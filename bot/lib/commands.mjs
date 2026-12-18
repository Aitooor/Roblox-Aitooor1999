// The tiny command language of the bot: "/name args" in any topic.
const NAMES = ["task", "status", "verify", "pr", "cancel", "help"];

export const HELP = [
    "Commands (one topic = one task):",
    "/task <title>  open a task in this topic",
    "/status        this topic's task, or the board",
    "/verify        run the verify gate for this task",
    "/pr            open a pull request for a verified task",
    "/cancel        cancel this topic's task",
    "/help          this list",
].join("\n");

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
