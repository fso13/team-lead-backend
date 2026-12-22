#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import vm from "node:vm";
import { fileURLToPath } from "node:url";

const ROOT = fileURLToPath(new URL("../", import.meta.url));
const errors = [];
const warnings = [];

function walk(directory, predicate) {
  const output = [];
  if (!fs.existsSync(directory)) return output;
  for (const entry of fs.readdirSync(directory, { withFileTypes: true })) {
    const absolute = path.join(directory, entry.name);
    if (entry.isDirectory()) output.push(...walk(absolute, predicate));
    else if (predicate(absolute)) output.push(absolute);
  }
  return output;
}

const htmlFiles = [
  path.join(ROOT, "index.html"),
  path.join(ROOT, "patterns.html"),
  path.join(ROOT, "404.html"),
  ...walk(path.join(ROOT, "categories"), (file) => file.endsWith(".html")),
  ...walk(path.join(ROOT, "patterns"), (file) => file.endsWith(".html")),
].filter((file) => fs.existsSync(file));

if (htmlFiles.length === 0) {
  console.error("Собранных HTML-файлов нет. Сначала запустите npm run build.");
  process.exit(1);
}

const fileCache = new Map();
const idMaps = new Map();

for (const file of htmlFiles) {
  const html = fs.readFileSync(file, "utf8");
  fileCache.set(file, html);

  if (!html.startsWith("<!doctype html>")) {
    errors.push(`${path.relative(ROOT, file)}: нет <!doctype html>.`);
  }
  if (!/<html[^>]*\blang="ru"/.test(html)) {
    errors.push(`${path.relative(ROOT, file)}: у <html> не указан lang="ru".`);
  }
  if (!/<meta[^>]+name="description"[^>]+content="[^"]+"/.test(html)) {
    errors.push(`${path.relative(ROOT, file)}: отсутствует meta description.`);
  }

  const ids = new Map();
  for (const match of html.matchAll(/\sid="([^"]+)"/g)) {
    const id = match[1];
    ids.set(id, (ids.get(id) ?? 0) + 1);
  }
  for (const [id, count] of ids) {
    if (count > 1) errors.push(`${path.relative(ROOT, file)}: повторяется id="${id}" (${count} раз).`);
  }
  idMaps.set(file, ids);

  for (const marker of ["{{", "<%=", "[object Object]"]) {
    if (html.includes(marker)) {
      errors.push(`${path.relative(ROOT, file)}: в HTML осталась техническая разметка «${marker}».`);
    }
  }
  if (/href="undefined"|href="#undefined"|src="undefined"/.test(html)) {
    errors.push(`${path.relative(ROOT, file)}: найден href/src со значением undefined.`);
  }
}

let checkedLinks = 0;
let checkedAnchors = 0;

function checkTarget(sourceFile, raw, attribute) {
  if (!raw) return;
  const value = raw.trim();
  if (
    value.startsWith("http://") ||
    value.startsWith("https://") ||
    value.startsWith("mailto:") ||
    value.startsWith("tel:") ||
    value.startsWith("data:") ||
    value.startsWith("//") ||
    value.startsWith("javascript:")
  ) {
    return;
  }

  let pathPart = value;
  let fragment = "";
  const hashIndex = value.indexOf("#");
  if (hashIndex !== -1) {
    pathPart = value.slice(0, hashIndex);
    fragment = value.slice(hashIndex + 1);
  }
  const queryIndex = pathPart.indexOf("?");
  if (queryIndex !== -1) pathPart = pathPart.slice(0, queryIndex);

  let targetFile;
  if (pathPart === "") {
    targetFile = sourceFile;
  } else {
    let decoded;
    try {
      decoded = decodeURIComponent(pathPart);
    } catch {
      errors.push(`${path.relative(ROOT, sourceFile)}: некорректно закодированный ${attribute}="${value}".`);
      return;
    }
    const absolute = path.resolve(path.dirname(sourceFile), decoded);
    if (!absolute.startsWith(ROOT)) {
      errors.push(`${path.relative(ROOT, sourceFile)}: ${attribute}="${value}" ведёт за пределы проекта.`);
      return;
    }
    if (!fs.existsSync(absolute)) {
      errors.push(`${path.relative(ROOT, sourceFile)}: ${attribute}="${value}" — файл не найден (${decoded}).`);
      return;
    }
    targetFile = absolute;
  }

  checkedLinks += 1;

  if (fragment) {
    let decodedFragment;
    try {
      decodedFragment = decodeURIComponent(fragment);
    } catch {
      decodedFragment = fragment;
    }
    if (targetFile.endsWith(".html")) {
      const ids = idMaps.get(targetFile);
      if (!ids) {
        errors.push(`${path.relative(ROOT, sourceFile)}: не удалось проверить якорь #${fragment}.`);
      } else if (!ids.has(decodedFragment)) {
        errors.push(
          `${path.relative(ROOT, sourceFile)}: ${attribute}="${value}" — на странице ${path.relative(ROOT, targetFile)} нет id="${decodedFragment}".`,
        );
      } else {
        checkedAnchors += 1;
      }
    } else {
      warnings.push(
        `${path.relative(ROOT, sourceFile)}: якорь #${fragment} у не-HTML ресурса ${path.relative(ROOT, targetFile)}.`,
      );
    }
  }
}

for (const [file, html] of fileCache) {
  for (const match of html.matchAll(/(href|src)="([^"]*)"/g)) {
    checkTarget(file, match[2], match[1]);
  }
}

/* ---------- Поиск и ссылки из индекса ---------- */

const searchFile = path.join(ROOT, "assets", "search-index.js");
if (!fs.existsSync(searchFile)) {
  errors.push("assets/search-index.js отсутствует.");
} else {
  const source = fs.readFileSync(searchFile, "utf8");
  try {
    const sandbox = { window: {} };
    vm.runInNewContext(source, sandbox, { filename: "search-index.js" });
    const entries = sandbox.window.__ATLAS_INDEX__;
    if (!Array.isArray(entries)) {
      errors.push("assets/search-index.js: window.__ATLAS_INDEX__ не является массивом.");
    } else {
      for (const entry of entries) {
        if (!entry || typeof entry.slug !== "string") {
          errors.push("assets/search-index.js: запись без slug.");
          continue;
        }
        const patternFile = path.join(ROOT, "patterns", `${entry.slug}.html`);
        if (!fs.existsSync(patternFile)) {
          errors.push(`assets/search-index.js: нет страницы patterns/${entry.slug}.html.`);
        }
        if (!("tagline" in entry) || !Array.isArray(entry.tags)) {
          errors.push(`assets/search-index.js: у ${entry.slug} неполные данные для поиска.`);
        }
      }
      const patternFiles = walk(path.join(ROOT, "patterns"), (file) => file.endsWith(".html"));
      if (entries.length !== patternFiles.length) {
        errors.push(
          `assets/search-index.js: ${entries.length} записей, а HTML-страниц паттернов ${patternFiles.length}.`,
        );
      }
      if (new Set(entries.map((entry) => entry.slug)).size !== entries.length) {
        errors.push("assets/search-index.js: есть дубликаты slug.");
      }
    }
  } catch (error) {
    errors.push(`assets/search-index.js: ошибка выполнения — ${error.message}`);
  }
}

/* ---------- Обязательные элементы интерактивных страниц ---------- */

const catalog = fileCache.get(path.join(ROOT, "patterns.html"));
if (catalog) {
  for (const marker of [
    "data-catalog-grid",
    "data-catalog-search",
    "data-filter-category",
    "data-catalog-empty",
    "data-progress-label",
  ]) {
    if (!catalog.includes(marker)) errors.push(`patterns.html: отсутствует ${marker}.`);
  }
}
const home = fileCache.get(path.join(ROOT, "index.html"));
if (home) {
  for (const marker of ["data-search-open", "data-search-dialog"]) {
    if (!home.includes(marker)) errors.push(`index.html: отсутствует ${marker}.`);
  }
}
const homePatternCards = (home?.match(/class="pattern-card /g) ?? []).length;
if (home && homePatternCards < 1) errors.push("index.html: нет карточек разборов.");

/* ---------- Итог ---------- */

const relativeFiles = htmlFiles.map((file) => path.relative(ROOT, file));
const patternCount = htmlFiles.filter((file) => file.includes(`${path.sep}patterns${path.sep}`)).length;
const categoryCount = htmlFiles.filter((file) => file.includes(`${path.sep}categories${path.sep}`)).length;
const searchEntries = (() => {
  if (!fs.existsSync(searchFile)) return 0;
  try {
    const sandbox = { window: {} };
    vm.runInNewContext(fs.readFileSync(searchFile, "utf8"), sandbox);
    return Array.isArray(sandbox.window.__ATLAS_INDEX__) ? sandbox.window.__ATLAS_INDEX__.length : 0;
  } catch {
    return 0;
  }
})();

console.log(`HTML-файлов: ${relativeFiles.length} (главная, каталог, 404, ${categoryCount} категорий, ${patternCount} материалов).`);
console.log(`Проверено внутренних ссылок/ресурсов: ${checkedLinks}; якорей: ${checkedAnchors}.`);
console.log(`Записей в поисковом индексе: ${searchEntries}.`);
const diagramCount = [...fileCache.values()].filter((html) => html.includes('class="pattern-diagram"')).length;
console.log(`Схем на страницах: ${diagramCount}.`);

if (warnings.length > 0) {
  console.log("\nПредупреждения:");
  for (const warning of warnings) console.log(`  - ${warning}`);
}

if (errors.length > 0) {
  console.error(`\nНайдено проблем: ${errors.length}`);
  for (const error of errors) console.error(`  ✗ ${error}`);
  process.exit(1);
}

console.log("\nПроверка пройдена: битых внутренних ссылок и якорей не найдено.");
