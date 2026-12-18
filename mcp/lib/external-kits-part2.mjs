// Curated catalog of CC0 external asset kits (part 2: Quaternius RPG, Poly Pizza, Poly Haven, Game-icons).

export const EXTERNAL_KITS_PART2 = [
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
