use crate::domain::models::HubError;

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

    let mut segments = Vec::new();
    for seg in trimmed.split('/') {
        if seg.is_empty() || seg == "." {
            continue;
        }
        if seg == ".." {
            return Err(HubError::bad_request("path traversal '..' is not allowed"));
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
