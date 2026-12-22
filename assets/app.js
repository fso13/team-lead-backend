(() => {
  "use strict";

  const root = document.documentElement.dataset.root || "";
  const withRoot = (path) => (root ? `${root}/${path}` : path);
  const normalize = (value) =>
    String(value ?? "")
      .toLowerCase()
      .replace(/ё/g, "е")
      .replace(/\s+/g, " ")
      .trim();

  const $ = (selector, scope = document) => scope.querySelector(selector);
  const $$ = (selector, scope = document) => Array.from(scope.querySelectorAll(selector));

  const index = Array.isArray(window.__ATLAS_INDEX__) ? window.__ATLAS_INDEX__ : [];
  const knownSlugs = new Set(index.map((item) => item.slug));

  /* ---------- Уведомления ---------- */

  const toast = $("[data-toast]");
  let toastTimer = null;

  function showToast(message) {
    if (!toast) return;
    toast.textContent = message;
    toast.classList.add("is-visible");
    window.clearTimeout(toastTimer);
    toastTimer = window.setTimeout(() => {
      toast.classList.remove("is-visible");
    }, 2300);
  }

  async function copyText(text) {
    try {
      if (navigator.clipboard && window.isSecureContext) {
        await navigator.clipboard.writeText(text);
        return true;
      }
    } catch {
      // Пробуем запасной путь ниже.
    }

    try {
      const field = document.createElement("textarea");
      field.value = text;
      field.setAttribute("readonly", "");
      field.style.position = "fixed";
      field.style.top = "-1000px";
      field.style.opacity = "0";
      document.body.appendChild(field);
      field.select();
      const copied = document.execCommand("copy");
      field.remove();
      return copied;
    } catch {
      return false;
    }
  }

  /* ---------- Личный прогресс ---------- */

  const storageKey = "pattern-atlas:learned";
  let learned = new Set();

  try {
    const stored = JSON.parse(window.localStorage.getItem(storageKey) || "[]");
    if (Array.isArray(stored)) {
      learned = new Set(stored.filter((item) => typeof item === "string"));
    }
  } catch {
    // В приватном режиме или при отключённом localStorage просто работаем без сохранения.
  }

  function saveLearned() {
    try {
      window.localStorage.setItem(storageKey, JSON.stringify(Array.from(learned)));
    } catch {
      // Сохранение недоступно — прогресс останется в памяти вкладки.
    }
  }

  function updateLearnedUi() {
    $$("[data-learn-toggle]").forEach((button) => {
      const slug = button.dataset.learnSlug;
      if (!slug) return;
      const isLearned = learned.has(slug);
      button.setAttribute("aria-pressed", String(isLearned));
      const label = $("[data-learn-label]", button);
      if (label) label.textContent = isLearned ? "Изучено" : "Отметить изученным";
      button.title = isLearned ? "Снять отметку" : "Отметить материал как изученный";
    });

    $$(".pattern-card[data-slug]").forEach((card) => {
      card.classList.toggle("is-learned", learned.has(card.dataset.slug));
    });

    const status = $("[data-learn-status]");
    if (status) {
      const toggle = $("[data-learn-toggle]");
      if (toggle?.dataset.learnSlug) {
        status.textContent = learned.has(toggle.dataset.learnSlug)
          ? "Материал изучен"
          : "Материал ещё не отмечен";
      }
    }

    const progressLabel = $("[data-progress-label]");
    const progressBar = $("[data-progress-bar]");
    const progressTrack = $("[data-progress-track]");
    if (progressLabel || progressBar) {
      const total = index.length > 0 ? index.length : $$(".pattern-card[data-slug]").length;
      const done = Array.from(learned).filter((slug) => knownSlugs.size === 0 || knownSlugs.has(slug)).length;
      if (progressLabel) progressLabel.textContent = `Изучено ${Math.min(done, total)} из ${total}`;
      if (progressBar) {
        const percent = total > 0 ? Math.round((Math.min(done, total) / total) * 100) : 0;
        progressBar.style.width = `${percent}%`;
      }
      if (progressTrack) {
        progressTrack.setAttribute("aria-valuenow", String(Math.min(done, total)));
        progressTrack.setAttribute("aria-valuemax", String(total));
      }
    }
  }

  $$("[data-learn-toggle]").forEach((button) => {
    button.addEventListener("click", () => {
      const slug = button.dataset.learnSlug;
      if (!slug) return;
      const willLearn = !learned.has(slug);
      if (willLearn) learned.add(slug);
      else learned.delete(slug);
      saveLearned();
      updateLearnedUi();
      showToast(willLearn ? "Материал отмечен как изученный" : "Отметка снята");
    });
  });

  /* ---------- Кнопки копирования ---------- */

  $$("[data-copy]").forEach((button) => {
    button.addEventListener("click", async () => {
      const id = button.dataset.copy;
      const code = id ? document.getElementById(id) : null;
      if (!code) {
        showToast("Не удалось найти код");
        return;
      }
      const copied = await copyText(code.innerText);
      showToast(copied ? "Код скопирован" : "Не удалось скопировать код");
    });
  });

  $$("[data-share]").forEach((button) => {
    button.addEventListener("click", async () => {
      const copied = await copyText(window.location.href);
      showToast(copied ? "Ссылка на материал скопирована" : "Не удалось скопировать ссылку");
    });
  });

  /* ---------- Поиск ---------- */

  const searchDialog = $("[data-search-dialog]");
  const searchInput = $("[data-search-input]");
  const searchResults = $("[data-search-results]");
  const searchHint = $("[data-search-hint]");
  const searchAll = $("[data-search-all]");
  const searchTriggers = $$("[data-search-open]");

  function plural(count, one, few, many) {
    const mod10 = count % 10;
    const mod100 = count % 100;
    if (mod10 === 1 && mod100 !== 11) return one;
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
    return many;
  }

  function searchByQuery(query) {
    const q = normalize(query);
    if (!q) {
      const featured = index.filter((item) => item.featured);
      return { entries: featured, total: featured.length, query: "" };
    }

    const tokens = q.split(/\s+/).filter(Boolean);
    const scored = [];

    for (const entry of index) {
      const title = normalize(entry.title);
      const category = normalize(entry.categoryTitle);
      const subcategory = normalize(entry.subcategoryTitle || "");
      const tags = entry.tags.map(normalize).join(" ");
      const tagline = normalize(entry.tagline);
      const summary = normalize(entry.summary);
      const details = normalize(entry.searchText || "");
      const searchable = [title, category, subcategory, tags, tagline, summary, normalize(entry.level), details].join(" ");

      if (!tokens.every((token) => searchable.includes(token))) continue;

      let score = 0;
      if (title === q) score += 120;
      else if (title.startsWith(q)) score += 70;
      else if (title.includes(q)) score += 45;

      for (const token of tokens) {
        if (title.includes(token)) score += 18;
        if (tags.includes(token)) score += 12;
        if (tagline.includes(token)) score += 6;
        if (summary.includes(token)) score += 2;
        if (details.includes(token)) score += 1;
        if (category.includes(token) || subcategory.includes(token)) score += 3;
      }
      if (entry.featured) score += 1;

      scored.push({ entry, score });
    }

    scored.sort((a, b) => b.score - a.score || a.entry.title.localeCompare(b.entry.title, "ru"));
    const entries = scored.map((item) => item.entry);
    return { entries, total: entries.length, query: q };
  }

  function resultLink(entry) {
    const link = document.createElement("a");
    link.className = "search-result";
    link.href = withRoot(entry.url);

    const meta = document.createElement("span");
    meta.className = "search-result__meta";

    const category = document.createElement("span");
    category.className = "search-result__cat";
    category.textContent = entry.subcategoryTitle
      ? `${entry.categoryTitle} · ${entry.subcategoryTitle}`
      : entry.categoryTitle;
    meta.append(category);

    const level = document.createElement("span");
    level.textContent = entry.level;
    meta.append(level);

    const title = document.createElement("strong");
    title.className = "search-result__title";
    title.textContent = entry.title;

    const tagline = document.createElement("span");
    tagline.className = "search-result__tagline";
    tagline.textContent = entry.tagline;

    link.append(meta, title, tagline);
    return link;
  }

  function emptySearch(query) {
    const box = document.createElement("div");
    box.className = "search-empty";
    const title = document.createElement("strong");
    title.textContent = "Ничего не нашлось";
    title.style.display = "block";
    title.style.color = "var(--ink)";
    title.style.fontFamily = "var(--font-display)";
    title.style.fontSize = "1.2rem";
    title.style.fontWeight = "600";
    title.style.marginBottom = "5px";
    const text = document.createElement("span");
    text.textContent = query
      ? `По запросу «${query}» ничего нет. Попробуйте другое слово или откройте все материалы.`
      : "Пока нет материалов для поиска.";
    box.append(title, text);
    return box;
  }

  function renderSearch() {
    if (!searchResults || !searchInput || !searchHint) return;

    const query = searchInput.value.trim();
    const result = searchByQuery(query);
    searchResults.replaceChildren();

    if (result.total === 0) {
      searchResults.append(emptySearch(query));
      searchHint.textContent = query ? `По запросу «${query}» ничего не найдено.` : "Пока нет материалов для поиска.";
      if (searchAll) searchAll.href = query
        ? `${withRoot("patterns.html")}?q=${encodeURIComponent(query)}`
        : withRoot("patterns.html");
      return;
    }

    const label = document.createElement("div");
    label.className = "search-results__label";
    label.textContent = query
      ? `Найдено ${result.total} ${plural(result.total, "материал", "материала", "материалов")}`
      : "Популярные материалы";
    searchResults.append(label);

    for (const entry of result.entries.slice(0, 8)) {
      searchResults.append(resultLink(entry));
    }

    searchHint.textContent = query
      ? "Выберите подходящий материал или уточните запрос."
      : "Начните вводить запрос — или посмотрите популярные материалы.";

    if (searchAll) {
      searchAll.href = query
        ? `${withRoot("patterns.html")}?q=${encodeURIComponent(query)}`
        : withRoot("patterns.html");
    }
  }

  function syncBodyLock() {
    const menuOpen = Boolean(menu && !menu.hidden);
    const dialogOpen = Boolean(searchDialog?.open);
    document.body.classList.toggle("has-modal", menuOpen || dialogOpen);
  }

  function openSearch(trigger) {
    if (!searchDialog) return;
    const menuWasOpen = Boolean(menu && !menu.hidden);
    if (menuWasOpen) closeMenu({ restoreFocus: false });
    if (menuWasOpen || trigger?.closest?.("[data-menu]")) {
      const fallback = $(".search-trigger");
      fallback?.focus({ preventScroll: true });
    }
    if (typeof searchDialog.showModal === "function") {
      searchDialog.showModal();
    } else {
      searchDialog.setAttribute("open", "");
    }
    syncBodyLock();
    if (searchInput) {
      searchInput.value = "";
      renderSearch();
      window.requestAnimationFrame(() => searchInput.focus());
    }
  }

  function closeSearch() {
    if (!searchDialog) return;
    if (typeof searchDialog.close === "function" && searchDialog.open) {
      searchDialog.close();
    } else {
      searchDialog.removeAttribute("open");
    }
    syncBodyLock();
  }

  if (searchDialog) {
    searchTriggers.forEach((trigger) => {
      trigger.addEventListener("click", () => openSearch(trigger));
    });

    $$("[data-search-close]", searchDialog).forEach((button) => {
      button.addEventListener("click", closeSearch);
    });

    searchDialog.addEventListener("click", (event) => {
      if (event.target === searchDialog) closeSearch();
    });

    searchDialog.addEventListener("close", () => {
      syncBodyLock();
    });

    searchInput?.addEventListener("input", renderSearch);

    searchInput?.addEventListener("keydown", (event) => {
      if (event.key === "Enter") {
        const first = $(".search-result", searchResults);
        if (first) {
          event.preventDefault();
          first.click();
        }
      }
      if (event.key === "ArrowDown") {
        const first = $(".search-result", searchResults);
        if (first) {
          event.preventDefault();
          first.focus();
        }
      }
    });

    searchResults?.addEventListener("keydown", (event) => {
      const links = $$(".search-result", searchResults);
      const current = links.indexOf(document.activeElement);
      if (current < 0) return;

      if (event.key === "ArrowDown") {
        event.preventDefault();
        (links[current + 1] || links[0]).focus();
      } else if (event.key === "ArrowUp") {
        event.preventDefault();
        if (current === 0) {
          searchInput?.focus();
        } else {
          links[current - 1].focus();
        }
      } else if (event.key === "Home") {
        event.preventDefault();
        links[0].focus();
      } else if (event.key === "End") {
        event.preventDefault();
        links[links.length - 1].focus();
      }
    });

    document.addEventListener("keydown", (event) => {
      if ((event.metaKey || event.ctrlKey) && event.key.toLowerCase() === "k") {
        event.preventDefault();
        if (searchDialog.open) {
          searchInput?.focus();
        } else {
          openSearch();
        }
      }
    });

    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && searchDialog.open) {
        event.preventDefault();
        closeSearch();
      }
    });

    searchDialog.addEventListener("cancel", (event) => {
      event.preventDefault();
      closeSearch();
    });
  }

  const isMac = /mac|iphone|ipad|ipod/i.test(
    navigator.userAgentData?.platform || navigator.platform || navigator.userAgent || "",
  );
  const shortcutLabel = isMac ? "⌘K" : "Ctrl K";
  $$("[data-search-shortcut]").forEach((element) => {
    element.textContent = shortcutLabel;
  });
  $$(".search-trigger").forEach((trigger) => {
    trigger.setAttribute("aria-label", `Поиск, ${shortcutLabel}`);
  });

  /* ---------- Мобильное меню ---------- */

  const menu = $("[data-menu]");
  const menuToggle = $("[data-menu-toggle]");
  const menuPanel = $(".mobile-menu__panel", menu || document);
  const pageHeader = $("[data-header]");
  const pageMain = $("#main");
  const pageFooter = $(".site-footer");
  let menuOpener = null;

  function setBackgroundInert(value) {
    if (pageHeader) pageHeader.inert = value;
    if (pageMain) pageMain.inert = value;
    if (pageFooter) pageFooter.inert = value;
  }

  function focusableIn(scope) {
    if (!scope) return [];
    return $$(
      'a[href], button:not([disabled]), input:not([disabled]), select:not([disabled]), textarea:not([disabled]), [tabindex]:not([tabindex="-1"])',
      scope,
    ).filter((element) => !element.hidden && element.getClientRects().length > 0);
  }

  function openMenu() {
    if (!menu || !menuPanel) return;
    if (searchDialog?.open) closeSearch();
    menuOpener = document.activeElement instanceof HTMLElement ? document.activeElement : menuToggle;
    menu.hidden = false;
    menuToggle?.setAttribute("aria-expanded", "true");
    setBackgroundInert(true);
    syncBodyLock();
    const closeButton = $(".mobile-menu__head .icon-button", menuPanel);
    window.requestAnimationFrame(() => closeButton?.focus());
  }

  function closeMenu({ restoreFocus = true } = {}) {
    if (!menu || menu.hidden) return;
    menu.hidden = true;
    menuToggle?.setAttribute("aria-expanded", "false");
    setBackgroundInert(false);
    syncBodyLock();
    if (restoreFocus && menuOpener instanceof HTMLElement) menuOpener.focus();
  }

  if (menu) {
    menuToggle?.addEventListener("click", () => {
      if (menu.hidden) openMenu();
      else closeMenu();
    });

    $$("[data-menu-close]").forEach((element) => {
      element.addEventListener("click", () => closeMenu());
    });

    menuPanel?.addEventListener("keydown", (event) => {
      if (event.key !== "Tab") return;
      const items = focusableIn(menuPanel);
      if (items.length === 0) return;
      const first = items[0];
      const last = items[items.length - 1];
      if (event.shiftKey && document.activeElement === first) {
        event.preventDefault();
        last.focus();
      } else if (!event.shiftKey && document.activeElement === last) {
        event.preventDefault();
        first.focus();
      }
    });

    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && !menu.hidden) {
        event.preventDefault();
        closeMenu();
      }
    });

    window.addEventListener("resize", () => {
      if (window.innerWidth > 1160 && !menu.hidden) closeMenu({ restoreFocus: false });
    });
  }

  /* ---------- Каталог ---------- */

  const catalog = $("[data-catalog]");
  if (catalog) {
    const catalogSearch = $("[data-catalog-search]");
    const filterButtons = $$("[data-filter-category]");
    const catalogCards = $$(".pattern-card[data-slug]", catalog);
    const catalogCount = $("[data-catalog-count]");
    const emptyState = $("[data-catalog-empty]");
    const resetButtons = $$("[data-catalog-reset]");
    const validCategories = new Set(index.map((item) => item.category));
    let activeCategory = "all";

    function readCatalogParams() {
      const parameters = new URLSearchParams(window.location.search);
      const q = parameters.get("q") || "";
      const category = parameters.get("category") || "all";
      return {
        q,
        category: category === "all" || validCategories.has(category) ? category : "all",
      };
    }

    function writeCatalogParams() {
      try {
        const url = new URL(window.location.href);
        if (catalogSearch?.value.trim()) url.searchParams.set("q", catalogSearch.value.trim());
        else url.searchParams.delete("q");
        if (activeCategory !== "all") url.searchParams.set("category", activeCategory);
        else url.searchParams.delete("category");
        window.history.replaceState({}, "", url);
      } catch {
        // URL можно не обновлять; фильтрация от этого не зависит.
      }
    }

    function applyCatalogFilters() {
      const query = normalize(catalogSearch?.value || "");
      const tokens = query.split(/\s+/).filter(Boolean);
      let visible = 0;

      for (const card of catalogCards) {
        const categoryMatch = activeCategory === "all" || card.dataset.category === activeCategory;
        const searchable = card.dataset.search || "";
        const queryMatch = tokens.every((token) => searchable.includes(token));
        const show = categoryMatch && queryMatch;
        card.hidden = !show;
        if (show) visible += 1;
      }

      if (catalogCount) catalogCount.textContent = String(visible);
      if (emptyState) emptyState.hidden = visible !== 0;

      const hasFilters = Boolean(query) || activeCategory !== "all";
      resetButtons.forEach((button) => {
        button.hidden = !hasFilters;
      });

      filterButtons.forEach((button) => {
        const isActive = (button.dataset.filterCategory || "all") === activeCategory;
        button.classList.toggle("is-active", isActive);
        button.setAttribute("aria-pressed", String(isActive));
      });

      writeCatalogParams();
    }

    function setActiveCategory(category) {
      // Категории, которых нет в индексе, игнорируем.
      if (category !== "all" && !validCategories.has(category)) return;
      activeCategory = category;
      applyCatalogFilters();
    }

    function resetCatalog() {
      if (catalogSearch) catalogSearch.value = "";
      activeCategory = "all";
      applyCatalogFilters();
    }

    filterButtons.forEach((button) => {
      button.addEventListener("click", () => setActiveCategory(button.dataset.filterCategory || "all"));
    });

    resetButtons.forEach((button) => {
      button.addEventListener("click", resetCatalog);
    });

    catalogSearch?.addEventListener("input", applyCatalogFilters);
    catalogSearch?.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && catalogSearch.value) {
        event.preventDefault();
        catalogSearch.value = "";
        applyCatalogFilters();
      }
    });

    const initial = readCatalogParams();
    activeCategory = initial.category;
    if (catalogSearch) catalogSearch.value = initial.q;
    applyCatalogFilters();
  }

  /* ---------- Скроллспай, прогресс чтения и шапка ---------- */

  const tocLinks = $$("[data-toc-link]");
  const tocSections = [];

  if (tocLinks.length > 0) {
    for (const link of tocLinks) {
      const id = link.dataset.tocLink;
      if (!id) continue;
      const section = document.getElementById(id);
      if (section && !tocSections.includes(section)) tocSections.push(section);
    }
  }

  const readingProgress = $("[data-reading-progress]");
  let scrollTick = false;

  function updateScrollUi() {
    scrollTick = false;

    if (pageHeader) pageHeader.classList.toggle("is-scrolled", window.scrollY > 8);

    if (readingProgress) {
      const doc = document.documentElement;
      const max = doc.scrollHeight - window.innerHeight;
      const ratio = max > 0 ? Math.min(1, Math.max(0, window.scrollY / max)) : 0;
      const bar = readingProgress.querySelector("span");
      if (bar) bar.style.width = `${ratio * 100}%`;
    }

    if (tocSections.length > 0) {
      const threshold = (pageHeader?.offsetHeight || 0) + 100;
      let activeId = tocSections[0].id;
      for (const section of tocSections) {
        if (section.getBoundingClientRect().top <= threshold) activeId = section.id;
      }
      tocLinks.forEach((link) => {
        const isActive = link.dataset.tocLink === activeId;
        link.classList.toggle("is-active", isActive);
        if (isActive) link.setAttribute("aria-current", "location");
        else link.removeAttribute("aria-current");
      });
    }
  }

  function onScroll() {
    if (scrollTick) return;
    scrollTick = true;
    window.requestAnimationFrame(updateScrollUi);
  }

  window.addEventListener("scroll", onScroll, { passive: true });
  window.addEventListener("resize", onScroll);

  $$(".mobile-toc a").forEach((link) => {
    link.addEventListener("click", () => {
      link.closest("details")?.removeAttribute("open");
    });
  });

  /* ---------- Варианты решения: без Spring / Spring Boot ---------- */

  function initSolutionVariants() {
    $$("[data-variants]").forEach((root) => {
      const tabs = $$('[role="tab"]', root);
      const panels = $$('[role="tabpanel"]', root);
      if (tabs.length === 0 || panels.length === 0) return;

      function activate(tab, focus = false) {
        tabs.forEach((item) => {
          const active = item === tab;
          item.setAttribute("aria-selected", String(active));
          item.tabIndex = active ? 0 : -1;
        });
        panels.forEach((panel) => {
          panel.hidden = panel.dataset.variantPanel !== tab.dataset.variantTab;
        });
        if (focus) tab.focus();
      }

      const initialTab = tabs.find((tab) => tab.getAttribute("aria-selected") === "true") ?? tabs[0];
      activate(initialTab);

      tabs.forEach((tab, index) => {
        tab.addEventListener("click", () => activate(tab));
        tab.addEventListener("keydown", (event) => {
          let nextIndex = null;
          if (event.key === "ArrowRight") nextIndex = (index + 1) % tabs.length;
          else if (event.key === "ArrowLeft") nextIndex = (index - 1 + tabs.length) % tabs.length;
          else if (event.key === "Home") nextIndex = 0;
          else if (event.key === "End") nextIndex = tabs.length - 1;
          if (nextIndex === null) return;
          event.preventDefault();
          activate(tabs[nextIndex], true);
        });
      });
    });
  }

  initSolutionVariants();

  updateScrollUi();
  updateLearnedUi();

  // Подсветка Prism запускается своим обработчиком DOMContentLoaded;
  // этот скрипт загружается с defer и выполняется после него.
})();
