// Visual themes (UI palette + daylight) applied on top of presets.

export const THEMES = {
    "dark-dungeon": {
        description: "Dark roguelike dungeon (Archero / Doors / Dungeon Quest).",
        ui: {
            Background: [16, 12, 20],
            Surface: [32, 22, 36],
            Accent: [255, 110, 72],
            Text: [245, 236, 230],
            Muted: [164, 146, 160],
            Disabled: [96, 82, 98],
            Corner: 6,
            Font: "Merriweather",
            Style: "Ornate",
        },
        day: { Atmosphere: [152, 96, 138], Ambient: [110, 88, 120] },
    },
    "candy-pop": {
        description: "Vibrant playful simulator (Pet Simulator / Adopt Me / Grow a Garden).",
        ui: {
            Background: [24, 30, 56],
            Surface: [44, 54, 92],
            Accent: [255, 112, 210],
            Text: [250, 250, 255],
            Muted: [176, 192, 226],
            Disabled: [110, 122, 152],
            Corner: 18,
            Font: "FredokaOne",
            Style: "Chunky",
        },
        day: { Atmosphere: [190, 224, 255], Ambient: [156, 164, 186] },
    },
    "cyber-neon": {
        description: "High-contrast neon arena (Blade Ball / BedWars / Anime Defenders).",
        ui: {
            Background: [8, 14, 28],
            Surface: [18, 28, 52],
            Accent: [64, 240, 255],
            Text: [232, 248, 255],
            Muted: [132, 168, 196],
            Disabled: [76, 94, 120],
            Corner: 4,
            Font: "Michroma",
            Style: "Cyber",
        },
        day: { Atmosphere: [110, 178, 236], Ambient: [108, 128, 160] },
    },
    "sunset-adventure": {
        description: "Warm adventure & tycoon (Blox Fruits / Brookhaven).",
        ui: {
            Background: [28, 20, 18],
            Surface: [48, 34, 28],
            Accent: [255, 196, 68],
            Text: [255, 244, 228],
            Muted: [188, 162, 140],
            Disabled: [118, 98, 88],
            Corner: 12,
            Font: "GothamBold",
            Style: "Sleek",
        },
        day: { Atmosphere: [242, 184, 138], Ambient: [150, 126, 116] },
    },
};
