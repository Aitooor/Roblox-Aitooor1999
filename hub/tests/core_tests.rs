use std::time::Duration;

use swarm_hub::auth::rate_limit::RateLimiter;
use swarm_hub::auth::tokens::{
    can_manage_tokens, can_release_claim, generate_token, hash_token, verify_token_hash,
};
use swarm_hub::domain::models::{
    HubError, MessageKind, NewClaim, NewHandoff, NewMessage, NewProviderProfile, NewTask,
    PatchProviderProfile, PatchTask, ProviderStatus, Role, TaskStatus,
};
use swarm_hub::domain::paths::{normalize_path, paths_overlap};
use swarm_hub::store::memory::MemoryStore;
use swarm_hub::store::HubStore;

#[test]
fn path_normalization_and_validation() {
    assert!(normalize_path("src/*/*").is_err());
    assert!(normalize_path("src/*/file").is_err());
    assert_eq!(
        normalize_path(r".\src\games\lumen\init.lua").unwrap(),
        "src/games/lumen/init.lua"
    );
    assert_eq!(
        normalize_path("/").err(),
        Some(HubError::bad_request("absolute paths are not allowed"))
    );
    assert_eq!(
        normalize_path("./").err(),
        Some(HubError::bad_request("path cannot be empty"))
    );
    assert!(matches!(
        normalize_path("src/../secret"),
        Err(HubError::BadRequest(_))
    ));
    assert!(matches!(
        normalize_path("C:\\Windows\\System32"),
        Err(HubError::BadRequest(_))
    ));
    assert!(matches!(
        normalize_path("src/foo\0bar"),
        Err(HubError::BadRequest(_))
    ));
}

#[test]
fn path_overlap_rules() {
    assert!(paths_overlap(
        "src/games/lumen/init.lua",
        "src/games/lumen/init.lua"
    ));
    assert!(paths_overlap("src/games/lumen", "src/games/lumen/init.lua"));
    assert!(paths_overlap(
        "src/games/lumen/*",
        "src/games/lumen/client/ui.luau"
    ));
    assert!(paths_overlap("src/games/*", "src/games/lumen"));
    assert!(!paths_overlap("src/game", "src/games/lumen"));
    assert!(!paths_overlap(
        "src/games/lumen/*",
        "src/framework/net.luau"
    ));
}

#[test]
fn token_generation_hashing_and_permissions() {
    let raw = generate_token();
    assert!(raw.starts_with("hub_"));
    assert_eq!(raw.len(), 68);
    assert!(raw[4..]
        .chars()
        .all(|c| c.is_ascii_hexdigit() && !c.is_ascii_uppercase()));

    let digest = hash_token(&raw);
    assert_eq!(digest.len(), 64);
    assert!(verify_token_hash(&raw, &digest));
    assert!(!verify_token_hash("hub_wrong", &digest));

    assert!(can_manage_tokens(Role::Admin));
    assert!(!can_manage_tokens(Role::Member));
    assert!(can_release_claim(Role::Admin, "aldo", "aitor"));
    assert!(can_release_claim(Role::Member, "aitor", "aitor"));
    assert!(!can_release_claim(Role::Member, "aldo", "aitor"));
}

#[test]
fn rate_limiter_enforces_window_per_key() {
    let limiter = RateLimiter::new(2);
    assert!(limiter.check("aitor").is_ok());
    assert!(limiter.check("aitor").is_ok());
    assert!(matches!(
        limiter.check("aitor"),
        Err(HubError::RateLimited(_))
    ));
    assert!(limiter.check("aldo").is_ok());
}

#[tokio::test]
async fn memory_store_board_tasks_and_votes() {
    let store = MemoryStore::new();
    let overview = store.overview("roblox").await.unwrap();
    assert_eq!(overview.project.slug, "roblox");
    assert_eq!(overview.project.repo, "Aitooor/Roblox");

    let m1 = store
        .post_message(
            "roblox",
            NewMessage {
                task_id: None,
                author: "aitor".into(),
                client_ai: "claude".into(),
                kind: MessageKind::Idea,
                body: "Add laser tag arena".into(),
                mentions: vec!["aldo".into()],
            },
        )
        .await
        .unwrap();
    let m2 = store
        .post_message(
            "roblox",
            NewMessage {
                task_id: None,
                author: "aldo".into(),
                client_ai: "codex".into(),
                kind: MessageKind::Note,
                body: "Sounds fun".into(),
                mentions: vec![],
            },
        )
        .await
        .unwrap();
    assert_eq!(m1.seq, 1);
    assert_eq!(m2.seq, 2);

    let since = store.list_messages("roblox", Some(1), 50).await.unwrap();
    assert_eq!(since.len(), 1);
    assert_eq!(since[0].seq, 2);

    let votes = store.toggle_idea_vote(m1.seq, "aitor", 1).await.unwrap();
    assert_eq!(votes.len(), 1);
    assert_eq!(votes[0].vote, 1);
    let votes = store.toggle_idea_vote(m1.seq, "aldo", -1).await.unwrap();
    assert_eq!(votes.len(), 2);
    let votes = store.toggle_idea_vote(m1.seq, "aitor", -1).await.unwrap();
    assert_eq!(votes.len(), 2);
    assert!(votes.iter().all(|v| v.vote == -1));
    let votes = store.toggle_idea_vote(m1.seq, "aitor", -1).await.unwrap();
    assert_eq!(votes.len(), 1);
    assert_eq!(votes[0].voter, "aldo");
    assert_eq!(votes[0].vote, -1);

    let t = store
        .create_task(
            "roblox",
            NewTask {
                parent_id: None,
                title: "Build laser tag".into(),
                status: None,
                owner: Some("aitor".into()),
                branch: Some("feat/laser-tag".into()),
                pr_url: None,
                tg_topic_id: None,
            },
        )
        .await
        .unwrap();
    assert_eq!(t.status, TaskStatus::Todo);

    let patched = store
        .patch_task(
            t.id,
            PatchTask {
                status: Some(TaskStatus::Doing),
                ..Default::default()
            },
        )
        .await
        .unwrap();
    assert_eq!(patched.status, TaskStatus::Doing);
    assert_eq!(
        store
            .list_tasks("roblox", Some(TaskStatus::Doing))
            .await
            .unwrap()
            .len(),
        1
    );
    assert_eq!(store.get_task(t.id).await.unwrap().id, t.id);
}

#[tokio::test]
async fn memory_store_claims_conflicts_expiry_and_roles() {
    let store = MemoryStore::new();

    let c1 = store
        .acquire_claim(
            "roblox",
            NewClaim {
                session_id: None,
                renew_id: None,
                path_pattern: "src/games/lumen/*".into(),
                owner: "aitor".into(),
                task_id: None,
                reason: "implementing combat".into(),
                ttl_secs: 60,
            },
        )
        .await
        .unwrap();

    // Overlapping claim by different actor -> 409 Conflict
    let conflict = store
        .acquire_claim(
            "roblox",
            NewClaim {
                session_id: None,
                renew_id: None,
                path_pattern: "src/games/lumen/init.lua".into(),
                owner: "aldo".into(),
                task_id: None,
                reason: "conflict".into(),
                ttl_secs: 60,
            },
        )
        .await;
    assert!(matches!(conflict, Err(HubError::Conflict(_))));

    // Same owner renewal extends TTL
    let renewed = store
        .acquire_claim(
            "roblox",
            NewClaim {
                session_id: None,
                renew_id: Some(c1.id),
                path_pattern: "./src/games/lumen/*".into(),
                owner: "aitor".into(),
                task_id: None,
                reason: "still working".into(),
                ttl_secs: 120,
            },
        )
        .await
        .unwrap();
    assert_eq!(renewed.id, c1.id);
    assert!(renewed.expires_at > c1.expires_at);

    // Member cannot release another actor's claim -> 403 Forbidden
    let forbidden = store.release_claim(c1.id, "aldo", Role::Member, None).await;
    assert!(matches!(forbidden, Err(HubError::Forbidden(_))));

    // Admin can override release
    let released = store
        .release_claim(c1.id, "aldo", Role::Admin, None)
        .await
        .unwrap();
    assert_eq!(released.id, c1.id);

    // Short TTL expires automatically
    let _short = store
        .acquire_claim(
            "roblox",
            NewClaim {
                session_id: None,
                renew_id: None,
                path_pattern: "src/framework/*".into(),
                owner: "aitor".into(),
                task_id: None,
                reason: "quick".into(),
                ttl_secs: 1,
            },
        )
        .await
        .unwrap();
    tokio::time::sleep(Duration::from_millis(1100)).await;
    assert!(store.list_claims("roblox").await.unwrap().is_empty());
}

#[tokio::test]
async fn memory_store_handoffs_providers_and_tokens() {
    let store = MemoryStore::new();
    assert!(store.latest_handoff("roblox").await.unwrap().is_none());

    let h = store
        .save_handoff(
            "roblox",
            NewHandoff {
                session_id: None,
                task_id: None,
                author: "aitor".into(),
                client_ai: "claude".into(),
                branch: Some("feat/lumen".into()),
                worktree: None,
                summary: "Finished combat loop".into(),
                next_steps: "Add SFX".into(),
                touched_files: vec!["src/games/lumen/combat.luau".into()],
                open_risks: "None".into(),
                resume_prompt: "Continue with SFX".into(),
            },
        )
        .await
        .unwrap();
    assert_eq!(
        store.latest_handoff("roblox").await.unwrap().unwrap().id,
        h.id
    );

    let p = store
        .upsert_provider(NewProviderProfile {
            owner: "aitor".into(),
            provider: "anthropic".into(),
            label: "personal".into(),
            env_key_name: "ANTHROPIC_API_KEY".into(),
            status: None,
            cooldown_until: None,
            priority: Some(10),
        })
        .await
        .unwrap();
    assert_eq!(p.status, ProviderStatus::Active);

    let forbidden = store
        .patch_provider(
            p.id,
            "aldo",
            Role::Member,
            PatchProviderProfile {
                status: Some(ProviderStatus::Disabled),
                ..Default::default()
            },
        )
        .await;
    assert!(matches!(forbidden, Err(HubError::Forbidden(_))));

    let updated = store
        .patch_provider(
            p.id,
            "aitor",
            Role::Member,
            PatchProviderProfile {
                status: Some(ProviderStatus::Cooldown),
                ..Default::default()
            },
        )
        .await
        .unwrap();
    assert_eq!(updated.status, ProviderStatus::Cooldown);

    let (rec, raw) = store
        .create_token("aitor", Role::Admin, "dev-pc")
        .await
        .unwrap();
    let ident = store.authenticate_token(&raw).await.unwrap();
    assert_eq!(ident.token_id, rec.id);
    assert_eq!(ident.actor, "aitor");
    assert_eq!(ident.role, Role::Admin);

    let revoked = store.revoke_actor_tokens("aitor").await.unwrap();
    assert_eq!(revoked, 1);
    assert!(matches!(
        store.authenticate_token(&raw).await,
        Err(HubError::Unauthorized(_))
    ));
}
