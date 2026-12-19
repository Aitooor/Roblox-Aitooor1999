use axum::{
    response::{Html, Redirect},
    routing::get,
    Router,
};

const INDEX_HTML: &str = include_str!("index.html");

pub fn router() -> Router {
    Router::new()
        .route("/", get(|| async { Redirect::temporary("/ui") }))
        .route("/ui", get(|| async { Html(INDEX_HTML) }))
        .route("/ui/{*rest}", get(|| async { Html(INDEX_HTML) }))
}
