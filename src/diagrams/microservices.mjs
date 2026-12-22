import { n, e, p } from "./helpers.mjs";

export const microservicesDiagrams = {
  "api-gateway": {
    title: "Один вход для всех клиентов",
    caption:
      "Шлюз принимает HTTPS, проверяет JWT и маршрутизирует запрос по префиксу. Каталог, заказы и клиенты не знают внешних адресов и не повторяют аутентификацию; внутренние адреса остаются скрыты.",
    height: 358,
    nodes: [
      n("clients", 28, 152, 160, 66, "Web / Mobile", { tag: "клиенты", tone: "muted" }),
      n("gateway", 248, 118, 240, 118, "API Gateway", {
        tag: "JWT · маршруты",
        subtitle: "StripPrefix · rate limit",
        tone: "core",
      }),
      n("catalog", 560, 34, 230, 64, "Каталог", { tag: "сервис" }),
      n("orders", 560, 128, 230, 64, "Заказы", { tag: "сервис" }),
      n("customers", 560, 222, 230, 64, "Клиенты", { tag: "сервис" }),
    ],
    edges: [
      e("clients", "gateway", { label: "HTTPS", tone: "accent" }),
      e("gateway", "catalog"),
      e("gateway", "orders"),
      e("gateway", "customers"),
    ],
  },

  bff: {
    title: "Отдельный backend под каждый экран",
    caption:
      "У веб-кабинета и мобильного приложения разные экраны и контракты. Каждый BFF собирает свой ответ из общих сервисов, ограничивает вызовы по времени и не тащит чужой формат данных в клиент.",
    height: 382,
    nodes: [
      n("web", 28, 42, 160, 62, "Web-клиент", { tag: "десктоп", tone: "muted" }),
      n("mobile", 28, 272, 160, 62, "Mobile-клиент", { tag: "приложение", tone: "muted" }),
      n("web-bff", 250, 24, 200, 92, "WebDashboardBff", {
        tag: "BFF",
        subtitle: "контракт под экран",
        tone: "core",
      }),
      n("mobile-bff", 250, 254, 200, 92, "MobileDashboardBff", {
        tag: "BFF",
        subtitle: "свой контракт",
        tone: "core",
      }),
      n("services", 548, 130, 222, 116, "Общие сервисы", {
        tag: "accounts · operations",
        subtitle: "источники данных для обоих BFF",
      }),
    ],
    edges: [
      e("web", "web-bff", { tone: "accent" }),
      e("mobile", "mobile-bff", { tone: "accent" }),
      e("web-bff", "services", { label: "свой контракт" }),
      e("mobile-bff", "services", { label: "свой контракт" }),
    ],
  },

  "service-discovery": {
    title: "Сервисы находят друг друга по имени",
    caption:
      "Экземпляры регистрируются в Eureka и продлевают heartbeat. Потребитель получает список по логическому имени `inventory`, а LoadBalancer выбирает один экземпляр; количество реплик и адреса меняются незаметно.",
    height: 372,
    nodes: [
      n("consumer", 28, 148, 180, 76, "OrderService", {
        tag: "потребитель",
        subtitle: "Feign: inventory",
      }),
      n("registry", 258, 120, 220, 106, "Eureka Server", {
        tag: "реестр",
        subtitle: "регистрация · heartbeat",
        tone: "core",
      }),
      n("inv1", 550, 38, 222, 62, "inventory-1", { tag: "instance" }),
      n("inv2", 550, 138, 222, 62, "inventory-2", { tag: "instance" }),
      n("inv3", 550, 238, 222, 62, "inventory-3", { tag: "instance" }),
      n("note", 258, 270, 220, 54, "LoadBalancer выбирает экземпляр", {
        shape: "note",
      }),
    ],
    edges: [
      e("consumer", "registry", { label: "lookup", mono: true, tone: "accent" }),
      e("registry", "inv1", { arrow: "both", tone: "muted" }),
      e("registry", "inv2", { arrow: "both", tone: "muted" }),
      e("registry", "inv3", { arrow: "both", tone: "muted" }),
    ],
  },

  "api-composition": {
    title: "Экран собирается из трёх сервисов",
    caption:
      "Композитор не владеет данными: он параллельно вызывает три источника и собирает страницу объявления. Таймауты и частичный ответ не дают одному медленному сервису утащить весь экран.",
    height: 360,
    nodes: [
      n("page", 28, 148, 160, 70, "Страница объявления", { tag: "экран", tone: "muted" }),
      n("composer", 238, 128, 230, 104, "PropertyDetailsComposer", {
        tag: "композитор",
        subtitle: "Mono.zip · параллельно",
        tone: "core",
      }),
      n("property", 540, 30, 230, 62, "PropertyService", { tag: "данные объекта" }),
      n("history", 540, 112, 230, 62, "PriceHistoryService", { tag: "история цен" }),
      n("mortgage", 540, 194, 230, 62, "MortgageService", { tag: "ипотечные предложения" }),
      n("partial", 238, 280, 230, 50, "Частичный ответ", {
        subtitle: "ошибка → available = false",
        shape: "note",
      }),
    ],
    edges: [
      e("page", "composer", { label: "запрос", tone: "accent" }),
      e("composer", "property", { tone: "accent" }),
      e("composer", "history", { tone: "accent" }),
      e("composer", "mortgage", { tone: "accent" }),
    ],
  },

  "consumer-driven-contracts": {
    title: "Контракт потребителя становится тестом поставщика",
    caption:
      "Потребитель описывает только нужные поля и коды ответа. Из контракта собирается тест поставщика и stub для теста потребителя; переименование поля ломает сборку до production.",
    height: 380,
    nodes: [
      n("consumer", 28, 150, 206, 80, "ShipmentStatusContractTest", {
        tag: "потребитель",
        subtitle: "ожидания по API",
      }),
      n("contract", 278, 130, 224, 100, "Contract YAML", {
        tag: "контракт",
        subtitle: "только нужные поля",
        tone: "core",
      }),
      n("provider", 560, 40, 224, 78, "Provider test", {
        tag: "поставщик",
        subtitle: "падает при breaking change",
      }),
      n("stub", 560, 222, 224, 80, "Stub Runner", {
        tag: "потребитель",
        subtitle: "WireMock в тесте",
      }),
    ],
    edges: [
      e("consumer", "contract", { label: "пишет", tone: "accent" }),
      e("contract", "provider", { label: "тест" }),
      e("contract", "stub", { label: "stub" }),
    ],
  },

  "circuit-breaker": {
    title: "Предохранитель перестаёт звать упавшую зависимость",
    caption:
      "В `CLOSED` вызовы идут, но ошибки считаются. При превышении порога предохранитель переходит в `OPEN` и мгновенно отдаёт fallback, а через паузу пробует один вызов в `HALF_OPEN`.",
    height: 374,
    nodes: [
      n("closed", 80, 54, 210, 72, "CLOSED", {
        tag: "вызовы идут",
        tone: "good",
      }),
      n("open", 520, 54, 210, 72, "OPEN", {
        tag: "быстрый отказ",
        tone: "danger",
      }),
      n("half", 300, 248, 220, 72, "HALF_OPEN", {
        tag: "пробный вызов",
        tone: "warn",
      }),
      n("fallback", 520, 260, 210, 60, "fallback", {
        tag: "на время OPEN",
        subtitle: "кэш или пустой ответ",
      }),
    ],
    edges: [
      e("closed", "open", { label: "ошибки", tone: "danger" }),
      e("open", "half", { label: "пауза", tone: "warn" }),
      e("half", "closed", { label: "успех", tone: "good" }),
      e("half", "open", { label: "сбой", tone: "danger" }),
      e("open", "fallback", { tone: "muted", style: "dashed" }),
    ],
  },

  "retry-backoff": {
    title: "Повтор с паузой, а не штурм",
    caption:
      "Повтор срабатывает только на перечисленные transient-ошибки. Экспоненциальная задержка с jitter даёт зависимости паузу и ограничивается `maxAttempts`; после лимита вызывается `@Recover`.",
    height: 372,
    nodes: [
      n("service", 28, 140, 180, 80, "RouteService", {
        tag: "клиент",
        subtitle: "@Retryable",
      }),
      n("retry", 250, 126, 230, 104, "Retry with Backoff", {
        tag: "AOP",
        subtitle: "1s → 2s → 4s · jitter",
        tone: "core",
      }),
      n("dep", 550, 140, 230, 80, "RouteProvider", {
        tag: "зависимость",
        subtitle: "transient-ошибки",
      }),
      n("recover", 250, 268, 230, 52, "@Recover", {
        tag: "после лимита",
        subtitle: "fallback",
        shape: "note",
      }),
    ],
    edges: [
      e("service", "retry", { label: "call", mono: true, tone: "accent" }),
      e("retry", "dep", { label: "attempt", mono: true }),
      e("retry", "recover", { label: "лимит", tone: "muted", style: "dashed" }),
    ],
  },

  bulkhead: {
    title: "Разные отсеки для разных зависимостей",
    caption:
      "Записи и лаборатории вызываются через разные bulkhead: семафор ограничивает одновременные вызовы, отдельный пул потоков изолирует медленную зависимость. Отказ одной ветки не забирает все потоки сервиса.",
    height: 354,
    nodes: [
      n("controller", 28, 150, 170, 70, "PatientChartController", { tag: "HTTP" }),
      n("service", 230, 142, 200, 86, "PatientChartService", {
        tag: "оркестратор",
        subtitle: "два независимых вызова",
        tone: "core",
      }),
      n("records", 520, 40, 250, 80, "Records", {
        tag: "bulkhead · semaphore",
        subtitle: "не больше 10 вызовов",
        tone: "accent",
      }),
      n("labs", 520, 220, 250, 80, "Labs", {
        tag: "bulkhead · thread pool",
        subtitle: "свой пул потоков",
        tone: "accent",
      }),
    ],
    edges: [
      e("controller", "service", { label: "chart", tone: "accent" }),
      e("service", "records", { label: "вызов" }),
      e("service", "labs", { label: "вызов" }),
    ],
  },

  "rate-limiter": {
    title: "Один лимит для всех экземпляров",
    caption:
      "Лимит живёт в gateway и общем Redis: token bucket обновляется атомарным Lua-скриптом. Все реплики видят одну квоту, а локальный счётчик в памяти превратил бы N экземпляров в N-кратный лимит.",
    height: 360,
    nodes: [
      n("clients", 28, 150, 160, 70, "Партнёры", { tag: "клиенты", tone: "muted" }),
      n("gateway", 230, 126, 230, 104, "API Gateway", {
        tag: "Rate Limiter",
        subtitle: "Redis token bucket",
        tone: "core",
      }),
      n("service", 550, 150, 220, 72, "Партнёрский API", { tag: "сервис" }),
      n("redis", 230, 270, 230, 54, "Redis", {
        tag: "общее состояние",
        shape: "cylinder",
        tone: "muted",
      }),
    ],
    edges: [
      e("clients", "gateway", { tone: "accent" }),
      e("gateway", "service", { label: "квота", tone: "accent" }),
      e("gateway", "redis", { label: "токены", arrow: "both", tone: "muted" }),
    ],
  },

  idempotency: {
    title: "Повтор не создаёт второе начисление",
    caption:
      "Клиент передаёт `Idempotency-Key`. Вставка ключа и начисление идут в одной транзакции; при повторе сервер находит ключ и возвращает сохранённый ответ, не выполняя операцию второй раз.",
    height: 374,
    nodes: [
      n("client", 28, 138, 170, 80, "Клиент", {
        tag: "первый / повтор",
        subtitle: "Idempotency-Key",
      }),
      n("service", 238, 128, 200, 90, "RewardService", {
        tag: "операция",
        subtitle: "ключ + начисление",
        tone: "core",
      }),
      n("db", 530, 128, 240, 90, "БД сервиса", {
        tag: "одна транзакция",
        subtitle: "reward_requests + reward",
        shape: "cylinder",
        tone: "accent",
      }),
      n("note", 238, 282, 240, 50, "Повтор — тот же результат", {
        subtitle: "сохранённый ответ",
        shape: "note",
      }),
    ],
    edges: [
      e("client", "service", { label: "POST", mono: true, tone: "accent" }),
      e("service", "db", { label: "атомарно" }),
    ],
  },

  "database-per-service": {
    title: "У каждого сервиса своя база",
    caption:
      "Заказы владеют своей схемой, склад — своей. Чужие таблицы читать нельзя: сервис заказов вызывает API склада и хранит у себя идентификатор брони. Независимый деплой становится возможным, но распределённый JOIN приходится заменить вызовом.",
    height: 360,
    nodes: [
      n("order", 28, 88, 220, 80, "Order Service", {
        tag: "владелец заказов",
        subtitle: "своя схема",
        tone: "core",
      }),
      n("inventory", 550, 88, 220, 80, "Inventory Service", {
        tag: "владелец склада",
        subtitle: "своя схема",
        tone: "core",
      }),
      n("order-db", 28, 226, 220, 58, "orders_db", {
        tag: "только сервис заказов",
        shape: "cylinder",
        tone: "muted",
      }),
      n("inventory-db", 550, 226, 220, 58, "inventory_db", {
        tag: "только сервис склада",
        shape: "cylinder",
        tone: "muted",
      }),
      n("note", 294, 212, 210, 74, "Только через API", {
        subtitle: "никаких прямых JOIN",
        shape: "note",
      }),
    ],
    edges: [
      e("order", "order-db", { label: "SQL", tone: "muted" }),
      e("inventory", "inventory-db", { label: "SQL", tone: "muted" }),
      e("order", "inventory", {
        label: "POST /reservations",
        mono: true,
        tone: "accent",
      }),
    ],
  },

  saga: {
    title: "Оркестратор ведёт шаги и компенсации",
    caption:
      "`TourBookingSaga` вызывает сервисы по очереди и сохраняет состояние шагов. При сбое она запускает компенсации в обратном порядке; идентификатор саги передаётся сервисам как ключ идемпотентности.",
    height: 380,
    nodes: [
      n("saga", 270, 26, 280, 82, "TourBookingSaga", {
        tag: "оркестратор",
        subtitle: "SagaStore · идемпотентность",
        tone: "core",
      }),
      n("hotel", 36, 170, 190, 66, "Отель", {
        tag: "шаг 1",
        subtitle: "бронь",
        badge: "1",
      }),
      n("payment", 315, 170, 190, 66, "Оплата", {
        tag: "шаг 2",
        subtitle: "списание",
        badge: "2",
      }),
      n("transport", 594, 170, 190, 66, "Транспорт", {
        tag: "шаг 3",
        subtitle: "билет",
        badge: "3",
      }),
    ],
    edges: [
      e("saga", "hotel", { tone: "accent" }),
      e("saga", "payment", { tone: "accent" }),
      e("saga", "transport", { tone: "accent" }),
      e("transport", "hotel", {
        label: "компенсации",
        tone: "danger",
        style: "dashed",
        fromSide: "bottom",
        toSide: "bottom",
        via: [
          [689, 320],
          [131, 320],
        ],
      }),
    ],
  },

  "transactional-outbox": {
    title: "Событие и данные фиксируются вместе",
    caption:
      "`PolicyService` в одной локальной транзакции сохраняет полис и строку outbox. Сеть внутри транзакции не вызывается: отдельный публикатор читает outbox и доставляет событие в брокер, поэтому оно переживает сбой между БД и отправкой.",
    height: 380,
    panels: [p(16, 28, 310, 320, { label: "Локальная транзакция", tone: "tint", dashed: true })],
    nodes: [
      n("service", 44, 58, 254, 80, "PolicyService", {
        tag: "одна транзакция",
        subtitle: "полис + событие в outbox",
        tone: "core",
      }),
      n("policy", 40, 186, 120, 94, "policy", {
        tag: "таблица",
        shape: "cylinder",
        tone: "muted",
      }),
      n("outbox", 172, 186, 126, 94, "outbox", {
        tag: "намерение",
        shape: "cylinder",
        tone: "accent",
      }),
      n("publisher", 390, 78, 190, 88, "OutboxPublisher", {
        tag: "фон",
        subtitle: "читает и удаляет",
      }),
      n("broker", 630, 56, 170, 74, "Kafka", { tag: "брокер", tone: "accent" }),
      n("consumer", 630, 220, 170, 74, "Billing", { tag: "consumer" }),
    ],
    edges: [
      e("service", "policy", { tone: "muted" }),
      e("service", "outbox", { label: "INSERT", mono: true, tone: "accent" }),
      e("publisher", "outbox", { label: "poll", mono: true, tone: "muted" }),
      e("publisher", "broker", { label: "publish", mono: true }),
      e("broker", "consumer", { label: "at-least-once", tone: "muted" }),
    ],
  },

  cqrs: {
    title: "Разные модели для команд и чтения",
    caption:
      "Команда меняет write-агрегат и публикует событие. Проекция применяет событие к плоской read-модели, поэтому чтение дешёвое, но становится eventually consistent: данные для консоли появляются после обработки события.",
    height: 360,
    nodes: [
      n("command", 28, 58, 212, 84, "TicketService", {
        tag: "write side",
        subtitle: "команды",
        tone: "core",
      }),
      n("write-db", 28, 188, 212, 66, "ticket", {
        tag: "write model",
        shape: "cylinder",
        tone: "muted",
      }),
      n("events", 310, 118, 190, 86, "События", {
        tag: "event stream",
        subtitle: "TicketChanged",
        tone: "accent",
      }),
      n("projection", 540, 50, 250, 84, "TicketConsoleProjection", {
        tag: "read side",
        subtitle: "плоская таблица",
      }),
      n("read-db", 540, 190, 250, 66, "ticket_console_view", {
        tag: "read model",
        shape: "cylinder",
        tone: "accent",
      }),
    ],
    edges: [
      e("command", "write-db", { label: "save", mono: true }),
      e("command", "events", { label: "publish", mono: true, tone: "accent" }),
      e("events", "projection", { label: "apply", mono: true }),
      e("projection", "read-db", { label: "upsert", mono: true }),
    ],
  },

  "event-sourcing": {
    title: "Состояние — это история событий",
    caption:
      "Агрегат не хранит текущее состояние как истину: команда создаёт событие, агрегат применяет его к себе и добавляет в поток. Восстановление — это replay событий, а новая проекция строится из того же лога.",
    height: 366,
    nodes: [
      n("command", 28, 150, 170, 76, "Команда", {
        tag: "use case",
        subtitle: "CreateTicket",
      }),
      n("aggregate", 230, 136, 210, 104, "Portfolio", {
        tag: "aggregate",
        subtitle: "apply(event)",
        tone: "core",
      }),
      n("store", 500, 64, 270, 96, "PortfolioEventStore", {
        tag: "event log",
        subtitle: "append / replay",
        shape: "cylinder",
      }),
      n("projection", 500, 228, 270, 82, "Проекция", {
        tag: "read model",
        subtitle: "строится из событий",
      }),
      n("note", 230, 278, 210, 50, "Источник истины", {
        subtitle: "поток событий",
        shape: "note",
      }),
    ],
    edges: [
      e("command", "aggregate", { tone: "accent" }),
      e("aggregate", "store", { label: "append", mono: true, tone: "accent" }),
      e("store", "projection", { label: "события", tone: "muted" }),
    ],
  },

  "config-server": {
    title: "Настройки из одного репозитория",
    caption:
      "Config Server читает git-репозиторий и выдаёт сервису конфигурацию по имени и профилю. `@RefreshScope` применяет изменения без пересборки и рестарта, поэтому окружение и версия конфигурации должны быть предсказуемыми.",
    height: 348,
    nodes: [
      n("git", 28, 128, 200, 80, "Git-репозиторий", {
        tag: "конфигурация",
        subtitle: "application.yml",
        shape: "document",
      }),
      n("server", 270, 120, 210, 96, "Config Server", {
        tag: "Spring Cloud",
        subtitle: "профиль и версия",
        tone: "core",
      }),
      n("pricing", 540, 38, 230, 72, "RentalPricingService", {
        tag: "клиент",
        subtitle: "@RefreshScope",
      }),
      n("other", 540, 166, 230, 64, "Другие сервисы", { tag: "клиенты" }),
      n("note", 540, 266, 230, 52, "Refresh без рестарта", {
        shape: "note",
      }),
    ],
    edges: [
      e("git", "server", { label: "читает", tone: "accent" }),
      e("server", "pricing", { label: "config" }),
      e("server", "other", { label: "config" }),
    ],
  },

  sidecar: {
    title: "Сетевые обязанности — в отдельном контейнере",
    caption:
      "В одном поде рядом с приложением работает Envoy. Приложение говорит по localhost, а sidecar берёт на себя mTLS, ретраи, метрики и политики; приложение не знает о mesh и остаётся простым HTTP-клиентом.",
    height: 380,
    panels: [p(28, 48, 338, 262, { label: "Pod", tone: "tint", dashed: true })],
    nodes: [
      n("app", 50, 94, 140, 104, "Spring Boot app", {
        tag: "приложение",
        subtitle: "HTTP-клиент",
      }),
      n("envoy", 214, 94, 132, 104, "Envoy", {
        tag: "sidecar",
        subtitle: "mTLS · retries",
        tone: "core",
      }),
      n("service", 560, 108, 212, 80, "Сервис B", { tag: "peer", tone: "accent" }),
      n("control", 560, 258, 212, 72, "Istio control plane", {
        tag: "xDS",
        subtitle: "политики и маршруты",
        tone: "muted",
      }),
    ],
    edges: [
      e("app", "envoy", { tone: "muted" }),
      e("envoy", "service", { label: "mTLS", mono: true, tone: "accent" }),
      e("control", "envoy", { label: "xDS", mono: true, tone: "muted", style: "dashed" }),
    ],
  },

  "strangler-fig": {
    title: "Фасад направляет трафик по частям",
    caption:
      "Перед монолитом появляется фасад, который для каждой операции знает, куда идти. Правило rollout постепенно переключает читателей на новый сервис; старый код остаётся запасным путём, пока его не заменят целиком.",
    height: 358,
    nodes: [
      n("client", 28, 140, 160, 70, "Клиент", {
        tag: "legacy / modern",
        tone: "muted",
      }),
      n("facade", 250, 130, 200, 90, "ReservationFacade", {
        tag: "фасад",
        subtitle: "маршрутизация",
        tone: "core",
      }),
      n("legacy", 540, 42, 230, 76, "Монолит", {
        tag: "старый путь",
        subtitle: "часть трафика",
      }),
      n("new", 540, 184, 230, 76, "Новый сервис", {
        tag: "новый путь",
        subtitle: "часть трафика",
        tone: "accent",
      }),
      n("rollout", 250, 270, 200, 52, "ReservationRollout", {
        tag: "правило",
        subtitle: "ключ или процент",
        tone: "muted",
      }),
    ],
    edges: [
      e("client", "facade", { label: "запрос", tone: "accent" }),
      e("facade", "legacy"),
      e("facade", "new"),
      e("rollout", "facade", { tone: "muted", style: "dashed" }),
    ],
  },

  "feature-toggle": {
    title: "Флаг меняет поведение без релиза",
    caption:
      "`FeatureFlagService` читает типизированные флаги, проверяет kill switch и срок жизни, а затем выбирает ветку. `RELEASE` открывает новую функцию, `EXPERIMENT` делит трафик; для постоянных правил нужен конфиг, а не вечная ветка.",
    height: 382,
    nodes: [
      n("service", 28, 146, 200, 80, "ClaimSettlementService", {
        tag: "клиент",
        subtitle: "спрашивает флаг",
      }),
      n("flags", 270, 130, 220, 100, "FeatureFlagService", {
        tag: "решение",
        subtitle: "on/off · тип · expiry",
        tone: "core",
      }),
      n("config", 270, 280, 220, 52, "application.yml", {
        tag: "флаги",
        subtitle: "typed config",
        shape: "document",
      }),
      n("old", 540, 50, 230, 72, "Старый расчёт", {
        tag: "off",
        subtitle: "legacy",
        tone: "muted",
      }),
      n("new", 540, 190, 230, 72, "Новый расчёт", {
        tag: "on",
        subtitle: "rollout",
        tone: "accent",
      }),
    ],
    edges: [
      e("service", "flags", { label: "флаг", tone: "accent" }),
      e("flags", "old", { label: "off" }),
      e("flags", "new", { label: "on" }),
      e("config", "flags", { label: "читает", tone: "muted", style: "dashed" }),
    ],
  },

  "distributed-tracing": {
    title: "Один traceId через весь путь запроса",
    caption:
      "Gateway или первый сервис создаёт trace и передаёт W3C-контекст дальше. Каждый сервис добавляет span, поэтому видно, на каком шаге потерялись секунды и где оборвался вызов.",
    height: 354,
    nodes: [
      n("client", 28, 140, 140, 70, "Клиент", { tag: "traceId" }),
      n("order", 200, 140, 160, 70, "OrderService", { tag: "span" }),
      n("kitchen", 390, 140, 160, 70, "KitchenService", { tag: "span" }),
      n("courier", 580, 140, 200, 70, "CourierService", {
        tag: "span",
        tone: "accent",
      }),
      n("note", 200, 270, 560, 52, "Один traceId, много span", {
        subtitle: "контекст W3C передаётся между сервисами",
        shape: "note",
      }),
    ],
    edges: [
      e("client", "order", { label: "traceId", tone: "accent" }),
      e("order", "kitchen", { label: "W3C" }),
      e("kitchen", "courier", { label: "W3C" }),
    ],
  },
};
