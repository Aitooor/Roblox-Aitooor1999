// Minimal Telegram Bot API client. The token lives in the URL only, never in a log.
export function api(token, fetchImpl = globalThis.fetch) {
    if (!token) {
        throw new Error("TELEGRAM_BOT_TOKEN is required");
    }
    async function call(method, payload) {
        let response;
        try {
            response = await fetchImpl(`https://api.telegram.org/bot${token}/${method}`, {
                method: "POST",
                headers: { "content-type": "application/json" },
                body: JSON.stringify(payload),
            });
        } catch {
            throw new Error(`Telegram ${method} request failed`);
        }
        const body = await response.json();
        if (!body.ok) {
            throw new Error(`Telegram ${method} failed: ${body.description}`);
        }
        return body.result;
    }
    return {
        updates: (offset = 0, timeout = 25) => call("getUpdates", { offset, timeout, allowed_updates: ["message"] }),
        say: (chatId, text, threadId) =>
            call("sendMessage", {
                chat_id: chatId,
                text,
                message_thread_id: threadId,
                disable_web_page_preview: true,
            }),
    };
}
