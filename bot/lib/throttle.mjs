// Per-topic pacing, so a burst or a backlog cannot turn into a wall of messages.
export function allow(state, key, now, gap = 1200) {
    const last = state[key];
    if (last !== undefined && now - last < gap) {
        return false;
    }
    state[key] = now;
    return true;
}

// A message queued while the bot was down is not answered when it comes back.
export function fresh(message, nowSeconds, maxAge = 180) {
    return typeof message.date !== "number" || nowSeconds - message.date <= maxAge;
}

// Only the group and, in private, its owner are answered.
export function permitted(message, chatId, ownerId) {
    const id = String(message.chat.id);
    if (id === String(chatId)) {
        return true;
    }
    return message.chat.type === "private" && ownerId !== undefined && id === String(ownerId);
}

// The group drops an old backlog on restart; a private command is always answered.
export function maxAge(message) {
    return message.chat.type === "private" ? Infinity : 180;
}
