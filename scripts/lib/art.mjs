// The storefront art, drawn in code: a lit orb over a night sky. No text, so no font
// is needed, and the same size always draws the same pixels.

import { encodePng } from "./png.mjs";

const ICON_SIZE = 512;

function positive(value, label) {
    if (!Number.isInteger(value) || value <= 0) {
        throw new Error(`${label} must be a positive whole number, got ${value}`);
    }
    return value;
}

function mix(from, to, alpha) {
    const clamped = Math.min(1, Math.max(0, alpha));
    return Math.round(from + (to - from) * clamped);
}

function draw(width, height) {
    const rgba = new Uint8Array(width * height * 4);
    const centreX = width / 2;
    const centreY = height / 2;
    const orbRadius = Math.min(width, height) * 0.22;

    for (let y = 0; y < height; y += 1) {
        for (let x = 0; x < width; x += 1) {
            const dx = x - centreX;
            const dy = y - centreY;
            const distance = Math.sqrt(dx * dx + dy * dy);

            // Sky: darker up high, warmer towards the horizon.
            const sky = Math.min(1, Math.max(0, y / (height * 0.55)));
            let red = mix(12, 48, sky);
            let green = mix(16, 44, sky);
            let blue = mix(52, 92, sky);

            // Glow around the orb, then the orb itself with a light from the top left.
            const glow = Math.max(0, 1 - Math.abs(distance - orbRadius * 1.6) / (orbRadius * 3));
            red = mix(red, 120, glow * 0.35);
            green = mix(green, 200, glow * 0.35);
            blue = mix(blue, 255, glow * 0.35);

            if (distance <= orbRadius) {
                const light = Math.min(1, Math.max(0, 1 - (distance / orbRadius) * 0.9));
                red = mix(40, 190, light);
                green = mix(90, 240, light);
                blue = mix(160, 255, light);
            }

            const index = (y * width + x) * 4;
            rgba[index] = red;
            rgba[index + 1] = green;
            rgba[index + 2] = blue;
            rgba[index + 3] = 255;
        }
    }

    return { width, height, rgba };
}

export function icon(size = ICON_SIZE) {
    positive(size, "the icon size");
    if (size !== ICON_SIZE) {
        throw new Error(`the game icon must be a ${ICON_SIZE}x${ICON_SIZE} square`);
    }
    const pixels = draw(size, size);
    return { ...pixels, png: encodePng(pixels.width, pixels.height, pixels.rgba) };
}

export function thumbnail(width, height) {
    positive(width, "the thumbnail width");
    positive(height, "the thumbnail height");
    const pixels = draw(width, height);
    return { ...pixels, png: encodePng(pixels.width, pixels.height, pixels.rgba) };
}
