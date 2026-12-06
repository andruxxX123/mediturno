import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import { makeSite } from "../src/site.js";

const template = await readFile("src/index.html", "utf8");
const revision = "abcdef1234567890";
const site = makeSite(template, revision);
test("la portada explica la propuesta y las tres prestaciones", () => {
  for (const text of ["15 centros", "Reserva de horas", "Ficha clínica", "Telemedicina"]) assert.ok(site.html.includes(text));
});
test("la página proporciona un contacto utilizable", () => assert.match(site.html, /href="https:\/\/github.com\/andruxxX123\/mediturno-nube\/issues"/));
test("el pie identifica la revisión desplegada", () => assert.ok(site.html.includes("<code>" + revision + "</code>")));
test("health permite comprobar estado y revisión exacta", () => assert.deepEqual(JSON.parse(site.health), { status: "ok", version: revision }));
test("el modo local tiene una versión identificable", () => assert.ok(makeSite(template, "local").html.includes("<code>local</code>")));
test("rechaza versiones que podrían alterar la página", () => assert.throws(() => makeSite(template, "<script>"), /hexadecimal/));
test("detecta una plantilla sin versión", () => assert.throws(() => makeSite("<footer></footer>", revision), /plantilla/));

