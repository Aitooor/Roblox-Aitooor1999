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
    store: Arc<dyn HubStore>,
    aitor_token: String,
    aldo_token: String,
    config: Arc<Config>,
}

async fn setup() -> TestHarness {
    harness(Arc::new(MemoryStore::new())).await
}
async fn harness(store: Arc<dyn HubStore>) -> TestHarness {
    harness_role(store, Role::Member).await
}
async fn harness_role(store: Arc<dyn HubStore>, aldo_role: Role) -> TestHarness {
    let (_, aitor_token) = store
        .create_token("aitor", Role::Admin, "primary")
        .await
        .expect("aitor token");
    let (_, aldo_token) = store
        .create_token("aldo", aldo_role, "chatgpt")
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
        telegram_owner_id: Some("aitor:12345,aldo:98765".to_string()),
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
        Some(json!({ "vote": 1 })),
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(votes.as_array().unwrap().len(), 1);
    assert_eq!(votes[0]["vote"], 1);

    let (st, votes) = send_json(
        &h.app,
        "POST",
        &format!("/v1/messages/{seq}/vote"),
        Some(&h.aitor_token),
        Some(json!({ "vote": -1 })),
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(votes.as_array().unwrap().len(), 1);
    assert_eq!(votes[0]["vote"], -1);

    let (st, votes) = send_json(
        &h.app,
        "POST",
        &format!("/v1/messages/{seq}/vote"),
        Some(&h.aitor_token),
        Some(json!({ "vote": -1 })),
    )
    .await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(votes.as_array().unwrap().len(), 0);

    let (st, _) = send_json(
        &h.app,
        "POST",
        &format!("/v1/messages/{seq}/vote"),
        Some(&h.aitor_token),
        Some(json!({ "vote": 0 })),
    )
    .await;
    assert_eq!(st, StatusCode::BAD_REQUEST);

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
    assert_eq!(list["result"]["tools"].as_array().unwrap().len(), 9);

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
        "repository":{"full_name":"Aitooor/Roblox"}, "action": "opened",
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
    let mut no_allowlist = (*h.config).clone();
    no_allowlist.telegram_owner_id = None;
    assert!(handle_update_at(
        h.store.as_ref(),
        &mut state,
        &idea_update,
        &no_allowlist,
        now
    )
    .await
    .unwrap()
    .is_empty());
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
    let mut wrong = vote_update.clone();
    wrong.callback_query.as_mut().unwrap().from.id = 98765;
    handle_update_at(h.store.as_ref(), &mut state, &wrong, &h.config, now)
        .await
        .unwrap();
    assert!(h.store.list_idea_votes(seq).await.unwrap().is_empty());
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

async fn call_tool(h: &TestHarness, name: &str, arguments: Value) -> Value {
    let (status, reply) = send_json(
        &h.app,
        "POST",
        "/mcp",
        Some(&h.aitor_token),
        Some(json!({
            "jsonrpc": "2.0", "id": 7, "method": "tools/call",
            "params": {"name": name, "arguments": arguments}
        })),
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(reply["result"]["isError"], false, "{reply}");
    serde_json::from_str(reply["result"]["content"][0]["text"].as_str().unwrap()).unwrap()
}

#[tokio::test]
async fn interleaved_reviews_restore_the_right_task_across_clients() {
    let h = setup().await;
    let a = call_tool(
        &h,
        "task_upsert",
        json!({"title":"Build inventory", "status":"doing"}),
    )
    .await;
    let b = call_tool(&h, "task_upsert", json!({"title":"Build shop"})).await;
    let id = a["id"].as_str().unwrap();
    let slot = format!(".hub/tasks/{id}");
    let lock = call_tool(
        &h,
        "claim_acquire",
        json!({"path_pattern":slot,"task_id":id}),
    )
    .await;
    call_tool(&h,"handoff_sync", json!({"mode":"save","task_id":id,"summary":"Inventory ready","next_steps":"Review the diff"})).await;
    call_tool(&h, "task_upsert", json!({"id":id,"status":"review"})).await;
    call_tool(&h, "claim_release", json!({"id":lock["id"]})).await;
    let aldo = Some(h.aldo_token.as_str());
    let (status, _) = send_json(&h.app,"POST","/v1/handoffs",aldo,Some(json!({
        "task_id":b["id"], "summary":"Shop ready","next_steps":"Test","resume_prompt":"Review shop"
    }))).await;
    assert_eq!(status, StatusCode::CREATED);
    let global = call_tool(&h, "handoff_sync", json!({"mode":"get"})).await;
    assert_eq!(global["handoff"]["task_id"], b["id"]);
    let selected = call_tool(&h, "handoff_sync", json!({"mode":"get","task_id":id})).await;
    assert_eq!(selected["handoff"]["summary"], "Inventory ready");
    let (status, review) = send_json(
        &h.app,
        "GET",
        &format!("/v1/handoffs/latest?task_id={id}"),
        aldo,
        None,
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(review, selected["handoff"]);
    let (status, _) = send_json(
        &h.app,
        "POST",
        "/v1/claims",
        aldo,
        Some(json!({"task_id":id,"path_pattern":slot,"reason":"Independent review"})),
    )
    .await;
    assert_eq!(status, StatusCode::CREATED);
    let missing = call_tool(
        &h,
        "handoff_sync",
        json!({"mode":"get","task_id":uuid::Uuid::new_v4()}),
    )
    .await;
    assert!(missing["handoff"].is_null());
}

#[tokio::test]
async fn same_actor_requires_explicit_renewal_even_for_the_same_task() {
    let h = setup().await;
    let token = Some(h.aitor_token.as_str());
    let request = json!({"path_pattern":"src/shared","reason":"Codex"});
    let (first, second) = tokio::join!(
        send_json(&h.app, "POST", "/v1/claims", token, Some(request.clone())),
        send_json(&h.app, "POST", "/v1/claims", token, Some(request.clone()))
    );
    let (winner, loser) = if first.0 == StatusCode::CREATED {
        (first, second)
    } else {
        (second, first)
    };
    assert_eq!(winner.0, StatusCode::CREATED);
    assert_eq!(loser.0, StatusCode::CONFLICT);
    let id = &winner.1["id"];
    for invalid in [
        json!({"path_pattern":"src/shared/init.lua","reason":"Editor"}),
        json!({"path_pattern":"src/shared","reason":"Other task","renew_id":id,"task_id":uuid::Uuid::new_v4()}),
        json!({"path_pattern":"elsewhere","reason":"Moved","renew_id":id}),
    ] {
        let (st, _) = send_json(&h.app, "POST", "/v1/claims", token, Some(invalid)).await;
        assert_eq!(st, StatusCode::CONFLICT);
    }
    let renewal = json!({"path_pattern":"src/shared","renew_id":id,"reason":"Continuing"});
    let updated = call_tool(&h, "claim_acquire", renewal.clone()).await;
    assert_eq!(updated["id"], *id);
    call_tool(&h, "claim_release", json!({"id":id})).await;
    let (st, _) = send_json(&h.app, "POST", "/v1/claims", token, Some(renewal)).await;
    assert_eq!(st, StatusCode::CONFLICT);
}

#[tokio::test]
async fn multi_session_coordination() {
    coordination(setup().await, None).await
}

#[sqlx::test(migrations = "./migrations")]
#[ignore = "requires a disposable PostgreSQL server with CREATEDB"]
async fn postgres_coordination(pool: sqlx::PgPool) {
    use swarm_hub::store::pg::PgStore;
    let h = harness(Arc::new(PgStore::from_pool(pool.clone()))).await;
    coordination(h, Some(pool)).await
}

async fn coordination(h: TestHarness, pool: Option<sqlx::PgPool>) {
    let a = Some(h.aitor_token.as_str());
    let b = Some(h.aldo_token.as_str());
    let request = |method, uri: &str, token, body| {
        let uri = uri.to_owned();
        let app = &h.app;
        async move { send_json(app, method, &uri, token, body).await }
    };
    assert_eq!(
        request("GET", "/v1/overview?project=other", a, None)
            .await
            .0,
        StatusCode::FORBIDDEN
    );
    let mut bot = BotState::new();
    bot.topic_map.insert(8, TopicKind::Crear);
    let update: TgUpdate = serde_json::from_value(json!({"update_id":42,"message":{
        "message_id":51,"message_thread_id":8,"from":{"id":12345,"first_name":"Aitor"},
        "chat":{"id":-1005744084268_i64},"date":Utc::now().timestamp(),"text":"Inventory system"
    }}))
    .unwrap();
    handle_update_at(h.store.as_ref(), &mut bot, &update, &h.config, Utc::now())
        .await
        .unwrap();
    let ov = call_tool(&h, "hub_overview", json!({})).await;
    let parent = &ov["tasks"][0]["id"];
    assert!(parent.is_string());
    let child = json!({"title":"Inventory UI","branch":"feat/inventory-ui","parent_id":parent});
    let (one, two) = tokio::join!(
        request("POST", "/v1/tasks", a, Some(child.clone())),
        request("POST", "/v1/tasks", b, Some(child))
    );
    let (created, other) = if one.0 == StatusCode::CREATED {
        (one, two)
    } else {
        (two, one)
    };
    assert_eq!(created.0, StatusCode::CREATED, "{created:?}");
    assert_eq!(other.0, StatusCode::CONFLICT);
    assert_eq!(created.1["parent_id"], *parent);
    let id = created.1["id"].as_str().unwrap();
    let slot = format!(".hub/tasks/{id}");
    let task = format!("/v1/tasks/{id}");
    let new_session = || uuid::Uuid::new_v4();
    let codex = new_session();
    let other_window = new_session();
    let lock = |sid, reason: &str, path: &str| {
        Some(json!({"task_id":id,"path_pattern":path,"session_id":sid,"reason":reason}))
    };
    let (x, y) = tokio::join!(
        request("POST", "/v1/claims", a, lock(codex, "Codex", &slot)),
        request("POST", "/v1/claims", a, lock(other_window, "Codex", &slot))
    );
    let (won, lost) = if x.0 == StatusCode::CREATED {
        (x, y)
    } else {
        (y, x)
    };
    assert_eq!(won.0, StatusCode::CREATED, "{won:?}");
    assert_eq!(lost.0, StatusCode::CONFLICT);
    let sid = &won.1["session_id"];
    let claim = &won.1["id"].as_str().unwrap();
    assert_eq!(
        request(
            "POST",
            "/v1/claims",
            b,
            lock(new_session(), "ChatGPT", &slot)
        )
        .await
        .0,
        StatusCode::CONFLICT
    );
    assert_eq!(
        request("DELETE", &format!("/v1/claims/{claim}"), a, None)
            .await
            .0,
        StatusCode::FORBIDDEN
    );
    assert_eq!(
        request(
            "PATCH",
            &task,
            a,
            Some(json!({"owner":"other","session_id":new_session()}))
        )
        .await
        .0,
        StatusCode::CONFLICT
    );
    assert_eq!(
        request("PATCH", &task, b, Some(json!({"status":"done"})))
            .await
            .0,
        StatusCode::CONFLICT
    );
    call_tool(
        &h,
        "task_upsert",
        json!({"id":id,"owner":"aitor","status":"doing","session_id":sid}),
    )
    .await;
    let (x, y) = tokio::join!(
        request(
            "POST",
            "/v1/claims",
            a,
            lock(new_session(), "Antigravity", "src/UI")
        ),
        request(
            "POST",
            "/v1/claims",
            a,
            lock(new_session(), "OpenCode", "src/ui/icon.lua")
        )
    );
    assert!(
        [x.0, y.0].contains(&StatusCode::CONFLICT) && [x.0, y.0].contains(&StatusCode::CREATED)
    );
    let checkpoint = json!({"mode":"save","task_id":id,"session_id":sid,"summary":"UI checkpoint","next_steps":"Review"});
    call_tool(&h, "handoff_sync", checkpoint).await;
    call_tool(
        &h,
        "handoff_sync",
        json!({"mode":"save","task_id":parent,"summary":"Different task"}),
    )
    .await;
    call_tool(&h,"board_post",json!({"kind":"decision","task_id":id,"body":"Please review inventory","mentions":["aldo"]})).await;
    let inbox = request(
        "GET",
        &format!("/v1/messages?mention=aldo&task_id={id}"),
        b,
        None,
    )
    .await;
    assert_eq!(inbox.1[0]["kind"], "decision");
    assert_eq!(
        call_tool(&h, "board_read", json!({"mention":"other"})).await["messages"],
        json!([])
    );
    assert_eq!(
        call_tool(&h, "hub_search", json!({"query":"inventory"})).await["tasks"]
            .as_array()
            .unwrap()
            .len(),
        2
    );
    if let Some(pool) = pool {
        // Simulate a lost client by advancing its lease to expiration without a release request.
        sqlx::query("UPDATE claims SET expires_at=now()-interval '1 second'")
            .execute(&pool)
            .await
            .unwrap();
        assert_eq!(request("GET", "/v1/claims", b, None).await.1, json!([]));
        assert_eq!(
            request(
                "PATCH",
                &task,
                a,
                Some(json!({"session_id":sid,"status":"done"}))
            )
            .await
            .0,
            StatusCode::CONFLICT
        );
    } else {
        call_tool(&h, "claim_release", json!({"id":claim,"session_id":sid})).await;
    }
    let reviewer = new_session();
    assert_eq!(
        request("POST", "/v1/claims", b, lock(reviewer, "ChatGPT", &slot))
            .await
            .0,
        StatusCode::CREATED
    );
    let mut lookup = update;
    lookup.message.as_mut().unwrap().text = Some(format!("/handoff {}", &id[..8]));
    let replies = handle_update_at(h.store.as_ref(), &mut bot, &lookup, &h.config, Utc::now())
        .await
        .unwrap();
    assert!(
        matches!(&replies[0],BotAction::SendMessage{text,..} if text.contains("UI checkpoint"))
    );
    let restored = request("GET", &format!("/v1/handoffs/latest?task_id={id}"), b, None).await;
    assert_eq!(restored.1["summary"], "UI checkpoint");
    assert_eq!(
        request(
            "PATCH",
            &task,
            b,
            Some(json!({"status":"review","session_id":reviewer}))
        )
        .await
        .0,
        StatusCode::OK
    );
    let note = json!({"task_id":id,"body":"Review complete","mentions":["aitor"]});
    assert_eq!(
        request("POST", "/v1/messages", b, Some(note)).await.0,
        StatusCode::CREATED
    );
    assert_eq!(
        call_tool(&h, "board_read", json!({"mention":"aitor","task_id":id})).await["messages"][0]
            ["author"],
        "aldo"
    );
}

#[tokio::test]
async fn board_windows_and_unassignment() {
    let h = setup().await;
    for body in ["old", "new"] {
        call_tool(&h, "board_post", json!({"body":body})).await;
    }
    for (args, expected) in [
        (json!({"limit":1}), "new"),
        (json!({"limit":1,"since":0}), "old"),
    ] {
        assert_eq!(
            call_tool(&h, "board_read", args).await["messages"][0]["body"],
            expected
        );
    }
    let task = call_tool(
        &h,
        "task_upsert",
        json!({"title":"Queue","owner":"aitor","branch":"feat/queue"}),
    )
    .await;
    let uri = format!("/v1/tasks/{}", task["id"].as_str().unwrap());
    let (status, result) = send_json(
        &h.app,
        "PATCH",
        &uri,
        Some(&h.aitor_token),
        Some(json!({"owner":null})),
    )
    .await;
    assert_eq!(status, StatusCode::OK);
    assert_eq!(result["branch"], "feat/queue");
    assert!(result["owner"].is_null());
}

#[tokio::test]
async fn authenticated_profile_and_updated_telegram_ideas() {
    let h = setup().await;
    let (st, me) = send_json(&h.app, "GET", "/v1/me", Some(&h.aldo_token), None).await;
    assert_eq!(st, StatusCode::OK);
    assert_eq!(me["actor"], "aldo");
    assert_eq!(me["repo"], "Aitooor/Roblox");
    assert_eq!(
        send_json(&h.app, "GET", "/v1/me", None, None).await.0,
        StatusCode::UNAUTHORIZED
    );
    let task = call_tool(&h, "task_upsert", json!({"title":"initial"})).await;
    let changed = call_tool(
        &h,
        "task_upsert",
        json!({"id":task["id"],"title":format!("hub_{}","f".repeat(64))}),
    )
    .await;
    assert_eq!(changed["title"], "[REDACTED]");
    let mut state = BotState::new();
    state.topic_map.insert(2, TopicKind::Ideas);
    let now = Utc::now();
    let msg = json!({"message_id":51,"message_thread_id":2,"from":{"id":12345,"first_name":"Aitor"},"chat":{"id":-1005744084268_i64},"date":now.timestamp(),"text":"Old idea"});
    let add: TgUpdate = serde_json::from_value(json!({"update_id":42,"message":msg})).unwrap();
    handle_update_at(h.store.as_ref(), &mut state, &add, &h.config, now)
        .await
        .unwrap();
    let seq = h.store.list_messages("roblox", None, 1).await.unwrap()[0].seq;
    h.store
        .update_message_body(seq, "Revised idea")
        .await
        .unwrap();
    for _ in 0..101 {
        call_tool(&h, "board_post", json!({"body":"later"})).await;
    }
    let promote:TgUpdate=serde_json::from_value(json!({"update_id":43,"callback_query":{"id":"a","from":{"id":98765,"first_name":"Aldo"},"message":msg,"data":format!("idea:promote:{seq}")}})).unwrap();
    handle_update_at(h.store.as_ref(), &mut state, &promote, &h.config, now)
        .await
        .unwrap();
    assert_eq!(
        h.store
            .list_tasks("roblox", None)
            .await
            .unwrap()
            .last()
            .unwrap()
            .title,
        "Revised idea"
    );
    h.store.delete_message(seq).await.unwrap();
    handle_update_at(h.store.as_ref(), &mut state, &promote, &h.config, now)
        .await
        .unwrap();
    assert_eq!(h.store.list_tasks("roblox", None).await.unwrap().len(), 2);
}

#[tokio::test]
async fn game_admin_cannot_manage_infrastructure() {
    let h = harness_role(Arc::new(MemoryStore::new()), Role::Admin).await;
    let aldo = Some(h.aldo_token.as_str());
    let aitor = Some(h.aitor_token.as_str());
    let (_, me) = send_json(&h.app, "GET", "/v1/me", aldo, None).await;
    assert_eq!(me["role"], "admin");
    assert_eq!(me["infrastructure"], false);
    for path in [
        "Hub/src/main.rs",
        "hub/src/telegram",
        ".github",
        "scripts/*",
        "AGENTS.md",
        "docs/INFRASTRUCTURE.md",
        "*",
    ] {
        assert_eq!(
            send_json(
                &h.app,
                "POST",
                "/v1/claims",
                aldo,
                Some(json!({"path_pattern":path,"reason":"test"}))
            )
            .await
            .0,
            StatusCode::FORBIDDEN
        );
    }
    let (_, lock) = send_json(
        &h.app,
        "POST",
        "/v1/claims",
        aitor,
        Some(json!({"path_pattern":"hub","reason":"test"})),
    )
    .await;
    let url = format!("/v1/claims/{}", lock["id"].as_str().unwrap());
    assert_eq!(
        send_json(&h.app, "DELETE", &url, aldo, None).await.0,
        StatusCode::FORBIDDEN
    );
    assert_eq!(
        send_json(
            &h.app,
            "POST",
            "/v1/providers",
            aldo,
            Some(json!({"provider":"test","label":"test","env_key_name":"TEST_KEY"}))
        )
        .await
        .0,
        StatusCode::FORBIDDEN
    );
    assert_eq!(
        send_json(
            &h.app,
            "POST",
            "/v1/claims",
            aldo,
            Some(json!({"path_pattern":"src/framework","reason":"game"}))
        )
        .await
        .0,
        StatusCode::CREATED
    );
}
