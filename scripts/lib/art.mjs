// The storefront art, drawn in code. No text, so no font is needed, and the same size always
// draws the same pixels.
//
// Two rules shape everything here, and both come from where the art is seen:
//
//   1. It is seen **tiny**. A chart icon is a thumbnail of a thumbnail, so each game gets one
//      bold subject that fills most of the frame, on a ground with real contrast. Thin detail
//      is wasted ink.
//   2. It has to look like the **game it sells**. The palettes are the framework's own colours
//      (the cyan and pink of the pickups, the grass, the day and night atmosphere), so a player
//      who clicks through finds the world they were promised.
//
// The compositions differ per game on purpose: an endless run reads as speed and a trail, a
// timed round reads as a coin and streaks, and a simulator reads as a totem of orbs climbing.
// Square art gets the subject centred and close; wide art gets it off-centre with the horizon.

import { encodePng } from "./png.mjs";

const ICON_SIZE = 512;

// Colours taken from the framework, not invented: Collectables' orbs, Worldgen's grass,
// Environment's day and night atmosphere.
export const GAMES = {
    "orb-rush": {
        skyTop: [8, 12, 30],
        skyBottom: [26, 42, 88],
        glow: [96, 190, 255],
        orb: [120, 220, 255],
        core: [236, 250, 255],
        accent: [255, 120, 220],
        rim: [96, 156, 84],
    },
    "coin-rush": {
        skyTop: [54, 20, 6],
        skyBottom: [212, 116, 22],
        glow: [255, 198, 84],
        orb: [255, 202, 64],
        core: [255, 246, 196],
        accent: [255, 255, 255],
        rim: [255, 202, 64],
    },
    "collect-an-orb": {
        skyTop: [38, 12, 60],
        skyBottom: [148, 38, 148],
        glow: [186, 116, 255],
        orb: [120, 220, 255],
        core: [240, 250, 255],
        accent: [255, 120, 220],
        rim: [186, 116, 255],
    },
    "archer-arena": {
        skyTop: [16, 10, 24],
        skyBottom: [84, 26, 44],
        glow: [255, 110, 72],
        orb: [255, 206, 78],
        core: [255, 248, 220],
        accent: [255, 92, 92],
        rim: [255, 146, 82],
    },
    "sky-tycoon": {
        skyTop: [36, 46, 98],
        skyBottom: [244, 174, 128],
        glow: [255, 210, 98],
        orb: [255, 196, 68],
        core: [255, 250, 224],
        accent: [120, 232, 168],
        rim: [255, 196, 68],
    },
    "neon-obby": {
        skyTop: [8, 12, 26],
        skyBottom: [20, 48, 86],
        glow: [64, 240, 255],
        orb: [64, 240, 255],
        core: [232, 252, 255],
        accent: [255, 68, 196],
        rim: [64, 240, 255],
    },
    "blade-clash": {
        skyTop: [12, 8, 28],
        skyBottom: [36, 18, 72],
        glow: [0, 228, 255],
        orb: [0, 228, 255],
        core: [240, 252, 255],
        accent: [255, 56, 156],
        rim: [0, 228, 255],
    },
    "cyber-defense": {
        skyTop: [6, 10, 24],
        skyBottom: [18, 40, 88],
        glow: [56, 232, 255],
        orb: [56, 232, 255],
        core: [232, 252, 255],
        accent: [255, 84, 176],
        rim: [56, 232, 255],
    },
    "nightfall-survival": {
        skyTop: [8, 8, 16],
        skyBottom: [28, 22, 42],
        glow: [148, 92, 255],
        orb: [255, 198, 96],
        core: [255, 248, 220],
        accent: [220, 64, 72],
        rim: [120, 96, 168],
    },
    "party-royale": {
        skyTop: [124, 56, 206],
        skyBottom: [255, 154, 214],
        glow: [255, 224, 96],
        orb: [255, 224, 96],
        core: [255, 252, 232],
        accent: [88, 236, 255],
        rim: [255, 112, 198],
    },
    "sunset-haven": {
        skyTop: [62, 42, 108],
        skyBottom: [255, 142, 92],
        glow: [255, 204, 108],
        orb: [255, 204, 108],
        core: [255, 248, 220],
        accent: [116, 218, 156],
        rim: [255, 166, 98],
    },
};

const clamp01 = (value) => (value < 0 ? 0 : value > 1 ? 1 : value);
const lerp = (from, to, t) => from + (to - from) * t;
const byte = (value) => (value < 0 ? 0 : value > 255 ? 255 : Math.round(value));

function smoothstep(edge0, edge1, x) {
    const t = clamp01((x - edge0) / (edge1 - edge0));
    return t * t * (3 - 2 * t);
}

// A stable pseudo-random number for a pixel: no `Math.random`, so a run is reproducible.
function noise(x, y) {
    const value = Math.sin(x * 127.1 + y * 311.7) * 43758.5453;
    return value - Math.floor(value);
}

function paletteOf(slug) {
    const palette = GAMES[slug];
    if (palette === undefined) {
        throw new Error(`no art for "${slug}": known games are ${Object.keys(GAMES).join(", ")}`);
    }
    return palette;
}

function sky(palette, y, height) {
    const t = smoothstep(0, 1, y / height);
    return [
        lerp(palette.skyTop[0], palette.skyBottom[0], t),
        lerp(palette.skyTop[1], palette.skyBottom[1], t),
        lerp(palette.skyTop[2], palette.skyBottom[2], t),
    ];
}

function add(colour, light, amount) {
    const a = clamp01(amount);
    return [colour[0] + light[0] * a, colour[1] + light[1] * a, colour[2] + light[2] * a];
}

// A ball of light: a body lit from the upper left, a rim where it turns away, and a real specular
// highlight. The light is a direction and the highlight is the half vector between it and the
// viewer, which is what keeps the shine a small point instead of a blown-out centre.
const LIGHT = (() => {
    const length = Math.hypot(0.55, 0.7, 0.45);
    return [-0.55 / length, -0.7 / length, 0.45 / length];
})();

const HALF = (() => {
    const length = Math.hypot(LIGHT[0], LIGHT[1], LIGHT[2] + 1);
    return [LIGHT[0] / length, LIGHT[1] / length, (LIGHT[2] + 1) / length];
})();

function sphere(palette, x, y, cx, cy, radius) {
    const dx = (x - cx) / radius;
    const dy = (y - cy) / radius;
    const distance2 = dx * dx + dy * dy;
    if (distance2 > 1) {
        return null;
    }

    const distance = Math.sqrt(distance2);
    const normalZ = Math.sqrt(Math.max(0, 1 - distance2));
    const diffuse = clamp01(dx * LIGHT[0] + dy * LIGHT[1] + normalZ * LIGHT[2]);
    const rim = Math.pow(distance, 8) * 0.6;
    const level = 0.18 + 0.82 * diffuse + rim;
    const specular = Math.pow(clamp01(dx * HALF[0] + dy * HALF[1] + normalZ * HALF[2]), 60) * 0.9;

    const orb = palette.orb;
    const core = palette.core;
    return [
        byte(lerp(orb[0] * level, core[0], specular)),
        byte(lerp(orb[1] * level, core[1], specular)),
        byte(lerp(orb[2] * level, core[2], specular)),
    ];
}

// How much of the glow reaches a pixel: bright at the centre, gone at the edge.
function halo(x, y, cx, cy, radius) {
    return Math.pow(clamp01(1 - Math.hypot(x - cx, y - cy) / radius), 2.2);
}

// The horizon: the world's silhouette along the bottom of a wide frame, with a lit top edge in
// the game's own accent. It is what makes a thumbnail a place and not a poster — and it has to be
// a lit *edge*, not a black band, or the bottom third of the frame reads as a void.
function ground(palette, x, y, width, height, horizon) {
    const lump = Math.pow(Math.sin(x * 0.0016) * 0.5 + 0.5, 1.6) * height * 0.035;
    const top = horizon - lump;
    if (y < top) {
        return null;
    }

    const depth = clamp01((y - top) / (height * 0.2));
    // A dark version of the sky rather than flat black, so the silhouette keeps the scene's colour.
    const body = [
        lerp(palette.skyTop[0], palette.skyBottom[0], 0.35) * 0.3,
        lerp(palette.skyTop[1], palette.skyBottom[1], 0.35) * 0.3,
        lerp(palette.skyTop[2], palette.skyBottom[2], 0.35) * 0.3,
    ];
    const edge = Math.pow(clamp01(1 - (y - top) / (height * 0.02)), 2);
    return [
        byte(lerp(body[0], palette.rim[0], edge * 0.6) * (1 - depth * 0.5)),
        byte(lerp(body[1], palette.rim[1], edge * 0.6) * (1 - depth * 0.5)),
        byte(lerp(body[2], palette.rim[2], edge * 0.6) * (1 - depth * 0.5)),
    ];
}

function stars(colour, x, y, palette) {
    const grain = noise(x, y * 1.7);
    if (grain > 0.9975) {
        return add(colour, [255, 255, 255], (grain - 0.9975) * 260);
    }
    return colour;
}

// An endless run: the orb is the subject, the trail is the promise, and the pink one is the
// reason to keep looking.
function paintOrbRush(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.52 : width * 0.34;
    const cy = square ? height * 0.46 : height * 0.44;
    const radius = square ? min * 0.29 : min * 0.26;
    let colour = sky(palette, y, height);

    colour = stars(colour, x, y, palette);
    colour = add(colour, palette.glow, halo(x, y, cx, cy, radius * 3.1) * 0.42);

    // The trail: spheres along a curve back down the run, fading as they go.
    const steps = 16;
    for (let step = 1; step <= steps; step += 1) {
        const t = step / steps;
        const tx = cx - width * 0.34 * t;
        const ty = cy + height * 0.3 * t * t + height * 0.06 * t;
        const size = radius * (1 - t * 0.86);
        const amount = (1 - t) * (1 - t) * 0.5;
        colour = add(colour, palette.glow, halo(x, y, tx, ty, size * 1.7) * amount);
    }

    // The rare orb, small and high: the colour the game uses for the one worth chasing.
    const rare = sphere({ orb: palette.accent, core: [255, 255, 255] }, x, y, width * 0.84, height * 0.17, min * 0.07);
    if (rare) {
        colour = rare;
    } else {
        colour = add(colour, palette.accent, halo(x, y, width * 0.84, height * 0.17, min * 0.2) * 0.3);
    }

    const body = sphere(palette, x, y, cx, cy, radius);
    if (body) {
        colour = body;
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.82);
    if (land) {
        colour = land;
    }
    return colour;
}

// One coin: a bevelled rim, a face, a minted groove and a glint. A function of position, so the
// game can throw several of them, which is the whole point of a rush.
function coin(palette, x, y, cx, cy, radius) {
    const dx = x - cx;
    const dy = y - cy;
    const distance = Math.hypot(dx, dy);
    if (distance > radius) {
        return null;
    }

    const edge = distance / radius;
    const normalZ = Math.sqrt(Math.max(0, 1 - edge * edge));
    // Gold never goes grey: every shade is the same saturated gold, just darker, and white is
    // reserved for a small glint. Mixing towards white is what kills metal.
    const light = clamp01((dx / radius) * -0.45 + (dy / radius) * -0.6 + normalZ * 0.75);
    let colour;

    if (edge > 0.87) {
        const level = 0.74 + 0.46 * light;
        colour = [palette.orb[0] * level, palette.orb[1] * level, palette.orb[2] * level];
        colour = add(colour, palette.core, Math.max(0, light - 0.7) * 1.5);
    } else if (edge > 0.79) {
        // The bevel: a step down from the rim, which is what says "struck metal" and not "disc".
        const level = 0.34 + 0.3 * light;
        colour = [palette.orb[0] * level, palette.orb[1] * level, palette.orb[2] * level];
    } else {
        const minted = edge > 0.52 && edge < 0.6 ? 0.82 : 1;
        const level = (0.46 + 0.54 * light) * minted;
        colour = [palette.orb[0] * level, palette.orb[1] * level, palette.orb[2] * level];
    }

    const gx = (x - (cx - radius * 0.34)) / radius;
    const gy = (y - (cy - radius * 0.37)) / radius;
    const cross = Math.min(Math.abs(gx) * 7 + Math.abs(gy), Math.abs(gy) * 7 + Math.abs(gx));
    if (cross < 0.14) {
        colour = add(colour, [255, 255, 255], (1 - cross / 0.14) * 0.85);
    }
    return colour;
}

// A timed round: a flurry of coins, each with its own shadow, thrown across the frame. The older
// design was one coin with rays, and it read as a sun — that is what the coins are here to fix.
function paintCoinRush(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.42;
    let colour = sky(palette, y, height);

    colour = add(colour, palette.glow, halo(x, y, cx, height * 0.5, min * 1.3) * 0.3);

    // Speed: a handful of long, soft bands sweeping across the frame.
    for (let band = 0; band < 7; band += 1) {
        const by = height * (0.08 + band * 0.14);
        const thickness = height * 0.007;
        if (Math.abs(y - by) < thickness) {
            const along = smoothstep(0, 0.35, x / width) * (1 - smoothstep(0.6, 1, x / width));
            colour = add(colour, palette.core, 0.15 * along * (1 - Math.abs(y - by) / thickness));
        }
    }

    // Far to near, so the biggest coin ends up in front and the group reads as depth.
    const coins = [
        { cx: width * (square ? 0.74 : 0.72), cy: height * 0.23, r: min * 0.098 },
        { cx: width * (square ? 0.28 : 0.24), cy: height * 0.36, r: min * 0.15 },
        { cx: cx, cy: height * 0.58, r: min * 0.27 },
    ];

    for (const piece of coins) {
        const separation = 1 - 0.42 * halo(x, y, piece.cx + piece.r * 0.18, piece.cy + piece.r * 0.26, piece.r * 1.5);
        colour = [colour[0] * separation, colour[1] * separation, colour[2] * separation];
        const body = coin(palette, x, y, piece.cx, piece.cy, piece.r);
        if (body) {
            colour = body;
        }
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.87);
    if (land) {
        colour = land;
    }
    return colour;
}

// A simulator: orbs stacking up into a totem, the pink one on top, and it climbs. The spheres have
// to be **spaced by more than they overlap**, or they melt into one blob: a totem reads as a
// totem only when you can count the balls.
function paintCollectAnOrb(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.36;
    let colour = sky(palette, y, height);

    colour = add(colour, palette.glow, halo(x, y, cx, height * 0.52, min * 1.05) * 0.3);

    // Back to front, top to bottom: the totem grows towards the player, and the biggest orb is
    // the one the whole silhouette stands on.
    const stack = [
        { at: 0.2, size: 0.072 },
        { at: 0.38, size: 0.1 },
        { at: 0.58, size: 0.134 },
        { at: 0.8, size: 0.174 },
    ];

    for (const orb of stack) {
        const oy = height * orb.at;
        const radius = min * orb.size;
        colour = add(colour, palette.glow, halo(x, y, cx, oy, radius * 1.9) * 0.3);
        const body = sphere(palette, x, y, cx, oy, radius);
        if (body) {
            colour = body;
        }
    }

    // The pink one, perched on top: the reward at the end of the climb.
    const crown = sphere({ orb: palette.accent, core: [255, 255, 255] }, x, y, cx, height * 0.072, min * 0.05);
    if (crown) {
        colour = crown;
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.9);
    if (land) {
        colour = land;
    }
    return colour;
}

function paintArcherArena(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.42;
    const cy = square ? height * 0.5 : height * 0.46;
    let colour = sky(palette, y, height);

    const dist = Math.hypot(x - cx, y - cy);
    colour = add(colour, palette.glow, halo(x, y, cx, cy, min * 0.9) * 0.45);

    // Concentric target rings + glowing golden arrow core.
    const rOuter = min * 0.34;
    const rMid = min * 0.21;
    const rInner = min * 0.09;
    if (Math.abs(dist - rOuter) < min * 0.025) {
        colour = palette.accent;
    } else if (Math.abs(dist - rMid) < min * 0.022) {
        colour = palette.orb;
    } else if (dist < rInner) {
        colour = palette.core;
    }

    // Diagonal arrow shaft + fletching toward center.
    const dx = x - cx;
    const dy = y - cy;
    const along = (dx - dy) * 0.7071;
    const perp = Math.abs(dx + dy) * 0.7071;
    if (along >= 0 && along < min * 0.42 && perp < min * 0.018) {
        colour = palette.orb;
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.88);
    if (land) {
        colour = land;
    }
    return colour;
}

function paintSkyTycoon(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.4;
    let colour = sky(palette, y, height);

    colour = add(colour, palette.glow, halo(x, y, cx, height * 0.46, min * 0.95) * 0.35);

    // Stepped tycoon pads + glowing golden coin crown.
    const steps = [
        { y: 0.72, w: 0.44, h: 0.1, c: palette.accent },
        { y: 0.58, w: 0.3, h: 0.1, c: palette.rim },
    ];
    for (const st of steps) {
        if (Math.abs(x - cx) < min * st.w * 0.5 && Math.abs(y - height * st.y) < min * st.h * 0.5) {
            colour = st.c;
        }
    }

    const coin = sphere(palette, x, y, cx, height * 0.34, min * 0.16);
    if (coin) {
        colour = coin;
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.88);
    if (land) {
        colour = land;
    }
    return colour;
}

function paintNeonObby(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.42;
    let colour = sky(palette, y, height);

    colour = add(colour, palette.glow, halo(x, y, cx, height * 0.5, min * 0.9) * 0.35);

    // Ascending neon cyber obby platforms.
    const platforms = [
        { x: -0.22, y: 0.72, w: 0.24, c: palette.rim },
        { x: 0.0, y: 0.52, w: 0.24, c: palette.accent },
        { x: 0.22, y: 0.32, w: 0.24, c: palette.core },
    ];
    for (const p of platforms) {
        const px = cx + min * p.x;
        const py = height * p.y;
        if (Math.abs(x - px) < min * p.w * 0.5 && Math.abs(y - py) < min * 0.045) {
            colour = p.c;
        }
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.88);
    if (land) {
        colour = land;
    }
    return colour;
}

function paintBladeClash(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.44;
    const cy = height * 0.48;
    let colour = sky(palette, y, height);

    colour = add(colour, palette.glow, halo(x, y, cx, cy, min * 0.85) * 0.35);

    const dx = x - cx;
    const dy = y - cy;
    const bladeLen = min * 0.34;
    const bladeHalf = min * 0.028;

    // Crossed cyber blades forming an X at the arena centre.
    const d1 = Math.abs(dx - dy) / Math.SQRT2;
    const a1 = Math.abs(dx + dy) / Math.SQRT2;
    if (d1 < bladeHalf && a1 < bladeLen) {
        colour = palette.rim;
    }

    const d2 = Math.abs(dx + dy) / Math.SQRT2;
    const a2 = Math.abs(dx - dy) / Math.SQRT2;
    if (d2 < bladeHalf && a2 < bladeLen) {
        colour = palette.accent;
    }

    const spark = sphere({ orb: palette.core, core: [255, 255, 255] }, x, y, cx, cy, min * 0.09);
    if (spark) {
        colour = spark;
    } else {
        colour = add(colour, palette.core, halo(x, y, cx, cy, min * 0.25) * 0.65);
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.86);
    if (land) {
        colour = land;
    }
    return colour;
}

function paintCyberDefense(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.45;
    const cy = height * 0.5;
    let colour = sky(palette, y, height);

    colour = add(colour, palette.glow, halo(x, y, cx, cy, min * 0.95) * 0.35);

    // Neon lane path and three defense turret nodes.
    if (Math.abs(y - cy) < min * 0.035) {
        colour = palette.accent;
    }
    const turrets = [
        { tx: cx - min * 0.24, ty: cy - min * 0.16, r: min * 0.09 },
        { tx: cx, ty: cy + min * 0.17, r: min * 0.11 },
        { tx: cx + min * 0.24, ty: cy - min * 0.16, r: min * 0.09 },
    ];
    for (const t of turrets) {
        const node = sphere(palette, x, y, t.tx, t.ty, t.r);
        if (node) {
            colour = node;
        }
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.87);
    if (land) {
        colour = land;
    }
    return colour;
}

function paintNightfallSurvival(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.45;
    const cy = height * 0.42;
    let colour = sky(palette, y, height);

    // Moonlit lantern glow in a dark dungeon corridor.
    colour = add(colour, palette.glow, halo(x, y, cx, cy, min * 0.9) * 0.45);
    const moon = sphere(palette, x, y, cx, cy, min * 0.19);
    if (moon) {
        colour = moon;
    }

    // Twin danger eyes in the lower shadow.
    for (const ex of [cx - min * 0.1, cx + min * 0.1]) {
        const ey = height * 0.68;
        if (Math.hypot(x - ex, y - ey) < min * 0.032) {
            colour = palette.accent;
        }
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.85);
    if (land) {
        colour = land;
    }
    return colour;
}

function paintPartyRoyale(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.44;
    const cy = height * 0.48;
    let colour = sky(palette, y, height);

    colour = add(colour, palette.glow, halo(x, y, cx, cy, min * 0.9) * 0.35);

    // Three colourful party crown/balloons floating above a candy track.
    const nodes = [
        { nx: cx - min * 0.22, ny: cy - min * 0.04, r: min * 0.12, p: { orb: palette.accent, core: palette.core } },
        { nx: cx + min * 0.22, ny: cy - min * 0.04, r: min * 0.12, p: { orb: palette.rim, core: palette.core } },
        { nx: cx, ny: cy - min * 0.14, r: min * 0.18, p: palette },
    ];
    for (const n of nodes) {
        const s = sphere(n.p, x, y, n.nx, n.ny, n.r);
        if (s) {
            colour = s;
        }
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.86);
    if (land) {
        colour = land;
    }
    return colour;
}

function paintSunsetHaven(palette, x, y, width, height) {
    const square = width === height;
    const min = Math.min(width, height);
    const cx = square ? width * 0.5 : width * 0.44;
    const cy = height * 0.46;
    let colour = sky(palette, y, height);

    // Warm sunset sun above a cozy house silhouette.
    colour = add(colour, palette.glow, halo(x, y, cx, cy, min * 1.1) * 0.4);
    const sun = sphere(palette, x, y, cx, cy - min * 0.08, min * 0.22);
    if (sun) {
        colour = sun;
    }

    // Cozy cabin body + roof on the right/center.
    const hx = cx + min * 0.06;
    const hy = height * 0.68;
    if (Math.abs(x - hx) < min * 0.16 && Math.abs(y - hy) < min * 0.1) {
        colour = palette.rim;
    }

    const land = square ? null : ground(palette, x, y, width, height, height * 0.84);
    if (land) {
        colour = land;
    }
    return colour;
}

const PAINTERS = {
    "orb-rush": paintOrbRush,
    "coin-rush": paintCoinRush,
    "collect-an-orb": paintCollectAnOrb,
    "archer-arena": paintArcherArena,
    "sky-tycoon": paintSkyTycoon,
    "neon-obby": paintNeonObby,
    "blade-clash": paintBladeClash,
    "cyber-defense": paintCyberDefense,
    "nightfall-survival": paintNightfallSurvival,
    "party-royale": paintPartyRoyale,
    "sunset-haven": paintSunsetHaven,
};

// The frame: a vignette so the eye lands on the subject, and a fine grain so the background is
// never a flat gradient (which is what makes generated art look generated).
function finish(colour, x, y, width, height) {
    const nx = (x - width / 2) / (width / 2);
    const ny = (y - height / 2) / (height / 2);
    const edge = clamp01((Math.hypot(nx, ny) - 0.55) / 0.8);
    const vignette = 1 - 0.42 * edge * edge;
    const grain = (noise(x * 0.5, y * 0.5) - 0.5) * 8;
    return [byte(colour[0] * vignette + grain), byte(colour[1] * vignette + grain), byte(colour[2] * vignette + grain)];
}

function draw(slug, width, height) {
    const palette = paletteOf(slug);
    const painter = PAINTERS[slug];
    const rgba = new Uint8Array(width * height * 4);

    for (let y = 0; y < height; y += 1) {
        for (let x = 0; x < width; x += 1) {
            const [red, green, blue] = finish(painter(palette, x + 0.5, y + 0.5, width, height), x, y, width, height);
            const index = (y * width + x) * 4;
            rgba[index] = red;
            rgba[index + 1] = green;
            rgba[index + 2] = blue;
            rgba[index + 3] = 255;
        }
    }
    return { width, height, rgba };
}

function positive(value, label) {
    if (!Number.isInteger(value) || value <= 0) {
        throw new Error(`${label} must be a positive whole number, got ${value}`);
    }
    return value;
}

export function icon(slug, size = ICON_SIZE) {
    positive(size, "the icon size");
    if (size !== ICON_SIZE) {
        throw new Error(`the game icon must be a ${ICON_SIZE}x${ICON_SIZE} square`);
    }
    const pixels = draw(slug, size, size);
    return { ...pixels, png: encodePng(pixels.width, pixels.height, pixels.rgba) };
}

export function thumbnail(slug, width, height) {
    positive(width, "the thumbnail width");
    positive(height, "the thumbnail height");
    const pixels = draw(slug, width, height);
    return { ...pixels, png: encodePng(pixels.width, pixels.height, pixels.rgba) };
}
