// Curated catalog of CC0 external asset kits (3D models, PBR textures, and UI icons)
// ready for Roblox Studio import via AssetKit.

export const EXTERNAL_KIT_CATEGORIES = ["environment", "characters", "props", "ui", "textures"];

export const EXTERNAL_KITS = [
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
    {
        id: "quaternius-rpg-items",
        name: "Quaternius RPG Items Pack",
        creator: "Quaternius",
        url: "https://quaternius.com/packs/rpgitems.html",
        license: "CC0",
        formats: ["fbx", "glb", "obj"],
        category: "props",
        description: "Swords, shields, potions, chests, scrolls, and collectibles for RPG/tycoon games.",
        robloxImportTips:
            "Import .fbx as MeshParts, set Anchored=false and CanCollide=false when attaching to Tools or spinning pickups.",
    },
    {
        id: "poly-pizza-lowpoly",
        name: "Poly Pizza Low-Poly Library",
        creator: "Poly Pizza",
        url: "https://poly.pizza",
        license: "CC0",
        formats: ["glb", "fbx", "obj"],
        category: "props",
        description: "Searchable community library of lightweight CC0 low-poly props, vehicles, and buildings.",
        robloxImportTips:
            "Filter by CC0 license on poly.pizza, download .glb or .fbx, and import via Studio 3D Importer. Check triangle count (<10k per MeshPart).",
    },
    {
        id: "poly-haven-textures",
        name: "Poly Haven PBR Textures",
        creator: "Poly Haven",
        url: "https://polyhaven.com/textures",
        license: "CC0",
        formats: ["png"],
        category: "textures",
        description: "High-resolution CC0 PBR texture sets (Albedo, Normal, Roughness, Metalness) for materials.",
        robloxImportTips:
            "Download 1K/2K .png maps and assign ColorMap, NormalMap, RoughnessMap, and MetalnessMap on a Roblox MaterialVariant or SurfaceAppearance.",
    },
    {
        id: "poly-haven-models",
        name: "Poly Haven 3D Models",
        creator: "Poly Haven",
        url: "https://polyhaven.com/models",
        license: "CC0",
        formats: ["fbx", "glb"],
        category: "props",
        description: "Photorealistic CC0 furniture, rocks, foliage, and architectural props with PBR textures.",
        robloxImportTips:
            "Download .glb/.fbx with 1K textures to stay within Roblox MeshPart limits and auto-bind SurfaceAppearance PBR maps.",
    },
    {
        id: "game-icons-net",
        name: "Game-icons.net Vector & PNG Icons",
        creator: "Game-icons.net",
        url: "https://game-icons.net",
        license: "CC0",
        formats: ["png", "svg"],
        category: "ui",
        description: "4,000+ crisp monochrome skill, item, badge, and ability icons for HUDs and skill bars.",
        robloxImportTips:
            "Export as 256x256 white-on-transparent .png so you can tint dynamically with ImageLabel.ImageColor3 in Roblox UI.",
    },
];

export function listExternalKits(filter) {
    if (!filter) {
        return EXTERNAL_KITS;
    }

    if (typeof filter === "string") {
        const q = filter.trim().toLowerCase();
        if (!q) {
            return EXTERNAL_KITS;
        }
        return EXTERNAL_KITS.filter(
            (kit) =>
                kit.category.toLowerCase() === q ||
                kit.id.toLowerCase().includes(q) ||
                kit.name.toLowerCase().includes(q) ||
                kit.creator.toLowerCase().includes(q) ||
                kit.description.toLowerCase().includes(q) ||
                kit.formats.some((fmt) => fmt.toLowerCase() === q)
        );
    }

    const category = typeof filter.category === "string" ? filter.category.trim().toLowerCase() : "";
    const format = typeof filter.format === "string" ? filter.format.trim().toLowerCase() : "";
    const creator = typeof filter.creator === "string" ? filter.creator.trim().toLowerCase() : "";
    const query = typeof filter.query === "string" ? filter.query.trim().toLowerCase() : "";

    return EXTERNAL_KITS.filter((kit) => {
        if (category && kit.category.toLowerCase() !== category) {
            return false;
        }
        if (format && !kit.formats.some((fmt) => fmt.toLowerCase() === format)) {
            return false;
        }
        if (creator && !kit.creator.toLowerCase().includes(creator)) {
            return false;
        }
        if (query) {
            const haystack = `${kit.id} ${kit.name} ${kit.creator} ${kit.category} ${kit.description}`.toLowerCase();
            if (!haystack.includes(query)) {
                return false;
            }
        }
        return true;
    });
}
