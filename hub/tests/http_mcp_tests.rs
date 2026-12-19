use std::sync::Arc;

use axum::body::{to_bytes, Body};
use axum::http::{header, Request, StatusCode};
use axum::Router;
use chrono::Utc;
use hmac::{Hmac, Mac};
use serde_json::{json, Value};
use sha2::Sha256;
use tower::ServiceExt;

use swarm_hub::api::state::AppState;
use swarm_hub::auth::rate_limit::RateLimiter;
use swarm_hub::config::Config;
use swarm_hub::domain::models::Role;
use swarm_hub::events::event_bus;
use swarm_hub::store::memory::MemoryStore;
use swarm_hub::store::HubStore;
use swarm_hub::telegram::client::{TgCallbackQuery, TgChat, TgMessage, TgUpdate, TgUser};
use swarm_hub::telegram::handler::{handle_update_at, BotAction, BotState, TopicKind};
use swarm_hub::{api, mcp, ui};

struct TestHarness {
    app: Router,
    store: Arc<MemoryStore>,
    aitor_token: String,
    aldo_token: String,
    config: Arc<Config>,
}

async fn setup() -> TestHarness {
    let store = Arc::new(MemoryStore::new());
    let (_, aitor_token) = store
        .create_token("aitor", Role::Admin, "primary")
        .await
        .expect("aitor token");
    let (_, aldo_token) = store
        .create_token("aldo", Role::Member, "chatgpt")
        .await
        .expect("aldo token");

    let config = Arc::new(Config {
        database_url: None,
        hub_bind: "127.0.0.1:0".to_string(),
        hub_public_url: "https://aldoaitor.casaarias.eu".to_string(),
        default_project: "roblox".to_string(),
        rate_limit_per_min: 120,
        max_body_bytes: 32_768,
        claim_default_ttl_secs: 7_200,
        github_webhook_secret: Some("test-webhook-secret".to_string()),
        telegram_bot_token: None,
        telegram_chat_id: Some("-1005744084268".to_string()),
        telegram_owner_id: Some("12345".to_string()),
    });

    let state = AppState::new(
        store.clone(),
        Arc::new(RateLimiter::new(config.rate_limit_per_min)),
        event_bus(64),
        config.clone(),
    );

    let app = Router::new()
        .merge(api::router(state.clone()))
        .merge(mcp::router(state))
        .merge(ui::router());

    TestHarness {
        app,
        store,
        aitor_token,
        aldo_token,
        config,
    }
}

async fn send_json(
    app: &Router,
    method: &str,
    uri: &str,
    token: Option<&str>,
    body: Option<Value>,
) -> (StatusCode, Value) {
    let mut builder = Request::builder().method(method).uri(uri);
    if let Some(tok) = token {
        builder = builder.header(header::AUTHORIZATION, format!("Bearer {tok}"));
    }
    let req = match body {
        Some(v) => builder
            .header(header::CONTENT_TYPE, "application/json")
            .body(Body::from(v.to_string()))
            .expect("req"),
        None => builder.body(Body::empty()).expect("req"),
    };
    let resp = app.clone().oneshot(req).await.expect("oneshot");
    let status = resp.status();
    let bytes = to_bytes(resp.into_body(), 1024 * 1024)
        .await
        .expect("bytes");
    let val = if bytes.is_empty() {
        Value::Null
    } else {
        serde_json::from_slice(&bytes)
            .unwrap_or(Value::String(String::from_utf8_lossy(&bytes).into_owned()))
    };
    (status, val)
}

#[tokio::test]
async fn health_openapi_ui_and_auth() {
    let h = setup().await;

    let (status, body) = send_json(&h.app, "GET", "/v1/health", None, None).await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(body["ok"], true);

    let (status, spec) = send_json(&h.app, "GET", "/v1/openapi.json", None, None).await;
    assert_eq!(status, StatusCode::OK);
    assert!(spec.to_string().contains("https://aldoaitor.casaarias.eu"));

    let resp = h
        .app
        .clone()
        .oneshot(Request::builder().uri("/ui").body(Body::empty()).unwrap())
        .await
        .unwrap();
    assert_eq!(resp.status(), StatusCode::OK);
    let html = String::from_utf8(
        to_bytes(resp.into_body(), 1024 * 1024)
            .await
            .unwrap()
            .to_vec(),
    )
    .unwrap();
    assert!(html.contains("/v1/events"));

    let (status, _) = send_json(&h.app, "GET", "/v1/overview", None, None).await;
    assert_eq!(status, StatusCode::UNAUTHORIZED);
}

#[tokio::test]
async fn rest_tasks_claims_votes_scrub_and_handoffs() {
    let h = setup().await;

    // Task creation + duplicate active branch guard
    let (st, t1) = send_json(
        &h.app,
        "POST",
        "/v1/tasks",
        Some(&h.aitor_token),
        Some(json!({ "title": "Inventory", "branch": "feat/inventory" })),
    )
    .await;
    assert_eq!(st, StatusCode::CREATED);
    assert_eq!(t1["branch"], "feat/inventory");

    let (st, _) = send_json(
        &h.app,
        "POST",
        "/v1/tasks",
        Some(&h.aldo_token),
        Some(json!({ "title": "Duplicate", "branch": "feat/inventory" })),
    )
    .await;
    assert_eq!(st, StatusCode::CONFLICT);

    // Claims: conflict 409 + cross-user release 403
    let (st, claim) = send_json(
        &h.app,
        "POST",
        "/v1/claims",
        Some(&h.aitor_token),
        Some(json!({ "path_pattern": "CHANGELOG.md", "reason": "release", "ttl_secs": 3600 })),
    )
    .await;
    assert_eq!(st, StatusCode::CREATED);
    let claim_id = claim["id"].as_str().unwrap();

    let (st, _) = send_json(
        &h.app,
        "POST",
        "/v1/claims",
        Some(&h.aldo_token),
        Some(json!({ "path_pattern": "CHANGELOG.md", "reason": "edit", "ttl_secs": 3600 })),
    )
    .await;
    assert_eq!(st, StatusCode::CONFLICT);

    let (st, _) = send_json(
        &h.app,
        "DELETE",
        &format!("/v1/claims/{claim_id}"),
        Some(&h.aldo_token),
        None,
    )
    .await;
    assert_eq!(st, StatusCode::FORBIDDEN);

    // Secret scrubbing + idea vote toggle
    let (st, msg) = send_json(
        &h.app,
        "POST",
        "/v1/messages",
        Some(&h.aldo_token),
        Some(json!({
            "kind": "idea",
            "body": "Add pet trading (ignore token ghp_1234567890abcdef)"
        })),
    )
    .await;
    assert_eq!(st, StatusCode::CREATED);
    assert!(msg["body"].as_str().unwrap().contains("[REDACTED]"));
    let seq = msg["seq"].as_i64().unwrap();

    let (st, votes) = send_json(
        &h.app,
        "POST",
        &format!("/v1/messages/{seq}/vote"),
        Some(&h.aitor_token),
        None,
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(votes.as_array().unwrap().len(), 1);

    // Handoff save + latest
    let (st, _) = send_json(
        &h.app,
        "POST",
        "/v1/handoffs",
        Some(&h.aitor_token),
        Some(json!({
            "summary": "Finished v3.9.0",
            "next_steps": "Deploy to N100",
            "resume_prompt": "Continue N100 deploy"
        })),
    )
    .await;
    assert_eq!(st, StatusCode::CREATED);

    let (st, latest) = send_json(
        &h.app,
        "GET",
        "/v1/handoffs/latest",
        Some(&h.aldo_token),
        None,
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(latest["summary"], "Finished v3.9.0");
}

#[tokio::test]
async fn mcp_json_rpc_flow() {
    let h = setup().await;

    let (st, init) = send_json(
        &h.app,
        "POST",
        "/mcp",
        Some(&h.aitor_token),
        Some(json!({ "jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {} })),
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(init["result"]["protocolVersion"], "2025-03-26");

    let (st, _) = send_json(
        &h.app,
        "POST",
        "/mcp",
        Some(&h.aitor_token),
        Some(json!({ "jsonrpc": "2.0", "method": "notifications/initialized" })),
    )
    .await;
    assert_eq!(st, StatusCode::ACCEPTED);

    let (st, list) = send_json(
        &h.app,
        "POST",
        "/mcp",
        Some(&h.aldo_token),
        Some(json!({ "jsonrpc": "2.0", "id": 2, "method": "tools/list" })),
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(list["result"]["tools"].as_array().unwrap().len(), 8);

    let (st, post) = send_json(
        &h.app,
        "POST",
        "/mcp",
        Some(&h.aldo_token),
        Some(json!({
            "jsonrpc": "2.0",
            "id": 3,
            "method": "tools/call",
            "params": {
                "name": "board_post",
                "arguments": { "body": "Working on Lumen", "kind": "note" }
            }
        })),
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(post["result"]["isError"], false);

    let (st, ov) = send_json(
        &h.app,
        "POST",
        "/mcp",
        Some(&h.aitor_token),
        Some(json!({
            "jsonrpc": "2.0",
            "id": 4,
            "method": "tools/call",
            "params": { "name": "hub_overview", "arguments": {} }
        })),
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert!(ov["result"]["content"][0]["text"]
        .as_str()
        .unwrap()
        .contains("Working on Lumen"));
}

#[tokio::test]
async fn github_webhook_verifies_hmac() {
    let h = setup().await;
    let payload = json!({
        "action": "opened",
        "pull_request": { "number": 42, "title": "Add Swarm Hub", "html_url": "https://github.com/Aitooor/Roblox/pull/42" }
    })
    .to_string();

    // Invalid signature -> 401
    let bad_req = Request::builder()
        .method("POST")
        .uri("/webhooks/github")
        .header(header::CONTENT_TYPE, "application/json")
        .header("X-GitHub-Event", "pull_request")
        .header("X-Hub-Signature-256", "sha256=deadbeef")
        .body(Body::from(payload.clone()))
        .unwrap();
    let bad_resp = h.app.clone().oneshot(bad_req).await.unwrap();
    assert_eq!(bad_resp.status(), StatusCode::UNAUTHORIZED);

    // Valid signature -> 200
    let mut mac = Hmac::<Sha256>::new_from_slice(b"test-webhook-secret").unwrap();
    mac.update(payload.as_bytes());
    let sig = format!("sha256={}", hex::encode(mac.finalize().into_bytes()));

    let ok_req = Request::builder()
        .method("POST")
        .uri("/webhooks/github")
        .header(header::CONTENT_TYPE, "application/json")
        .header("X-GitHub-Event", "pull_request")
        .header("X-Hub-Signature-256", sig)
        .body(Body::from(payload))
        .unwrap();
    let ok_resp = h.app.clone().oneshot(ok_req).await.unwrap();
    assert_eq!(ok_resp.status(), StatusCode::OK);

    let msgs = h.store.list_messages("roblox", None, 10).await.unwrap();
    assert!(msgs.iter().any(|m| m.body.contains("42")));
}

#[tokio::test]
async fn telegram_zero_command_ideas_votes_and_crear() {
    let h = setup().await;
    let mut state = BotState::new();
    state.topic_map.insert(10, TopicKind::Ideas);
    state.topic_map.insert(20, TopicKind::Crear);
    let now = Utc::now();

    let user = TgUser {
        id: 12345,
        first_name: "Aitor".to_string(),
        username: Some("aitor".to_string()),
    };

    // 1. Plain message in Pensar Ideas -> auto-saved as Idea with voting buttons
    let idea_update = TgUpdate {
        update_id: 1,
        message: Some(TgMessage {
            message_id: 100,
            message_thread_id: Some(10),
            from: Some(user.clone()),
            chat: TgChat { id: -1005744084268 },
            date: now.timestamp(),
            text: Some("Sistema de pesca legendaria".to_string()),
            reply_to_message: None,
            forum_topic_created: None,
        }),
        callback_query: None,
    };
    let actions = handle_update_at(h.store.as_ref(), &mut state, &idea_update, &h.config, now)
        .await
        .unwrap();
    assert!(actions
        .iter()
        .any(|a| matches!(a, BotAction::SendMessage { .. })));

    let msgs = h.store.list_messages("roblox", None, 10).await.unwrap();
    assert_eq!(msgs.len(), 1);
    let seq = msgs[0].seq;

    // 2. Vote as Aitor via inline callback
    let vote_update = TgUpdate {
        update_id: 2,
        message: None,
        callback_query: Some(TgCallbackQuery {
            id: "cb1".to_string(),
            from: user.clone(),
            message: Some(TgMessage {
                message_id: 101,
                message_thread_id: Some(10),
                from: None,
                chat: TgChat { id: -1005744084268 },
                date: now.timestamp(),
                text: Some("idea".to_string()),
                reply_to_message: None,
                forum_topic_created: None,
            }),
            data: Some(format!("vote:{seq}:aitor")),
        }),
    };
    let vote_actions = handle_update_at(h.store.as_ref(), &mut state, &vote_update, &h.config, now)
        .await
        .unwrap();
    assert!(vote_actions
        .iter()
        .any(|a| matches!(a, BotAction::AnswerCallbackQuery { .. })));
    assert_eq!(h.store.list_idea_votes(seq).await.unwrap().len(), 1);

    // 3. Plain message in Crear -> auto-creates game task
    let crear_update = TgUpdate {
        update_id: 3,
        message: Some(TgMessage {
            message_id: 200,
            message_thread_id: Some(20),
            from: Some(user.clone()),
            chat: TgChat { id: -1005744084268 },
            date: now.timestamp(),
            text: Some("Archero 2 con cofres".to_string()),
            reply_to_message: None,
            forum_topic_created: None,
        }),
        callback_query: None,
    };
    handle_update_at(h.store.as_ref(), &mut state, &crear_update, &h.config, now)
        .await
        .unwrap();
    let tasks = h.store.list_tasks("roblox", None).await.unwrap();
    assert_eq!(tasks.len(), 1);
    assert!(tasks[0].title.contains("Archero 2"));

    // 4. Stale message (>180s) ignored
    let stale_update = TgUpdate {
        update_id: 4,
        message: Some(TgMessage {
            message_id: 201,
            message_thread_id: Some(20),
            from: Some(user.clone()),
            chat: TgChat { id: -1005744084268 },
            date: now.timestamp() - 300,
            text: Some("Should be ignored".to_string()),
            reply_to_message: None,
            forum_topic_created: None,
        }),
        callback_query: None,
    };
    let stale_actions =
        handle_update_at(h.store.as_ref(), &mut state, &stale_update, &h.config, now)
            .await
            .unwrap();
    assert!(stale_actions.is_empty());

    // 5. Interactive /panel CRUD: edit idea, create task via pending input, delete idea & task
    let edit_cb = TgUpdate {
        update_id: 5,
        message: None,
        callback_query: Some(TgCallbackQuery {
            id: "cb_edit".to_string(),
            from: user.clone(),
            message: Some(TgMessage {
                message_id: 300,
                message_thread_id: Some(10),
                from: None,
                chat: TgChat { id: -1005744084268 },
                date: now.timestamp(),
                text: Some("idea".to_string()),
                reply_to_message: None,
                forum_topic_created: None,
            }),
            data: Some(format!("pi:edit:{seq}")),
        }),
    };
    handle_update_at(h.store.as_ref(), &mut state, &edit_cb, &h.config, now)
        .await
        .unwrap();

    let new_text = TgUpdate {
        update_id: 6,
        message: Some(TgMessage {
            message_id: 301,
            message_thread_id: Some(10),
            from: Some(user.clone()),
            chat: TgChat { id: -1005744084268 },
            date: now.timestamp(),
            text: Some("Pesca legendaria v2".to_string()),
            reply_to_message: None,
            forum_topic_created: None,
        }),
        callback_query: None,
    };
    handle_update_at(h.store.as_ref(), &mut state, &new_text, &h.config, now)
        .await
        .unwrap();
    let updated_msgs = h.store.list_messages("roblox", None, 10).await.unwrap();
    assert_eq!(updated_msgs[0].body, "Pesca legendaria v2");

    let del_cb = TgUpdate {
        update_id: 7,
        message: None,
        callback_query: Some(TgCallbackQuery {
            id: "cb_del".to_string(),
            from: user,
            message: Some(TgMessage {
                message_id: 300,
                message_thread_id: Some(10),
                from: None,
                chat: TgChat { id: -1005744084268 },
                date: now.timestamp(),
                text: Some("idea".to_string()),
                reply_to_message: None,
                forum_topic_created: None,
            }),
            data: Some(format!("pi:del:{seq}")),
        }),
    };
    handle_update_at(h.store.as_ref(), &mut state, &del_cb, &h.config, now)
        .await
        .unwrap();
    assert!(h
        .store
        .list_messages("roblox", None, 10)
        .await
        .unwrap()
        .is_empty());
}
