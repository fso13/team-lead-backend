import { site, categories, catalog } from "../../src/config.mjs";
import { icon } from "./icons.mjs";
import {
  esc,
  inline,
  plain,
  rel,
  pad,
  materialCount,
  levelKey,
  renderLayout,
  renderPatternCard,
  renderCodeCard,
  renderBreadcrumbs,
  renderTagList,
} from "./html.mjs";
import { renderPatternDiagram } from "./diagram.mjs";

function countsByCategory(data) {
  return new Map(
    categories.map((category) => [category.slug, data.pagesByCategory.get(category.slug)?.count ?? 0]),
  );
}

function allPages(data) {
  return categories.flatMap((category) => data.pagesByCategory.get(category.slug)?.pages ?? []);
}

function clampMeta(value, max = 165) {
  const text = plain(value);
  if (text.length <= max) return text;
  return `${text.slice(0, max - 1).replace(/\s+\S*$/, "")}…`;
}

function sectionHead(number, title, id) {
  return `<div class="article-section__head">
    <span class="article-section__num" aria-hidden="true">${esc(number)}</span>
    <h2 class="article-section__title" id="${id}-title">${esc(title)}</h2>
  </div>`;
}

function categoryCard(category, data) {
  const categoryData = data.pagesByCategory.get(category.slug);
  const chips = category.subcategories.length
    ? category.subcategories.map((subcategory) => subcategory.title)
    : categoryData.pages.slice(0, 3).map((page) => page.title.split(" (")[0]);
  const href = rel("", `categories/${category.slug}.html`);
  return `<a class="category-card theme-${category.slug}" href="${href}">
    <div class="category-card__top">
      <span class="category-card__number">${esc(category.number)}</span>
      <span class="category-card__icon">${icon(category.icon, { size: 28 })}</span>
    </div>
    <h3 class="category-card__title">${esc(category.title)}</h3>
    <p class="category-card__description">${esc(category.cardDescription)}</p>
    <div class="category-card__chips">
      ${chips.map((chip) => `<span>${esc(chip)}</span>`).join("")}
    </div>
    <div class="category-card__footer">
      <span>${materialCount(categoryData.count)}</span>
      <span class="category-card__open">Открыть ${icon("arrow-right", { size: 16 })}</span>
    </div>
  </a>`;
}

function heroArt(data) {
  const tree = categories
    .map(
      (category) => `<li>
        <span class="hero-art__dot dot-${category.slug}"></span>
        <span class="hero-art__tree-name">${esc(category.navTitle)}</span>
      </li>`,
    )
    .join("");

  return `<div class="hero-art" aria-hidden="true">
    <div class="hero-art__sheet hero-art__sheet--back">
      <div class="hero-art__sheet-head"><span>Карта атласа</span><span>${pad(data.stats.categories)}</span></div>
      <ul class="hero-art__tree">${tree}</ul>
    </div>
    <div class="hero-art__sheet hero-art__sheet--main">
      <div class="hero-art__sheet-head"><span>Pattern · Strategy</span><span>Spring Boot</span></div>
      <div class="hero-art__code">
        <span class="hero-art__comment">// было</span>
        <span class="hero-art__line hero-art__line--strike"><span class="tok-key">if</span> (type.equals(<span class="tok-str">"vip"</span>)) ...</span>
        <span class="hero-art__line hero-art__line--strike"><span class="tok-key">else if</span> (type.equals(<span class="tok-str">"promo"</span>)) ...</span>
        <span class="hero-art__comment">// стало</span>
        <span class="hero-art__line hero-art__line--good"><span class="tok-key">return</span> strategies</span>
        <span class="hero-art__line hero-art__line--good">    .get(type)</span>
        <span class="hero-art__line hero-art__line--good">    .total(order);</span>
      </div>
      <div class="hero-art__result">
        <span class="hero-art__result-dot"></span>
        <span>одна ответственность</span>
        <span class="hero-art__result-arrow">→</span>
        <span>новые типы без правок</span>
      </div>
    </div>
    <div class="hero-art__sticker">
      <strong>${data.stats.total}</strong>
      <span>материалов</span>
    </div>
    <span class="hero-art__chip hero-art__chip--one">проблема</span>
    <span class="hero-art__chip hero-art__chip--two">решение</span>
  </div>`;
}

export function renderHome(data) {
  const counts = countsByCategory(data);
  const featured = site.featured
    .map((slug) => data.pageBySlug.get(slug))
    .filter(Boolean);
  const root = "";

  const stats = [
    { value: data.stats.total, label: "материалов" },
    { value: data.stats.categories, label: "категорий" },
    { value: data.stats.gof, label: "паттерна GoF" },
    { value: data.stats.microservices, label: "микросервисных" },
  ]
    .map(
      (item) => `<div class="hero-stat">
        <dt>${item.value}</dt>
        <dd>${esc(item.label)}</dd>
      </div>`,
    )
    .join("");

  const steps = site.steps
    .map(
      (step) => `<li class="step">
        <span class="step__num">${esc(step.number)}</span>
        <h3>${esc(step.title)}</h3>
        <p>${esc(step.text)}</p>
      </li>`,
    )
    .join("");

  const categoryCards = categories
    .filter((category) => category.slug !== "teamlead")
    .map((category) => categoryCard(category, data))
    .join("");

  const teamleadLinks = [
    { href: "patterns/teamlead-role.html", label: "Роль тимлида", note: "Что требуется и как это делать" },
    { href: "patterns/teamlead-glossary.html", label: "Словарь терминов", note: "DoR, DoD, SLO, DORA, RACI" },
    { href: "patterns/teamlead-process.html", label: "Процесс и ритм", note: "От идеи до релиза" },
    { href: "patterns/teamlead-checklist.html", label: "Чек-листы", note: "День, неделя, месяц, квартал" },
    { href: "categories/teamlead.html#toolkit", label: "Шаблоны и инструменты", note: "Созвоны, метрики, записи" },
  ]
    .map(
      (link) => `<a class="teamlead-home__link" href="${rel(root, link.href)}">
        <span class="teamlead-home__link-copy">
          <strong>${esc(link.label)}</strong>
          <small>${esc(link.note)}</small>
        </span>
        ${icon("arrow-up-right", { size: 18 })}
      </a>`,
    )
    .join("");

  const featuredCards = featured
    .map((page) => renderPatternCard(page, root, { kicker: page.category.shortTitle }))
    .join("");

  const pathSteps = site.learningPath
    .map(
      (step) => `<li class="path-step">
        <span class="path-step__num">${esc(step.number)}</span>
        <div class="path-step__body">
          <h3>${esc(step.title)}</h3>
          <p>${esc(step.description)}</p>
          <div class="path-step__links">
            ${step.links
              .map(
                (link) =>
                  `<a href="${rel(root, link.href)}">${esc(link.label)} ${icon("arrow-up-right", { size: 15 })}</a>`,
              )
              .join("")}
          </div>
        </div>
      </li>`,
    )
    .join("");

  const content = `
    <section class="hero">
      <div class="container hero__grid">
        <div class="hero__copy">
          <p class="eyebrow"><span class="eyebrow__dot"></span>${esc(site.hero.eyebrow)}</p>
          <h1>${site.hero.title}</h1>
          <p class="hero__lead">${esc(site.hero.lead)}</p>
          <div class="hero__actions">
            <a class="btn btn--primary" href="${rel(root, "patterns.html")}">
              <span>Все материалы</span>
              ${icon("arrow-right", { size: 18 })}
            </a>
            <a class="btn btn--ghost" href="${rel(root, "patterns/solid.html")}">
              <span>Начать с SOLID</span>
            </a>
          </div>
          <button class="hero-search" type="button" data-search-open aria-haspopup="dialog">
            ${icon("search", { size: 19 })}
            <span>Найти материал или проблему</span>
            <kbd data-search-shortcut>⌘K</kbd>
          </button>
          <dl class="hero__stats">${stats}</dl>
        </div>
        ${heroArt(data)}
      </div>
    </section>

    <section class="section steps-section" aria-labelledby="format-title">
      <div class="container">
        <div class="section-head">
          <p class="eyebrow">Формат</p>
          <h2 id="format-title">Технический разбор — схема и четыре шага</h2>
          <p class="section-head__text">Сначала наглядная схема, затем боль, плохой код, рабочее решение и честный разговор о цене. Практика тимлида — отдельные руководства с терминами, шаблонами и чек-листами.</p>
        </div>
        <ol class="steps">${steps}</ol>
      </div>
    </section>

    <section class="section categories-section" id="categories" aria-labelledby="categories-title">
      <div class="container">
        <div class="section-head section-head--split">
          <div>
            <p class="eyebrow">Категории</p>
            <h2 id="categories-title">Шесть технических разделов. Один маршрут.</h2>
          </div>
          <a class="text-link" href="${rel(root, "patterns.html")}">Все материалы ${icon("arrow-right", { size: 16 })}</a>
        </div>
        <div class="category-grid">${categoryCards}</div>
      </div>
    </section>

    <section class="teamlead-home" aria-labelledby="teamlead-home-title">
      <div class="container">
        <div class="teamlead-home__panel theme-teamlead">
          <div class="teamlead-home__copy">
            <p class="eyebrow"><span class="eyebrow__dot"></span>Тимлиду</p>
            <h2 id="teamlead-home-title">Команда — тоже <em>система</em>.</h2>
            <p>Роль и ответственность, термины, процессы, люди и результат. ${data.stats.guides} практических руководств с шаблонами, разговорами и чек-листами для тимлида бэкенд-команды.</p>
            <div class="teamlead-home__actions">
              <a class="btn btn--primary" href="${rel(root, "categories/teamlead.html")}">
                <span>Открыть раздел</span>
                ${icon("arrow-right", { size: 18 })}
              </a>
              <a class="text-link" href="${rel(root, "patterns/teamlead-role.html")}">Начать с роли ${icon("arrow-up-right", { size: 16 })}</a>
            </div>
          </div>
          <div class="teamlead-home__links">${teamleadLinks}</div>
        </div>
      </div>
    </section>

    <section class="section featured-section" aria-labelledby="featured-title">
      <div class="container">
        <div class="section-head section-head--split">
          <div>
            <p class="eyebrow">С чего начать</p>
            <h2 id="featured-title">Шесть разборов, которые задают язык</h2>
          </div>
          <a class="text-link" href="${rel(root, "patterns.html")}">Смотреть все ${icon("arrow-right", { size: 16 })}</a>
        </div>
        <div class="cards-grid cards-grid--featured">${featuredCards}</div>
      </div>
    </section>

    <section class="path-section" id="path" aria-labelledby="path-title">
      <div class="container">
        <div class="path__intro">
          <p class="eyebrow eyebrow--light">Учебный маршрут</p>
          <h2 id="path-title">От принципов —<br>к распределённым системам.</h2>
          <p>Четыре этапа, которые складываются в цельную картину. Можно идти подряд или заглядывать в нужный раздел, когда задача уже на столе.</p>
        </div>
        <ol class="path">${pathSteps}</ol>
        <div class="path__actions">
          <a class="btn btn--light" href="${rel(root, "patterns.html")}">
            <span>Открыть все ${data.stats.total} материалов</span>
            ${icon("arrow-right", { size: 18 })}
          </a>
          <button class="btn btn--outline-light" type="button" data-search-open>
            ${icon("search", { size: 18 })}
            <span>Найти по проблеме</span>
          </button>
        </div>
      </div>
    </section>`;

  return renderLayout({
    title: site.title,
    description: site.description,
    root,
    type: "website",
    pageType: "home",
    content,
    totalPages: data.stats.total,
    countsByCategory: counts,
  });
}

export function renderCategoryPage(data, categorySlug) {
  const categoryData = data.pagesByCategory.get(categorySlug);
  const { category, pages, groups } = categoryData;
  const root = "..";
  const counts = countsByCategory(data);
  const index = categories.findIndex((item) => item.slug === categorySlug);
  const nextCategory = categories[index + 1] ?? null;

  const cardsFor = (items) =>
    items
      .map((page) =>
        renderPatternCard(page, root, {
          kicker: `${pad(page.categoryIndex)} / ${pad(page.categoryCount)}`,
        }),
      )
      .join("");

  const groupsHtml = groups
    .map(
      (group) => `<section class="pattern-group" id="${esc(group.subcategory.id)}" aria-labelledby="${esc(group.subcategory.id)}-title">
        <header class="pattern-group__head">
          <span class="pattern-group__index">${pad(group.index)}</span>
          <div class="pattern-group__copy">
            <h2 id="${esc(group.subcategory.id)}-title">${esc(group.subcategory.title)}</h2>
            <p>${esc(group.subcategory.description)}</p>
          </div>
          <span class="pattern-group__count">${materialCount(group.count)}</span>
        </header>
        <div class="cards-grid cards-grid--category">${cardsFor(group.pages)}</div>
      </section>`,
    )
    .join("");

  const content = `
    <section class="page-hero page-hero--category">
      <div class="container">
        ${renderBreadcrumbs(
          [
            { label: "Главная", href: "index.html" },
            { label: category.title },
          ],
          root,
        )}
        <div class="page-hero__grid">
          <div class="page-hero__copy">
            <p class="eyebrow"><span class="eyebrow__dot"></span>Категория ${esc(category.number)}</p>
            <h1>${esc(category.title)}</h1>
            <p class="page-hero__lede">${esc(category.description)}</p>
            <div class="page-hero__meta">
              <span class="meta-pill">${materialCount(pages.length)}</span>
              ${groups.length ? `<span class="meta-pill">${groups.length} ${groups.length === 1 ? "подраздел" : "подраздела"}</span>` : ""}
              ${pages.some((page) => page.plainSolution) ? '<span class="meta-pill meta-pill--variants">2 варианта кода</span>' : ""}
            </div>
          </div>
          <div class="page-hero__visual" aria-hidden="true">
            <span class="page-hero__icon">${icon(category.icon, { size: 40 })}</span>
            <span class="page-hero__num">${pad(pages.length)}</span>
            <span class="page-hero__unit">материалов</span>
          </div>
        </div>
      </div>
    </section>

    <section class="category-body">
      <div class="container">
        ${groups.length ? groupsHtml : `<h2 class="sr-only">Материалы раздела</h2><div class="cards-grid cards-grid--category">${cardsFor(pages)}</div>`}
        <div class="category-outro">
          <a class="outro-tile" href="${rel(root, "patterns.html")}">
            <span class="outro-tile__icon">${icon("grid", { size: 22 })}</span>
            <span class="outro-tile__copy">
              <small>Каталог</small>
              <strong>Все материалы</strong>
            </span>
            ${icon("arrow-right", { size: 20 })}
          </a>
          ${
            nextCategory
              ? `<a class="outro-tile" href="${rel(root, `categories/${nextCategory.slug}.html`)}">
            <span class="outro-tile__icon">${icon(nextCategory.icon, { size: 22 })}</span>
            <span class="outro-tile__copy">
              <small>Следующий раздел</small>
              <strong>${esc(nextCategory.title)}</strong>
            </span>
            ${icon("arrow-right", { size: 20 })}
          </a>`
              : ""
          }
        </div>
      </div>
    </section>`;

  return renderLayout({
    title: `${category.title} — ${site.name}`,
    description: clampMeta(category.description),
    root,
    type: "website",
    pageType: "category",
    activeCategory: categorySlug,
    bodyClass: `theme-${categorySlug}`,
    content,
    totalPages: data.stats.total,
    countsByCategory: counts,
  });
}

function renderSolutionPoints(points) {
  return points
    .map(
      (item) => `<li class="issue issue--good">
        <span class="issue__icon">${icon("check", { size: 18 })}</span>
        <div class="issue__body">
          <strong>${esc(item.title)}</strong>
          <p>${inline(item.text)}</p>
        </div>
      </li>`,
    )
    .join("");
}

function renderSolutionBody(solution, page, variantKey, variantLabel) {
  const fileCards = solution.files
    .map((file, index) =>
      renderCodeCard({
        kind: "good",
        label: "Хорошо",
        filename: file.filename,
        language: file.language,
        code: file.code,
        id: `code-${page.slug}-${variantKey}-${index}`,
        ariaLabel: `Пример решения (${variantLabel}): ${file.filename}`,
      }),
    )
    .join("");

  return `<h3 class="case-title">${inline(solution.title)}</h3>
    <div class="article-prose">
      ${solution.description.map((paragraph) => `<p>${inline(paragraph)}</p>`).join("")}
    </div>
    <div class="framework-row">
      <span class="framework-chip">${icon(variantKey === "plain" ? "code" : "spark", { size: 16 })}<span>${esc(solution.framework)}</span></span>
    </div>
    ${fileCards}
    <div class="issue-block">
      <h4>Почему это работает</h4>
      <ul class="issue-list">${renderSolutionPoints(solution.points)}</ul>
    </div>`;
}

export function renderPatternPage(data, page) {
  const root = "..";
  const counts = countsByCategory(data);
  const { category, subcategory } = page;
  const toc = [];

  if (page.pillars) {
    toc.push({ id: "principles", label: "Пять принципов" });
  }
  if (page.diagram) {
    toc.push({ id: "diagram", label: "Схема" });
  }
  toc.push(
    { id: "problem", label: "Проблема" },
    { id: "antipattern", label: "Антипаттерн" },
    { id: "solution", label: "Решение" },
    { id: "when", label: "Когда применять" },
    { id: "tradeoffs", label: "Компромиссы" },
    { id: "related", label: "Связанные материалы" },
  );

  const tocLinks = toc
    .map((item) => `<li><a href="#${item.id}" data-toc-link="${item.id}">${esc(item.label)}</a></li>`)
    .join("");

  const mobileToc = `<details class="mobile-toc">
    <summary>Содержание <span class="mobile-toc__meta">${page.readingTime} мин</span>${icon("chevron-down", { size: 18 })}</summary>
    <ol>${tocLinks}</ol>
  </details>`;

  const pillars = page.pillars
    ? `<section class="article-section article-section--pillars" id="principles" aria-labelledby="principles-title">
        ${sectionHead("SOLID", "Пять принципов", "principles")}
        <p class="article-section__lede">SOLID — это не список заклинаний, а пять вопросов, которые помогают заметить хрупкость кода до того, как она станет болью. Начните с обзора, затем разберите каждый принцип отдельно.</p>
        <div class="pillars-grid">
          ${page.pillars
            .map(
              (pillar) => `<a class="pillar theme-${categorySlugForPillar(pillar.slug)}" href="${rel(root, `patterns/${pillar.slug}.html`)}">
                <span class="pillar__letter">${esc(pillar.letter)}</span>
                <span class="pillar__copy">
                  <strong class="pillar__title">${esc(pillar.title)}</strong>
                  <span class="pillar__desc">${inline(pillar.description)}</span>
                </span>
                <span class="pillar__open">${icon("arrow-up-right", { size: 16 })}</span>
              </a>`,
            )
            .join("")}
        </div>
      </section>`
    : "";

  const symptoms = page.problem.symptoms
    .map((item) => `<li>${inline(item)}</li>`)
    .join("");

  const badIssues = page.bad.problems
    .map(
      (item) => `<li class="issue">
        <span class="issue__icon">${icon("x", { size: 18 })}</span>
        <div class="issue__body">
          <strong>${esc(item.title)}</strong>
          <p>${inline(item.text)}</p>
        </div>
      </li>`,
    )
    .join("");

  const relatedCards = page.relatedPages
    .map((related) => renderPatternCard(related, root, { kicker: related.category.shortTitle }))
    .join("");

  const prevNext = `<nav class="prev-next" aria-label="Соседние материалы раздела">
    ${
      page.previous
        ? `<a class="prev-next__link prev-next__link--prev" href="${rel(root, `patterns/${page.previous.slug}.html`)}">
      <span class="prev-next__label">${icon("arrow-left", { size: 15 })} Предыдущий разбор</span>
      <strong>${esc(page.previous.title)}</strong>
    </a>`
        : "<span></span>"
    }
    ${
      page.next
        ? `<a class="prev-next__link prev-next__link--next" href="${rel(root, `patterns/${page.next.slug}.html`)}">
      <span class="prev-next__label">Следующий разбор ${icon("arrow-right", { size: 15 })}</span>
      <strong>${esc(page.next.title)}</strong>
    </a>`
        : "<span></span>"
    }
  </nav>`;

  const content = `
    <article class="pattern-article">
      <header class="article-hero">
        <div class="container">
          ${renderBreadcrumbs(
            [
              { label: "Главная", href: "index.html" },
              { label: category.title, href: `categories/${category.slug}.html` },
              { label: page.title },
            ],
            root,
          )}
          <div class="article-hero__meta">
            <a class="category-badge" href="${rel(root, `categories/${category.slug}.html`)}">
              ${icon(category.icon, { size: 16 })}
              <span>${esc(category.title)}</span>
            </a>
            ${subcategory ? `<span class="article-hero__group">${esc(subcategory.title)}</span>` : ""}
            <span class="level-pill level-pill--${levelKey(page.level)}">${esc(page.level)}</span>
            ${page.plainSolution ? `<span class="article-hero__variants">${icon("code", { size: 15 })}<span>2 варианта кода</span></span>` : ""}
            <span class="article-hero__time">${icon("clock", { size: 15 })}<span>${page.readingTime} мин чтения</span></span>
          </div>
          <h1>${esc(page.title)}</h1>
          <p class="article-hero__lede">${inline(page.tagline)}</p>
          <div class="article-hero__foot">
            <div class="tag-list">${renderTagList(page.tags)}</div>
            <div class="article-actions">
              <button class="learn-button" type="button" data-learn-toggle data-learn-slug="${esc(page.slug)}" aria-pressed="false">
                ${icon("check", { size: 17 })}
                <span data-learn-label>Отметить изученным</span>
              </button>
              <button class="share-button" type="button" data-share>
                ${icon("link", { size: 17 })}
                <span>Скопировать ссылку</span>
              </button>
            </div>
          </div>
        </div>
      </header>

      <div class="container article-layout">
        <aside class="article-aside" aria-label="Навигация по странице">
          <div class="aside-card aside-card--toc">
            <p class="aside-label">На этой странице</p>
            <nav aria-label="Содержание страницы">
              <ol class="toc">${tocLinks}</ol>
            </nav>
          </div>
          <div class="aside-card aside-card--learn">
            <p class="aside-label">Прогресс</p>
            <p class="aside-status" data-learn-status>Материал ещё не отмечен</p>
            <p class="aside-note">Отметка сохраняется в вашем браузере и помогает собрать личный маршрут.</p>
            <a class="aside-link" href="${rel(root, `categories/${category.slug}.html`)}">
              Все материалы раздела ${icon("arrow-right", { size: 15 })}
            </a>
          </div>
        </aside>

        <div class="article-body">
          ${mobileToc}
          <div class="article-summary">
            ${page.summary.map((paragraph) => `<p>${inline(paragraph)}</p>`).join("")}
          </div>

          ${renderPatternDiagram(page)}

          ${pillars}

          <section class="article-section" id="problem" aria-labelledby="problem-title">
            ${sectionHead("01", "Проблема", "problem")}
            <div class="article-prose">
              ${page.problem.text.map((paragraph) => `<p>${inline(paragraph)}</p>`).join("")}
            </div>
            <div class="symptom-box">
              <h3>Как это проявляется</h3>
              <ul class="symptom-list">${symptoms}</ul>
            </div>
          </section>

          <section class="article-section" id="antipattern" aria-labelledby="antipattern-title">
            ${sectionHead("02", "Антипаттерн", "antipattern")}
            <h3 class="case-title">${inline(page.bad.title)}</h3>
            <p class="article-section__lede">${inline(page.bad.description)}</p>
            ${renderCodeCard({
              kind: "bad",
              label: "Плохо",
              filename: page.bad.filename,
              language: page.bad.language,
              code: page.bad.code,
              id: `code-${page.slug}-bad`,
              ariaLabel: `Антипаттерн: ${page.bad.filename}`,
            })}
            <div class="issue-block">
              <h4>Что здесь не так</h4>
              <ul class="issue-list">${badIssues}</ul>
            </div>
          </section>

          <section class="article-section" id="solution" aria-labelledby="solution-title">
            ${sectionHead("03", "Решение", "solution")}
            ${
              page.plainSolution
                ? `<p class="article-section__lede solution-intro">Один и тот же приём — в двух исполнениях: сначала на чистой Java, затем в Spring Boot.</p>
            <div class="solution-variants" data-variants>
              <div class="variant-tabs" role="tablist" aria-label="Варианты реализации">
                <button class="variant-tab" type="button" role="tab" id="variant-tab-plain" aria-selected="true" aria-controls="variant-panel-plain" tabindex="0" data-variant-tab="plain">
                  ${icon("code", { size: 16 })}<span>Без Spring</span>
                </button>
                <button class="variant-tab" type="button" role="tab" id="variant-tab-spring" aria-selected="false" aria-controls="variant-panel-spring" tabindex="-1" data-variant-tab="spring">
                  ${icon("spark", { size: 16 })}<span>Spring Boot</span>
                </button>
              </div>
              <div class="variant-panel" id="variant-panel-plain" role="tabpanel" aria-labelledby="variant-tab-plain" data-variant-panel="plain">
                ${renderSolutionBody(page.plainSolution, page, "plain", "Без Spring")}
              </div>
              <div class="variant-panel" id="variant-panel-spring" role="tabpanel" aria-labelledby="variant-tab-spring" data-variant-panel="spring" hidden>
                ${renderSolutionBody(page.solution, page, "spring", "Spring Boot")}
              </div>
            </div>`
                : renderSolutionBody(page.solution, page, "spring", "Spring Boot")
            }
          </section>

          <section class="article-section" id="when" aria-labelledby="when-title">
            ${sectionHead("04", "Когда применять", "when")}
            <div class="when-grid">
              <div class="when-card when-card--do">
                <h3>${icon("check", { size: 19 })} Применяйте, когда</h3>
                <ul>${page.whenToUse.map((item) => `<li>${inline(item)}</li>`).join("")}</ul>
              </div>
              <div class="when-card when-card--dont">
                <h3>${icon("minus", { size: 19 })} Не стоит, когда</h3>
                <ul>${page.whenNotToUse.map((item) => `<li>${inline(item)}</li>`).join("")}</ul>
              </div>
            </div>
          </section>

          <section class="article-section" id="tradeoffs" aria-labelledby="tradeoffs-title">
            ${sectionHead("05", "Компромиссы", "tradeoffs")}
            <div class="tradeoff-grid">
              <div class="tradeoff-card tradeoff-card--plus">
                <h3>Плюсы</h3>
                <ul>${page.pros.map((item) => `<li>${inline(item)}</li>`).join("")}</ul>
              </div>
              <div class="tradeoff-card tradeoff-card--minus">
                <h3>Минусы</h3>
                <ul>${page.cons.map((item) => `<li>${inline(item)}</li>`).join("")}</ul>
              </div>
            </div>
          </section>

          <section class="article-section article-section--related" id="related" aria-labelledby="related-title">
            ${sectionHead("06", "Связанные материалы", "related")}
            <div class="cards-grid cards-grid--related">${relatedCards}</div>
          </section>

          ${prevNext}
        </div>
      </div>
    </article>`;

  return renderLayout({
    title: `${page.title} — ${site.name}`,
    description: clampMeta(page.tagline),
    root,
    type: "article",
    pageType: "pattern",
    activeCategory: page.categorySlug,
    bodyClass: `theme-${page.categorySlug}`,
    content,
    totalPages: data.stats.total,
    countsByCategory: counts,
    withPrism: true,
    readingProgress: true,
  });
}

function guideBlockHeading(block, sectionTitle) {
  return block.title && block.title !== sectionTitle
    ? `<h3 class="guide-block__title">${inline(block.title)}</h3>`
    : "";
}

function renderGuideBlock(block, page, section, index) {
  const heading = guideBlockHeading(block, section.title);

  switch (block.type) {
    case "paragraphs":
      return `<div class="article-prose guide-prose">
        ${heading}
        ${block.items.map((item) => `<p>${inline(item)}</p>`).join("")}
      </div>`;

    case "bullets":
      return `<div class="guide-list-block">
        ${heading}
        <ul class="guide-list">${block.items.map((item) => `<li>${inline(item)}</li>`).join("")}</ul>
      </div>`;

    case "steps":
      return `<div class="guide-steps-block">
        ${heading}
        <ol class="guide-steps">${block.items
          .map(
            (item, stepIndex) => `<li class="guide-step">
              <span class="guide-step__num" aria-hidden="true">${pad(stepIndex + 1)}</span>
              <div class="guide-step__body">
                <strong>${inline(item.title)}</strong>
                <p>${inline(item.text)}</p>
              </div>
            </li>`,
          )
          .join("")}</ol>
      </div>`;

    case "table": {
      const tableLabel = block.title || block.caption || "Таблица";
      return `<div class="guide-table-block">
        ${heading}
        <div class="guide-table-wrap" role="region" aria-label="${esc(tableLabel)}" tabindex="0">
          <table class="guide-table">
            ${block.caption ? `<caption>${inline(block.caption)}</caption>` : ""}
            <thead>
              <tr>${block.columns.map((column) => `<th scope="col">${inline(column)}</th>`).join("")}</tr>
            </thead>
            <tbody>
              ${block.rows
                .map(
                  (row) =>
                    `<tr>${row.map((cell) => `<td>${inline(cell)}</td>`).join("")}</tr>`,
                )
                .join("")}
            </tbody>
          </table>
        </div>
      </div>`;
    }

    case "callout":
      return `<aside class="guide-callout guide-callout--${esc(block.tone)}" role="note">
        ${block.title ? `<strong class="guide-callout__title">${inline(block.title)}</strong>` : ""}
        <p>${inline(block.text)}</p>
      </aside>`;

    case "checklist":
      return `<div class="guide-checklist">
        ${heading}
        <ul class="guide-checklist__items">${block.items
          .map(
            (item) =>
              `<li><span class="guide-checklist__mark">${icon("check", { size: 16 })}</span><span>${inline(item)}</span></li>`,
          )
          .join("")}</ul>
      </div>`;

    case "terms":
      return `<div class="guide-terms">
        ${heading}
        <dl class="guide-terms__list">${block.items
          .map(
            (item) => `<div class="guide-term">
              <dt>${inline(item.term)}</dt>
              <dd>${inline(item.definition)}</dd>
            </div>`,
          )
          .join("")}</dl>
      </div>`;

    case "code":
      return `<div class="guide-code-block">
        ${heading}
        ${renderCodeCard({
          kind: "guide",
          label: block.label ?? "Шаблон",
          filename: block.filename,
          language: block.language,
          code: block.code,
          id: `code-${page.slug}-${section.id}-${index}`,
          ariaLabel: `${block.label ?? "Шаблон"}: ${block.filename}`,
        })}
      </div>`;

    default:
      return "";
  }
}

export function renderGuidePage(data, page) {
  const root = "..";
  const counts = countsByCategory(data);
  const { category, subcategory } = page;
  const toc = page.sections.map((section) => ({ id: section.id, label: section.title }));
  toc.push({ id: "related", label: "Связанные материалы" });

  const tocLinks = toc
    .map((item) => `<li><a href="#${esc(item.id)}" data-toc-link="${esc(item.id)}">${esc(item.label)}</a></li>`)
    .join("");

  const mobileToc = `<details class="mobile-toc">
    <summary>Содержание <span class="mobile-toc__meta">${page.readingTime} мин</span>${icon("chevron-down", { size: 18 })}</summary>
    <ol>${tocLinks}</ol>
  </details>`;

  const sectionsHtml = page.sections
    .map(
      (section, index) => `<section class="article-section article-section--guide" id="${esc(section.id)}" aria-labelledby="${esc(section.id)}-title">
        ${sectionHead(pad(index + 1), section.title, section.id)}
        ${section.lede ? `<p class="article-section__lede">${inline(section.lede)}</p>` : ""}
        ${section.blocks.map((block, blockIndex) => renderGuideBlock(block, page, section, blockIndex)).join("")}
      </section>`,
    )
    .join("");

  const relatedCards = page.relatedPages
    .map((related) => renderPatternCard(related, root, { kicker: related.category.shortTitle }))
    .join("");

  const prevNext = `<nav class="prev-next" aria-label="Соседние материалы раздела">
    ${
      page.previous
        ? `<a class="prev-next__link prev-next__link--prev" href="${rel(root, `patterns/${page.previous.slug}.html`)}">
      <span class="prev-next__label">${icon("arrow-left", { size: 15 })} Предыдущий материал</span>
      <strong>${esc(page.previous.title)}</strong>
    </a>`
        : "<span></span>"
    }
    ${
      page.next
        ? `<a class="prev-next__link prev-next__link--next" href="${rel(root, `patterns/${page.next.slug}.html`)}">
      <span class="prev-next__label">Следующий материал ${icon("arrow-right", { size: 15 })}</span>
      <strong>${esc(page.next.title)}</strong>
    </a>`
        : "<span></span>"
    }
  </nav>`;

  const hasCode = page.sections.some((section) =>
    section.blocks.some((block) => block.type === "code"),
  );

  const content = `
    <article class="pattern-article guide-article">
      <header class="article-hero">
        <div class="container">
          ${renderBreadcrumbs(
            [
              { label: "Главная", href: "index.html" },
              { label: category.title, href: `categories/${category.slug}.html` },
              { label: page.title },
            ],
            root,
          )}
          <div class="article-hero__meta">
            <a class="category-badge" href="${rel(root, `categories/${category.slug}.html`)}">
              ${icon(category.icon, { size: 16 })}
              <span>${esc(category.title)}</span>
            </a>
            ${subcategory ? `<span class="article-hero__group">${esc(subcategory.title)}</span>` : ""}
            <span class="level-pill level-pill--${levelKey(page.level)}">${esc(page.level)}</span>
            <span class="article-hero__time">${icon("clock", { size: 15 })}<span>${page.readingTime} мин чтения</span></span>
          </div>
          <h1>${esc(page.title)}</h1>
          <p class="article-hero__lede">${inline(page.tagline)}</p>
          <div class="article-hero__foot">
            <div class="tag-list">${renderTagList(page.tags)}</div>
            <div class="article-actions">
              <button class="learn-button" type="button" data-learn-toggle data-learn-slug="${esc(page.slug)}" aria-pressed="false">
                ${icon("check", { size: 17 })}
                <span data-learn-label>Отметить изученным</span>
              </button>
              <button class="share-button" type="button" data-share>
                ${icon("link", { size: 17 })}
                <span>Скопировать ссылку</span>
              </button>
            </div>
          </div>
        </div>
      </header>

      <div class="container article-layout">
        <aside class="article-aside" aria-label="Навигация по странице">
          <div class="aside-card aside-card--toc">
            <p class="aside-label">На этой странице</p>
            <nav aria-label="Содержание страницы">
              <ol class="toc">${tocLinks}</ol>
            </nav>
          </div>
          <div class="aside-card aside-card--learn">
            <p class="aside-label">Прогресс</p>
            <p class="aside-status" data-learn-status>Материал ещё не отмечен</p>
            <p class="aside-note">Отметка сохраняется в вашем браузере и помогает собрать личный маршрут.</p>
            <a class="aside-link" href="${rel(root, `categories/${category.slug}.html`)}">
              Все материалы раздела ${icon("arrow-right", { size: 15 })}
            </a>
          </div>
        </aside>

        <div class="article-body">
          ${mobileToc}
          <div class="article-summary">
            ${page.summary.map((paragraph) => `<p>${inline(paragraph)}</p>`).join("")}
          </div>

          ${sectionsHtml}

          <section class="article-section article-section--related" id="related" aria-labelledby="related-title">
            ${sectionHead(pad(page.sections.length + 1), "Связанные материалы", "related")}
            <div class="cards-grid cards-grid--related">${relatedCards}</div>
          </section>

          ${prevNext}
        </div>
      </div>
    </article>`;

  return renderLayout({
    title: `${page.title} — ${site.name}`,
    description: clampMeta(page.tagline),
    root,
    type: "article",
    pageType: "guide",
    activeCategory: page.categorySlug,
    bodyClass: `theme-${page.categorySlug}`,
    content,
    totalPages: data.stats.total,
    countsByCategory: counts,
    withPrism: hasCode,
    readingProgress: true,
  });
}

function categorySlugForPillar(slug) {
  const mapping = {
    "single-responsibility": "principles",
    "open-closed": "principles",
    "liskov-substitution": "principles",
    "interface-segregation": "principles",
    "dependency-inversion": "principles",
  };
  return mapping[slug] ?? "principles";
}

export function renderCatalog(data) {
  const root = "";
  const counts = countsByCategory(data);
  const pages = allPages(data);

  const filterChips = [
    `<button class="filter-chip is-active" type="button" data-filter-category="all" aria-pressed="true">Все <span>${data.stats.total}</span></button>`,
    ...categories.map(
      (category) =>
        `<button class="filter-chip theme-${category.slug}" type="button" data-filter-category="${esc(category.slug)}" aria-pressed="false">${esc(category.shortTitle)} <span>${counts.get(category.slug) ?? 0}</span></button>`,
    ),
  ].join("");

  const cards = pages
    .map((page) =>
      renderPatternCard(page, root, {
        kicker: page.subcategory
          ? `${page.category.shortTitle} · ${page.subcategory.title}`
          : page.category.shortTitle,
        searchText: page.searchText,
      }),
    )
    .join("");

  const content = `
    <section class="page-hero page-hero--catalog">
      <div class="container">
        ${renderBreadcrumbs(
          [
            { label: "Главная", href: "index.html" },
            { label: "Все материалы" },
          ],
          root,
        )}
        <div class="page-hero__copy">
          <p class="eyebrow"><span class="eyebrow__dot"></span>Каталог</p>
          <h1>Все материалы</h1>
          <p class="page-hero__lede">${esc(catalog.description)}</p>
          <div class="page-hero__meta">
            <span class="meta-pill">${materialCount(data.stats.total)}</span>
            <span class="meta-pill">${data.stats.gof} паттерна GoF</span>
            <span class="meta-pill">${data.stats.microservices} микросервисных</span>
            <span class="meta-pill">${data.stats.guides} для тимлида</span>
          </div>
        </div>
      </div>
    </section>

    <section class="catalog-progress-section" aria-label="Личный прогресс">
      <div class="container">
        <div class="catalog-progress">
          <div class="catalog-progress__head">
            <div>
              <span class="catalog-progress__label">Личный прогресс</span>
              <strong data-progress-label>Изучено 0 из ${data.stats.total}</strong>
            </div>
            <span class="catalog-progress__hint">Отметки хранятся локально в вашем браузере</span>
          </div>
          <div class="progress-track" role="progressbar" aria-label="Прогресс изучения" aria-valuemin="0" aria-valuemax="${data.stats.total}" aria-valuenow="0" data-progress-track><span data-progress-bar></span></div>
        </div>
      </div>
    </section>

    <div class="catalog-toolbar" data-catalog-toolbar>
      <div class="container">
        <div class="catalog-toolbar__row">
          <label class="catalog-search">
            ${icon("search", { size: 20 })}
            <input id="catalog-search" type="search" placeholder="Поиск: Saga, кэширование, SOLID…" autocomplete="off" spellcheck="false" data-catalog-search aria-label="Поиск по каталогу">
          </label>
          <button class="catalog-reset" type="button" data-catalog-reset hidden>Сбросить фильтры</button>
        </div>
        <div class="filter-chips" role="group" aria-label="Фильтр по категориям">
          ${filterChips}
        </div>
      </div>
    </div>

    <section class="catalog-content" data-catalog aria-label="Каталог материалов">
      <div class="container">
        <div class="catalog-meta">
          <p>Показано <span data-catalog-count>${data.stats.total}</span> из ${data.stats.total}</p>
          <p class="catalog-meta__hint">Сначала — принципы и классические паттерны, затем — архитектура, распределённые системы и практика тимлида.</p>
        </div>
        <h2 class="sr-only">Список материалов</h2>
        <div class="cards-grid cards-grid--catalog" data-catalog-grid>${cards}</div>
        <div class="empty-state" data-catalog-empty hidden>
          <span class="empty-state__icon">${icon("search", { size: 32 })}</span>
          <h2>Ничего не нашлось</h2>
          <p>Попробуйте другой запрос или сбросьте фильтры — в атласе ${materialCount(data.stats.total)}.</p>
          <button class="btn btn--ghost" type="button" data-catalog-reset>Сбросить фильтры</button>
        </div>
      </div>
    </section>`;

  return renderLayout({
    title: `${catalog.title} — ${site.name}`,
    description: clampMeta(catalog.description),
    root,
    type: "website",
    pageType: "catalog",
    content,
    totalPages: data.stats.total,
    countsByCategory: counts,
  });
}

export function renderNotFound(data) {
  const root = "";
  const counts = countsByCategory(data);
  const content = `
    <section class="not-found">
      <div class="container">
        <p class="eyebrow"><span class="eyebrow__dot"></span>Ошибка 404</p>
        <div class="not-found__grid">
          <div>
            <h1>Страница потерялась<br>между слоями.</h1>
            <p class="not-found__text">Возможно, ссылка устарела или в адресе опечатка. Зато весь атлас — ${materialCount(data.stats.total)} — на месте.</p>
            <div class="not-found__actions">
              <a class="btn btn--primary" href="${rel(root, "patterns.html")}">Все материалы ${icon("arrow-right", { size: 18 })}</a>
              <a class="btn btn--ghost" href="${rel(root, "index.html")}">На главную</a>
            </div>
            <button class="hero-search hero-search--small" type="button" data-search-open aria-haspopup="dialog">
              ${icon("search", { size: 19 })}
              <span>Найти материал или проблему</span>
              <kbd data-search-shortcut>⌘K</kbd>
            </button>
          </div>
          <div class="not-found__number" aria-hidden="true">404</div>
        </div>
      </div>
    </section>`;

  return renderLayout({
    title: `Страница не найдена — ${site.name}`,
    description: "Такой страницы нет. Вернитесь в атлас паттернов или воспользуйтесь поиском.",
    root,
    type: "website",
    pageType: "not-found",
    content,
    totalPages: data.stats.total,
    countsByCategory: counts,
    noindex: true,
  });
}
