// Keyword tables for the blueprint recommender.

export const GENRES = [
    { preset: "survival-horror", theme: "dark-dungeon", cameraMode: "FirstPersonBob", extraCapabilities: ["ActionCamera", "Inventory", "Audio"], terms: ["doors", "horror", "terror", "miedo", "susto", "scary", "haunted", "asylum", "backrooms", "fnaf", "linterna", "flashlight", "habitaciones", "monstruo", "monster"] },
    { preset: "roguelike-arena", theme: "dark-dungeon", cameraMode: "TopDown", extraCapabilities: ["BossBar", "SkillDraft", "AutoAttack", "Combo", "FloatingText", "StatusEffects"], terms: ["archero", "roguelike", "rogue", "dungeon", "mazmorra", "calabozo", "oleada", "oleadas", "wave", "horde", "horda", "survivors", "autodisparo", "auto-shoot", "bullet hell"] },
    { preset: "tower-defense", theme: "cyber-neon", cameraMode: "Isometric", extraCapabilities: ["TowerDefense", "ActionCamera"], terms: ["tower defense", "defensa de torres", "torreta", "torretas", "torres", "anime defenders", "bloons", "defender la base", "defend the base"] },
    { preset: "pvp-arena", theme: "cyber-neon", cameraMode: "OverShoulder", extraCapabilities: ["Combat", "Lobby", "Matchmaking"], terms: ["blade ball", "bedwars", "pvp", "duelo", "duelos", "duel", "arena", "1v1", "2v2", "3v3", "combate", "pelea", "lucha", "fighting", "brawl", "batalla", "clash", "ranked", "clasificatoria", "elo"] },
    { preset: "tycoon", theme: "sunset-adventure", cameraMode: "ThirdPersonWide", extraCapabilities: ["Tycoon", "Zones", "Rebirth"], terms: ["tycoon", "magnate", "imperio", "fabrica", "negocio", "restaurante", "dropper", "conveyor", "construye tu", "build your", "base builder", "ciudad"] },
    { preset: "obby", theme: "cyber-neon", cameraMode: "ThirdPerson", extraCapabilities: ["Obby", "Timers"], terms: ["obby", "parkour", "obstaculo", "obstaculos", "obstacle", "checkpoint", "punto de control", "saltar", "saltos", "tower of hell", "plataforma", "plataformas"] },
    { preset: "party-minigames", theme: "candy-pop", cameraMode: "ThirdPersonWide", extraCapabilities: ["Timers", "Lobby", "Matchmaking"], terms: ["party-minigames", "party minigames", "fall guys", "epic minigames", "stumble guys", "racing", "race", "carrera", "carreras", "finish line", "checkpoints", "puntos de control", "eliminacion", "elimination", "knockout", "party game", "juego de fiesta"] },
    { preset: "timed-rounds", theme: "candy-pop", cameraMode: "ThirdPersonWide", extraCapabilities: ["Timers", "Lobby", "Matchmaking"], terms: ["timed", "ronda", "rondas", "round", "rounds", "minijuego", "minijuegos", "minigame", "minigames", "countdown", "cuenta atras", "tiempo limite", "party"] },
    { preset: "endless-collectathon", theme: "sunset-adventure", cameraMode: "ThirdPersonWide", extraCapabilities: ["Worldgen", "Collectables"], terms: ["collectathon", "endless", "infinito", "infinita", "mundo abierto", "open world", "explorar", "exploracion", "explore", "coleccionar", "recoger", "streaming world"] },
    { preset: "sandbox-rp", theme: "candy-pop", cameraMode: "ThirdPersonWide", extraCapabilities: ["Pets", "Trading", "Zones"], terms: ["sandbox-rp", "sandbox rp", "brookhaven", "adopt me", "roleplay", "juego de rol", "rol", "housing", "house", "casa", "casas", "hogar", "garden", "jardin", "farm", "granja", "cultivo", "cultivos", "sandbox", "life sim", "simulacion de vida", "vecindario", "neighborhood", "pueblo", "adoptar"] },
    { preset: "simulator", theme: "candy-pop", cameraMode: "ThirdPersonWide", extraCapabilities: ["Pets", "Gacha", "Trading", "TreasureChest", "RobuxStore"], terms: ["adopt me", "simulator", "simulador", "mascota", "mascotas", "pet", "pets", "clicker", "granja", "farm", "rebirth", "renacer", "huevos", "hatch", "gacha", "mineria", "mining", "pesca", "fishing", "jardin"] },
];

export const THEME_HINTS = [
    { theme: "dark-dungeon", terms: ["dark", "oscuro", "oscura", "dungeon", "mazmorra", "gothic", "gotico", "terror", "horror", "medieval"] },
    { theme: "candy-pop", terms: ["candy", "caramelo", "dulce", "cute", "kawaii", "pastel", "colorido", "vibrant", "adorable"] },
    { theme: "cyber-neon", terms: ["cyber", "neon", "futurista", "sci-fi", "scifi", "cyberpunk", "espacial", "space", "laser"] },
    { theme: "sunset-adventure", terms: ["sunset", "atardecer", "aventura", "adventure", "tropical", "isla", "island", "pirata", "pirate"] },
];

export const EXTRA_HINTS = [
    { cap: "Matchmaking", terms: ["matchmaking", "ranked", "clasificatoria", "elo", "equipos", "team", "pvp", "1v1", "2v2"] },
    { cap: "Pets", terms: ["pet", "pets", "mascota", "mascotas", "adopt"] },
    { cap: "Trading", terms: ["trade", "trading", "intercambio"] },
    { cap: "Gacha", terms: ["gacha", "egg", "huevos", "lootbox"] },
    { cap: "Quests", terms: ["quest", "quests", "mision", "misiones"] },
    { cap: "Combo", terms: ["combo", "racha", "streak", "fever", "dopamina", "dopamine", "arcade", "archero", "survivors"] },
    { cap: "FloatingText", terms: ["damage", "dano", "crit", "critico", "dopamina", "dopamine", "rpg", "archero", "combat"] },
    { cap: "TreasureChest", terms: ["chest", "cofre", "cofres", "crate", "cajas", "loot", "dopamina", "dopamine"] },
    { cap: "RobuxStore", terms: ["robux", "monetizacion", "monetization", "micropago", "micropagos", "gamepass", "vip", "tienda", "shop", "store"] },
    { cap: "StatusEffects", terms: ["buff", "buffs", "debuff", "status", "estados", "veneno", "poison", "fuego", "burn", "hielo", "freeze", "archero"] },
    { cap: "ScreenJuice", terms: ["juice", "dopamina", "dopamine", "flash", "impacto", "arcade"] },
    { cap: "Auras", terms: ["aura", "auras", "rng", "sols rng", "sol's rng", "brillo", "rareza"] },
    { cap: "FlashSale", terms: ["flash sale", "oferta", "ofertas", "descuento", "fomo", "rebajas"] },
    { cap: "LuckMeter", terms: ["luck", "suerte", "rng", "sols rng", "gacha", "cofre", "cofres"] },
    { cap: "SkillTree", terms: ["skill tree", "talentos", "talents", "arbol de habilidades", "upgrade tree", "rpg"] },
    { cap: "GroupRewards", terms: ["group", "grupo", "likes", "comunidad", "community"] },
    { cap: "CollectionBook", terms: ["index", "pokedex", "coleccion", "collection", "catalogo", "descubrir", "book"] },
    { cap: "OfflineEarnings", terms: ["idle", "offline", "afk", "tycoon", "simulator", "pasivo", "passive"] },
    { cap: "Party", terms: ["party", "squad", "coop", "co-op", "cooperativo", "amigos", "friends", "grupo"] },
    { cap: "GlobalAnnounce", terms: ["announce", "anuncio", "mythic", "secret", "global banner"] },
    { cap: "Bounties", terms: ["bounty", "bounties", "wanted", "recompensa", "blox fruits"] },
    { cap: "Fishing", terms: ["fishing", "pesca", "pescar", "fisch", "pez", "peces"] },
    { cap: "GiftShop", terms: ["gift", "gifting", "regalo", "regalar", "regalos"] },
    { cap: "Enchants", terms: ["enchant", "enchants", "encantamiento", "encantar", "reroll"] },
    { cap: "DungeonRuns", terms: ["dungeon", "raid", "mazmorra", "dificultad", "nightmare", "archero"] },
];
