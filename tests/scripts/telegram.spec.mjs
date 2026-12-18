// Run headless: node --test tests/scripts/telegram.spec.mjs
import assert from "node:assert/strict";
import { test } from "node:test";
import { parse } from "../../bot/lib/commands.mjs";
import { handle } from "../../bot/lib/dispatch.mjs";
import { api } from "../../bot/lib/telegram.mjs";
import { allow, fresh, maxAge, permitted } from "../../bot/lib/throttle.mjs";
import * as Tasks from "../../bot/lib/tasks.mjs";
import * as Topics from "../../bot/lib/topics.mjs";

test("parses only known commands, with or without args", () => {
    assert.deepEqual(parse("/task build the pet system"), { name: "task", args: "build the pet system" });
    assert.deepEqual(parse("/status"), { name: "status", args: "" });
    assert.deepEqual(parse("/help@LumenBot"), { name: "help", args: "" });
    assert.deepEqual(parse("/start"), { name: "start", args: "" });
    for (const bad of ["hello", "/unknown", undefined]) assert.equal(parse(bad), null);
});

test("slug makes safe branch names from Spanish titles", () => {
    assert.equal(Tasks.slug("Misión: árbol de habilidades"), "mision-arbol-de-habilidades");
    assert.equal(Tasks.slug("!!!"), "task");
});

test("a topic holds one active task at a time", () => {
    const board = Tasks.blank();
    const task = Tasks.open(board, 7, "Pet system", 10);
    assert.equal(task.branch, "task/pet-system");
    assert.equal(Tasks.open(board, 7, "Another", 11), null, "one task per topic");
    assert.equal(Tasks.summary(task), "OPEN · Pet system · task/pet-system");
    Tasks.cancel(board, 7, 12);
    assert.equal(Tasks.get(board, 7).state, "cancelled");
    assert.notEqual(Tasks.open(board, 7, "Another", 13), null, "a closed task frees the topic");
    assert.throws(() => Tasks.patch(board, 7, { state: "nope" }), /unknown state/);
});

const message = (text, thread = 3) => ({ text, message_thread_id: thread });

test("dispatch turns messages into replies and effects", () => {
    const board = Tasks.blank();
    const registry = Topics.blank();

    const opened = handle(board, registry, message("/task Lumen stats"), 10);
    assert.match(opened.text, /opened/);
    assert.equal(opened.effect.type, "start");
    assert.equal(Topics.roleOf(registry, 3), "builder", "the first task makes the topic a builder");
    assert.match(handle(board, registry, message("/task second"), 11).text, /already has a task/);

    assert.match(handle(board, registry, message("/verify"), 12).text, /verifying/);
    assert.match(handle(board, registry, message("/pr"), 13).text, /verify it first/);

    Tasks.patch(board, 3, { state: "verified" }, 14);
    assert.equal(handle(board, registry, message("/pr"), 15).effect.type, "pr");
    assert.match(handle(board, registry, message("/cancel"), 16).text, /cancelled/);
    assert.match(handle(board, registry, message("/status"), 17).text, /CANCELLED/);
    assert.equal(handle(board, registry, message("/help"), 18).text.split("\n")[0].startsWith("Each topic"), true);
    assert.equal(handle(board, registry, message("random chat"), 19), null);
});

test("each topic has its own role", () => {
    const board = Tasks.blank();
    const registry = Topics.blank();

    assert.match(handle(board, registry, message("/idea flying pets", 9), 1).text, /idea saved/);
    assert.equal(Topics.roleOf(registry, 9), "brainstorm", "an unassigned topic learns from its first command");
    assert.match(handle(board, registry, message("/task nope", 9), 2).text, /not available in a brainstorm topic/);
    assert.equal(Topics.roleOf(registry, 3), "chat", "another topic keeps its own role");

    assert.match(handle(board, registry, message("/role observer", 12), 3).text, /now observer/);
    assert.equal(handle(board, registry, message("/role nope"), 4).text.includes("unknown role"), true);
});

test("the bot paces replies per topic and drops the stale backlog", () => {
    const state = {};
    assert.equal(allow(state, "3", 1000), true);
    assert.equal(allow(state, "3", 1200), false, "the same topic waits its turn");
    assert.equal(allow(state, "4", 1200), true, "another topic is independent");
    assert.equal(allow(state, "3", 2500), true);
    assert.equal(fresh({ date: 100 }, 110), true);
    assert.equal(fresh({ date: 100 }, 500), false, "an old queued message is not answered");
    assert.equal(permitted({ chat: { id: 7, type: "private" } }, "-100", "7"), true);
    assert.equal(permitted({ chat: { id: 8, type: "private" } }, "-100", "7"), false);
    assert.equal(maxAge({ chat: { type: "private" } }), Infinity);
});

test("the Telegram client never leaks the token in an error", async () => {
    const seen = [];
    const fetchImpl = async (url) => {
        seen.push(url);
        return { json: async () => ({ ok: false, description: "Unauthorized" }) };
    };
    const client = api("SECRET", fetchImpl);
    await assert.rejects(
        () => client.updates(0, 0),
        (error) => !error.message.includes("SECRET") && /Unauthorized/.test(error.message)
    );
    assert.match(seen[0], /getUpdates/);
    assert.throws(() => api(undefined), /TELEGRAM_BOT_TOKEN/);
});
