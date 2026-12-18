// Curated catalog of verified free Roblox Creator Store 3D model IDs.

function defineModel(assetId, category, name, creator) {
    return {
        id: String(assetId),
        assetId,
        rbxassetid: `rbxassetid://${assetId}`,
        type: "model",
        category,
        genre: category,
        name,
        creator,
        description: `Verified free Creator Store 3D model: ${name} by ${creator}.`,
    };
}

export const MODEL_ASSETS = [
    defineModel(8074049556, "dungeon", "Torch", "YeahIChangedMyName"),
    defineModel(666737805, "dungeon", "Tiki Torch", "Kristuminati"),
    defineModel(13455620376, "dungeon", "Realm Archer Tower", "LOVEPUGS12345678910a"),
    defineModel(74092040814822, "nature", "Low Poly Nature Pack", "K3LLo29"),
    defineModel(84668467276129, "nature", "Low Poly Pine Tree", "Falar1401"),
    defineModel(98888830458193, "cyber", "Sci Fi Teleporter Portal", "xxasdz_devroblox"),
    defineModel(15177875883, "cyber", "Portal", "GFSGomes"),
    defineModel(74559523986890, "pets", "Cute Pet Companion", "LukeEagleLucky8520"),
    defineModel(102897928423678, "pets", "Dachshund Pet Companion", "IcelQMechaM1687"),
];
