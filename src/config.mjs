export const site = {
  name: "Атлас паттернов",
  shortName: "Атлас",
  url: "",
  language: "ru",
  title: "Атлас паттернов — от SOLID до микросервисов",
  description:
    "Практический справочник инженера и тимлида: паттерны, архитектура, микросервисы и руководство бэкенд-командой. Наглядные схемы, разборы и два варианта кода: без Spring и на Spring Boot. Для тимлида — отдельные руководства о процессах, людях и результате.",
  hero: {
    eyebrow: "Справочник инженера и тимлида · Java 21 · Spring Boot",
    title: "Паттерны, которые объясняют <em>почему</em>.",
    lead:
      "От Singleton до Saga и от code review до развития команды. Технические материалы — со схемой, проблемой, антипаттерном и рабочим решением; для технических материалов вне микросервисов — два варианта кода: без Spring и на Spring Boot. Для тимлида — отдельный раздел о процессах, людях и результате.",
  },
  sources: [
    {
      title: "Design Patterns: Elements of Reusable Object-Oriented Software",
      note: "Э. Гамма, Р. Хелм, Р. Джонсон, Дж. Влиссидес — классический каталог GoF.",
      url: "https://www.oreilly.com/library/view/design-patterns-elements/0201633612/",
    },
    {
      title: "Refactoring.Guru",
      note: "Визуальные объяснения паттернов и рефакторинга.",
      url: "https://refactoring.guru/ru/design-patterns",
    },
    {
      title: "Microservices.io",
      note: "Каталог паттернов микросервисной архитектуры Криса Ричардсона.",
      url: "https://microservices.io/patterns/index.html",
    },
    {
      title: "Spring Boot Reference Documentation",
      note: "Официальная документация Spring Boot.",
      url: "https://docs.spring.io/spring-boot/index.html",
    },
    {
      title: "The Manager's Path",
      note: "Кэмиль Фурнье — практический путь инженерного менеджера: от тимлида до директора.",
      url: "https://www.oreilly.com/library/view/the-managers-path/9781491973882/",
    },
    {
      title: "An Elegant Puzzle",
      note: "Уилл Ларсон — системы, процессы и компромиссы инженерных организаций.",
      url: "https://www.oreilly.com/library/view/an-elegant-puzzle/9781732265189/",
    },
    {
      title: "Accelerate",
      note: "Николь Форсгрен, Джез Хамбл, Джин Ким — исследование DORA о скорости и надёжности доставки.",
      url: "https://itrevolution.com/product/accelerate/",
    },
  ],
  learningPath: [
    {
      number: "01",
      title: "Фундамент",
      description:
        "Сначала — принципы. SOLID, DRY, KISS и YAGNI задают критерии, по которым потом можно оценивать любую архитектуру.",
      links: [
        { label: "Принципы и подходы", href: "categories/principles.html" },
        { label: "SOLID", href: "patterns/solid.html" },
      ],
    },
    {
      number: "02",
      title: "Базовые паттерны",
      description:
        "Порождающие и структурные паттерны: создание объектов без жёстких связей, адаптеры, декораторы, фасады и композиция.",
      links: [
        { label: "Порождающие", href: "categories/creational.html" },
        { label: "Структурные", href: "categories/structural.html" },
      ],
    },
    {
      number: "03",
      title: "Поведение и архитектура",
      description:
        "Как объекты взаимодействуют и как из этого вырастают слои, гексагон и сценарии использования.",
      links: [
        { label: "Поведенческие", href: "categories/behavioral.html" },
        { label: "Архитектурные", href: "categories/architectural.html" },
      ],
    },
    {
      number: "04",
      title: "Распределённые системы",
      description:
        "Надёжность, согласованность данных и эксплуатация: от API Gateway и Circuit Breaker до Saga, Outbox и трассировки.",
      links: [
        { label: "Микросервисные паттерны", href: "categories/microservices.html" },
        { label: "Saga", href: "patterns/saga.html" },
      ],
    },
  ],
  featured: [
    "solid",
    "builder",
    "decorator",
    "strategy",
    "hexagonal-architecture",
    "saga",
  ],
  steps: [
    {
      number: "01",
      title: "Проблема",
      text: "До кода: в чём боль, какие симптомы и почему очевидное решение не помогает.",
    },
    {
      number: "02",
      title: "Антипаттерн",
      text: "Рабочий, но плохой пример. С разбором: что именно здесь сломается при изменении.",
    },
    {
      number: "03",
      title: "Решение",
      text: "Для технических материалов вне микросервисов — два варианта: чистая Java и Spring Boot. Плюс DI, конфигурация и границы ответственности.",
    },
    {
      number: "04",
      title: "Компромиссы",
      text: "Когда применять, когда не стоит, чем платим и с какими паттернами это сочетается.",
    },
  ],
};

export const categories = [
  {
    slug: "principles",
    title: "Принципы и подходы",
    shortTitle: "Принципы",
    navTitle: "Принципы",
    number: "01",
    icon: "compass",
    accent: "amber",
    description:
      "Фундамент, на котором держатся паттерны: SOLID, DRY, KISS, YAGNI и другие правила, помогающие принимать решения каждый день.",
    cardDescription:
      "SOLID, DRY, KISS, YAGNI, внедрение зависимостей и другие правила, которые делают код понятнее и устойчивее к изменениям.",
    subcategories: [
      {
        id: "solid-core",
        title: "SOLID",
        description:
          "Пять принципов объектного проектирования: обзор и отдельный глубокий разбор каждого.",
      },
      {
        id: "heuristics",
        title: "Подходы и эвристики",
        description:
          "DRY, KISS, YAGNI, композиция, закон Деметры, Fail Fast и другие практические ориентиры.",
      },
    ],
  },
  {
    slug: "creational",
    title: "Порождающие паттерны",
    shortTitle: "Порождающие",
    navTitle: "Порождающие",
    number: "02",
    icon: "cube",
    accent: "blue",
    description:
      "Отвечают на вопрос «как создавать объекты». Пять классических паттернов GoF и Object Pool — от Singleton до управления дорогими ресурсами.",
    cardDescription:
      "Singleton, фабрики, Builder, Prototype и пул объектов: создаём объекты так, чтобы код не зависел от конкретных классов.",
    subcategories: [],
  },
  {
    slug: "structural",
    title: "Структурные паттерны",
    shortTitle: "Структурные",
    navTitle: "Структурные",
    number: "03",
    icon: "layers",
    accent: "teal",
    description:
      "Как собирать объекты в более крупные структуры, сохраняя гибкость. Семь классических паттернов GoF — от Adapter до Proxy.",
    cardDescription:
      "Adapter, Bridge, Composite, Decorator, Facade, Flyweight и Proxy: соединяем объекты и системы, не усиливая связанность.",
    subcategories: [],
  },
  {
    slug: "behavioral",
    title: "Поведенческие паттерны",
    shortTitle: "Поведенческие",
    navTitle: "Поведенческие",
    number: "04",
    icon: "flow",
    accent: "violet",
    description:
      "Как объекты общаются и распределяют обязанности: одиннадцать паттернов GoF, Null Object, состояния, события и стратегии.",
    cardDescription:
      "Strategy, Observer, State, Command, Chain of Responsibility и другие способы выстроить взаимодействие объектов.",
    subcategories: [],
  },
  {
    slug: "architectural",
    title: "Архитектурные паттерны",
    shortTitle: "Архитектурные",
    navTitle: "Архитектура",
    number: "05",
    icon: "building",
    accent: "rose",
    description:
      "Крупные решения об организации кода: слои, MVC, репозитории, единица работы и архитектурные границы между доменом, приложением и инфраструктурой.",
    cardDescription:
      "Слоистая архитектура, MVC, Repository, Unit of Work, гексагон и Clean Architecture: где провести границы и куда направить зависимости.",
    subcategories: [],
  },
  {
    slug: "microservices",
    title: "Микросервисные паттерны",
    shortTitle: "Микросервисы",
    navTitle: "Микросервисы",
    number: "06",
    icon: "network",
    accent: "green",
    description:
      "Паттерны распределённых систем: от API Gateway и Service Discovery до Saga, Transactional Outbox и распределённой трассировки.",
    cardDescription:
      "Интеграция, надёжность, данные и эксплуатация: API Gateway, Circuit Breaker, Saga, Outbox, трассировка и другие паттерны распределённых систем.",
    subcategories: [
      {
        id: "integration",
        title: "Интеграция и API",
        description:
          "Как сервисы находят друг друга, общаются с клиентами и сохраняют контракты.",
      },
      {
        id: "reliability",
        title: "Надёжность",
        description:
          "Что делать, когда зависимость отвечает медленно, падает или получает слишком много запросов.",
      },
      {
        id: "data",
        title: "Данные и согласованность",
        description:
          "Согласованность и хранение данных без общей базы и распределённых транзакций.",
      },
      {
        id: "ops",
        title: "Эксплуатация и эволюция",
        description:
          "Конфигурация, развитие системы и наблюдаемость распределённых приложений.",
      },
    ],
  },
  {
    slug: "teamlead",
    title: "Тимлиду",
    shortTitle: "Тимлиду",
    navTitle: "Тимлиду",
    number: "07",
    icon: "users",
    accent: "slate",
    description:
      "Практический справочник тимлида бэкенд-команды: что от него требуется, как устроены процессы, люди и результат. Термины, шаблоны и чек-листы без теории ради теории.",
    cardDescription:
      "Роль и ответственность, найм и онбординг, 1-on-1, code review, инциденты, архитектура, метрики, шаблоны и инструменты.",
    subcategories: [
      {
        id: "role",
        title: "Роль и термины",
        description:
          "Что требуется от тимлида, границы ответственности, общий словарь терминов и практические чек-листы.",
      },
      {
        id: "process",
        title: "Процессы и качество",
        description:
          "Поток задач, планирование, code review, инциденты, архитектурные решения и техдолг.",
      },
      {
        id: "people",
        title: "Люди и развитие",
        description:
          "Найм, онбординг, 1-on-1, обратная связь, цели и карьерный рост разработчиков.",
      },
      {
        id: "delivery",
        title: "Результат и коммуникация",
        description:
          "Метрики, статус, ожидания стейкхолдеров, эскалации и разговоры о результате.",
      },
      {
        id: "toolkit",
        title: "Шаблоны и инструменты",
        description:
          "Готовые шаблоны созвонов, метрик и заметок: что копировать, как адаптировать и где хранить.",
      },
    ],
  },
];

export const categoryBySlug = Object.fromEntries(categories.map((c) => [c.slug, c]));

export const catalog = {
  title: "Все материалы",
  description:
    "Полный каталог: 14 принципов и подходов, 23 классических паттерна GoF и два дополнительных приёма, 6 архитектурных подходов, 20 паттернов для микросервисов и 18 материалов для тимлида. Ищите по названию, проблеме, термину или технологии.",
  levels: ["Базовый", "Средний", "Продвинутый"],
};
