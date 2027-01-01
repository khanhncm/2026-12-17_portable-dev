#[path = "1.config.rs"]
mod config;
#[path = "2.server.rs"]
mod server;
#[path = "3.tools/mod.rs"]
mod tools;
use axum::Router;
use axum::http::{HeaderName, Method};
use config::Config;
use rmcp::transport::streamable_http_server::session::local::LocalSessionManager;
use rmcp::transport::streamable_http_server::{StreamableHttpServerConfig, StreamableHttpService};
use server::McpServer;
use std::sync::Arc;
use tokio::net::TcpListener;
use tower_http::cors::{AllowOrigin, CorsLayer};
#[tokio::main]
async fn main() {
  println!("step: load config");
  let cfg = Arc::new(Config::load());
  println!("step: init streamable http service");
  let svc_cfg = cfg.clone();
  let http_cfg = StreamableHttpServerConfig::default().with_json_response(true);
  let service = StreamableHttpService::new(
    move || Ok(McpServer::new(svc_cfg.clone())),
    LocalSessionManager::default().into(),
    http_cfg,
  );
  let origin = AllowOrigin::predicate(|origin, _| {
    origin.as_bytes().starts_with(b"chrome-extension://")
  });
  let cors = CorsLayer::new()
    .allow_origin(origin)
    .allow_methods([Method::GET, Method::POST, Method::DELETE, Method::OPTIONS])
    .allow_headers([
      HeaderName::from_static("content-type"),
      HeaderName::from_static("accept"),
      HeaderName::from_static("mcp-session-id"),
      HeaderName::from_static("mcp-protocol-version"),
      HeaderName::from_static("last-event-id"),
      HeaderName::from_static("authorization"),
    ])
    .expose_headers([
      HeaderName::from_static("mcp-session-id"),
      HeaderName::from_static("mcp-protocol-version"),
    ]);
  let app = Router::new().nest_service("/mcp", service).layer(cors);
  println!("step: bind {}", cfg.bind_addr);
  let listener = TcpListener::bind(&cfg.bind_addr).await.expect("bind tcp listener");
  println!("step: listening on http://{}/mcp", cfg.bind_addr);
  axum::serve(listener, app)
    .with_graceful_shutdown(async {
      tokio::signal::ctrl_c().await.expect("install ctrl-c handler");
      println!("step: shutting down");
    })
    .await
    .expect("serve axum http");
}
