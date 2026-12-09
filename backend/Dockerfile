# Resonance API: multi-stage build producing a small non-root image.
# Migrations are embedded in the binary (sqlx::migrate!) and run at start-up.
FROM rust:1-bookworm AS build
WORKDIR /app
ENV CARGO_TERM_COLOR=never

# Build dependencies first so source changes do not invalidate this layer.
# The stub sources use no crates, so cargo's unused_dependencies lint would
# flag real dependencies; it is allowed for this step only (this assumes
# Cargo.toml has no [lints.cargo] table of its own) and the untouched
# manifest is copied back before the real build.
COPY Cargo.toml Cargo.lock ./
RUN mkdir src \
    && echo 'fn main() {}' > src/main.rs \
    && touch src/lib.rs \
    && printf '\n[lints.cargo]\nunused_dependencies = "allow"\n' >> Cargo.toml \
    && cargo build --release --locked \
    && rm -rf src

COPY Cargo.toml ./
COPY migrations ./migrations
COPY src ./src
RUN touch src/main.rs src/lib.rs && cargo build --release --locked --bin resonance-api

FROM debian:bookworm-slim
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --uid 10001 --no-create-home resonance
COPY --from=build /app/target/release/resonance-api /usr/local/bin/resonance-api
USER resonance
ENV HOST=0.0.0.0 PORT=8080 LOG_FORMAT=json
EXPOSE 8080
HEALTHCHECK --interval=15s --timeout=5s --start-period=30s --retries=3 \
    CMD ["/usr/local/bin/resonance-api", "healthcheck"]
ENTRYPOINT ["/usr/local/bin/resonance-api"]
