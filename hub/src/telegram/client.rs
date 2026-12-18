use serde::{Deserialize, Serialize};
use serde_json::{json, Value};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TgUpdate {
    pub update_id: i64,
    #[serde(default)]
    pub message: Option<TgMessage>,
    #[serde(default)]
    pub callback_query: Option<TgCallbackQuery>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TgMessage {
    pub message_id: i64,
    #[serde(default)]
    pub message_thread_id: Option<i64>,
    #[serde(default)]
    pub from: Option<TgUser>,
    pub chat: TgChat,
    pub date: i64,
    #[serde(default)]
    pub text: Option<String>,
    #[serde(default)]
    pub reply_to_message: Option<Box<TgMessage>>,
    #[serde(default)]
    pub forum_topic_created: Option<TgForumTopicCreated>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TgUser {
    pub id: i64,
    pub first_name: String,
    #[serde(default)]
    pub username: Option<String>,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TgChat {
    pub id: i64,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TgForumTopicCreated {
    pub name: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct TgCallbackQuery {
    pub id: String,
    pub from: TgUser,
    #[serde(default)]
    pub message: Option<TgMessage>,
    #[serde(default)]
    pub data: Option<String>,
}

fn default_none<T>() -> Option<T> {
    None
}

#[derive(Debug, Deserialize)]
struct TgResponse<T> {
    ok: bool,
    #[serde(default = "default_none")]
    result: Option<T>,
    #[serde(default)]
    description: Option<String>,
}

#[derive(Clone)]
pub struct TelegramClient {
    client: reqwest::Client,
    token: String,
    base_url: String,
}

impl TelegramClient {
    pub fn new(token: impl Into<String>) -> Self {
        Self::with_base_url(token, "https://api.telegram.org")
    }

    pub fn with_base_url(token: impl Into<String>, base_url: impl Into<String>) -> Self {
        let client = reqwest::Client::builder()
            .timeout(std::time::Duration::from_secs(40))
            .build()
            .unwrap_or_else(|_| reqwest::Client::new());
        Self {
            client,
            token: token.into(),
            base_url: base_url.into().trim_end_matches('/').to_string(),
        }
    }

    fn endpoint(&self, method: &str) -> String {
        format!("{}/bot{}/{}", self.base_url, self.token, method)
    }

    fn redact(&self, text: &str) -> String {
        redact_token(text, &self.token)
    }

    async fn post_json<T: serde::de::DeserializeOwned>(
        &self,
        method: &str,
        body: &Value,
    ) -> Result<T, String> {
        let resp = self
            .client
            .post(self.endpoint(method))
            .json(body)
            .send()
            .await
            .map_err(|e| self.redact(&format!("telegram {method} request error: {e}")))?;

        let status = resp.status();
        let raw = resp
            .text()
            .await
            .map_err(|e| self.redact(&format!("telegram {method} body error: {e}")))?;

        let parsed: TgResponse<T> = serde_json::from_str(&raw).map_err(|e| {
            self.redact(&format!(
                "telegram {method} decode error (status {status}): {e}"
            ))
        })?;

        if !parsed.ok {
            let desc = parsed
                .description
                .unwrap_or_else(|| format!("http status {status}"));
            return Err(self.redact(&format!("telegram {method} api error: {desc}")));
        }

        parsed
            .result
            .ok_or_else(|| self.redact(&format!("telegram {method} missing result")))
    }

    pub async fn get_updates(
        &self,
        offset: Option<i64>,
        timeout_secs: u64,
    ) -> Result<Vec<TgUpdate>, String> {
        let mut body = json!({
            "timeout": timeout_secs,
            "allowed_updates": ["message", "callback_query"]
        });
        if let Some(off) = offset {
            body["offset"] = json!(off);
        }
        self.post_json("getUpdates", &body).await
    }

    pub async fn send_message(
        &self,
        chat_id: &str,
        thread_id: Option<i64>,
        text: &str,
        reply_markup: Option<&Value>,
        reply_to_message_id: Option<i64>,
    ) -> Result<TgMessage, String> {
        let mut body = json!({
            "chat_id": chat_id,
            "text": text,
        });
        if let Some(tid) = thread_id {
            body["message_thread_id"] = json!(tid);
        }
        if let Some(markup) = reply_markup {
            body["reply_markup"] = markup.clone();
        }
        if let Some(reply_id) = reply_to_message_id {
            body["reply_to_message_id"] = json!(reply_id);
        }
        self.post_json("sendMessage", &body).await
    }

    pub async fn edit_message_text(
        &self,
        chat_id: &str,
        message_id: i64,
        text: &str,
        reply_markup: Option<&Value>,
    ) -> Result<TgMessage, String> {
        let mut body = json!({
            "chat_id": chat_id,
            "message_id": message_id,
            "text": text,
        });
        if let Some(markup) = reply_markup {
            body["reply_markup"] = markup.clone();
        }
        self.post_json("editMessageText", &body).await
    }

    pub async fn answer_callback_query(
        &self,
        callback_query_id: &str,
        text: Option<&str>,
    ) -> Result<(), String> {
        let mut body = json!({
            "callback_query_id": callback_query_id,
        });
        if let Some(t) = text {
            body["text"] = json!(t);
        }
        let _: bool = self.post_json("answerCallbackQuery", &body).await?;
        Ok(())
    }
}

/// Redact any occurrence of the bot token from logs or error messages.
pub fn redact_token(input: &str, token: &str) -> String {
    if token.is_empty() {
        return input.to_string();
    }
    input.replace(token, "[REDACTED]")
}
