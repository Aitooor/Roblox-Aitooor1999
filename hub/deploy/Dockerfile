# syntax=docker/dockerfile:1

FROM rust:1-slim-bookworm AS builder

WORKDIR /build

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates pkg-config \
    && rm -rf /var/lib/apt/lists/*

# Pre-fetch and compile dependencies for layer caching (no sqlx::query! macros, so offline build works)
COPY Cargo.toml Cargo.lock* ./
RUN mkdir -p src \
    && printf 'pub fn _dummy() {}\n' > src/lib.rs \
    && printf 'fn main() {}\n' > src/main.rs \
    && cargo build --release \
    && rm -rf src target/release/.fingerprint/swarm-hub-* target/release/deps/swarm_hub* target/release/deps/libswarm_hub* target/release/swarm-hub*

# Build the real application with migrations embedded
COPY src ./src
COPY migrations ./migrations
RUN touch src/lib.rs src/main.rs \
    && cargo build --release \
    && strip target/release/swarm-hub

FROM debian:bookworm-slim AS runtime

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --system hub \
    && useradd --system --gid hub --create-home --home-dir /app --shell /usr/sbin/nologin hub

WORKDIR /app

COPY --from=builder /build/target/release/swarm-hub /app/swarm-hub
RUN chown -R hub:hub /app

USER hub

EXPOSE 8787

ENTRYPOINT ["/app/swarm-hub"]
CMD ["serve"]
