use crate::domain::models::{Claim, HubError, NewClaim};

/// Normalize a repo-relative path or glob pattern and reject traversal or absolute paths.
pub fn normalize_path(input: &str) -> Result<String, HubError> {
    if input.contains('\0') {
        return Err(HubError::bad_request("path contains null byte"));
    }

    let replaced = input.replace('\\', "/");
    let trimmed = replaced.trim();

    if trimmed.starts_with('/') || has_windows_drive_prefix(trimmed) {
        return Err(HubError::bad_request("absolute paths are not allowed"));
    }

    if trimmed.matches('*').count() > 1 {
        return Err(HubError::bad_request(
            "only one trailing wildcard is supported",
        ));
    }
    let mut segments = Vec::new();
    for seg in trimmed.split('/') {
        if seg.is_empty() || seg == "." {
            continue;
        }
        if seg == ".." {
            return Err(HubError::bad_request("path traversal '..' is not allowed"));
        }
        if seg.contains('*') && !(seg == "*" && trimmed.ends_with("/*")) && trimmed != "*" {
            return Err(HubError::bad_request("use a literal path or a trailing /*"));
        }
        segments.push(seg);
    }

    if segments.is_empty() {
        return Err(HubError::bad_request("path cannot be empty"));
    }

    Ok(segments.join("/"))
}

/// Check whether two normalized path patterns overlap on segment boundaries or trailing wildcards.
pub fn paths_overlap(a: &str, b: &str) -> bool {
    let na = normalize_path(a).unwrap_or_else(|_| a.to_string());
    let nb = normalize_path(b).unwrap_or_else(|_| b.to_string());

    let na = na.to_lowercase();
    let nb = nb.to_lowercase();
    if na == nb {
        return true;
    }

    let (pa, wa) = strip_trailing_wildcard(&na);
    let (pb, wb) = strip_trailing_wildcard(&nb);

    if pa.is_empty() || pb.is_empty() {
        return true;
    }

    if pa == pb {
        return true;
    }

    // Check segment-boundary prefix in both directions.
    // A bare directory prefix like "src/games" or wildcard "src/games/*" covers "src/games/lumen/init.lua".
    let _ = (wa, wb);
    is_segment_prefix(pa, pb) || is_segment_prefix(pb, pa)
}

fn has_windows_drive_prefix(s: &str) -> bool {
    let bytes = s.as_bytes();
    bytes.len() >= 2 && bytes[0].is_ascii_alphabetic() && bytes[1] == b':'
}

fn strip_trailing_wildcard(s: &str) -> (&str, bool) {
    if let Some(prefix) = s.strip_suffix("/*") {
        (prefix, true)
    } else if let Some(prefix) = s.strip_suffix('*') {
        (prefix.trim_end_matches('/'), true)
    } else {
        (s, false)
    }
}

fn is_segment_prefix(prefix: &str, target: &str) -> bool {
    target.starts_with(prefix) && target.as_bytes().get(prefix.len()) == Some(&b'/')
}

/// Two clients may authenticate as the same actor. Reacquisition is never implicit.
pub fn check_claim<'a>(
    active: impl Iterator<Item = &'a Claim>,
    norm: &str,
    input: &NewClaim,
) -> Result<(), HubError> {
    authorize_path(&input.owner, norm)?;
    if norm.to_ascii_lowercase().starts_with(".hub/")
        && !input
            .task_id
            .is_some_and(|id| norm == format!(".hub/tasks/{id}"))
    {
        return Err(HubError::bad_request(
            "use .hub/tasks/<task_id> with matching task_id",
        ));
    }
    let mut matched = false;
    for claim in active {
        if input.renew_id == Some(claim.id)
            && claim.owner == input.owner
            && claim.session_id == input.session_id
            && claim.task_id == input.task_id
            && claim.path_pattern == norm
        {
            matched = true;
        } else if paths_overlap(&claim.path_pattern, norm) {
            return Err(HubError::conflict(format!(
                "path '{}' overlaps active claim '{}' owned by '{}'",
                norm, claim.path_pattern, claim.owner
            )));
        }
    }
    if input.renew_id.is_some() && !matched {
        return Err(HubError::conflict("renewal does not match an active claim"));
    }
    Ok(())
}

/// Session IDs prevent accidental cross-client writes. They are public coordination labels.
pub fn check_reservation<'a>(
    active: impl Iterator<Item = &'a Claim>,
    id: uuid::Uuid,
    actor: Option<&str>,
    session: Option<uuid::Uuid>,
) -> Result<(), HubError> {
    let path = format!(".hub/tasks/{id}");
    let reservation = active.into_iter().find(|c| c.path_pattern == path);
    match reservation {
        Some(c) if Some(c.owner.as_str()) == actor && c.session_id == session => Ok(()),
        None if session.is_none() => Ok(()),
        _ => Err(HubError::conflict(
            "task reservation expired or held by another session",
        )),
    }
}

/// Game administration is shared. Only Aitor operates infrastructure.
pub fn authorize_path(actor: &str, path: &str) -> Result<(), HubError> {
    const INFRA: &[&str] = &[
        "hub",
        "bot",
        ".git",
        ".github",
        ".local",
        ".gitignore",
        "AGENTS.md",
        "docs/INFRASTRUCTURE.md",
        "scripts/setup-hub.py",
        "scripts/setup-hub.sh",
        "scripts/setup-hub.ps1",
        "scripts/git-sync.py",
        "tests/scripts/git-sync.spec.mjs",
        "tests/scripts/setup-hub.spec.mjs",
    ];
    if actor != "aitor" && INFRA.iter().any(|entry| paths_overlap(path, entry)) {
        return Err(HubError::forbidden(
            "Infrastructure is managed by Aitor only",
        ));
    }
    Ok(())
}
