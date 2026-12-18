// The task board: one task per Telegram topic, saved as JSON outside the repo.
const STATES = ["open", "working", "verified", "pr", "done", "cancelled"];

export function blank() {
    return { tasks: {}, ideas: [] };
}

export function addIdea(board, topicId, text, at = 0) {
    board.ideas = board.ideas || [];
    const idea = { topic: String(topicId), text, at };
    board.ideas.push(idea);
    return idea;
}

export function slug(title) {
    const plain = title
        .normalize("NFD")
        .replace(/\p{Diacritic}/gu, "")
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, "-")
        .replace(/^-+|-+$/g, "")
        .slice(0, 40);
    return plain || "task";
}

export function get(board, topicId) {
    return board.tasks[String(topicId)];
}

export function active(board, topicId) {
    const task = get(board, topicId);
    return task && task.state !== "done" && task.state !== "cancelled" ? task : null;
}

export function open(board, topicId, title, at = 0) {
    if (active(board, topicId)) {
        return null;
    }
    const task = {
        topic: String(topicId),
        title,
        state: "open",
        branch: `task/${slug(title)}`,
        pr: null,
        createdAt: at,
        updatedAt: at,
    };
    board.tasks[task.topic] = task;
    return task;
}

export function patch(board, topicId, fields, at = 0) {
    const task = get(board, topicId);
    if (!task) {
        return null;
    }
    if (fields.state && !STATES.includes(fields.state)) {
        throw new Error(`unknown state: ${fields.state}`);
    }
    Object.assign(task, fields, { updatedAt: at });
    return task;
}

export function cancel(board, topicId, at = 0) {
    return patch(board, topicId, { state: "cancelled" }, at);
}

export function summary(task) {
    if (!task) {
        return "no task in this topic";
    }
    const pr = task.pr ? ` · PR ${task.pr}` : "";
    return `${task.state.toUpperCase()} · ${task.title} · ${task.branch}${pr}`;
}

export function counts(board) {
    const byState = {};
    for (const task of Object.values(board.tasks)) {
        byState[task.state] = (byState[task.state] || 0) + 1;
    }
    const text = Object.entries(byState)
        .map(([state, count]) => `${state}: ${count}`)
        .join(" · ");
    return text || "empty board";
}
