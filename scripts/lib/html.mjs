import { categories, site } from "../../src/config.mjs";
import { icon, logoMark } from "./icons.mjs";

export function esc(value) {
  return String(value ?? "")
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

export function inline(value) {
  const codes = [];
  let html = esc(value).replace(/`([^`]+)`/g, (_, code) => {
    const token = `\u0000${codes.length}\u0000`;
    codes.push(code);
    return token;
  });
  html = html.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
  html = html.replace(/\u0000(\d+)\u0000/g, (_, index) => `<code>${codes[Number(index)]}</code>`);
  return html;
}

export function plain(value) {
  return String(value ?? "")
    .replace(/`([^`]+)`/g, "$1")
    .replace(/\*\*([^*]+)\*\*/g, "$1")
    .replace(/\s+/g, " ")
    .trim();
}

export function rel(root, target) {
  if (/^(https?:)?\/\//.test(target) || target.startsWith("#") || target.startsWith("mailto:")) {
    return target;
  }
  const clean = String(root ?? "").replace(/\/+$/, "");
  return clean ? `${clean}/${target}` : target;
}

export function plural(count, one, few, many) {
  const mod10 = count % 10;
  const mod100 = count % 100;
  if (mod10 === 1 && mod100 !== 11) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
  return many;
}

export function materialCount(count) {
  return `${count} ${plural(count, "материал", "материала", "материалов")}`;
}

export function pad(number) {
  return String(number).padStart(2, "0");
}

export function levelKey(level) {
  if (level === "Базовый") return "basic";
  if (level === "Средний") return "medium";
  return "advanced";
}

const languageLabels = {
  java: "Java",
  yaml: "YAML",
  properties: "Properties",
  xml: "XML",
  sql: "SQL",
  bash: "Bash",
  json: "JSON",
  html: "HTML",
  text: "Текст",
};

export function languageLabel(language) {
  return languageLabels[language] ?? language;
}

export function homeHref(root) {
  return rel(root, "index.html");
}

export function renderHead({ title, description, root, type = "website", noindex = false }) {
  return `<!doctype html>
<html lang="ru" data-root="${esc(root)}">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>${esc(title)}</title>
  <meta name="description" content="${esc(description)}">
  <meta name="theme-color" content="#F3EFE6">
  <meta name="color-scheme" content="light">
  <meta name="generator" content="Атлас паттернов">
  ${noindex ? '<meta name="robots" content="noindex">' : ""}
  <meta property="og:type" content="${type}">
  <meta property="og:locale" content="ru_RU">
  <meta property="og:site_name" content="${esc(site.name)}">
  <meta property="og:title" content="${esc(title)}">
  <meta property="og:description" content="${esc(description)}">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="${esc(title)}">
  <meta name="twitter:description" content="${esc(description)}">
  <link rel="icon" href="${rel(root, "assets/favicon.svg")}" type="image/svg+xml">
  <link rel="stylesheet" href="${rel(root, "assets/vendor/prism/prism-line-numbers.min.css")}">
  <link rel="stylesheet" href="${rel(root, "assets/styles.css")}">
</head>`;
}

export function renderBrand({ root, inverse = false }) {
  return `<a class="brand" href="${homeHref(root)}" aria-label="${esc(site.name)} — на главную">
    ${logoMark({ inverse })}
    <span class="brand__text">
      <span class="brand__name">Атлас</span>
      <span class="brand__sub">паттернов</span>
    </span>
  </a>`;
}

export function renderHeader({ root, activeCategory, pageType, totalPages }) {
  const navItems = categories
    .map((category) => {
      const current = activeCategory === category.slug;
      return `<a href="${rel(root, `categories/${category.slug}.html`)}"${current ? ' aria-current="page"' : ""}>${esc(category.navTitle)}</a>`;
    })
    .join("\n        ");

  return `<header class="site-header" data-header>
    <div class="container site-header__inner">
      ${renderBrand({ root })}
      <nav class="main-nav" aria-label="Разделы сайта">
        ${navItems}
      </nav>
      <div class="header-actions">
        <a class="header-catalog${pageType === "catalog" ? " is-active" : ""}" href="${rel(root, "patterns.html")}"${pageType === "catalog" ? ' aria-current="page"' : ""}>Все материалы</a>
        <button class="search-trigger" type="button" data-search-open aria-haspopup="dialog" aria-label="Поиск">
          ${icon("search", { size: 18 })}
          <span>Поиск</span>
          <kbd data-search-shortcut>⌘K</kbd>
        </button>
        <button class="menu-toggle" type="button" data-menu-toggle aria-controls="mobile-menu" aria-expanded="false" aria-label="Открыть меню">
          ${icon("menu", { size: 22 })}
        </button>
      </div>
    </div>
  </header>`;
}

export function renderMobileMenu({ root, activeCategory, totalPages, countsByCategory, pageType }) {
  const categoryLinks = categories
    .map((category) => {
      const current = activeCategory === category.slug;
      return `<a class="mobile-menu__link${current ? " is-active" : ""}" href="${rel(root, `categories/${category.slug}.html`)}"${current ? ' aria-current="page"' : ""}>
        <span>${esc(category.title)}</span>
        <span class="mobile-menu__count">${countsByCategory.get(category.slug) ?? 0}</span>
      </a>`;
    })
    .join("\n        ");

  return `<div class="mobile-menu" id="mobile-menu" data-menu hidden>
    <div class="mobile-menu__scrim" data-menu-close></div>
    <div class="mobile-menu__panel" role="dialog" aria-modal="true" aria-label="Меню сайта">
      <div class="mobile-menu__head">
        ${renderBrand({ root })}
        <button class="icon-button" type="button" data-menu-close aria-label="Закрыть меню">${icon("x", { size: 22 })}</button>
      </div>
      <button class="mobile-menu__search" type="button" data-search-open>
        ${icon("search", { size: 18 })}
        <span>Найти материал или проблему</span>
      </button>
      <nav class="mobile-menu__nav" aria-label="Мобильная навигация">
        <p class="mobile-menu__label">Категории</p>
        ${categoryLinks}
        <a class="mobile-menu__link mobile-menu__link--all${pageType === "catalog" ? " is-active" : ""}" href="${rel(root, "patterns.html")}">
          <span>Все материалы</span>
          <span class="mobile-menu__count">${totalPages}</span>
        </a>
      </nav>
      <p class="mobile-menu__note">Паттерны · архитектура · практика тимлида</p>
    </div>
  </div>`;
}

export function renderFooter({ root, totalPages, countsByCategory }) {
  const year = new Date().getFullYear();
  const categoryLinks = categories
    .map(
      (category) => `<li><a href="${rel(root, `categories/${category.slug}.html`)}">
        <span>${esc(category.title)}</span>
        <span>${countsByCategory.get(category.slug) ?? 0}</span>
      </a></li>`,
    )
    .join("\n          ");

  const sources = site.sources
    .map(
      (source) => `<li><a href="${esc(source.url)}" target="_blank" rel="noopener noreferrer" title="${esc(source.note)}">
        <span>${esc(source.title)}</span>
        ${icon("external", { size: 14 })}
      </a></li>`,
    )
    .join("\n          ");

  return `<footer class="site-footer">
    <div class="container">
      <div class="footer__top">
        <div class="footer__brand">
          ${renderBrand({ root, inverse: true })}
          <p>Практический справочник инженера и тимлида: от принципов и классических паттернов до архитектуры распределённых систем и управления командой.</p>
          <div class="footer__chips">
            <span>Java 21</span>
            <span>Spring Boot 3.x</span>
            <span>${totalPages} материалов</span>
          </div>
        </div>
        <div class="footer__column">
          <h2 class="footer__title">Разделы</h2>
          <ul class="footer__links footer__links--categories">
          ${categoryLinks}
            <li><a href="${rel(root, "patterns.html")}"><span>Все материалы</span><span>${totalPages}</span></a></li>
          </ul>
        </div>
        <div class="footer__column footer__column--sources">
          <h2 class="footer__title">Ориентиры</h2>
          <ul class="footer__links footer__links--sources">
          ${sources}
          </ul>
        </div>
      </div>
      <div class="footer__bottom">
        <p>© ${year} ${esc(site.name)}. Учебный проект: примеры упрощены и предназначены для изучения.</p>
        <p>Собрано как статический сайт · <a href="${rel(root, "index.html")}">На главную</a></p>
      </div>
    </div>
  </footer>`;
}

export function renderSearchDialog({ root }) {
  return `<dialog class="search-dialog" data-search-dialog aria-labelledby="search-dialog-title">
    <div class="search-dialog__panel">
      <p class="sr-only" id="search-dialog-title">Поиск по материалам сайта</p>
      <div class="search-dialog__bar">
        ${icon("search", { size: 22 })}
        <input id="search-input" class="search-dialog__input" type="search" placeholder="Материал, термин, технология…" autocomplete="off" spellcheck="false" data-search-input aria-label="Поиск по материалам" aria-controls="search-results">
        <div class="search-dialog__close-group">
          <kbd class="search-dialog__esc" aria-hidden="true">Esc</kbd>
          <button class="search-dialog__close" type="button" data-search-close aria-label="Закрыть поиск">
            ${icon("x", { size: 18 })}
          </button>
        </div>
      </div>
      <div class="search-dialog__hint" data-search-hint>Начните вводить запрос — или посмотрите популярные материалы.</div>
      <div class="search-dialog__results" id="search-results" data-search-results></div>
      <div class="search-dialog__footer">
        <span class="search-dialog__keys"><kbd>↑</kbd><kbd>↓</kbd> выбрать <kbd>Enter</kbd> открыть</span>
        <a class="search-dialog__all" href="${rel(root, "patterns.html")}" data-search-all>Все материалы ${icon("arrow-right", { size: 16 })}</a>
      </div>
    </div>
  </dialog>`;
}

export function renderLayout({
  title,
  description,
  root = "",
  type = "website",
  bodyClass = "",
  pageType,
  activeCategory = null,
  content,
  totalPages,
  countsByCategory,
  withPrism = false,
  readingProgress = false,
  noindex = false,
}) {
  return `${renderHead({ title, description, root, type, noindex })}
<body class="page-${pageType}${bodyClass ? ` ${bodyClass}` : ""}">
  <a class="skip-link" href="#main">Перейти к содержанию</a>
  ${readingProgress ? '<div class="reading-progress" data-reading-progress aria-hidden="true"><span></span></div>' : ""}
  ${renderHeader({ root, activeCategory, pageType, totalPages })}
  ${renderMobileMenu({ root, activeCategory, totalPages, countsByCategory, pageType })}
  <main id="main" class="site-main">
    ${content}
  </main>
  ${renderFooter({ root, totalPages, countsByCategory })}
  ${renderSearchDialog({ root })}
  <div class="toast" role="status" aria-live="polite" data-toast></div>
  ${withPrism ? `<script src="${rel(root, "assets/vendor/prism/prism-bundle.js")}" defer></script>` : ""}
  <script src="${rel(root, "assets/search-index.js")}" defer></script>
  <script src="${rel(root, "assets/app.js")}" defer></script>
</body>
</html>
`;
}

export function renderPatternCard(page, root, { kicker, searchText = null } = {}) {
  const href = rel(root, `patterns/${page.slug}.html`);
  const kickerText =
    kicker ??
    (page.subcategory ? `${page.category.shortTitle} · ${page.subcategory.title}` : page.category.shortTitle);
  return `<article class="pattern-card theme-${page.categorySlug}" data-slug="${esc(page.slug)}" data-category="${esc(page.categorySlug)}" data-level="${esc(page.level)}"${searchText ? ` data-search="${esc(searchText)}"` : ""}>
    <a class="pattern-card__link" href="${href}">
      <div class="pattern-card__top">
        <span class="pattern-card__kicker">${esc(kickerText)}</span>
        <span class="pattern-card__learned">${icon("check", { size: 14 })}<span>Изучено</span></span>
      </div>
      <h3 class="pattern-card__title">${esc(page.title)}</h3>
      <p class="pattern-card__tagline">${inline(page.tagline)}</p>
      <div class="pattern-card__meta">
        <span class="level-pill level-pill--${levelKey(page.level)}">${esc(page.level)}</span>
        <span class="pattern-card__time">${icon("clock", { size: 15 })}<span>${page.readingTime} мин</span></span>
        ${page.diagram ? `<span class="pattern-card__diagram">${icon("grid", { size: 14 })}<span>схема</span></span>` : ""}
        <span class="pattern-card__arrow">${icon("arrow-up-right", { size: 20 })}</span>
      </div>
    </a>
  </article>`;
}

export function renderCodeCard({ kind, label, filename, language, code, id, ariaLabel }) {
  const cleanCode = String(code)
    .replace(/\r\n/g, "\n")
    .replace(/\t/g, "    ")
    .replace(/^\n+/, "")
    .replace(/\n+$/, "");
  return `<div class="code-card code-card--${kind}">
    <div class="code-card__bar">
      <span class="code-card__kind"><span class="code-card__dot"></span>${esc(label)}</span>
      <span class="code-card__file">${esc(filename)}</span>
      <span class="code-card__lang">${esc(languageLabel(language))}</span>
      <button class="copy-button" type="button" data-copy="${esc(id)}" aria-label="Копировать код из файла ${esc(filename)}">
        ${icon("copy", { size: 15 })}
        <span>Копировать</span>
      </button>
    </div>
    <pre class="language-${esc(language)} line-numbers" tabindex="0" aria-label="${esc(ariaLabel ?? `Пример кода ${filename}`)}"><code id="${esc(id)}" class="language-${esc(language)}">${esc(cleanCode)}</code></pre>
  </div>`;
}

export function renderBreadcrumbs(items, root) {
  const parts = items
    .map((item, index) => {
      const isLast = index === items.length - 1;
      if (isLast) {
        return `<span aria-current="page">${esc(item.label)}</span>`;
      }
      return `<a href="${rel(root, item.href)}">${esc(item.label)}</a>`;
    })
    .join('<span class="breadcrumbs__sep" aria-hidden="true">/</span>');
  return `<nav class="breadcrumbs" aria-label="Хлебные крошки">${parts}</nav>`;
}

export function renderTagList(tags) {
  return tags.map((tag) => `<span class="tag-chip">${esc(tag.replace(/^#/, ""))}</span>`).join("");
}
