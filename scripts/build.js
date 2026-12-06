import { mkdir, readFile, writeFile, copyFile } from "node:fs/promises";
import process from "node:process";
import { makeSite } from "../src/site.js";

const template = await readFile("src/index.html", "utf8");
const site = makeSite(template, process.env.APP_VERSION || "local");
await mkdir("dist", { recursive: true });
await Promise.all([
  writeFile("dist/index.html", site.html),
  writeFile("dist/health", site.health),
  copyFile("src/style.css", "dist/style.css")
]);

