use rand::RngCore;
use sha2::{Digest, Sha256};
use subtle::ConstantTimeEq;

use crate::domain::models::Role;

/// Generate a bearer token in the form `hub_<64 lowercase hex chars>`.
pub fn generate_token() -> String {
    let mut bytes = [0u8; 32];
    rand::thread_rng().fill_bytes(&mut bytes);
    format!("hub_{}", hex::encode(bytes))
}

/// Compute lowercase SHA-256 hex digest of a raw token.
pub fn hash_token(raw: &str) -> String {
    let mut hasher = Sha256::new();
    hasher.update(raw.as_bytes());
    hex::encode(hasher.finalize())
}

/// Verify a raw token against a stored SHA-256 hex digest in constant time.
pub fn verify_token_hash(raw: &str, expected_hex: &str) -> bool {
    let actual_hex = hash_token(raw);
    let actual = actual_hex.as_bytes();
    let expected = expected_hex.as_bytes();
    actual.len() == expected.len() && bool::from(actual.ct_eq(expected))
}

pub fn can_manage_tokens(role: Role) -> bool {
    role == Role::Admin
}

pub fn can_release_claim(role: Role, actor: &str, claim_owner: &str) -> bool {
    role == Role::Admin || actor == claim_owner
}
