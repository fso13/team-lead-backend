import { n, e } from "./helpers.mjs";

export const creationalDiagrams = {
  singleton: {
    title: "Один экземпляр на приложение",
    caption:
      "Клиенты не создают объект через `new`: они получают один и тот же экземпляр. Spring делает сервис singleton-бином по умолчанию, а изменяемое состояние защищает код — само по себе имя паттерна потокобезопасность не гарантирует.",
    height: 390,
    nodes: [
      n("client-a", 28, 72, 154, 62, "Клиент A", { tag: "потребитель", tone: "muted" }),
      n("client-b", 28, 254, 154, 62, "Клиент B", { tag: "потребитель", tone: "muted" }),
      n("instance", 286, 126, 238, 108, "TicketNumberGenerator", {
        tag: "один экземпляр",
        subtitle: "getInstance()",
        tone: "core",
      }),
      n("note", 590, 144, 190, 82, "Один ресурс", {
        subtitle: "на всё приложение",
        shape: "note",
      }),
    ],
    edges: [
      e("client-a", "instance", { tone: "accent" }),
      e("client-b", "instance", { tone: "accent" }),
    ],
  },

  "factory-method": {
    title: "Фабрика выбирает класс, сценарий — нет",
    caption:
      "Сервис получает реестр фабрик и вызывает `create()` у выбранной. Конкретный класс уведомления остаётся внутри фабрики: новый канал добавляет новый бин, не меняя сценарий.",
    height: 404,
    nodes: [
      n("service", 28, 150, 184, 76, "ClaimNotificationService", {
        subtitle: "выбирает фабрику по каналу",
      }),
      n("registry", 260, 148, 200, 80, "Map<Channel, Factory>", {
        tag: "реестр Spring",
        subtitle: "неизменяемая карта",
        tone: "core",
      }),
      n("product", 548, 150, 220, 76, "ClaimNotification", {
        tag: "продукт",
        subtitle: "send()",
        tone: "accent",
      }),
      n("email", 90, 290, 168, 54, "EmailFactory"),
      n("sms", 350, 290, 168, 54, "SmsFactory"),
      n("push", 610, 290, 168, 54, "PushFactory"),
    ],
    edges: [
      e("service", "registry", { tone: "accent" }),
      e("registry", "product", { label: "create(text)", mono: true }),
      e("email", "registry", { tone: "muted", style: "dashed" }),
      e("sms", "registry", { tone: "muted", style: "dashed" }),
      e("push", "registry", { tone: "muted", style: "dashed" }),
    ],
  },

  "abstract-factory": {
    title: "Семейство продуктов из одной фабрики",
    caption:
      "Сервис зависит от интерфейса фабрики и получает сразу три согласованных документа. Активный профиль выбирает платформу; смешать счёт одного перевозчика с декларацией другого нельзя.",
    height: 432,
    nodes: [
      n("service", 28, 34, 178, 72, "CustomsDocumentService", {
        subtitle: "знает только интерфейс",
      }),
      n("factory", 266, 30, 232, 82, "ShippingDocumentFactory", {
        tag: "абстрактная фабрика",
        subtitle: "счёт · накладная · декларация",
        tone: "core",
      }),
      n("sea", 116, 160, 218, 66, "SeaDocumentsFactory", {
        tag: "платформа A",
        tone: "accent",
      }),
      n("air", 486, 160, 218, 66, "AirDocumentsFactory", {
        tag: "платформа B",
      }),
      n("sea-family", 108, 300, 236, 64, "3 документа", {
        subtitle: "одно семейство",
        tone: "paper",
      }),
      n("air-family", 478, 300, 236, 64, "3 документа", {
        subtitle: "одно семейство",
        tone: "paper",
      }),
    ],
    edges: [
      e("service", "factory", { label: "create*", mono: true, tone: "accent" }),
      e("sea", "factory", { tone: "muted", style: "dashed" }),
      e("air", "factory", { tone: "muted", style: "dashed" }),
      e("sea", "sea-family", { label: "создаёт", tone: "accent" }),
      e("air", "air-family", { label: "создаёт", tone: "accent" }),
    ],
  },

  builder: {
    title: "Обязательные шаги и проверка в build()",
    caption:
      "Builder принимает обязательные аргументы в конструкторе, опциональные — fluent-методами, а инварианты проверяет в `build()`. Наружу возвращается только готовый неизменяемый объект.",
    height: 390,
    nodes: [
      n("service", 28, 150, 182, 74, "TariffService", { subtitle: "сценарий" }),
      n("builder", 270, 128, 250, 118, "TariffPlan.Builder", {
        tag: "обязательные + опциональные",
        subtitle: "code(...).price(...).build()",
        tone: "core",
      }),
      n("product", 586, 150, 200, 74, "TariffPlan", {
        tag: "record",
        subtitle: "неизменяемый",
        tone: "accent",
      }),
      n("checks", 264, 282, 262, 54, "Проверки в build()", {
        subtitle: "невалидный объект не собрать",
        shape: "note",
      }),
    ],
    edges: [
      e("service", "builder", { tone: "accent" }),
      e("builder", "product", { label: "build()", mono: true, tone: "accent" }),
    ],
  },

  prototype: {
    title: "Копия создаётся рядом с объектом",
    caption:
      "Сервис вызывает `copy()` и меняет только копию: оригинальный шаблон из кэша остаётся нетронутым. `ObjectProvider` для prototype-бина — отдельный механизм: Spring создаёт новый бин, но не клонирует данные.",
    height: 340,
    nodes: [
      n("service", 28, 150, 180, 74, "ReportExportService", {
        subtitle: "экспорт отчёта",
      }),
      n("original", 274, 36, 232, 72, "ReportTemplate", {
        tag: "оригинал",
        subtitle: "из кэша",
        tone: "accent",
      }),
      n("copy", 274, 148, 232, 78, "ReportTemplate", {
        tag: "копия",
        subtitle: "copy()",
        tone: "core",
      }),
      n("provider", 558, 146, 222, 82, "ObjectProvider", {
        tag: "prototype-бин",
        subtitle: "новый бин на запрос",
        shape: "note",
      }),
    ],
    edges: [
      e("original", "copy", { label: "copy()", mono: true, tone: "accent" }),
      e("service", "copy", { tone: "muted", style: "dashed" }),
    ],
  },

  "object-pool": {
    title: "Ограниченный пул дорогих ресурсов",
    caption:
      "Пул выдаёт не больше заданного числа сессий, а при исчерпании ограничивает ожидание таймаутом. Сессия возвращается в `finally`, иначе слот теряется навсегда; для JDBC используйте HikariCP, а не собственный пул.",
    height: 384,
    nodes: [
      n("service", 28, 150, 192, 74, "DocumentSigningService", {
        subtitle: "подпись документа",
      }),
      n("pool", 262, 130, 212, 100, "CryptoSessionPool", {
        tag: "ограниченный пул",
        subtitle: "borrow / release",
        tone: "core",
      }),
      n("busy", 568, 42, 194, 64, "CryptoSession", {
        tag: "занята",
        tone: "accent",
      }),
      n("free-a", 568, 150, 194, 64, "CryptoSession", {
        tag: "свободна",
        tone: "paper",
      }),
      n("free-b", 568, 258, 194, 64, "CryptoSession", {
        tag: "свободна",
        tone: "paper",
      }),
      n("timeout", 268, 276, 200, 52, "Таймаут ожидания", {
        subtitle: "PoolExhaustedException",
        shape: "note",
      }),
    ],
    edges: [
      e("service", "pool", { label: "borrow", mono: true, tone: "accent" }),
      e("pool", "busy", { label: "borrow / release", arrow: "both", tone: "accent" }),
    ],
  },
};
