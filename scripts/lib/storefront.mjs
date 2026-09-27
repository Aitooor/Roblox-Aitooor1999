// Pure request builders for the storefront: what to send where, and nothing about the
// network. The key travels in a header and never appears in a log line or a file.

export const API = "https://apis.roblox.com";
export const KEYCHAIN_SERVICE = "roblox-open-cloud";

const MAX_DESCRIPTION = 1000;

function required(value, name) {
    if (value === undefined || value === null || value === "") {
        throw new Error(`missing ${name}`);
    }
    return value;
}

function whole(value, name) {
    const number = typeof value === "string" ? Number(value) : value;
    if (!Number.isInteger(number) || number <= 0) {
        throw new Error(`${name} must be a positive whole number`);
    }
    return number;
}

// The key comes from the environment first, then from the keychain. A secret is
// never read from a file in the repo, and the returned `source` is safe to print.
export function resolveKey(env, readKeychain) {
    if (env.ROBLOX_API_KEY) {
        return { key: env.ROBLOX_API_KEY, source: "the environment" };
    }
    const stored = readKeychain(KEYCHAIN_SERVICE);
    if (stored) {
        return { key: stored, source: "the keychain" };
    }
    throw new Error(`no Roblox API key: set ROBLOX_API_KEY or store it in the keychain (service ${KEYCHAIN_SERVICE})`);
}

function idOrPlaceholder(raw, name, dryRun) {
    // `0` is what the guide's template shows before the experience exists, so it means
    // "not set yet": a dry run accepts it, a real run refuses it.
    if (raw === undefined || raw === null || raw === "" || raw === 0 || raw === "0") {
        if (dryRun) {
            return 0;
        }
        throw new Error(`missing ${name}`);
    }
    return whole(raw, name);
}

export function parseConfig(project, env, options = {}) {
    const { dryRun = false, readKeychain = () => undefined } = options;
    const universeId = idOrPlaceholder(project.universeId ?? env.ROBLOX_UNIVERSE_ID, "universeId", dryRun);
    const placeId = idOrPlaceholder(project.placeId ?? env.ROBLOX_PLACE_ID, "placeId", dryRun);

    const name = required(project.name, "name");
    const description = required(project.description, "description");
    if (description.length > MAX_DESCRIPTION) {
        throw new Error(`the description must be at most ${MAX_DESCRIPTION} characters`);
    }

    if (dryRun) {
        return { universeId, placeId, name, description, apiKey: undefined, language: project.language ?? "en-us" };
    }
    const resolved = resolveKey(env, readKeychain);
    return {
        universeId,
        placeId,
        name,
        description,
        apiKey: resolved.key,
        keySource: resolved.source,
        language: project.language ?? "en-us",
    };
}

function patchUniverse(config) {
    return {
        method: "PATCH",
        url: `${API}/cloud/v2/universes/${config.universeId}`,
        headers: { "x-api-key": config.apiKey, "content-type": "application/json" },
        body: JSON.stringify({ displayName: config.name, description: config.description }),
    };
}

function attach(config, path, png, suffix = "") {
    return {
        method: "POST",
        url: `${API}${path}/games/${config.universeId}/language-codes/${config.language}${suffix}`,
        headers: { "x-api-key": config.apiKey },
        multipart: { fileContent: png, fileName: "image.png" },
    };
}

// The icon and thumbnail endpoints take the image itself; uploading a reusable asset
// (POST /assets/v1/assets, then polling the operation) is only needed when something
// has to refer to an asset id, which this flow does not.
export function buildRequests(config, assets) {
    const requests = [patchUniverse(config)];
    if (assets.icon) {
        requests.push(attach(config, "/legacy-game-internationalization/v1/game-icon", assets.icon));
    }
    for (const thumbnail of assets.thumbnails ?? []) {
        requests.push(attach(config, "/legacy-game-internationalization/v1/game-thumbnails", thumbnail, "/image"));
    }
    return requests;
}

// What the dry run prints: never the key, only what would be sent where.
export function describeRequests(requests) {
    return requests.map((request) => {
        const hasBody = request.body !== undefined || request.multipart !== undefined;
        return `${request.method} ${request.url}${hasBody ? " (with a body)" : ""}`;
    });
}
