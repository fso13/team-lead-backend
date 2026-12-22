import { n, e } from "./helpers.mjs";

export const structuralDiagrams = {
  adapter: {
    title: "Порт остаётся доменным, адаптер прячет legacy",
    caption:
      "Сценарий знает только `PaymentGateway` и его тип суммы. Адаптер реализует порт, переводит исключения и ответы legacy-клиента в доменные, поэтому HTTP-коды и странные типы не протекают в бизнес-код.",
    height: 410,
    nodes: [
      n("service", 28, 150, 180, 74, "CheckoutService", { subtitle: "оплата заказа" }),
      n("port", 268, 140, 200, 84, "PaymentGateway", {
        tag: "порт приложения",
        subtitle: "pay(amount)",
        tone: "core",
      }),
      n("adapter", 530, 140, 210, 84, "LegacyAcquiringAdapter", {
        tag: "адаптер",
        subtitle: "типы и ошибки",
        tone: "accent",
      }),
      n("legacy", 530, 290, 210, 60, "LegacyAcquiringClient", {
        tag: "legacy API",
        tone: "muted",
      }),
    ],
    edges: [
      e("service", "port", { label: "оплата", tone: "accent" }),
      e("adapter", "port", {
        label: "implements",
        mono: true,
        tone: "muted",
        style: "dashed",
      }),
      e("adapter", "legacy", { label: "charge()", mono: true, tone: "muted" }),
    ],
  },

  bridge: {
    title: "Два независимых измерения",
    caption:
      "Тип уведомления и канал доставки развиваются отдельно. `Notification` содержит ссылку на `NotificationChannel`, а не наследуется от неё: комбинации не превращаются в класс на каждый случай.",
    height: 408,
    nodes: [
      n("client", 28, 160, 150, 64, "Клиент", { tone: "muted" }),
      n("abstraction", 240, 90, 220, 80, "Notification", {
        tag: "абстракция",
        subtitle: "send()",
        tone: "core",
      }),
      n("implementor", 540, 90, 200, 80, "NotificationChannel", {
        tag: "реализация",
        subtitle: "deliver()",
        tone: "accent",
      }),
      n("reminder", 240, 250, 220, 64, "LessonReminder", {
        tag: "уточнение",
        subtitle: "текст напоминания",
      }),
      n("email", 520, 220, 220, 62, "EmailChannel", {
        tag: "канал",
        subtitle: "SMTP",
      }),
    ],
    edges: [
      e("client", "abstraction", { label: "send", tone: "accent" }),
      e("reminder", "abstraction", { label: "is-a", mono: true, tone: "muted", style: "dashed" }),
      e("abstraction", "implementor", { label: "делегирует" }),
      e("email", "implementor", { tone: "muted", style: "dashed" }),
    ],
  },

  composite: {
    title: "Один интерфейс для блюда и раздела",
    caption:
      "Клиент вызывает `print()` у любого `MenuComponent`: лист печатает себя, а композиция обходит детей. Поэтому раздел может содержать и отдельные блюда, и другие разделы.",
    height: 392,
    nodes: [
      n("component", 280, 34, 244, 78, "MenuComponent", {
        tag: "компонент",
        subtitle: "name · price · print()",
        tone: "core",
      }),
      n("leaf", 96, 184, 210, 72, "MenuItem", {
        tag: "лист",
        subtitle: "отдельное блюдо",
      }),
      n("composite", 500, 184, 230, 72, "MenuSection", {
        tag: "композиция",
        subtitle: "содержит MenuComponent",
        tone: "accent",
      }),
    ],
    edges: [
      e("leaf", "component", { label: "is-a", mono: true, tone: "muted", style: "dashed" }),
      e("composite", "component", { label: "is-a", mono: true, tone: "muted", style: "dashed" }),
      e("composite", "composite", {
        label: "содержит",
        tone: "accent",
        fromSide: "top",
        toSide: "right",
        via: [
          [780, 170],
          [780, 206],
        ],
      }),
    ],
  },

  decorator: {
    title: "Каждая обёртка добавляет одно поведение",
    caption:
      "Клиент работает с `PriceProvider`, а цепочка декораторов добавляет кэш и метрики, делегируя вызов внутрь. Порядок обёрток задаёт конфигурация, а базовый класс не меняется.",
    height: 360,
    nodes: [
      n("client", 20, 150, 136, 64, "Клиент", { subtitle: "запрос цены", tone: "muted" }),
      n("cache", 190, 124, 194, 106, "CachingPriceProvider", {
        tag: "декоратор",
        subtitle: "кэш + делегирование",
        tone: "accent",
      }),
      n("metrics", 416, 124, 194, 106, "MetricsPriceProvider", {
        tag: "декоратор",
        subtitle: "метрики",
        tone: "accent",
      }),
      n("base", 642, 150, 154, 64, "BasePriceProvider", {
        tag: "компонент",
        subtitle: "реальная цена",
        tone: "core",
      }),
      n("note", 230, 274, 360, 50, "Порядок обёрток задаёт конфигурация", {
        shape: "note",
      }),
    ],
    edges: [
      e("client", "cache", { tone: "accent" }),
      e("cache", "metrics", { tone: "accent" }),
      e("metrics", "base", { tone: "accent" }),
    ],
  },

  facade: {
    title: "Один вызов вместо оркестрации в контроллере",
    caption:
      "Контроллер не знает порядок работы корзины, склада, оплаты и доставки. Фасад собирает сценарий в одном месте и задаёт границу транзакции, а подсистемы остаются доступными для собственных задач.",
    height: 390,
    nodes: [
      n("controller", 24, 160, 164, 64, "CheckoutController", {
        tag: "HTTP",
        tone: "muted",
      }),
      n("facade", 240, 130, 190, 96, "CheckoutFacade", {
        tag: "один вход",
        subtitle: "оформить заказ",
        tone: "core",
      }),
      n("cart", 530, 24, 210, 56, "Корзина", { tag: "CartService" }),
      n("stock", 530, 96, 210, 56, "Склад", { tag: "StockService" }),
      n("payment", 530, 168, 210, 56, "Оплата", { tag: "PaymentService" }),
      n("delivery", 530, 240, 210, 56, "Доставка", { tag: "DeliveryService" }),
      n("tx", 240, 278, 190, 50, "Граница транзакции", {
        subtitle: "в фасаде",
        shape: "note",
      }),
    ],
    edges: [
      e("controller", "facade", { label: "оформить", tone: "accent" }),
      e("facade", "cart", { tone: "accent" }),
      e("facade", "stock", { tone: "accent" }),
      e("facade", "payment", { tone: "accent" }),
      e("facade", "delivery", { tone: "accent" }),
    ],
  },

  flyweight: {
    title: "Внутреннее состояние делим, внешнее храним отдельно",
    caption:
      "`InstrumentSpec` неизменяем и разделяется тысячами позиций. `PortfolioPosition` хранит только изменяемые данные — количество и цену, — а фабрика выдаёт общий экземпляр по ключу.",
    height: 382,
    nodes: [
      n("service", 28, 150, 190, 74, "PortfolioService", {
        subtitle: "позиции портфеля",
      }),
      n("factory", 258, 100, 190, 92, "InstrumentSpecFactory", {
        tag: "фабрика",
        subtitle: "кэш по ключу",
        tone: "core",
      }),
      n("shared", 500, 38, 260, 76, "InstrumentSpec", {
        tag: "разделяемый объект",
        subtitle: "тикер · биржа · лот",
        tone: "accent",
      }),
      n("context", 500, 214, 260, 76, "PortfolioPosition", {
        tag: "контекст",
        subtitle: "количество · цена",
      }),
      n("note", 28, 270, 300, 52, "Один spec — много позиций", {
        subtitle: "внешнее состояние не разделяется",
        shape: "note",
      }),
    ],
    edges: [
      e("service", "factory", { label: "spec", mono: true, tone: "accent" }),
      e("service", "context", { label: "создаёт" }),
      e("factory", "shared", { label: "возвращает общий", tone: "accent" }),
      e("context", "shared", { label: "ссылается", tone: "muted", style: "dashed" }),
    ],
  },

  proxy: {
    title: "Тот же интерфейс, дополнительное поведение",
    caption:
      "Прокси реализует тот же `MedicalRecordService`, но перехватывает вызов: проверяет права, лениво загружает вложения или пишет аудит. Аннотация срабатывает на внешнем вызове — self-invocation внутри класса обходит прокси.",
    height: 382,
    nodes: [
      n("client", 28, 150, 150, 64, "Клиент", { tone: "muted" }),
      n("proxy", 250, 130, 210, 96, "LazyAttachments", {
        tag: "прокси",
        subtitle: "ленивая загрузка",
        tone: "accent",
      }),
      n("real", 530, 130, 210, 96, "MedicalRecordService", {
        tag: "реальный объект",
        subtitle: "чтение карты",
        tone: "core",
      }),
      n("note", 250, 276, 420, 50, "Прокси перехватывает внешний вызов", {
        subtitle: "права · lazy load · аудит",
        shape: "note",
      }),
    ],
    edges: [
      e("client", "proxy", { label: "getAttachments()", mono: true, tone: "accent" }),
      e("proxy", "real", { label: "по требованию", tone: "muted", style: "dashed" }),
    ],
  },
};
