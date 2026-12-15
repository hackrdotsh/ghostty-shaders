import { execFileSync } from "node:child_process";
import { mkdirSync, readdirSync, writeFileSync } from "node:fs";

const [, , gallery, output] = process.argv;
const { rgbaToThumbHash } = await import(`${output}/thumbhash.js`);
const hashes = {};

for (const theme of ["dark", "light"]) {
  const directory = `${output}/thumbnails/${theme}`;
  mkdirSync(directory, { recursive: true });
  hashes[theme] = {};
  for (const file of readdirSync(`${gallery}/${theme}`).sort()) {
    if (!file.endsWith(".png")) continue;
    const id = file.slice(0, -4);
    const pixels = execFileSync("magick", [
      `${gallery}/${theme}/${file}`,
      "-resize",
      "550x330",
      "-quality",
      "85",
      "-write",
      `${directory}/${id}.webp`,
      "-resize",
      "100x60!",
      "-depth",
      "8",
      "rgba:-",
    ]);
    const hash = rgbaToThumbHash(100, 60, pixels);
    hashes[theme][id] = Buffer.from(hash).toString("base64");
  }
}

writeFileSync(
  `${output}/hashes.js`,
  `export default ${JSON.stringify(hashes)};\n`,
);
