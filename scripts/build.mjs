#!/usr/bin/env node
import fs from "node:fs";
import path from "node:path";
import { performance } from "node:perf_hooks";
import { ROOT, loadSite } from "./lib/content.mjs";
import { materialCount } from "./lib/html.mjs";
import {
  renderHome,
  renderCategoryPage,
  renderPatternPage,
  renderGuidePage,
  renderCatalog,
  renderNotFound,
} from "./lib/pages.mjs";

function writeFile(relativePath, content) {
  const target = path.resolve(ROOT, relativePath);
  if (!target.startsWith(ROOT)) {
    throw new Error(`Попытка записать файл вне проекта: ${target}`);
  }
  fs.mkdirSync(path.dirname(target), { recursive: true });
  fs.writeFileSync(target, content);
}

function cleanGenerated() {
  for (const relative of ["patterns", "categories"]) {
    const target = path.resolve(ROOT, relative);
    fs.rmSync(target, { recursive: true, force: true });
    fs.mkdirSync(target, { recursive: true });
  }
  for (const relative of ["index.html", "patterns.html", "404.html"]) {
    fs.rmSync(path.resolve(ROOT, relative), { force: true });
  }
}

function buildSearchIndex(index) {
  const serialized = JSON.stringify(index).replace(/\u2028/g, "\\u2028").replace(/\u2029/g, "\\u2029");
  return `/* Сгенерировано scripts/build.mjs. Не редактируйте вручную. */\nwindow.__ATLAS_INDEX__ = ${serialized};\n`;
}

function main() {
  const startedAt = performance.now();
  const data = loadSite();
  const { pages, site } = data;

  cleanGenerated();

  writeFile("index.html", renderHome(data));
  writeFile("patterns.html", renderCatalog(data));
  writeFile("404.html", renderNotFound(data));

  for (const category of data.categories) {
    writeFile(`categories/${category.slug}.html`, renderCategoryPage(data, category.slug));
  }

  for (const page of pages) {
    const renderPage = page.kind === "guide" ? renderGuidePage : renderPatternPage;
    writeFile(`patterns/${page.slug}.html`, renderPage(data, page));
  }

  writeFile("assets/search-index.js", buildSearchIndex(data.searchIndex));

  const seconds = ((performance.now() - startedAt) / 1000).toFixed(2);
  console.log(`Готово: ${materialCount(pages.length)}, ${data.categories.length} категорий.`);
  console.log(`Собрано за ${seconds} с.`);
  console.log(`Главная:       index.html`);
  console.log(`Каталог:       patterns.html`);
  console.log(`Страниц:       ${pages.length + data.categories.length + 3}`);
  console.log(`Схем:          ${data.stats.diagrams}`);
  console.log(`Страницы:      patterns/<slug>.html`);
  console.log(`Категории:     categories/<slug>.html`);
  console.log(`Поиск:         assets/search-index.js`);

  if (data.warnings.length > 0) {
    console.log("\nПредупреждения:");
    for (const warning of data.warnings) {
      console.log(`  - ${warning}`);
    }
  }

  if (process.argv.includes("--open")) {
    console.log(`\nОткройте в браузере: file://${path.join(ROOT, "index.html")}`);
  }
}

try {
  main();
} catch (error) {
  if (error.validationErrors) {
    console.error("Контент не прошёл проверку:\n");
    for (const item of error.validationErrors) {
      console.error(`  ✗ ${item}`);
    }
    if (error.validationWarnings?.length) {
      console.error("\nПредупреждения:");
      for (const item of error.validationWarnings) {
        console.error(`  - ${item}`);
      }
    }
    console.error("\nСборка остановлена. Исправьте ошибки и запустите npm run build снова.");
    process.exitCode = 1;
  } else {
    console.error(error);
    process.exitCode = 1;
  }
}
