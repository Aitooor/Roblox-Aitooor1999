--!strict
-- Curated AssetKit v2 catalog: supports local CC0/imported prefabs
-- under ReplicatedStorage.FrameworkAssets / GameMeshes with Creator Store fallbacks.

export type AssetCategory = "Nature" | "Plaza" | "Eggs" | "Tools" | "Chests" | "Props" | "SkyIslands"

export type CatalogEntry = {
    key: string,
    category: AssetCategory,
    localName: string,
    fallbackId: number?,
    license: string,
    source: string,
    defaultScale: number,
}

local Catalog = {}

Catalog.ENTRIES = {
    {
        key = "tree_stylized",
        category = "Nature",
        localName = "CosmicTree",
        license = "Original",
        source = "Framework Procedural",
        defaultScale = 1.0,
    },
    {
        key = "crystal_cluster",
        category = "Nature",
        localName = "CrystalCluster",
        license = "Original",
        source = "Framework Procedural",
        defaultScale = 1.0,
    },
    {
        key = "egg_default",
        category = "Eggs",
        localName = "BrainrotEgg",
        license = "Original",
        source = "Framework GameMeshes",
        defaultScale = 1.0,
    },
    {
        key = "pet_default",
        category = "Props",
        localName = "BrainrotPet",
        license = "Original",
        source = "Framework GameMeshes",
        defaultScale = 1.0,
    },
    {
        key = "pickaxe_cosmic",
        category = "Tools",
        localName = "CosmicPickaxe",
        license = "Original",
        source = "Framework GameMeshes",
        defaultScale = 1.0,
    },
    {
        key = "meteor_rock",
        category = "Props",
        localName = "MeteorRock",
        license = "Original",
        source = "Framework GameMeshes",
        defaultScale = 1.0,
    },
    {
        key = "reward_chest",
        category = "Chests",
        localName = "RewardChest",
        license = "Original",
        source = "Framework GameMeshes",
        defaultScale = 1.0,
    },
} :: { CatalogEntry }

function Catalog.byCategory(category: AssetCategory): { CatalogEntry }
    local out: { CatalogEntry } = {}
    for _, entry in Catalog.ENTRIES do
        if entry.category == category then
            table.insert(out, entry)
        end
    end
    return out
end

function Catalog.find(key: string): CatalogEntry?
    for _, entry in Catalog.ENTRIES do
        if entry.key == key then
            return entry
        end
    end
    return nil
end

return Catalog
