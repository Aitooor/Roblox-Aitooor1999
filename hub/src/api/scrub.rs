const REDACTED: &str = "[REDACTED]";
const ROBLOX_WARNING_PREFIX: &str = "_|WARNING:-DO-NOT-SHARE-THIS";

/// Redact common secret/token patterns from user-supplied text before persisting.
pub fn scrub_secrets(input: &str) -> String {
    let bytes = input.as_bytes();
    let mut out = String::with_capacity(input.len());
    let mut i = 0;

    while i < input.len() {
        if let Some(len) = match_secret_at(input, bytes, i) {
            out.push_str(REDACTED);
            i += len;
            continue;
        }

        let ch = input[i..].chars().next().expect("valid char boundary");
        out.push(ch);
        i += ch.len_utf8();
    }

    out
}

fn match_secret_at(input: &str, bytes: &[u8], i: usize) -> Option<usize> {
    let rest = &input[i..];

    if rest.starts_with(ROBLOX_WARNING_PREFIX) {
        let mut end = ROBLOX_WARNING_PREFIX.len();
        for ch in rest[end..].chars() {
            if ch.is_whitespace() || ch == '"' {
                break;
            }
            end += ch.len_utf8();
        }
        return Some(end);
    }

    if rest.starts_with("hub_") {
        let count = count_matching(&bytes[i + 4..], |b| matches!(b, b'0'..=b'9' | b'a'..=b'f'));
        if count >= 16 {
            return Some(4 + count);
        }
    }

    if rest.starts_with("github_pat_") {
        let count = count_matching(&bytes[i + 11..], is_gh_char);
        if count >= 12 {
            return Some(11 + count);
        }
    }

    if bytes
        .get(i..i + 4)
        .is_some_and(|p| matches!(p, b"ghp_" | b"ghs_" | b"gho_" | b"ghu_"))
    {
        let count = count_matching(&bytes[i + 4..], is_gh_char);
        if count >= 12 {
            return Some(4 + count);
        }
    }

    if rest.starts_with("sk-") {
        let count = count_matching(&bytes[i + 3..], is_token_char);
        if count >= 16 {
            return Some(3 + count);
        }
    }

    // Telegram bot token: \d{8,12}:[A-Za-z0-9_-]{30,}
    if bytes[i].is_ascii_digit() && (i == 0 || !bytes[i - 1].is_ascii_digit()) {
        let digits = count_matching(&bytes[i..], |b| b.is_ascii_digit());
        if (8..=12).contains(&digits) && bytes.get(i + digits) == Some(&b':') {
            let token_len = count_matching(&bytes[i + digits + 1..], is_token_char);
            if token_len >= 30 {
                return Some(digits + 1 + token_len);
            }
        }
    }

    None
}

fn count_matching(slice: &[u8], pred: impl Fn(u8) -> bool) -> usize {
    slice.iter().take_while(|&&b| pred(b)).count()
}

fn is_gh_char(b: u8) -> bool {
    b.is_ascii_alphanumeric() || b == b'_'
}

fn is_token_char(b: u8) -> bool {
    b.is_ascii_alphanumeric() || b == b'_' || b == b'-'
}

#[cfg(test)]
mod tests {
    use super::scrub_secrets;

    #[test]
    fn redacts_all_supported_patterns() {
        let hub = "token=hub_0123456789abcdef0123";
        assert_eq!(scrub_secrets(hub), "token=[REDACTED]");

        let ghp = "ghp_AbCdEf1234567890";
        assert_eq!(scrub_secrets(ghp), "[REDACTED]");

        let gh_pat = "github_pat_AbCdEf123456_xyz";
        assert_eq!(scrub_secrets(gh_pat), "[REDACTED]");

        let sk = "sk-proj_1234567890abcdef";
        assert_eq!(scrub_secrets(sk), "[REDACTED]");

        let tg = "bot 123456789:ABCdefGHIjklMNOpqrSTUvwxYZ012345 ok";
        assert_eq!(scrub_secrets(tg), "bot [REDACTED] ok");

        let rbx = "cookie=\"_|WARNING:-DO-NOT-SHARE-THIS.--Roblox-Cookie\"";
        assert_eq!(scrub_secrets(rbx), "cookie=\"[REDACTED]\"");
    }

    #[test]
    fn leaves_normal_text_untouched() {
        let text = "hub_short sk-123 normal message with utf8 café";
        assert_eq!(scrub_secrets(text), text);
    }
}
