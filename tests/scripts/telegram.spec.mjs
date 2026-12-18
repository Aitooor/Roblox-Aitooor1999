// Run headless: node --test tests/scripts/telegram.spec.mjs
import assert from "node:assert/strict";
import { test } from "node:test";
import { parse } from "../../bot/lib/commands.mjs";
import { handle } from "../../bot/lib/dispatch.mjs";
import { api } from "../../bot/lib/telegram.mjs";
import * as Tasks from "../../bot/lib/tasks.mjs";

test("parses only known commands, with or without args", () => {
    assert.deepEqual(parse("/task build the pet system"), { name: "task", args: "build the pet system" });
    assert.deepEqual(parse("/status"), { name: "status", args: "" });
    assert.deepEqual(parse("/help@LumenBot"), { name: "help", args: "" });
    assert.equal(parse("hello"), null);
    assert.equal(parse("/unknown"), null);
    assert.equal(parse(undefined), null);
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

test("dispatch turns messages into replies and effects", () => {
    const board = Tasks.blank();
    const message = (text, thread = 3) => ({ text, message_thread_id: thread });

    const opened = handle(board, message("/task Lumen stats"), 10);
    assert.match(opened.text, /opened/);
    assert.equal(opened.effect.type, "start");
    assert.match(handle(board, message("/task second"), 11).text, /already has a task/);

    assert.match(handle(board, message("/verify"), 12).text, /verifying/);
    assert.match(handle(board, message("/pr"), 13).text, /verify it first/);

    Tasks.patch(board, 3, { state: "verified" }, 14);
    assert.equal(handle(board, message("/pr"), 15).effect.type, "pr");
    assert.match(handle(board, message("/cancel"), 16).text, /cancelled/);
    assert.match(handle(board, message("/status"), 17).text, /CANCELLED/);
    assert.equal(handle(board, message("/help"), 18).text.split("\n")[0], "Commands (one topic = one task):");
    assert.equal(handle(board, message("random chat"), 19), null);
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
