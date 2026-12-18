// One Telegram message in, one reply out. The dispatcher never runs git or an agent:
// it returns an effect the server executes, so this stays pure and testable.
import { allowed, HELP, parse } from "./commands.mjs";
import * as Tasks from "./tasks.mjs";
import * as Topics from "./topics.mjs";

// The effects the server knows how to run. Keeping them here documents the seam.
export const EFFECTS = ["start", "verify", "pr", "think"];

export function handle(board, registry, message, now = 0) {
    const parsed = parse(message.text);
    if (!parsed) {
        return null;
    }
    const topic = String(message.message_thread_id ?? 0);
    let role = Topics.roleOf(registry, topic);
    const explicit = Topics.has(registry, topic);
    const reply = (text, effect) => ({ text, effect });

    if (parsed.name === "role") {
        if (!parsed.args) {
            return reply(`role: ${role} · options: ${Topics.ROLES.join(", ")}`);
        }
        const assigned = Topics.assign(registry, topic, parsed.args);
        if (!assigned) {
            return reply(`unknown role · options: ${Topics.ROLES.join(", ")}`);
        }
        return reply(`this topic is now ${assigned}`);
    }
    if (!allowed(role, parsed.name)) {
        const hinted = Topics.suggest(parsed.name);
        if (!explicit && hinted) {
            role = Topics.assign(registry, topic, hinted);
        } else {
            const hint = hinted ? ` · use /role ${hinted} here` : "";
            return reply(`/${parsed.name} is not available in a ${role} topic${hint}`);
        }
    }

    switch (parsed.name) {
        case "start":
            return reply(`Roblox bot ready · this topic is a ${role} topic\n\n${HELP}`);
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
        case "idea": {
            if (!parsed.args) {
                return reply("usage: /idea <text>");
            }
            const idea = Tasks.addIdea(board, topic, parsed.args, now);
            return reply(`idea saved · ${idea.text}`, { type: "think", idea });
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
