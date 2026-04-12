# ======================
# Stage 1 : Build (compilation)
# ======================
FROM rust:1.85-slim AS builder

WORKDIR /app

# Copier les fichiers de dépendances d'abord (pour profiter du cache Docker)
COPY Cargo.toml Cargo.lock ./

# Créer un projet dummy pour compiler les dépendances (optimisation importante)
RUN mkdir src && echo "fn main() {}" > src/main.rs
RUN cargo build --release
RUN rm -rf src

# Copier le vrai code source
COPY src ./src

# Recompiler avec le vrai code
RUN touch src/main.rs && \
    cargo build --release

# ======================
# Stage 2 : Image finale (très légère)
# ======================
FROM debian:bookworm-slim AS runtime

# Installer les certificats (utile si tu fais des appels HTTPS) + utilisateur non-root
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/* \
    && useradd -m -u 1000 appuser

WORKDIR /app

# Copier uniquement le binaire compilé depuis l'étape de build
COPY --from=builder /app/target/release/mon-projet-axum ./mon-projet-axum

# Donner les droits à l'utilisateur non-root
RUN chown -R appuser:appuser /app
USER appuser

EXPOSE 3000

# Lancer le serveur
CMD ["./mon-projet-axum"]
