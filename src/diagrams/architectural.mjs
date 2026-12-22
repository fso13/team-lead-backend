import { n, e, p, t } from "./helpers.mjs";

export const architecturalDiagrams = {
  "layered-architecture": {
    title: "Слои и направление зависимостей",
    caption:
      "Контроллер принимает HTTP и передаёт сервису DTO; сервис держит сценарий и границы транзакции, репозиторий — доступ к данным. Каждый слой знает только о следующем: `SQL` не протекает в транспорт, а правила — в шаблоны.",
    height: 432,
    panels: [
      p(104, 28, 612, 92, { label: "01 · Транспорт", tone: "tint" }),
      p(104, 136, 612, 92, { label: "02 · Бизнес-правила", tone: "tint" }),
      p(104, 244, 612, 92, { label: "03 · Доступ к данным", tone: "tint" }),
    ],
    nodes: [
      n("controller", 240, 52, 340, 56, "REST-контроллер", {
        subtitle: "HTTP · валидация DTO",
      }),
      n("service", 240, 160, 340, 56, "Сервис", {
        subtitle: "сценарий и границы транзакции",
        tone: "accent",
      }),
      n("repository", 240, 268, 340, 56, "Репозиторий", {
        subtitle: "интерфейс доступа к данным",
      }),
      n("db", 300, 358, 300, 50, "PostgreSQL", {
        tag: "хранилище",
        shape: "cylinder",
        tone: "muted",
      }),
      n("rule", 640, 354, 150, 52, "Только вниз", {
        subtitle: "между слоями",
        shape: "note",
      }),
    ],
    edges: [
      e("controller", "service", { label: "DTO", tone: "accent" }),
      e("service", "repository", { label: "доменные объекты" }),
      e("repository", "db", { label: "SQL / JPA", tone: "muted" }),
    ],
  },

  mvc: {
    title: "Контроллер, модель и представление",
    caption:
      "Контроллер принимает HTTP, складывает типизированные данные в модель и выбирает представление. `View` только отображает модель, а SQL и форматирование остаются за его пределами.",
    height: 432,
    nodes: [
      n("client", 28, 162, 150, 64, "Клиент", {
        tag: "браузер",
        tone: "muted",
      }),
      n("controller", 242, 66, 230, 86, "Контроллер", {
        tag: "HTTP",
        subtitle: "данные + выбор view",
        tone: "accent",
      }),
      n("model", 558, 38, 224, 86, "Модель", {
        tag: "Model",
        subtitle: "типизированные данные",
      }),
      n("view", 558, 194, 224, 86, "Представление", {
        tag: "View",
        subtitle: "Thymeleaf · только рендер",
      }),
      n("boundary", 242, 282, 256, 54, "Граница", {
        subtitle: "без SQL и HTML в контроллере",
        shape: "note",
      }),
    ],
    edges: [
      e("client", "controller", { label: "HTTP-запрос", labelDx: -18, labelDy: -20 }),
      e("controller", "model", { label: "кладёт данные", tone: "accent" }),
      e("controller", "view", { label: "выбор шаблона", tone: "muted" }),
      e("model", "view", { label: "данные" }),
      e("view", "client", {
        label: "HTML-ответ",
        tone: "good",
        style: "dashed",
        fromSide: "bottom",
        toSide: "bottom",
        via: [
          [670, 370],
          [103, 370],
        ],
      }),
    ],
  },

  repository: {
    title: "Порт в домене, адаптер в инфраструктуре",
    caption:
      "Сервис зависит от интерфейса `StockRepository`, объявленного в домене. JPA-адаптер реализует порт снаружи и сам преобразует строки БД в `StockItem`; для тестов подставляется in-memory реализация.",
    height: 432,
    panels: [
      p(24, 34, 464, 290, { label: "Домен", tone: "tint" }),
      p(544, 34, 248, 350, { label: "Инфраструктура", tone: "ghost", dashed: true }),
    ],
    nodes: [
      n("service", 48, 142, 160, 78, "Сервис остатков", {
        subtitle: "сценарий списания",
      }),
      n("repository", 284, 142, 190, 78, "StockRepository", {
        subtitle: "коллекция домена",
        tone: "core",
      }),
      n("item", 284, 52, 190, 54, "StockItem", {
        tag: "доменная запись",
        tone: "accent",
      }),
      n("jpa", 572, 84, 192, 72, "JpaStockRepository", {
        subtitle: "Spring Data + маппинг",
      }),
      n("db", 572, 188, 192, 52, "PostgreSQL", {
        tag: "хранилище",
        shape: "cylinder",
        tone: "muted",
      }),
      n("memory", 572, 274, 192, 68, "InMemoryRepository", {
        subtitle: "для тестов",
        tone: "muted",
      }),
      n("domain-note", 48, 248, 210, 44, "Домен не знает о JPA", {
        shape: "note",
      }),
    ],
    edges: [
      e("service", "repository", { label: "save / find", mono: true }),
      e("repository", "item", { label: "возвращает", tone: "accent" }),
      e("jpa", "repository", {
        label: "implements",
        mono: true,
        tone: "muted",
        style: "dashed",
      }),
      e("memory", "repository", {
        tone: "muted",
        style: "dashed",
      }),
      e("jpa", "db", { label: "SQL", tone: "muted" }),
    ],
  },

  "unit-of-work": {
    title: "Одна транзакция на несколько изменений",
    caption:
      "Сервис открывает Unit of Work, меняет два репозитория и фиксирует их вместе. При ошибке откатываются оба изменения: счёт и проводка не могут разойтись.",
    height: 424,
    panels: [
      p(86, 160, 648, 242, { label: "Одна транзакция", tone: "tint" }),
    ],
    nodes: [
      n("service", 50, 50, 180, 76, "Сервис перевода", {
        subtitle: "сценарий",
      }),
      n("uow", 305, 50, 220, 76, "Unit of Work", {
        tag: "границы транзакции",
        subtitle: "@Transactional",
        tone: "core",
      }),
      n("account", 120, 208, 210, 68, "AccountRepository", {
        subtitle: "списать средства",
      }),
      n("ledger", 390, 208, 210, 68, "LedgerRepository", {
        subtitle: "зачислить",
      }),
      n("db", 240, 330, 340, 58, "База данных", {
        subtitle: "изменения фиксируются вместе",
        shape: "cylinder",
        tone: "muted",
      }),
    ],
    edges: [
      e("service", "uow", { label: "перевод", tone: "accent" }),
      e("uow", "account", { label: "1 · изменить" }),
      e("uow", "ledger", { label: "2 · изменить" }),
      e("account", "db", { label: "SQL", tone: "muted" }),
      e("ledger", "db", { label: "SQL", tone: "muted" }),
    ],
  },

  "hexagonal-architecture": {
    title: "Домен в центре, адаптеры на периферии",
    caption:
      "Ядро объявляет входящие и исходящие порты. HTTP, планировщик и тесты входят в сценарии через входные порты, а сценарии обращаются к БД, событиям и внешним API только через выходные. Адаптеры знают о портах, ядро не знает об адаптерах.",
    height: 480,
    panels: [
      p(16, 66, 176, 380, {
        label: "Входящие адаптеры",
        tone: "ghost",
        dashed: true,
      }),
      p(250, 66, 320, 380, { shape: "hexVertical", tone: "tint" }),
      p(630, 66, 176, 380, {
        label: "Исходящие адаптеры",
        tone: "ghost",
        dashed: true,
      }),
    ],
    nodes: [
      n("core-label", 365, 90, 90, 28, "ЯДРО", {
        shape: "pill",
        tone: "accent",
      }),
      n("domain", 320, 150, 180, 66, "Домен", {
        subtitle: "сущности и правила",
        tone: "accent",
      }),
      n("use-cases", 310, 242, 200, 68, "Сценарии", {
        subtitle: "use cases",
        tone: "core",
      }),

      n("http", 28, 113, 148, 64, "HTTP-контроллер", {
        subtitle: "REST-вход",
      }),
      n("scheduler", 28, 203, 148, 64, "Scheduler", {
        subtitle: "запуск по времени",
      }),
      n("tests", 28, 293, 148, 64, "CLI / тесты", {
        subtitle: "сценарии без Spring",
      }),

      n("http-port", 205, 132, 100, 26, "HTTP", {
        shape: "pill",
        tone: "accent",
      }),
      n("cli-port", 205, 222, 100, 26, "CLI", {
        shape: "pill",
        tone: "accent",
      }),
      n("test-port", 205, 312, 100, 26, "TEST", {
        shape: "pill",
        tone: "accent",
      }),

      n("repo-port", 515, 132, 100, 26, "Repo", {
        shape: "pill",
        tone: "accent",
      }),
      n("events-port", 515, 222, 100, 26, "Events", {
        shape: "pill",
        tone: "accent",
      }),
      n("payments-port", 515, 312, 100, 26, "Payments", {
        shape: "pill",
        tone: "accent",
      }),

      n("jpa", 646, 113, 142, 64, "JPA-репозиторий", {
        subtitle: "StockItem ↔ SQL",
      }),
      n("kafka", 646, 203, 142, 64, "Kafka-адаптер", {
        subtitle: "события",
      }),
      n("payment", 646, 293, 142, 64, "Payment API", {
        subtitle: "внешний HTTP",
      }),
    ],
    edges: [
      e("http", "http-port", { tone: "accent" }),
      e("scheduler", "cli-port", { tone: "accent" }),
      e("tests", "test-port", { tone: "accent" }),
      e("repo-port", "jpa", { tone: "accent" }),
      e("events-port", "kafka", { tone: "accent" }),
      e("payments-port", "payment", { tone: "accent" }),
    ],
  },

  "clean-architecture": {
    title: "Зависимости направлены к центру",
    caption:
      "Сущности не знают о сценариях, сценарии — о контроллерах и шлюзах, а адаптеры — о фреймворках. Код снаружи может знать о внутреннем слое, но не наоборот: направление зависимостей задаёт правило, а не расположение файлов.",
    height: 480,
    panels: [
      p(30, 40, 600, 400, { shape: "ellipse", tone: "paper" }),
      p(104, 94, 452, 292, { shape: "ellipse", tone: "tint" }),
      p(176, 140, 308, 200, { shape: "ellipse", tone: "accent" }),
      p(250, 188, 160, 104, { shape: "ellipse", tone: "ink" }),
    ],
    nodes: [
      n("rule-note", 650, 170, 150, 64, "Зависимости", {
        subtitle: "только внутрь",
        shape: "note",
      }),
    ],
    texts: [
      t(330, 71, "Фреймворки и драйверы", { size: 12, weight: 700 }),
      t(330, 87, "Spring · HTTP · JPA", { size: 9.5, tone: "muted" }),
      t(330, 121, "Интерфейсные адаптеры", { size: 11.5, weight: 700 }),
      t(330, 136, "Controllers · Gateways", { size: 9.5, tone: "muted" }),
      t(330, 168, "Сценарии использования", { size: 11.5, weight: 700, tone: "accent" }),
      t(330, 183, "Application services", { size: 9.5, tone: "muted" }),
      t(330, 237, "Сущности", { size: 13.5, weight: 700, tone: "light" }),
      t(330, 255, "Domain models", { size: 9.5, tone: "light" }),
    ],
  },
};
