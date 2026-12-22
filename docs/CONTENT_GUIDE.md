# Гид по контенту «Атласа паттернов»

Этот документ — контракт для всех, кто пишет страницы. Источник истины по составу страниц — `src/manifest.json`. В нём для каждой страницы заданы `slug`, `title`, `category`, `subcategory`, `order`, `level` и краткий `focus`. В JSON-файлах контента этих полей быть не должно: генератор берёт их из манифеста.

## Что получится на выходе

Одна страница = один JSON-объект в массиве. Файлы лежат в `content/` и называются по assignment. Например, `content/principles.json` — массив страниц категории «Принципы». Один файл может содержать несколько страниц; массив не должен быть пустым, дубликатов `slug` быть не должно.

Каждая страница должна давать читателю:

1. понятную формулировку проблемы;
2. реалистичный плохой код и объяснение, что именно в нём не так;
3. рабочую реализацию на Java 21 / Spring Boot 3.x;
4. границы применимости, компромиссы и связи с другими материалами.

## Схема объекта

```json
{
  "slug": "strategy",
  "tagline": "Короткий цепляющий тезис в одну-две фразы.",
  "summary": [
    "Первый абзац введения: зачем нужен паттерн и какую боль он снимает. Два-три предложения.",
    "Второй абзац: как идея проявляется в Spring Boot и что важно не упустить. Два-три предложения."
  ],
  "tags": ["GoF", "Spring Boot", "Поведенческие"],
  "problem": {
    "text": [
      "Абзац о проблеме. Что растёт, ломается или дублируется, когда паттерн не используют.",
      "Необязательный второй абзац с уточнением."
    ],
    "symptoms": [
      "Конкретный симптом № 1.",
      "Конкретный симптом № 2.",
      "Конкретный симптом № 3."
    ]
  },
  "bad": {
    "title": "Название антипаттерна",
    "description": "Одно-два предложения: что делает пример и почему это плохо.",
    "filename": "OrderService.java",
    "language": "java",
    "code": "public class OrderService {\n    // полный и осмысленный плохой пример\n}",
    "problems": [
      {
        "title": "Первая проблема",
        "text": "Объяснение последствия: что произойдёт при добавлении новой возможности."
      },
      {
        "title": "Вторая проблема",
        "text": "Объяснение последствия."
      },
      {
        "title": "Третья проблема",
        "text": "Объяснение последствия."
      }
    ]
  },
  "solution": {
    "title": "Название решения",
    "description": [
      "Абзац о том, как устроено решение и почему оно работает."
    ],
    "framework": "Spring Boot 3.x",
    "files": [
      {
        "filename": "ShippingStrategy.java",
        "language": "java",
        "code": "public interface ShippingStrategy {\n    long quote(Order order);\n}"
      }
    ],
    "points": [
      {
        "title": "Что даёт решение",
        "text": "Короткое объяснение механизма: DI, жизненный цикл бина, обратная сторона и т.п."
      },
      {
        "title": "Ещё один механизм",
        "text": "Объяснение."
      },
      {
        "title": "Третий механизм",
        "text": "Объяснение."
      }
    ]
  },
  "whenToUse": [
    "Ситуация № 1, когда паттерн уместен.",
    "Ситуация № 2.",
    "Ситуация № 3."
  ],
  "whenNotToUse": [
    "Ситуация № 1, когда паттерн принесёт больше вреда.",
    "Ситуация № 2.",
    "Ситуация № 3."
  ],
  "pros": [
    "Плюс № 1.",
    "Плюс № 2.",
    "Плюс № 3."
  ],
  "cons": [
    "Минус № 1.",
    "Минус № 2.",
    "Минус № 3."
  ],
  "related": ["factory-method", "open-closed"]
}
```

### Служебные поля

- `slug` — строго из manifest. Только строчные латинские буквы, дефисы.
- `tagline` — 1–2 предложения, 90–220 символов. Используется в карточках, поиске и подзаголовке страницы. Не начинайте со слова «Паттерн».
- `summary` — ровно 2 абзаца, каждый 2–4 предложения. Не повторяйте `tagline` дословно.
- `tags` — 2–4 коротких тега. Для GoF уместен тег «GoF», для микросервисов — «Spring Cloud» / «Resilience4j» и т.п.
- `problem.text` — 1–2 абзаца. Опишите боль до появления решения.
- `problem.symptoms` — 3–4 наблюдаемых признака. Не дублируйте формулировки из абзацев.
- `bad.title` / `solution.title` — короткие заголовки-подписи для кодовых блоков.
- `bad.description` / `solution.description` — 1–2 абзаца. В `solution.description` объясните ключевой механизм, а не пересказывайте код.
- `bad.problems` / `solution.points` — 3–4 пункта с заголовком и объяснением. В `bad.problems` говорите о последствиях, а в `solution.points` — о механике Spring Boot и связанных ограничениях.
- `whenToUse`, `whenNotToUse`, `pros`, `cons` — по 3–4 пункта. Пункты должны быть содержательными, не общими словами.
- `related` — 2–5 slug'ов из manifest, не саму страницу. Комбинируйте близкие паттерны и контрастные альтернативы. Для страницы `solid` — ровно пять дочерних принципов.
- `pillars` — только для страницы `solid`. Массив ровно из пяти объектов:
  `{"letter": "S", "title": "Single Responsibility", "description": "Одно предложение.", "slug": "single-responsibility"}`.
  Для остальных страниц поле запрещено.

### Кодовые поля

- `bad.code` — одна строка с полным кодом. Язык `language` у плохого примера — `java`.
- `solution.framework` — короткая подпись, например:
  `"Spring Boot 3.x"`, `"Spring Boot 3.x · Spring Cloud Gateway"`, `"Spring Boot 3.x · Spring Data JPA"`, `"Spring Boot 3.x · Spring Cloud Contract"`.
- `solution.files` — от 1 до 4 файлов. Каждый файл — объект `filename`, `language`, `code`.
- Допустимые значения `language`: `java`, `yaml`, `properties`, `xml`, `sql`, `bash`, `json`, `html`, `text`. Код на Java — обязателен хотя бы в одном файле. Для облачных паттернов допустимы YAML/properties в дополнение к Java.
- В `filename` указывайте имя файла с расширением, например `OrderState.java`, `application.yml`.
- Код — без Markdown-обёрток, без тройных бэктиков, без `...`-заглушек. Если классы сокращены, оставьте компилируемый фрагмент с нужными импортами или понятными ссылками на соседние классы; не пишите «тут магия» и не заменяйте реализацию комментарием.
- Импорты можно опускать, если классы очевидны, но не опускайте ключевые импорты Spring/Resilience4j, когда без них теряется смысл. Компилируемость важнее минимализма: если используете аннотацию Resilience4j, используйте правильный пакет и сигнатуру fallback-метода.
- Плохой и хороший примеры должны решать одну и ту же задачу. Хороший код должен быть настоящим исправлением, а не другим паттерном. Избегайте наукообразия ради паттерна: если в задаче достаточно простого решения, так и скажите.

### Оформление текста

- Язык — русский. Технические термины и идентификаторы — английские.
- В строках текста можно использовать `обратные кавычки` для кода и `**жирный**` для акцента. Никакого Markdown-заголовков, списков, таблиц, HTML и ссылок внутри строк: все перечисления задаются массивами.
- Пишите полными предложениями. Без канцелярита, без «в современном мире», без воды и без рекламных обещаний.
- Не используйте эмодзи. Тире — «—», кавычки — «ёлочки» при необходимости.
- Не повторяйте один и тот же пример из страницы в страницу. Домены примеров (заказы, платежи, доставка, бронирования, склад, телеком, медицина, образование, игры) можно и нужно варьировать.

## Второй вариант решения — без Spring

Для всех технических страниц (`kind: "pattern"`) вне категории `microservices` обязателен второй вариант решения — `plainSolution`: тот же приём, но на чистой Java 21 без Spring. Guide-страницы раздела `teamlead` это поле не используют. Он показывается на странице вместе с основным Spring-примером.

```json
"plainSolution": {
  "title": "Название варианта без Spring",
  "description": ["Абзац о решении и ручной сборке зависимостей."],
  "framework": "Java 21 · без Spring",
  "files": [
    {"filename": "Application.java", "language": "java", "code": "public final class Application {\n    public static void main(String[] args) {\n        System.out.println(\"ok\");\n    }\n}"}
  ],
  "points": [
    {"title": "Почему работает", "text": "Объяснение."}
  ]
}
```

Требования к `plainSolution`: 1–4 Java-файла, только `language: "java"`, никакого Spring (`org.springframework`, аннотации `@Service`, `@Configuration`, `@Bean`, `@Transactional`, `@RestController` и т.п.), Lombok, JPA, CDI и внешних библиотек. Зависимости собираются вручную через конструкторы и `new`. Для некоторых паттернов уместен `main` или composition root. Полный гид — [PLAIN_VARIANT_GUIDE.md](./PLAIN_VARIANT_GUIDE.md). Для материалов тимлида действует отдельная схема — [TEAMLEAD_GUIDE.md](./TEAMLEAD_GUIDE.md).

## Технические требования к примерам

Целевой стек — **Java 21, Spring Boot 3.x**. Это учебные, но реалистичные примеры.

- Java: `record` для DTO и значений, `sealed interface` там, где это уместно, `switch`-выражения, `Optional` по делу, `List.copyOf`, `var` умеренно. Не используйте Lombok.
- Spring Boot: конструкторное внедрение, `final`-поля, `@Service`, `@Component`, `@Configuration`, `@Bean`, `@RestController`, `@RestControllerAdvice`, `@Valid`, `@Transactional`, `ApplicationEventPublisher`, `@EventListener`, `@TransactionalEventListener`, `@ConfigurationProperties`, `@Profile`, `@Qualifier`, `@Order`, `ObjectProvider`, `@Scheduled`, `JdbcTemplate`, `JpaTemplate`/`EntityManager` — только реально существующие API.
- Только `jakarta.*`, не `javax.*`. Никаких `WebSecurityConfigurerAdapter` и прочих удалённых API.
- Не используйте `@Autowired` на полях; внедряйте через конструктор.
- В плохом коде допустимы намеренные ошибки, но они должны быть реалистичными: `new` внутри сервиса, `if`/`else` по типам, статический singleton, ручное копирование, отсутствие транзакции, публикация события до коммита, unbounded retry, общий пул потоков, `null`-проверки и т.п.
- В хорошем коде показывайте не только структуру паттерна, но и его жизнь в Spring Boot: бины, DI, конфигурацию, профили, события, транзакции.
- Если нужна библиотека вне Spring Boot, используйте только общеизвестные: Resilience4j, Spring Cloud (Gateway, OpenFeign, LoadBalancer, Config, Contract, CircuitBreaker), Micrometer Tracing, Spring Retry. Не придумывайте артефакты и классы. Если зависимость не входит в стандартный Spring Boot starter, упомяните её в `solution.description` или комментарии.
- Для микросервисов ориентируйтесь на актуальные API Spring Cloud 2023.x/2024.x: `spring-cloud-starter-gateway`, `spring-cloud-starter-netflix-eureka-server`, `spring-cloud-starter-openfeign`, `spring-cloud-starter-config`, `spring-cloud-starter-contract-verifier`, `spring-cloud-starter-circuitbreaker-resilience4j`. Не используйте Spring Cloud Netflix Ribbon/Zuul и Spring Cloud Sleuth: они устарели.
- Трассировка: Micrometer Tracing (`io.micrometer.tracing.Tracer`, `Span`, `@Observed`, W3C propagation), а не Sleuth. Не выдумывайте свойства Spring Boot: сверяйтесь с известными вам API; если сомневаетесь, используйте стандартные аннотации и явно настраиваемые бины.
- Для API Gateway используйте свойства `spring.cloud.gateway.routes`, `predicates`, `filters` (Boot 3 / Spring Cloud Gateway 4.x), а не старые Zuul-конфиги.
- Для Spring Cloud Config клиент в Boot 3 использует `spring.config.import=optional:configserver:...`.
- Resilience4j: аннотации из `io.github.resilience4j.*.annotation`, fallback-метод с той же сигнатурой и дополнительным исключением в конце. Не смешивайте `@Retry` и `@Retryable` на одной странице без объяснения.
- Не обещайте «ровно один» экземпляр в кластере Kubernetes, если речь про Spring singleton: бин один на контекст приложения, а не на весь кластер.
- Если используете `@Async`, `@Scheduled` или `@FeignClient`, покажите включение `@EnableAsync`, `@EnableScheduling` или `@EnableFeignClients` либо явно объясните, где оно выполняется.
- Не путайте паттерны: Spring `@Transactional` — это Unit of Work/Proxy, `@EventListener` — Observer, `@Bean` — не автоматически Factory Method. Объясняйте связь точно.

## Объём

- `bad.code` — обычно 20–45 строк.
- Каждый файл решения — обычно 20–80 строк, суммарно ориентир до 120 строк на страницу. Если без дополнительного кода пример теряет смысл или становится некомпилируемым, допустимо больше. Если для микросервисного паттерна нужна конфигурация, допустим YAML на 10–25 строк плюс Java на 20–40 строк.
- Никаких страниц-заглушек, «TODO», «аналогично предыдущему» и пересказа без примера.
- Не копируйте друг у друга страницы. У каждого паттерна своя проблема, свой пример и свой набор компромиссов.

## Схемы

Для технического паттерна схема хранится отдельно от JSON — в `src/diagrams/` в файле своей категории. Ключ объекта — `slug` страницы из `src/manifest.json`. Загрузчик сам добавляет схему на страницу, в оглавление, поисковый индекс и показывает предупреждение, если технический паттерн остался без неё.

Минимальный пример:

```js
import { n, e } from "./helpers.mjs";

export const diagrams = {
  "my-pattern": {
    title: "Как устроен паттерн",
    caption: "Одно-два предложения: кто с кем взаимодействует и почему это важно.",
    height: 340,
    nodes: [
      n("client", 30, 120, 170, 70, "Клиент", { subtitle: "инициатор" }),
      n("core", 300, 120, 200, 70, "Ядро", { tone: "core" }),
    ],
    edges: [
      e("client", "core", { label: "вызов", tone: "accent" }),
    ],
  },
};
```

- Ширина холста — 820; координаты `x`, `y`, `w`, `h` задаются в этих единицах.
- `nodes` — прямоугольники, `pill`, `hex`, `cylinder`, `document`, `note` и другие формы из `scripts/lib/diagram.mjs`. Тона: `paper`, `accent`, `core`, `muted`, `good`, `warn`, `danger`.
- `edges` — связи с автоматической привязкой к краям узлов. `via` задаёт промежуточные точки, `labelDx`/`labelDy` сдвигают подпись, `style: "dashed"` делает пунктир, `arrow: "both"` — двустороннюю стрелку.
- `panels` группируют узлы, `texts` добавляет подписи без рамок. Цвета берутся из темы категории, поэтому одна и та же схема автоматически становится синей, бирюзовой, фиолетовой, красной или зелёной.
- После изменения схем запустите `npm run verify`: генератор проверит метаданные, соберёт страницу и проверит дубли `id` в SVG.

## Проверка перед сдачей

1. Убедитесь, что JSON парсится:
   `node -e "JSON.parse(require('fs').readFileSync('content/ВАШ_ФАЙЛ.json','utf8'))"`
2. Проверьте, что все `slug` из assignment присутствуют, лишних нет, а `related` ссылаются только на slug'и из `src/manifest.json`.
3. Проверьте отсутствие Markdown-разметки в текстовых полях (кроме разрешённых `обратных кавычек` и `**жирного**`), отсутствие `...` и незаполненных фрагментов в коде.
4. Проверьте, что у страницы `solid` есть `pillars` из пяти пунктов, а у остальных этого поля нет.

## Пример (структура, не для копирования)

```json
{
  "slug": "sample-page",
  "tagline": "Короткий тезис о том, какую проблему решает приём.",
  "summary": [
    "Первый абзац введения с описанием боли и идеи решения.",
    "Второй абзац о том, как это выглядит в Spring Boot."
  ],
  "tags": ["Архитектура", "Spring Boot"],
  "problem": {
    "text": ["Описание проблемы."],
    "symptoms": ["Симптом 1.", "Симптом 2.", "Симптом 3."]
  },
  "bad": {
    "title": "Так делать не стоит",
    "description": "Описание плохого примера.",
    "filename": "OrderService.java",
    "language": "java",
    "code": "public class OrderService {\n    public void process(Order order) {\n        if (order.total() > 1000) {\n            order.applyDiscount(10);\n        }\n        repository.save(order);\n        mailSender.send(order.email());\n    }\n}",
    "problems": [
      {"title": "Проблема 1", "text": "Последствие."},
      {"title": "Проблема 2", "text": "Последствие."},
      {"title": "Проблема 3", "text": "Последствие."}
    ]
  },
  "solution": {
    "title": "Так лучше",
    "description": ["Описание решения."],
    "framework": "Spring Boot 3.x",
    "files": [
      {"filename": "OrderService.java", "language": "java", "code": "public class OrderService {\n    private final OrderRepository repository;\n\n    public OrderService(OrderRepository repository) {\n        this.repository = repository;\n    }\n\n    public void process(Order order) {\n        repository.save(order);\n    }\n}"}
    ],
    "points": [
      {"title": "Механизм 1", "text": "Объяснение."},
      {"title": "Механизм 2", "text": "Объяснение."},
      {"title": "Механизм 3", "text": "Объяснение."}
    ]
  },
  "whenToUse": ["Условие 1.", "Условие 2.", "Условие 3."],
  "whenNotToUse": ["Условие 1.", "Условие 2.", "Условие 3."],
  "pros": ["Плюс 1.", "Плюс 2.", "Плюс 3."],
  "cons": ["Минус 1.", "Минус 2.", "Минус 3."],
  "related": ["repository", "facade"]
}
```
