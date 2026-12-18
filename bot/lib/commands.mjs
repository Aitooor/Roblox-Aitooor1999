// The tiny command language of the bot: "/name args" in any topic.
const NAMES = ["start", "task", "status", "verify", "pr", "cancel", "idea", "role", "help"];

const ALLOWED = {
    chat: ["status"],
    builder: ["task", "status", "verify", "pr", "cancel"],
    brainstorm: ["idea", "status"],
    observer: ["status"],
};

export const HELP = [
    "Each topic has a role (/role chat|builder|brainstorm|observer):",
    "/start         welcome and this list",
    "/task <title>  open a task (builder)",
    "/verify        run the verify gate (builder)",
    "/pr            open a pull request (builder)",
    "/cancel        cancel this topic's task (builder)",
    "/idea <text>   save an idea (brainstorm)",
    "/status        this topic's task, or the board",
    "/role <name>   change what this topic is for",
    "/help          this list",
].join("\n");

export function allowed(role, name) {
    if (name === "help" || name === "role" || name === "start") {
        return true;
    }
    return (ALLOWED[role] || ALLOWED.chat).includes(name);
}

export function parse(text) {
    if (typeof text !== "string") {
        return null;
    }
    const match = text.trim().match(/^\/([a-z]+)(?:@\w+)?(?:\s+([\s\S]*))?$/i);
    if (!match) {
        return null;
    }
    const name = match[1].toLowerCase();
    if (!NAMES.includes(name)) {
        return null;
    }
    return { name, args: (match[2] || "").trim() };
}
