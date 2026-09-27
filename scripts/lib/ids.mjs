// The place id is the number in a game's URL; the universe id is what every Open Cloud call
// needs. Roblox publishes that mapping without auth, so a project only has to carry the place
// id and the rest is looked up.

const API = "https://apis.roblox.com/universes/v1/places";

export function universeIdFromPayload(payload) {
    const id = payload?.universeId;
    if (typeof id !== "number" || !Number.isInteger(id) || id <= 0) {
        throw new Error(`the response carried no universe id: ${JSON.stringify(payload)}`);
    }
    return id;
}

export async function universeIdForPlace(placeId, fetchImpl = fetch) {
    const response = await fetchImpl(`${API}/${placeId}/universe`);
    if (!response.ok) {
        throw new Error(`could not look up the universe for place ${placeId}: HTTP ${response.status}`);
    }
    return universeIdFromPayload(await response.json());
}
