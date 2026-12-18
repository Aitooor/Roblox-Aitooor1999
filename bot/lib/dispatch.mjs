// One Telegram message in, one reply out. The dispatcher never runs git or an agent:
// it returns an effect the server executes, so this stays pure and testable.
import { HELP, parse } from "./commands.mjs";
import * as Tasks from "./tasks.mjs";

// The effects the server knows how to run. Keeping them here documents the seam.
export const EFFECTS = ["start", "verify", "pr"];

export function handle(board, message, now = 0) {
    const parsed = parse(message.text);
    if (!parsed) {
        return null;
    }
    const topic = String(message.message_thread_id ?? 0);
    const reply = (text, effect) => ({ text, effect });

    switch (parsed.name) {
        case "help":
            return reply(HELP);
        case "task": {
            if (!parsed.args) {
                return reply("usage: /task <title>");
            }
            const task = Tasks.open(board, topic, parsed.args, now);
            if (!task) {
                return reply(`this topic already has a task: ${Tasks.summary(Tasks.get(board, topic))}`);
            }
            return reply(`opened · ${Tasks.summary(task)}`, { type: "start", task });
        }
        case "status": {
            const task = Tasks.get(board, topic);
            return reply(task ? Tasks.summary(task) : Tasks.counts(board));
        }
        case "verify": {
            const task = Tasks.get(board, topic);
            if (!task || !["open", "working"].includes(task.state)) {
                return reply("nothing to verify in this topic");
            }
            Tasks.patch(board, topic, { state: "working" }, now);
            return reply(`verifying · ${task.title}`, { type: "verify", task });
        }
        case "pr": {
            const task = Tasks.get(board, topic);
            if (!task || task.state !== "verified") {
                return reply("verify it first: /verify");
            }
            return reply(`opening a PR · ${task.title}`, { type: "pr", task });
        }
        case "cancel": {
            const task = Tasks.cancel(board, topic, now);
            return reply(task ? `cancelled · ${task.title}` : "no task in this topic");
        }
        default:
            return null;
    }
}
