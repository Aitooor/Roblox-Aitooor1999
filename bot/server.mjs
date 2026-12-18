// Long-polls Telegram and keeps one task per topic on disk.
// It only answers the allowlisted chat and never runs an unrestricted command.
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";
import { handle } from "./lib/dispatch.mjs";
import { executeEffect } from "./lib/effects.mjs";
import { api } from "./lib/telegram.mjs";
import { allow, fresh, maxAge, permitted } from "./lib/throttle.mjs";
import * as Tasks from "./lib/tasks.mjs";
import * as Topics from "./lib/topics.mjs";

const repo = dirname(dirname(fileURLToPath(import.meta.url)));
const dataDir = join(repo, ".local", "telegram");
const boardFile = join(dataDir, "board.json");
const offsetFile = join(dataDir, "offset.json");
const topicsFile = join(dataDir, "topics.json");

const token = process.env.TELEGRAM_BOT_TOKEN;
const chatId = process.env.TELEGRAM_CHAT_ID;
const ownerId = process.env.TELEGRAM_OWNER_ID;
if (!token || !chatId) {
    console.error("set TELEGRAM_BOT_TOKEN and TELEGRAM_CHAT_ID");
    process.exit(2);
}
const telegram = api(token);

function readJson(file, fallback) {
    try {
        return JSON.parse(readFileSync(file, "utf8"));
    } catch {
        return fallback;
    }
}

function save(file, value) {
    mkdirSync(dataDir, { recursive: true });
    writeFileSync(file, JSON.stringify(value, null, 2));
}

let board = readJson(boardFile, Tasks.blank());
let registry = readJson(topicsFile, Topics.blank());
let offset = readJson(offsetFile, 0);
const lastReply = {};

function note(effect) {
    if (!effect) return;
    const label = effect.task ? effect.task.branch : effect.idea ? effect.idea.text : "";
    console.log(`[${effect.type}] ${label}`);
}

function runEffect(effect, threadId) {
    if (!effect || !["start", "verify", "pr"].includes(effect.type)) return;
    executeEffect(effect, { repo })
        .then((reply) => reply && telegram.say(chatId, reply, threadId))
        .catch((err) => console.error(`effect ${effect.type} failed: ${err.message}`));
}

async function loop() {
    for (;;) {
        const updates = await telegram.updates(offset);
        for (const update of updates) {
            offset = update.update_id + 1;
            save(offsetFile, offset);
            const message = update.message;
            if (!message) {
                continue;
            }
            if (!permitted(message, chatId, ownerId)) {
                console.log(`ignoring chat ${message.chat.id} (${message.chat.title ?? "private"})`);
                continue;
            }
            const now = Date.now();
            if (!fresh(message, now / 1000, maxAge(message))) {
                continue;
            }
            try {
                const result = handle(board, registry, message, now);
                if (!result) {
                    continue;
                }
                save(boardFile, board);
                save(topicsFile, registry);
                note(result.effect);
                if (!allow(lastReply, String(message.message_thread_id ?? 0), now)) {
                    continue;
                }
                await telegram.say(chatId, result.text, message.message_thread_id);
                runEffect(result.effect, message.message_thread_id);
            } catch (error) {
                console.error(`update ${update.update_id} failed: ${error.message}`);
            }
        }
    }
}

loop().catch((error) => {
    console.error(error.message);
    process.exit(1);
});
