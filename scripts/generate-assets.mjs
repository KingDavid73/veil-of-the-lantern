import fs from "node:fs";
import path from "node:path";
import zlib from "node:zlib";

const root = path.resolve(import.meta.dirname, "..");
const src = path.join(root, "src");

function ensureDir(dir) {
  fs.mkdirSync(dir, { recursive: true });
}

function crc32(buf) {
  let crc = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    crc ^= buf[i];
    for (let bit = 0; bit < 8; bit++) {
      crc = (crc >>> 1) ^ (0xedb88320 & -(crc & 1));
    }
  }
  return (crc ^ 0xffffffff) >>> 0;
}

function chunk(type, data) {
  const typeBuf = Buffer.from(type, "ascii");
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length, 0);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(Buffer.concat([typeBuf, data])), 0);
  return Buffer.concat([len, typeBuf, data, crc]);
}

function writePng(file, width, height, pixelAt, options = {}) {
  const rows = [];
  for (let y = 0; y < height; y++) {
    const row = Buffer.alloc(1 + width * 4);
    row[0] = 0;
    for (let x = 0; x < width; x++) {
      const [r, g, b, a = 255] = pixelAt(x, y);
      const i = 1 + x * 4;
      row[i] = r;
      row[i + 1] = g;
      row[i + 2] = b;
      row[i + 3] = a;
    }
    rows.push(row);
  }

  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8;
  ihdr[9] = 6;
  ihdr[10] = 0;
  ihdr[11] = 0;
  ihdr[12] = 0;

  const chunks = [
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk("IHDR", ihdr),
  ];

  if (options.grab) {
    const grab = Buffer.alloc(8);
    grab.writeInt32BE(options.grab.x, 0);
    grab.writeInt32BE(options.grab.y, 4);
    chunks.push(chunk("grAb", grab));
  }

  chunks.push(
    chunk("IDAT", zlib.deflateSync(Buffer.concat(rows))),
    chunk("IEND", Buffer.alloc(0)),
  );

  const png = Buffer.concat(chunks);

  ensureDir(path.dirname(file));
  fs.writeFileSync(file, png);
}

function writeWad(file, lumps) {
  let offset = 12;
  const dataParts = [];
  const directory = [];

  for (const lump of lumps) {
    const data = Buffer.isBuffer(lump.data)
      ? lump.data
      : Buffer.from(lump.data ?? "", "utf8");
    dataParts.push(data);
    directory.push({ name: lump.name, offset, size: data.length });
    offset += data.length;
  }

  const dirOffset = offset;
  const dir = Buffer.alloc(directory.length * 16);
  directory.forEach((entry, index) => {
    const base = index * 16;
    dir.writeInt32LE(entry.offset, base);
    dir.writeInt32LE(entry.size, base + 4);
    Buffer.from(entry.name.slice(0, 8).padEnd(8, "\0"), "ascii").copy(dir, base + 8);
  });

  const header = Buffer.alloc(12);
  header.write("PWAD", 0, "ascii");
  header.writeInt32LE(directory.length, 4);
  header.writeInt32LE(dirOffset, 8);

  ensureDir(path.dirname(file));
  fs.writeFileSync(file, Buffer.concat([header, ...dataParts, dir]));
}

function writeWav(file, durationSeconds, sampleAt, sampleRate = 22050) {
  const sampleCount = Math.floor(durationSeconds * sampleRate);
  const data = Buffer.alloc(sampleCount * 2);
  for (let i = 0; i < sampleCount; i++) {
    const t = i / sampleRate;
    const value = Math.max(-1, Math.min(1, sampleAt(t, i, sampleRate)));
    data.writeInt16LE(Math.round(value * 32767), i * 2);
  }

  const header = Buffer.alloc(44);
  header.write("RIFF", 0, "ascii");
  header.writeUInt32LE(36 + data.length, 4);
  header.write("WAVE", 8, "ascii");
  header.write("fmt ", 12, "ascii");
  header.writeUInt32LE(16, 16);
  header.writeUInt16LE(1, 20);
  header.writeUInt16LE(1, 22);
  header.writeUInt32LE(sampleRate, 24);
  header.writeUInt32LE(sampleRate * 2, 28);
  header.writeUInt16LE(2, 32);
  header.writeUInt16LE(16, 34);
  header.write("data", 36, "ascii");
  header.writeUInt32LE(data.length, 40);

  ensureDir(path.dirname(file));
  fs.writeFileSync(file, Buffer.concat([header, data]));
}

function midiVar(value) {
  const bytes = [value & 0x7f];
  value >>= 7;
  while (value > 0) {
    bytes.unshift((value & 0x7f) | 0x80);
    value >>= 7;
  }
  return Buffer.from(bytes);
}

function writeMidi(file) {
  const events = [];
  const push = (...bytes) => events.push(Buffer.from(bytes));
  const delta = value => events.push(midiVar(value));

  delta(0); push(0xff, 0x51, 0x03, 0x09, 0x27, 0xc0); // 100 BPM
  delta(0); push(0xc0, 48); // string ensemble
  const notes = [
    [45, 240], [48, 240], [52, 480], [50, 240], [47, 240], [43, 480],
    [45, 240], [48, 240], [53, 480], [52, 240], [48, 240], [45, 480],
  ];
  for (const [note, length] of notes) {
    delta(0); push(0x90, note, 58);
    delta(length); push(0x80, note, 0);
  }
  delta(0); push(0xff, 0x2f, 0x00);

  const trackData = Buffer.concat(events);
  const header = Buffer.from([
    0x4d, 0x54, 0x68, 0x64,
    0x00, 0x00, 0x00, 0x06,
    0x00, 0x00,
    0x00, 0x01,
    0x01, 0xe0,
  ]);
  const trackHeader = Buffer.alloc(8);
  trackHeader.write("MTrk", 0, "ascii");
  trackHeader.writeUInt32BE(trackData.length, 4);

  ensureDir(path.dirname(file));
  fs.writeFileSync(file, Buffer.concat([header, trackHeader, trackData]));
}

function writePlaypal(file) {
  const palette = Buffer.alloc(14 * 256 * 3);
  for (let paletteIndex = 0; paletteIndex < 14; paletteIndex++) {
    for (let colorIndex = 0; colorIndex < 256; colorIndex++) {
      const r = ((colorIndex >> 5) & 0x07) * 36;
      const g = ((colorIndex >> 2) & 0x07) * 36;
      const b = (colorIndex & 0x03) * 85;
      const base = paletteIndex * 256 * 3 + colorIndex * 3;
      palette[base] = Math.min(r, 255);
      palette[base + 1] = Math.min(g, 255);
      palette[base + 2] = Math.min(b, 255);
    }
  }

  fs.writeFileSync(file, palette);
}

function writeColormap(file) {
  const tableCount = 34;
  const colormap = Buffer.alloc(tableCount * 256);
  for (let table = 0; table < tableCount; table++) {
    const factor = Math.max(0, 1 - table / (tableCount - 1));
    for (let colorIndex = 0; colorIndex < 256; colorIndex++) {
      const r = Math.round(((colorIndex >> 5) & 0x07) * factor);
      const g = Math.round(((colorIndex >> 2) & 0x07) * factor);
      const b = Math.round((colorIndex & 0x03) * factor);
      colormap[table * 256 + colorIndex] = (r << 5) | (g << 2) | b;
    }
  }

  fs.writeFileSync(file, colormap);
}

writePlaypal(path.join(src, "PLAYPAL"));
writeColormap(path.join(src, "COLORMAP"));
writeWav(path.join(src, "sounds", "pickup.wav"), 0.18, t => Math.sin(2 * Math.PI * (620 + 1800 * t) * t) * (1 - t / 0.18) * 0.35);
writeWav(path.join(src, "sounds", "button.wav"), 0.18, t => (Math.sin(2 * Math.PI * 120 * t) + Math.sin(2 * Math.PI * 240 * t) * 0.5) * (1 - t / 0.18) * 0.35);
writeWav(path.join(src, "sounds", "punch.wav"), 0.14, (t, i) => ((i * 1103515245 & 0xffff) / 32768 - 1) * (1 - t / 0.14) * 0.28 + Math.sin(2 * Math.PI * 95 * t) * (1 - t / 0.14) * 0.3);
writeWav(path.join(src, "sounds", "pistol.wav"), 0.16, (t, i) => ((i * 1664525 & 0xffff) / 32768 - 1) * Math.exp(-28 * t) * 0.85 + Math.sin(2 * Math.PI * 180 * t) * Math.exp(-18 * t) * 0.45);
writeWav(path.join(src, "sounds", "hurt.wav"), 0.28, t => Math.sin(2 * Math.PI * (260 - 400 * t) * t) * (1 - t / 0.28) * 0.4);
writeWav(path.join(src, "sounds", "hit.wav"), 0.12, (t, i) => ((i * 22695477 & 0xffff) / 32768 - 1) * (1 - t / 0.12) * 0.35);
writeWav(path.join(src, "sounds", "death.wav"), 0.5, t => Math.sin(2 * Math.PI * (180 - 130 * t) * t) * (1 - t / 0.5) * 0.45);
writeWav(path.join(src, "sounds", "door.wav"), 0.75, (t, i) => (Math.sin(2 * Math.PI * 62 * t) * 0.45 + ((i * 134775813 & 0xffff) / 32768 - 1) * 0.12) * (1 - t / 0.75) * 0.45);
writeMidi(path.join(src, "music", "VOTLTEST.mid"));
writePng(path.join(src, "graphics", "TITLEPIC.png"), 320, 200, () => [0, 0, 0, 255]);
writePng(path.join(src, "graphics", "CREDIT.png"), 320, 200, () => [0, 0, 0, 255]);
writePng(path.join(src, "graphics", "CURSOR.png"), 16, 16, (x, y) => {
  const edge = x === y || x === 0 || y === 15;
  return edge ? [216, 182, 111, 255] : [0, 0, 0, 0];
});
writePng(path.join(src, "flats", "F_SKY1.png"), 64, 64, () => [0, 0, 0, 255]);

for (const name of [
  "M_DOOM",
  "M_NGAME",
  "M_OPTION",
  "M_LOADG",
  "M_SAVEG",
  "M_QUITG",
  "M_EPISOD",
  "M_NEWG",
  "M_SKILL",
]) {
  writePng(path.join(src, "graphics", `${name}.png`), 96, 16, (x, y) => {
    const border = x === 0 || y === 0 || x === 95 || y === 15;
    return border ? [216, 182, 111, 255] : [0, 0, 0, 0];
  });
}

for (const name of ["M_SKULL1", "M_SKULL2"]) {
  writePng(path.join(src, "graphics", `${name}.png`), 16, 16, (x, y) => {
    const mark = Math.abs(x - 7) + Math.abs(y - 7) < 7;
    return mark ? [216, 182, 111, 255] : [0, 0, 0, 0];
  });
}

for (const name of ["brdr_t", "brdr_b", "brdr_l", "brdr_r", "brdr_tl", "brdr_tr", "brdr_bl", "brdr_br"]) {
  writePng(path.join(src, "graphics", `${name}.png`), 8, 8, () => [18, 16, 22, 255]);
}

writePng(path.join(src, "textures", "PORTAL_A.png"), 128, 128, (x, y) => {
  const border = x < 5 || y < 5 || x > 122 || y > 122;
  const rune = Math.abs(x - 64) < 4 || Math.abs(y - 64) < 4;
  return border || rune ? [226, 190, 104, 255] : [34, 46, 86, 255];
});

writePng(path.join(src, "textures", "PORTAL_B.png"), 128, 128, (x, y) => {
  const border = x < 5 || y < 5 || x > 122 || y > 122;
  const rune = Math.abs(x - y) < 4 || Math.abs(x + y - 127) < 4;
  return border || rune ? [226, 190, 104, 255] : [61, 35, 74, 255];
});

writePng(path.join(src, "textures", "PORTAL_C.png"), 128, 128, (x, y) => {
  const border = x < 5 || y < 5 || x > 122 || y > 122;
  const dx = x - 64;
  const dy = y - 64;
  const ring = Math.abs(Math.hypot(dx, dy) - 34) < 3;
  return border || ring ? [226, 190, 104, 255] : [32, 75, 58, 255];
});

writePng(path.join(src, "textures", "SWITCH_GATE.png"), 64, 64, (x, y) => {
  const border = x < 4 || y < 4 || x > 59 || y > 59;
  const plate = x >= 8 && x <= 55 && y >= 8 && y <= 55;
  const cross = plate && (Math.abs(x - 32) < 4 || Math.abs(y - 32) < 4);
  if (border || cross) return [226, 190, 104, 255];
  if (plate) return [60, 38, 72, 255];
  return [0, 0, 0, 0];
});

writePng(path.join(src, "textures", "SWITCH_DOOR.png"), 64, 64, (x, y) => {
  const border = x < 4 || y < 4 || x > 59 || y > 59;
  const plate = x >= 8 && x <= 55 && y >= 8 && y <= 55;
  const glyph = plate && (Math.abs(x - y) < 4 || Math.abs(x + y - 63) < 4);
  if (border || glyph) return [226, 190, 104, 255];
  if (plate) return [35, 72, 50, 255];
  return [0, 0, 0, 0];
});

writePng(path.join(src, "textures", "SWITCH_END.png"), 64, 64, (x, y) => {
  const border = x < 4 || y < 4 || x > 59 || y > 59;
  const plate = x >= 8 && x <= 55 && y >= 8 && y <= 55;
  const rune = plate && Math.abs(Math.hypot(x - 32, y - 32) - 16) < 3;
  if (border || rune) return [226, 190, 104, 255];
  if (plate) return [70, 44, 44, 255];
  return [0, 0, 0, 0];
});

writePng(path.join(src, "textures", "SWITCH_SECRET.png"), 64, 64, (x, y) => {
  const border = x < 4 || y < 4 || x > 59 || y > 59;
  const plate = x >= 8 && x <= 55 && y >= 8 && y <= 55;
  const keyhole = plate && x >= 28 && x <= 36 && y >= 26 && y <= 50;
  const head = Math.hypot(x - 32, y - 24) < 11;
  if (keyhole || head) return [226, 190, 104, 255];
  if (plate) return [38, 54, 78, 255];
  return [0, 0, 0, 0];
});

writePng(path.join(src, "textures", "HUBDOOR.png"), 128, 128, (x, y) => {
  const border = x < 7 || y < 7 || x > 120 || y > 120;
  const brace = Math.abs(x - y) < 5 || Math.abs(x + y - 127) < 5 || Math.abs(x - 64) < 4;
  if (border || brace) return [226, 190, 104, 255];
  return [42, 31, 47, 255];
});

writePng(path.join(src, "sprites", "VKEYA0.png"), 64, 64, (x, y) => {
  const headOuter = Math.hypot(x - 24, y - 22) <= 15;
  const headInner = Math.hypot(x - 24, y - 22) <= 8;
  const shaft = y >= 28 && y <= 37 && x >= 24 && x <= 52;
  const tooth = x >= 46 && x <= 54 && y >= 37 && y <= 51;
  const tooth2 = x >= 36 && x <= 43 && y >= 37 && y <= 46;
  const shine = y >= 18 && y <= 21 && x >= 21 && x <= 32;
  if ((headOuter && !headInner) || shaft || tooth || tooth2) return [226, 190, 104, 255];
  if (shine) return [255, 236, 158, 255];
  return [0, 0, 0, 0];
}, { grab: { x: 32, y: 64 } });

function buttonPixel(x, y, active) {
  const base = x >= 7 && x <= 56 && y >= 7 && y <= 56;
  const bevel = x >= 11 && x <= 52 && y >= 11 && y <= 52;
  const plate = x >= 16 && x <= 47 && y >= 16 && y <= 47;
  const glyph = Math.abs(x - 32) <= 3 || Math.abs(y - 32) <= 3;
  const lamp = Math.hypot(x - 32, y - 32) <= 10;
  if (active && lamp) return [86, 225, 137, 255];
  if (!active && glyph && plate) return [226, 190, 104, 255];
  if (plate) return active ? [28, 75, 48, 255] : [60, 38, 72, 255];
  if (bevel) return [112, 97, 82, 255];
  if (base) return [32, 28, 34, 255];
  return [0, 0, 0, 0];
}

writePng(path.join(src, "sprites", "VBTNA0.png"), 64, 64, (x, y) => buttonPixel(x, y, false), { grab: { x: 32, y: 62 } });
writePng(path.join(src, "sprites", "VBTNB0.png"), 64, 64, (x, y) => buttonPixel(x, y, true), { grab: { x: 32, y: 62 } });

const oldPortalSprite = path.join(src, "sprites", "VPORA0.png");
if (fs.existsSync(oldPortalSprite)) {
  fs.unlinkSync(oldPortalSprite);
}

const oldDoorSprite = path.join(src, "sprites", "VDRRA0.png");
if (fs.existsSync(oldDoorSprite)) {
  fs.unlinkSync(oldDoorSprite);
}

writePng(path.join(src, "sprites", "VAMOA0.png"), 24, 24, (x, y) => {
  const shell = Math.hypot(x - 12, y - 12) <= 9;
  const core = Math.hypot(x - 12, y - 12) <= 5;
  if (core) return [255, 236, 158, 255];
  if (shell) return [226, 190, 104, 255];
  return [0, 0, 0, 0];
}, { grab: { x: 12, y: 24 } });

writePng(path.join(src, "sprites", "VFSTA0.png"), 96, 96, (x, y) => {
  const wrist = x >= 35 && x <= 60 && y >= 58 && y <= 95;
  const fist = Math.hypot(x - 48, y - 50) <= 24;
  const knuckle = y >= 30 && y <= 45 && x >= 24 && x <= 72 && ((x - 24) % 13 < 8);
  if (knuckle) return [238, 210, 162, 255];
  if (fist || wrist) return [190, 145, 104, 255];
  return [0, 0, 0, 0];
}, { grab: { x: -112, y: -72 } });

writePng(path.join(src, "sprites", "VFSTB0.png"), 96, 96, (x, y) => {
  const wrist = x >= 36 && x <= 62 && y >= 60 && y <= 95;
  const fist = Math.hypot(x - 48, y - 43) <= 26;
  const knuckle = y >= 20 && y <= 37 && x >= 22 && x <= 74 && ((x - 22) % 13 < 8);
  if (knuckle) return [238, 210, 162, 255];
  if (fist || wrist) return [190, 145, 104, 255];
  return [0, 0, 0, 0];
}, { grab: { x: -112, y: -72 } });

writePng(path.join(src, "sprites", "VFSTC0.png"), 96, 96, (x, y) => {
  const arm = x >= 40 && x <= 66 && y >= 22 && y <= 95;
  const fist = Math.hypot(x - 52, y - 22) <= 24;
  if (fist) return [238, 210, 162, 255];
  if (arm) return [190, 145, 104, 255];
  return [0, 0, 0, 0];
}, { grab: { x: -112, y: -72 } });

writePng(path.join(src, "sprites", "VPISA0.png"), 128, 96, (x, y) => {
  const grip = x >= 70 && x <= 92 && y >= 52 && y <= 90;
  const slide = x >= 36 && x <= 96 && y >= 34 && y <= 52;
  const barrel = x >= 24 && x <= 38 && y >= 38 && y <= 47;
  const trigger = Math.hypot(x - 68, y - 60) < 9 && x < 70;
  if (trigger) return [20, 18, 24, 255];
  if (grip || slide || barrel) return [92, 88, 96, 255];
  return [0, 0, 0, 0];
}, { grab: { x: -96, y: -72 } });

writePng(path.join(src, "sprites", "VPISB0.png"), 128, 96, (x, y) => {
  const flash = Math.abs(x - 20) + Math.abs(y - 42) < 20;
  if (flash) return [255, 236, 158, 255];
  const grip = x >= 72 && x <= 94 && y >= 52 && y <= 90;
  const slide = x >= 38 && x <= 98 && y >= 34 && y <= 52;
  const barrel = x >= 22 && x <= 40 && y >= 38 && y <= 47;
  if (grip || slide || barrel) return [112, 108, 116, 255];
  return [0, 0, 0, 0];
}, { grab: { x: -96, y: -72 } });

writePng(path.join(src, "sprites", "VPGNA0.png"), 64, 40, (x, y) => {
  const grip = x >= 38 && x <= 49 && y >= 19 && y <= 36;
  const slide = x >= 14 && x <= 52 && y >= 10 && y <= 20;
  const barrel = x >= 7 && x <= 15 && y >= 13 && y <= 18;
  const trigger = Math.hypot(x - 36, y - 24) < 5 && x < 38;
  if (trigger) return [20, 18, 24, 255];
  if (grip || slide || barrel) return [118, 112, 122, 255];
  return [0, 0, 0, 0];
}, { grab: { x: 32, y: 38 } });

writePng(path.join(src, "sprites", "VNPCA0.png"), 64, 96, (x, y) => {
  const hood = Math.hypot((x - 32) / 18, (y - 24) / 20) <= 1;
  const body = ((x - 32) ** 2) / (18 ** 2) + ((y - 55) ** 2) / (32 ** 2) <= 1;
  const robe = y >= 48 && y <= 90 && x >= 18 - Math.floor((y - 48) / 5) && x <= 46 + Math.floor((y - 48) / 5);
  const face = x >= 25 && x <= 39 && y >= 24 && y <= 37;
  const eye = (y >= 29 && y <= 31) && (x >= 27 && x <= 29 || x >= 35 && x <= 37);
  const staff = x >= 51 && x <= 54 && y >= 18 && y <= 91;
  const staffTop = Math.hypot(x - 52, y - 16) <= 5;
  if (eye || staffTop) return [232, 202, 108, 255];
  if (face) return [102, 82, 70, 255];
  if (staff) return [126, 96, 58, 255];
  if (hood || body || robe) return [58, 74, 86, 255];
  return [0, 0, 0, 0];
}, { grab: { x: 32, y: 92 } });

function monsterPixel(x, y, color, frame) {
  if (frame >= 7) {
    const fade = 1 - Math.min(frame - 7, 3) * 0.18;
    const corpse = ((x - 32) ** 2) / (26 ** 2) + ((y - 56) ** 2) / (8 ** 2) <= 1;
    const shadow = y >= 58 && y <= 63 && x >= 14 && x <= 50;
    if (corpse || shadow) return color.map((channel, index) => index < 3 ? Math.floor(channel * fade) : channel);
    return [0, 0, 0, 0];
  }

  const bob = frame % 2 === 0 ? 0 : 3;
  const body = Math.hypot(x - 32, y - 34 + bob) <= 19;
  const head = Math.hypot(x - 32, y - 16 + bob) <= 13;
  const leftLeg = x >= 20 && x <= 29 && y >= 48 && y <= 63;
  const rightLeg = x >= 35 && x <= 44 && y >= 48 && y <= 63;
  const eye = y >= 13 + bob && y <= 17 + bob && (x >= 25 && x <= 29 || x >= 35 && x <= 39);
  if (eye) return [255, 236, 158, 255];
  if (frame === 6 && (head || body || leftLeg || rightLeg)) return [210, 96, 80, 255];
  if (head || body || leftLeg || rightLeg) return color;
  return [0, 0, 0, 0];
}

for (const [index, frame] of "ABCDEFGHIJK".split("").entries()) {
  writePng(path.join(src, "sprites", `VMLY${frame}0.png`), 64, 64,
    (x, y) => monsterPixel(x, y, [142, 64, 58, 255], index), { grab: { x: 32, y: 64 } });
  writePng(path.join(src, "sprites", `VRNG${frame}0.png`), 64, 64,
    (x, y) => monsterPixel(x, y, [58, 104, 146, 255], index), { grab: { x: 32, y: 64 } });
}

for (const [index, frame] of "ABCDE".split("").entries()) {
  writePng(path.join(src, "sprites", `VORB${frame}0.png`), 32, 32, (x, y) => {
    const r = 10 + index;
    const orb = Math.hypot(x - 16, y - 16) <= r;
    const core = Math.hypot(x - 16, y - 16) <= 5;
    if (core) return [255, 236, 158, 255];
    if (orb) return [86, 160, 225, 220];
    return [0, 0, 0, 0];
  }, { grab: { x: 16, y: 16 } });
}

function playerStart(x, y, angle, pos = 0) {
  return `thing
{
	x = ${x}.0;
	y = ${y}.0;
	angle = ${angle};
	type = 1;
	arg0 = ${pos};
	skill1 = true;
	skill2 = true;
	skill3 = true;
	skill4 = true;
	skill5 = true;
	single = true;
	coop = true;
}
`;
}

function mapWad(mapName, mapText) {
  writeWad(path.join(src, "maps", `${mapName}.wad`), [
    { name: mapName, data: "" },
    { name: "TEXTMAP", data: mapText },
    { name: "ENDMAP", data: "" },
  ]);
}

function sideFields(fields) {
  return Object.entries(fields)
    .map(([key, value]) => `\t${key} = ${typeof value === "number" ? value : `"${value}"`};`)
    .join("\n");
}

function sectorFields(fields = {}) {
  const defaults = {
    heightfloor: 0,
    heightceiling: 128,
    texturefloor: "STNFLOOR",
    textureceiling: "STNFLOOR",
    lightlevel: 192,
  };
  return sideFields({ ...defaults, ...fields });
}

function hubMapText() {
  const vertices = [];
  const sidedefs = [];
  const linedefs = [];

  const v = (x, y) => {
    vertices.push(`vertex { x = ${x}.0; y = ${y}.0; }`);
    return vertices.length - 1;
  };

  const side = (sector, fields) => {
    sidedefs.push(`sidedef\n{\n\tsector = ${sector};\n${sideFields(fields)}\n}`);
    return sidedefs.length - 1;
  };

  const lineExtra = (lineFields = {}) => Object.entries(lineFields)
    .map(([key, value]) => ` ${key} = ${typeof value === "number" ? value : value === true ? "true" : `"${value}"`};`)
    .join("");

  const oneSided = (v1, v2, sector, texture = "STNWALL", lineFields = {}) => {
    const sidefront = side(sector, { texturemiddle: texture });
    linedefs.push(`linedef { v1 = ${v1}; v2 = ${v2}; sidefront = ${sidefront}; blocking = true;${lineExtra(lineFields)} }`);
  };

  const twoSided = (v1, v2, frontSector, backSector, frontFields = {}, backFields = {}, lineFields = {}) => {
    const sidefront = side(frontSector, frontFields);
    const sideback = side(backSector, backFields);
    linedefs.push(`linedef { v1 = ${v1}; v2 = ${v2}; sidefront = ${sidefront}; sideback = ${sideback}; twosided = true;${lineExtra(lineFields)} }`);
  };

  const doorFace = { texturetop: "VDOOR", offsety: 0 };
  const doorFaceLine = { special: 11, arg1: 16, arg2: 0, playeruse: true, playeruseback: true, repeatspecial: true };
  const hubDoorLine = { ...doorFaceLine, arg0: 700 };
  const secretDoorLine = { ...doorFaceLine, arg0: 701 };
  const doorTrackLine = { dontpegbottom: true };
  const stone = "STNWALL";

  // Hub
  const h0 = v(-192, -192);
  const h1 = v(-64, -192);
  const h2 = v(64, -192);
  const h3 = v(192, -192);
  const h4 = v(192, -64);
  const h5 = v(192, 64);
  const h6 = v(192, 192);
  const h7 = v(64, 192);
  const h8 = v(-64, 192);
  const h9 = v(-192, 192);
  const h10 = v(-192, 64);
  const h11 = v(-192, -64);

  // Hub final door sector.
  const d0 = v(-64, 224);
  const d1 = v(64, 224);

  // Final enemy room.
  const f0 = v(-160, 224);
  const f1 = v(160, 224);
  const f2 = v(160, 320);
  const f3 = v(160, 384);
  const f4 = v(160, 448);
  const f5 = v(32, 448);
  const f6 = v(-32, 448);
  const f7 = v(-160, 448);
  const f8 = v(-160, 384);
  const f9 = v(-160, 320);

  // Secret door sector and secret room.
  const sd0 = v(-192, 320);
  const sd1 = v(-192, 384);
  const s0 = v(-352, 288);
  const s1 = v(-192, 288);
  const s2 = v(-192, 416);
  const s3 = v(-352, 416);

  // Hub walls and portal wall panels. Door/portal openings are exactly 128 map units wide.
  oneSided(h0, h11, 0, stone);
  oneSided(h11, h10, 0, "PORTAL_A");
  oneSided(h10, h9, 0, stone);
  oneSided(h9, h8, 0, stone);
  twoSided(h7, h8, 1, 0, doorFace, doorFace, hubDoorLine);
  oneSided(h7, h6, 0, stone);
  oneSided(h6, h5, 0, stone);
  oneSided(h5, h4, 0, "PORTAL_B");
  oneSided(h4, h3, 0, stone);
  oneSided(h3, h2, 0, stone);
  oneSided(h2, h1, 0, "PORTAL_C");
  oneSided(h1, h0, 0, stone);

  // Door sector side walls and connection into the final room.
  oneSided(h8, d0, 1, stone, doorTrackLine);
  twoSided(d0, d1, 1, 2, doorFace, doorFace, hubDoorLine);
  oneSided(d1, h7, 1, stone, doorTrackLine);

  // Final room boundary with a real secret door sector on the west wall.
  oneSided(f0, f9, 2, stone);
  twoSided(f8, f9, 3, 2, doorFace, doorFace, secretDoorLine);
  oneSided(f8, f7, 2, stone);
  oneSided(f7, f6, 2, stone);
  oneSided(f6, f5, 2, "VBTNOFF");
  oneSided(f5, f4, 2, stone);
  oneSided(f4, f3, 2, stone);
  oneSided(f3, f2, 2, "VBTNOFF");
  oneSided(f2, f1, 2, stone);
  oneSided(f1, d1, 2, stone);
  oneSided(d0, f0, 2, stone);

  // Secret door sector and room.
  oneSided(f9, sd0, 3, stone, doorTrackLine);
  twoSided(sd0, sd1, 3, 4, doorFace, doorFace, secretDoorLine);
  oneSided(sd1, f8, 3, stone, doorTrackLine);
  oneSided(s1, s0, 4, stone);
  oneSided(s0, s3, 4, stone);
  oneSided(s3, s2, 4, stone);
  oneSided(s2, sd1, 4, stone);
  oneSided(sd0, s1, 4, stone);
  const sectors = [
    `sector\n{\n${sectorFields()}\n}`,
    `sector\n{\n${sectorFields({ id: 700, heightceiling: 0 })}\n}`,
    `sector\n{\n${sectorFields()}\n}`,
    `sector\n{\n${sectorFields({ id: 701, heightceiling: 0 })}\n}`,
    `sector\n{\n${sectorFields()}\n}`,
  ];

  return `namespace = "zdoom";

${playerStart(0, -64, 90, 0)}
${playerStart(-96, 0, 0, 2)}
${playerStart(96, 0, 180, 3)}
${playerStart(0, -96, 90, 4)}
${portalThing(-176, 0, 0, 30020)}
${portalThing(176, 0, 180, 30021)}
${portalThing(0, -176, 90, 30022)}
${controllerThing(92, 92, 30040)}
${controllerThing(0, 0, 30013)}
${buttonThing(0, 444, 270, 30014)}
${buttonThing(156, 352, 180, 30015)}
${controllerThing(-272, 352, 30016)}
${enemyThing(-48, 336, 270, 30100)}
${enemyThing(48, 368, 270, 30101)}

${vertices.join("\n")}

${linedefs.join("\n")}

${sidedefs.join("\n")}

${sectors.join("\n\n")}
`;
}

const hubMap = hubMapText();

function keyThing(x, y) {
  return `thing
{
	x = ${x}.0;
	y = ${y}.0;
	angle = 0;
	type = 30010;
	skill1 = true;
	skill2 = true;
	skill3 = true;
	skill4 = true;
	skill5 = true;
	single = true;
	coop = true;
}
`;
}

function buttonThing(x, y, angle = 270, type = 30011) {
  return `thing
{
	x = ${x}.0;
	y = ${y}.0;
	height = 48.0;
	angle = ${angle};
	type = ${type};
	skill1 = true;
	skill2 = true;
	skill3 = true;
	skill4 = true;
	skill5 = true;
	single = true;
	coop = true;
}
`;
}

function controllerThing(x, y, type) {
  return `thing
{
	x = ${x}.0;
	y = ${y}.0;
	type = ${type};
	skill1 = true;
	skill2 = true;
	skill3 = true;
	skill4 = true;
	skill5 = true;
	single = true;
	coop = true;
}
`;
}

function weaponThing(x, y, angle, type) {
  return `thing
{
	x = ${x}.0;
	y = ${y}.0;
	angle = ${angle};
	type = ${type};
	skill1 = true;
	skill2 = true;
	skill3 = true;
	skill4 = true;
	skill5 = true;
	single = true;
	coop = true;
}
`;
}

function enemyThing(x, y, angle, type) {
  return `thing
{
	x = ${x}.0;
	y = ${y}.0;
	angle = ${angle};
	type = ${type};
	skill1 = true;
	skill2 = true;
	skill3 = true;
	skill4 = true;
	skill5 = true;
	single = true;
	coop = true;
}
`;
}

function portalThing(x, y, angle, type) {
  return `thing
{
	x = ${x}.0;
	y = ${y}.0;
	angle = ${angle};
	type = ${type};
	skill1 = true;
	skill2 = true;
	skill3 = true;
	skill4 = true;
	skill5 = true;
	single = true;
	coop = true;
}
`;
}

function spokeMap(returnPos, portalTexture, extraThings = "", switchTexture = "STNWALL") {
  const hasSwitch = switchTexture !== "STNWALL";
  const switchVertices = hasSwitch ? `
vertex { x = -32.0; y = -192.0; }
vertex { x = 32.0; y = -192.0; }
` : "";
  const bottomLines = hasSwitch ? `
linedef { v1 = 6; v2 = 0; sidefront = 0; blocking = true; }
linedef { v1 = 7; v2 = 6; sidefront = 1; blocking = true; }
linedef { v1 = 1; v2 = 7; sidefront = 2; blocking = true; }
` : `
linedef { v1 = 1; v2 = 0; sidefront = 0; blocking = true; }
`;
  const bottomSides = hasSwitch ? `
sidedef { sector = 0; texturemiddle = "STNWALL"; }
sidedef { sector = 0; texturemiddle = "${switchTexture}"; }
sidedef { sector = 0; texturemiddle = "STNWALL"; }
` : `
sidedef { sector = 0; texturemiddle = "STNWALL"; }
`;

  return `namespace = "zdoom";

${playerStart(0, 96, 270, 0)}
${extraThings}
${portalThing(0, 176, 270, returnPos === 2 ? 30023 : returnPos === 3 ? 30024 : 30025)}

vertex { x = -192.0; y = -192.0; }
vertex { x = 192.0; y = -192.0; }
vertex { x = 192.0; y = 64.0; }
vertex { x = 64.0; y = 192.0; }
vertex { x = -64.0; y = 192.0; }
vertex { x = -192.0; y = 64.0; }
${switchVertices}

${bottomLines}
linedef { v1 = 2; v2 = 1; sidefront = ${hasSwitch ? 3 : 1}; blocking = true; }
linedef { v1 = 3; v2 = 2; sidefront = ${hasSwitch ? 4 : 2}; blocking = true; }
linedef { v1 = 4; v2 = 3; sidefront = ${hasSwitch ? 5 : 3}; blocking = true; }
linedef { v1 = 5; v2 = 4; sidefront = ${hasSwitch ? 6 : 4}; blocking = true; }
linedef { v1 = 0; v2 = 5; sidefront = ${hasSwitch ? 7 : 5}; blocking = true; }

${bottomSides}
sidedef { sector = 0; texturemiddle = "STNWALL"; }
sidedef { sector = 0; texturemiddle = "STNWALL"; }
sidedef { sector = 0; texturemiddle = "${portalTexture}"; }
sidedef { sector = 0; texturemiddle = "STNWALL"; }
sidedef { sector = 0; texturemiddle = "STNWALL"; }

sector
{
	heightfloor = 0;
	heightceiling = 192;
	texturefloor = "STNFLOOR";
	textureceiling = "F_SKY1";
	lightlevel = 224;
}
`;
}

mapWad("MAP01", hubMap);
mapWad("MAP02", spokeMap(2, "PORTAL_A", keyThing(0, 48)));
mapWad("MAP03", spokeMap(3, "PORTAL_B", buttonThing(0, -184, 90), "VBTNOFF"));
mapWad("MAP04", spokeMap(4, "PORTAL_C", `${buttonThing(0, -184, 90, 30012)}
${weaponThing(0, 32, 90, 30030)}`, "VBTNOFF"));

console.log("Generated hub lock/key/button test maps MAP01-MAP04");
