use axum::{
    Router, routing::get, response::Html,
};
use std::net::SocketAddr;
use tower_http::{
    services::{ServeDir, ServeFile},
    trace::TraceLayer,
};
use tracing_subscriber;
use mime_guess; // ← À ajouter dans Cargo.toml

#[tokio::main]
async fn main() {
    tracing_subscriber::fmt::init();

    let static_dir = std::env::var("STATIC_DIR").unwrap_or_else(|_| "static".to_string());
    println!("📁 Serving static files from: {}", static_dir);

    // Service qui sert les fichiers avec détection MIME améliorée
    let serve_dir = ServeDir::new(&static_dir)
        .not_found_service(ServeFile::new(format!("{}/index.html", static_dir)))
        .append_index_html_on_directories(true);   // optionnel mais utile

    let app = Router::new()
        .route("/api/health", get(|| async { "OK" }))
        .route("/debug", get(move || {
            let dir = static_dir.clone();
            async move { Html(format!("<h1>Serving from: {}</h1><p>Try /styles-....css</p>", dir)) }
        }))
        // Fallback pour toute l'application SPA
        .fallback_service(serve_dir)
        .layer(TraceLayer::new_for_http());

    let addr = SocketAddr::from(([0, 0, 0, 0], 3000));
    let listener = tokio::net::TcpListener::bind(&addr).await.unwrap();

    println!("🚀 Serveur Axum sur http://{}", addr);

    axum::serve(listener, app)
        .with_graceful_shutdown(shutdown_signal())
        .await
        .unwrap();
}

async fn shutdown_signal() {
    let ctrl_c = async { tokio::signal::ctrl_c().await.expect("ctrl+c") };
    #[cfg(unix)]
    let terminate = async {
        tokio::signal::unix::signal(tokio::signal::unix::SignalKind::terminate())
            .expect("SIGTERM")
            .recv()
            .await;
    };
    #[cfg(not(unix))]
    let terminate = std::future::pending::<()>();

    tokio::select! { _ = ctrl_c => {}, _ = terminate => {} }
}