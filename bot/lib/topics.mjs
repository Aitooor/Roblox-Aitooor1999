// Per-topic roles: the same bot behaves differently in Logs, Crear or Pensar Ideas.
export const ROLES = ["chat", "builder", "brainstorm", "observer"];

export function blank() {
    return { topics: {} };
}

export function roleOf(registry, threadId) {
    const entry = registry.topics[String(threadId)];
    return entry && ROLES.includes(entry.role) ? entry.role : "chat";
}

export function assign(registry, threadId, role) {
    const wanted = String(role).trim().toLowerCase();
    if (!ROLES.includes(wanted)) {
        return null;
    }
    registry.topics[String(threadId)] = { role: wanted };
    return wanted;
}

export function has(registry, threadId) {
    return registry.topics[String(threadId)] !== undefined;
}

// The first command in an unassigned topic decides what the topic is for.
export function suggest(command) {
    if (command === "idea") {
        return "brainstorm";
    }
    if (["task", "verify", "pr", "cancel"].includes(command)) {
        return "builder";
    }
    return null;
}
