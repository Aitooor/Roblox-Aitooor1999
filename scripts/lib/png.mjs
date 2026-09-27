// A minimal PNG encoder: RGBA pixels in, a real PNG file out. Node's zlib does the
// compression, so this needs no dependency and costs nothing.

import { deflateSync } from "node:zlib";

const SIGNATURE = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);

const CRC_TABLE = (() => {
    const table = new Uint32Array(256);
    for (let index = 0; index < 256; index += 1) {
        let value = index;
        for (let bit = 0; bit < 8; bit += 1) {
            value = value & 1 ? 0xedb88320 ^ (value >>> 1) : value >>> 1;
        }
        table[index] = value >>> 0;
    }
    return table;
})();

export function crc32(buffer) {
    let crc = 0xffffffff;
    for (const byte of buffer) {
        crc = CRC_TABLE[(crc ^ byte) & 0xff] ^ (crc >>> 8);
    }
    return (crc ^ 0xffffffff) >>> 0;
}

function chunk(type, body) {
    const length = Buffer.alloc(4);
    length.writeUInt32BE(body.length, 0);
    const typeBytes = Buffer.from(type, "ascii");
    const crc = Buffer.alloc(4);
    crc.writeUInt32BE(crc32(Buffer.concat([typeBytes, body])), 0);
    return Buffer.concat([length, typeBytes, body, crc]);
}

function positiveInteger(value, label) {
    if (!Number.isInteger(value) || value <= 0) {
        throw new Error(`${label} must be a positive whole number, got ${value}`);
    }
    return value;
}

export function encodePng(width, height, rgba) {
    positiveInteger(width, "width");
    positiveInteger(height, "height");
    const expected = width * height * 4;
    if (!(rgba instanceof Uint8Array) || rgba.length !== expected) {
        throw new Error(`the pixel buffer must be ${width} * ${height} * 4 bytes`);
    }

    // Each scanline is prefixed with a filter byte; filter 0 means "no filtering".
    const stride = width * 4;
    const raw = Buffer.alloc((stride + 1) * height);
    for (let row = 0; row < height; row += 1) {
        raw[row * (stride + 1)] = 0;
        Buffer.from(rgba.buffer, rgba.byteOffset + row * stride, stride).copy(raw, row * (stride + 1) + 1);
    }

    const header = Buffer.alloc(13);
    header.writeUInt32BE(width, 0);
    header.writeUInt32BE(height, 4);
    header[8] = 8; // bit depth
    header[9] = 6; // colour type: RGBA
    header[10] = 0; // compression method: deflate
    header[11] = 0; // filter method: 0, the only one defined (filters are per scanline)
    header[12] = 0; // no interlace

    return Buffer.concat([
        SIGNATURE,
        chunk("IHDR", header),
        chunk("IDAT", deflateSync(raw, { level: 9 })),
        chunk("IEND", Buffer.alloc(0)),
    ]);
}
