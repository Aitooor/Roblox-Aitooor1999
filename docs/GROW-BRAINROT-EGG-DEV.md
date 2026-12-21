# Grow a Brainrot Egg! — DEV checks

Private DEV belongs to Aitooor1999 (9648253642). Match universe 10791950585
and root place 92895541223483 before saving. The place itself may have the
default localized name. The universe display name is the player-facing title.

## Persistence and purchases

- Studio uses EggStudio_v1. Live sessions use Egg_v1. Both are scoped to
  the current universe. Simulated Studio rewards must stay isolated.
- Studio needs API Services enabled on DEV to test real writes. A memory-only
  warning means the run cannot establish persistence. The framework leaderboard
  also needs API access. Do not enable Studio access on production for this test.
- Verify a join, first hatch, 60-second autosave, exit, rejoin and offline
  earnings. Check sparse avatar flags and claimed rewards. Rejoin wearing
  avatar 1. Try an overlapping load and stale save with a fake store.
- ReceiptLedger marks the purchase in the profile. Retried receipts must
  save successfully before acknowledgement. Exercise failure, redelivery
  and reconnect in DEV before setting any sale IDs.
- The current allowlist covers spins, secret eggs, rebirth and both boosts.
  Other products need implementation and delivery tests. Use distinct catalogs
  per universe. Never copy a DEV purchase ID into production.

## Release checks

- Preserve generated R15 models outside the built place before rebuilding
  with Rojo. Verify SkinsR15 children 1 through 7, upright movement, respawn,
  aura attachment and locked skin rejection.
- Repeat the 667 x 375 landscape test, gamepad navigation and two-player
  plot isolation, boss payout and trading tests. Check server and client logs.
- Keep production unpublished until the release passes these checks.
