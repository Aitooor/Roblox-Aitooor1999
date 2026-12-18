// Curated catalog of CC0 external asset kits (part 1: Kenney, KayKit, Quaternius nature).

export const EXTERNAL_KITS_PART1 = [
    {
        id: "kenney-nature-kit",
        name: "Kenney Nature Kit",
        creator: "Kenney.nl",
        url: "https://kenney.nl/assets/nature-kit",
        license: "CC0",
        formats: ["fbx", "glb", "obj"],
        category: "environment",
        description: "300+ stylized low-poly trees, rocks, bushes, rivers, and terrain props.",
        robloxImportTips:
            "Import .fbx via Studio Asset Manager (Import 3D). Set ScaleUnit to Studs/Meters (0.01 or 1 depending on pack) and enable Anchor + Box collision for static foliage.",
    },
    {
        id: "kenney-platformer-kit",
        name: "Kenney Platformer Kit",
        creator: "Kenney.nl",
        url: "https://kenney.nl/assets/platformer-kit",
        license: "CC0",
        formats: ["fbx", "glb", "obj"],
        category: "environment",
        description: "Modular obby/platformer blocks, ramps, coins, flags, spikes, and crates.",
        robloxImportTips:
            "Use .fbx files with Bulk Import in Asset Manager. Publish as Models to your group/account, then map IDs in Config.AssetKit.Models.",
    },
    {
        id: "kenney-ui-pack",
        name: "Kenney UI Pack",
        creator: "Kenney.nl",
        url: "https://kenney.nl/assets/ui-pack",
        license: "CC0",
        formats: ["png", "svg"],
        category: "ui",
        description: "Clean 9-slice buttons, panels, bars, and icons for Roblox ScreenGui.",
        robloxImportTips:
            "Upload .png files as Decals/Images via Asset Manager and configure ImageLabel.ScaleType = Slice with SliceCenter for crisp scaling.",
    },
    {
        id: "kaykit-dungeon-remastered",
        name: "KayKit Dungeon Pack Remastered",
        creator: "Kay Lousberg (KayKit / itch.io)",
        url: "https://kaylousberg.itch.io/kaykit-dungeon-remastered",
        license: "CC0",
        formats: ["fbx", "glb", "obj"],
        category: "environment",
        description: "Modular dungeon walls, floors, pillars, chests, torches, and props with shared palette.",
        robloxImportTips:
            "Import .fbx with the shared dungeon_texture.png palette. Keep Anchored=true for architecture and publish each prefab as a Model.",
    },
    {
        id: "kaykit-adventurers",
        name: "KayKit Character Pack: Adventurers",
        creator: "Kay Lousberg (KayKit / itch.io)",
        url: "https://kaylousberg.itch.io/kaykit-adventurers",
        license: "CC0",
        formats: ["fbx", "glb"],
        category: "characters",
        description: "Rigged stylized RPG characters (Knight, Mage, Rogue, Barbarian) with weapons and animations.",
        robloxImportTips:
            "Use Studio Avatar Importer / 3D Importer on .fbx to preserve rig hierarchy. Strip any imported scripts before caching in AssetKit.",
    },
    {
        id: "quaternius-stylized-nature",
        name: "Quaternius Ultimate Stylized Nature",
        creator: "Quaternius",
        url: "https://quaternius.com/packs/ultimatestylizednature.html",
        license: "CC0",
        formats: ["fbx", "glb", "obj"],
        category: "environment",
        description: "Vibrant stylized trees, grass, flowers, rocks, and cliffs for adventure worlds.",
        robloxImportTips:
            "Import .fbx into Roblox Studio; for foliage cards with alpha transparency, set SurfaceAppearance.AlphaMode = Transparency.",
    },
];
