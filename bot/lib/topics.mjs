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
