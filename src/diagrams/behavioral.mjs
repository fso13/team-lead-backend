import { n, e } from "./helpers.mjs";

export const behavioralDiagrams = {
  "chain-of-responsibility": {
    title: "Цепочка проверок по @Order",
    caption:
      "Spring собирает `List<OrderCheck>` в порядке `@Order`. Каждое звено проверяет одно условие и передаёт заказ дальше, пока не встретит первый отказ — тогда цепочка останавливается.",
    height: 336,
    nodes: [
      n("service", 28, 128, 168, 76, "PharmacyOrderService", {
        tag: "клиент цепочки",
        subtitle: "запускает проверки",
      }),
      n("stock", 244, 128, 150, 76, "Наличие", {
        tag: "OrderCheck 1",
        subtitle: "склад",
      }),
      n("recipe", 422, 128, 150, 76, "Рецепт", {
        tag: "OrderCheck 2",
        subtitle: "validate",
      }),
      n("payment", 600, 128, 150, 76, "Оплата", {
        tag: "OrderCheck 3",
        subtitle: "pay",
      }),
      n("note", 244, 238, 506, 48, "Первый отказ останавливает цепочку", {
        shape: "note",
      }),
    ],
    edges: [
      e("service", "stock", { label: "order", mono: true, tone: "accent" }),
      e("stock", "recipe", { label: "OK", mono: true }),
      e("recipe", "payment", { label: "OK", mono: true }),
    ],
  },

  command: {
    title: "Команда как данные, обработчик — как получатель",
    caption:
      "`OrderCommand` — sealed-иерархия запросов с данными, а действие выполняет обработчик. Диспетчер выбирает обработчик по типу команды и не смешивает выбор с бизнес-логикой.",
    height: 376,
    nodes: [
      n("client", 24, 160, 140, 64, "Клиент", { tone: "muted" }),
      n("dispatcher", 210, 140, 220, 88, "OrderCommandDispatcher", {
        tag: "invoker",
        subtitle: "handlerByType.get(...)",
        tone: "core",
      }),
      n("handler", 520, 208, 252, 78, "OrderCommandHandler", {
        tag: "receiver",
        subtitle: "handle(command)",
      }),
      n("command", 520, 38, 252, 78, "OrderCommand", {
        tag: "sealed-команда",
        subtitle: "CreateOrder · PayOrder",
        tone: "accent",
      }),
    ],
    edges: [
      e("client", "dispatcher", { tone: "accent" }),
      e("dispatcher", "handler", { label: "dispatch", mono: true }),
      e("handler", "command", { label: "читает", tone: "muted", style: "dashed" }),
    ],
  },

  interpreter: {
    title: "Условие как дерево выражений",
    caption:
      "Скидка описывается AST: составные `and` и `or` рекурсивно вызывают дочерние узлы, терминальные `eq` и `gte` проверяют контекст. Новое условие — новый узел, а не ветка в огромном `if`.",
    height: 356,
    nodes: [
      n("and", 320, 24, 180, 62, "AND", {
        tag: "composite",
        subtitle: "два условия",
        tone: "core",
      }),
      n("or", 150, 140, 176, 62, "OR", {
        tag: "composite",
        subtitle: "VIP или много заказов",
        tone: "accent",
      }),
      n("gte-price", 486, 140, 180, 62, "GTE", {
        tag: "term",
        subtitle: "price ≥ 1000",
      }),
      n("eq-segment", 44, 250, 154, 56, "EQ", {
        tag: "term",
        subtitle: "segment = VIP",
      }),
      n("gte-orders", 216, 250, 154, 56, "GTE", {
        tag: "term",
        subtitle: "orders ≥ 5",
      }),
    ],
    edges: [
      e("and", "or", { label: "test", mono: true }),
      e("and", "gte-price", { label: "test", mono: true }),
      e("or", "eq-segment", { label: "test", mono: true }),
      e("or", "gte-orders", { label: "test", mono: true }),
    ],
  },

  iterator: {
    title: "Клиент видит задачи, а не зоны",
    caption:
      "`PickList` хранит задачи по зонам, но наружу отдаёт только итератор. Внутренний порядок обхода остаётся скрытым: клиент получает задачи через обычный `for-each`, а не читает структуру склада.",
    height: 356,
    nodes: [
      n("client", 28, 148, 192, 74, "PickingService", {
        tag: "клиент",
        subtitle: "for-each по задачам",
      }),
      n("pick", 268, 120, 204, 90, "PickList", {
        tag: "Iterable",
        subtitle: "задачи по зонам",
        tone: "core",
      }),
      n("iterator", 530, 120, 220, 90, "PickListIterator", {
        tag: "Iterator",
        subtitle: "hasNext() · next()",
        tone: "accent",
      }),
      n("zone-a", 268, 262, 204, 50, "Зона A", { tag: "внутри" }),
      n("zone-b", 530, 262, 220, 50, "Зона B", { tag: "внутри" }),
    ],
    edges: [
      e("client", "pick", { label: "iterator()", mono: true, tone: "accent" }),
      e("pick", "iterator", { label: "создаёт" }),
      e("iterator", "zone-a", { tone: "muted", style: "dashed" }),
      e("iterator", "zone-b", { tone: "muted", style: "dashed" }),
    ],
  },

  mediator: {
    title: "Коллеги не знают друг о друге",
    caption:
      "`CheckoutMediator` знает сценарий и вызывает коллег в нужном порядке. `SeatReservationService`, `PaymentService` и `TicketDeliveryService` зависят только от посредника и не импортируют друг друга.",
    height: 372,
    nodes: [
      n("mediator", 300, 128, 220, 94, "CheckoutMediator", {
        tag: "посредник",
        subtitle: "шаги оформления",
        tone: "core",
      }),
      n("seat", 48, 48, 206, 68, "SeatReservationService", {
        tag: "1 · резерв",
        badge: "1",
      }),
      n("payment", 48, 234, 206, 68, "PaymentService", {
        tag: "2 · оплата",
        badge: "2",
      }),
      n("delivery", 582, 136, 208, 80, "TicketDeliveryService", {
        tag: "3 · доставка",
        badge: "3",
      }),
    ],
    edges: [
      e("seat", "mediator", { tone: "accent", arrow: "both" }),
      e("payment", "mediator", { tone: "accent", arrow: "both" }),
      e("mediator", "delivery", { tone: "accent", arrow: "both" }),
    ],
  },

  memento: {
    title: "Снимок, который не читает хранитель",
    caption:
      "`PurchaseOrderDraft` создаёт непрозрачный `Snapshot` с копией строк и умеет восстановиться из него. Хранитель держит историю снимков, но не знает, что внутри: поля и конструктор закрыты.",
    height: 344,
    nodes: [
      n("originator", 34, 136, 224, 88, "PurchaseOrderDraft", {
        tag: "создатель",
        subtitle: "createSnapshot / restore",
        tone: "core",
      }),
      n("memento", 330, 44, 200, 72, "Snapshot", {
        tag: "снимок",
        subtitle: "копия строк",
        tone: "accent",
      }),
      n("caretaker", 590, 136, 200, 88, "PurchaseOrderDraftService", {
        tag: "хранитель",
        subtitle: "история снимков",
      }),
      n("history", 590, 272, 200, 44, "Стек снимков", {
        tag: "history",
      }),
    ],
    edges: [
      e("originator", "memento", { label: "createSnapshot()", mono: true, tone: "accent" }),
      e("caretaker", "memento", { label: "хранит", tone: "muted" }),
      e("caretaker", "history", { tone: "muted", style: "dashed" }),
    ],
  },

  observer: {
    title: "Издатель не знает подписчиков",
    caption:
      "`OrderService` сохраняет заказ и публикует событие. Слушатели — отдельные компоненты, поэтому письмо, push и метрика подключаются независимо; `@TransactionalEventListener` запускает их после коммита.",
    height: 352,
    nodes: [
      n("subject", 28, 136, 198, 84, "OrderService", {
        tag: "издатель",
        subtitle: "publish(event)",
        tone: "core",
      }),
      n("event", 270, 136, 206, 84, "OrderPaid", {
        tag: "событие Spring",
        subtitle: "после коммита",
        tone: "accent",
      }),
      n("email", 530, 24, 236, 62, "EmailListener", { tag: "наблюдатель" }),
      n("push", 530, 114, 236, 62, "PushListener", { tag: "наблюдатель" }),
      n("metrics", 530, 204, 236, 62, "MetricsListener", { tag: "наблюдатель" }),
    ],
    edges: [
      e("subject", "event", { label: "publish", mono: true, tone: "accent" }),
      e("event", "email", { tone: "muted", style: "dashed" }),
      e("event", "push", { tone: "muted", style: "dashed" }),
      e("event", "metrics", { tone: "muted", style: "dashed" }),
    ],
  },

  state: {
    title: "Переходы живут в состояниях",
    caption:
      "Каждое состояние — отдельный бин, который знает допустимое действие и следующий статус. `FurnitureOrderWorkflow` только берёт текущее состояние из map и применяет переход; большой `switch` исчезает.",
    height: 386,
    nodes: [
      n("created", 80, 66, 210, 70, "CREATED", {
        tag: "создан",
        tone: "accent",
      }),
      n("production", 520, 66, 220, 70, "IN_PRODUCTION", {
        tag: "в производстве",
        tone: "core",
      }),
      n("shipped", 520, 266, 220, 70, "SHIPPED", {
        tag: "отгружен",
        tone: "good",
      }),
      n("cancelled", 80, 266, 210, 70, "CANCELLED", {
        tag: "отменён",
        tone: "danger",
      }),
    ],
    edges: [
      e("created", "production", { label: "START_PRODUCTION", mono: true, tone: "accent" }),
      e("production", "shipped", { label: "SHIP", mono: true, tone: "accent" }),
      e("created", "cancelled", { label: "CANCEL", mono: true, tone: "danger" }),
      e("production", "cancelled", { label: "CANCEL", mono: true, tone: "danger" }),
    ],
  },

  strategy: {
    title: "Тарифы — стратегии, выбор — по ключу",
    caption:
      "`ShippingQuoteService` зависит от `ShippingStrategy` и выбирает реализацию по способу доставки. Новый перевозчик — новая стратегия в карте, а не ещё одна ветка в сервисе.",
    height: 356,
    nodes: [
      n("service", 28, 140, 208, 84, "ShippingQuoteService", {
        tag: "контекст",
        subtitle: "выбирает стратегию",
      }),
      n("strategy", 280, 140, 200, 84, "ShippingStrategy", {
        tag: "стратегия",
        subtitle: "price(order)",
        tone: "core",
      }),
      n("express", 540, 28, 232, 60, "ExpressStrategy", { tag: "express" }),
      n("post", 540, 126, 232, 60, "PostStrategy", { tag: "post" }),
      n("pickup", 540, 224, 232, 60, "PickupStrategy", { tag: "pickup" }),
    ],
    edges: [
      e("service", "strategy", { label: "method", mono: true, tone: "accent" }),
      e("express", "strategy", { tone: "muted", style: "dashed" }),
      e("post", "strategy", { tone: "muted", style: "dashed" }),
      e("pickup", "strategy", { tone: "muted", style: "dashed" }),
    ],
  },

  "template-method": {
    title: "Каркас задаёт порядок, подклассы — шаг",
    caption:
      "`CatalogImportTemplate` фиксирует последовательность `parse → normalize → validate → save`. Csv- и Xml-импортеры переопределяют только разбор и хуки; порядок шагов изменить нельзя.",
    height: 334,
    nodes: [
      n("csv", 30, 38, 196, 64, "CsvProductImporter", { tag: "csv" }),
      n("template", 270, 26, 280, 86, "CatalogImportTemplate", {
        tag: "шаблонный метод",
        subtitle: "importCatalog()",
        tone: "core",
      }),
      n("xml", 590, 38, 196, 64, "XmlProductImporter", { tag: "xml" }),
      n("parse", 50, 168, 160, 60, "parse", { tag: "шаг 1", tone: "accent" }),
      n("normalize", 230, 168, 160, 60, "normalize", { tag: "шаг 2" }),
      n("validate", 410, 168, 160, 60, "validate", { tag: "шаг 3" }),
      n("save", 590, 168, 160, 60, "save", { tag: "шаг 4" }),
    ],
    edges: [
      e("csv", "template", { tone: "muted", style: "dashed" }),
      e("xml", "template", { tone: "muted", style: "dashed" }),
      e("parse", "normalize", { tone: "accent" }),
      e("normalize", "validate", { tone: "accent" }),
      e("validate", "save", { tone: "accent" }),
    ],
  },

  visitor: {
    title: "Операция выбирается по двум типам",
    caption:
      "Документ вызывает `accept(visitor)`, а посетитель — перегруженный `visit` для конкретного типа. Новая операция добавляет посетителя, не меняя классы документов; `instanceof` в экспорте не нужен.",
    height: 350,
    nodes: [
      n("element", 30, 70, 220, 82, "InsuranceDocument", {
        tag: "элемент",
        subtitle: "accept(visitor)",
        tone: "core",
      }),
      n("visitor", 540, 70, 230, 82, "DocumentVisitor", {
        tag: "посетитель",
        subtitle: "visit(element)",
        tone: "accent",
      }),
      n("policy", 20, 196, 120, 58, "Policy", { tag: "документ" }),
      n("claim", 152, 196, 120, 58, "Claim", { tag: "документ" }),
      n("json", 540, 208, 230, 76, "JsonExportVisitor", {
        tag: "конкретный посетитель",
        subtitle: "JSON-экспорт",
      }),
    ],
    edges: [
      e("policy", "element", { tone: "muted", style: "dashed" }),
      e("claim", "element", { tone: "muted", style: "dashed" }),
      e("element", "visitor", { label: "accept(visitor)", mono: true, tone: "accent" }),
      e("json", "visitor", { tone: "muted", style: "dashed" }),
    ],
  },

  "null-object": {
    title: "Отключённая фискализация — не null",
    caption:
      "`CheckoutService` всегда вызывает `Fiscalizer`, а `NoOpFiscalizer` просто ничего не делает. Ветки `if (fiscalizer != null)` исчезают, а реальная реализация подключается профилем или автоконфигурацией.",
    height: 360,
    nodes: [
      n("service", 28, 148, 190, 78, "CheckoutService", {
        tag: "клиент",
        subtitle: "fiscalize(receipt)",
      }),
      n("fiscalizer", 270, 140, 190, 84, "Fiscalizer", {
        tag: "порт",
        subtitle: "register(receipt)",
        tone: "core",
      }),
      n("real", 530, 38, 220, 72, "OfdFiscalizer", {
        tag: "реальная реализация",
        subtitle: "делегирует ОФД",
        tone: "accent",
      }),
      n("null", 530, 228, 220, 72, "NoOpFiscalizer", {
        tag: "null object",
        subtitle: "ничего не делает",
        tone: "muted",
      }),
      n("note", 28, 276, 420, 48, "Никаких проверок на null в сценарии", {
        shape: "note",
      }),
    ],
    edges: [
      e("service", "fiscalizer", { label: "fiscalize", mono: true, tone: "accent" }),
      e("real", "fiscalizer", { tone: "muted", style: "dashed" }),
      e("null", "fiscalizer", { tone: "muted", style: "dashed" }),
    ],
  },
};
