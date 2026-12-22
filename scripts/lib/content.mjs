import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { site, categories, categoryBySlug, catalog } from "../../src/config.mjs";
import { diagrams } from "../../src/diagrams/index.mjs";

export const ROOT = fileURLToPath(new URL("../../", import.meta.url));
const MANIFEST_PATH = path.join(ROOT, "src", "manifest.json");
const CONTENT_DIR = path.join(ROOT, "content");

const ALLOWED_LANGUAGES = new Set([
  "java",
  "yaml",
  "properties",
  "xml",
  "sql",
  "bash",
  "json",
  "html",
  "text",
]);

const standardGofExtras = new Set(["object-pool", "null-object"]);
const featuredSlugs = new Set(site.featured);

const PLAIN_FORBIDDEN_TOKENS = [
  "org.springframework",
  "springframework",
  "@SpringBootApplication",
  "@Service",
  "@Component",
  "@Configuration",
  "@Bean",
  "@Autowired",
  "@Transactional",
  "@Repository",
  "@RestController",
  "@Controller",
  "@RequestMapping",
  "@GetMapping",
  "@PostMapping",
  "@PutMapping",
  "@DeleteMapping",
  "@PatchMapping",
  "@ConfigurationProperties",
  "@Enable",
  "JdbcTemplate",
  "JdbcClient",
  "RestClient",
  "WebClient",
  "ApplicationEventPublisher",
  "@EventListener",
  "@TransactionalEventListener",
  "@Scheduled",
  "@Async",
  "@PreAuthorize",
  "@Profile",
  "@Scope",
  "@Order",
  "@Qualifier",
  "@Value",
  "@JmsListener",
  "@KafkaListener",
  "@KafkaHandler",
  "KafkaTemplate",
  "JpaRepository",
  "@Entity",
  "@FeignClient",
  "EnableFeignClients",
  "EnableScheduling",
  "EnableAsync",
  "EnableEurekaServer",
  "EnableConfigServer",
  "RefreshScope",
  "JsonDeserializer",
  "JsonSerializer",
  "spring.json",
  "@Inject",
  "@Named",
  "lombok",
  "jakarta.",
  "javax.inject",
  "org.hibernate",
  "com.google.inject",
  "io.micronaut",
  "io.quarkus",
  "com.fasterxml",
  "org.slf4j",
  "org.apache.",
  "org.junit",
  "junit.",
];

export function normalizeText(value) {
  return String(value)
    .toLowerCase()
    .replace(/ё/g, "е")
    .replace(/\s+/g, " ")
    .trim();
}

export function stripMarkup(value) {
  return String(value)
    .replace(/`([^`]+)`/g, "$1")
    .replace(/\*\*([^*]+)\*\*/g, "$1")
    .replace(/\s+/g, " ")
    .trim();
}

function isNonEmptyString(value) {
  return typeof value === "string" && value.trim().length > 0;
}

function isStringArray(value, min = 1) {
  return (
    Array.isArray(value) &&
    value.length >= min &&
    value.every((item) => isNonEmptyString(item))
  );
}

function isPointArray(value, min = 1) {
  return (
    Array.isArray(value) &&
    value.length >= min &&
    value.every(
      (item) =>
        item &&
        typeof item === "object" &&
        isNonEmptyString(item.title) &&
        isNonEmptyString(item.text),
    )
  );
}

function words(value) {
  const clean = stripMarkup(value);
  return clean ? clean.split(/\s+/).length : 0;
}

function countCodeLines(value) {
  return String(value)
    .split("\n")
    .filter((line) => line.trim().length > 0).length;
}

function collectGuideSectionText(page, { includeCode = false } = {}) {
  const parts = [];
  let codeLines = 0;
  const push = (value) => {
    if (isNonEmptyString(value)) parts.push(value);
  };

  for (const section of Array.isArray(page.sections) ? page.sections : []) {
    if (!section || typeof section !== "object") continue;
    push(section.title);
    push(section.lede);
    for (const block of Array.isArray(section.blocks) ? section.blocks : []) {
      if (!block || typeof block !== "object") continue;
      push(block.title);
      push(block.caption);
      switch (block.type) {
        case "paragraphs":
        case "bullets":
        case "checklist":
          if (Array.isArray(block.items)) block.items.forEach(push);
          break;
        case "steps":
          if (Array.isArray(block.items)) {
            for (const item of block.items) {
              if (!item || typeof item !== "object") continue;
              push(item.title);
              push(item.text);
            }
          }
          break;
        case "table":
          if (Array.isArray(block.columns)) block.columns.forEach(push);
          if (Array.isArray(block.rows)) {
            for (const row of block.rows) {
              if (!Array.isArray(row)) continue;
              row.forEach(push);
            }
          }
          break;
        case "callout":
          push(block.text);
          break;
        case "terms":
          if (Array.isArray(block.items)) {
            for (const item of block.items) {
              if (!item || typeof item !== "object") continue;
              push(item.term);
              push(item.definition);
            }
          }
          break;
        case "code":
          if (includeCode) {
            if (isNonEmptyString(block.code)) codeLines += countCodeLines(block.code);
          } else {
            push(block.label);
            push(block.filename);
          }
          break;
        default:
          break;
      }
    }
  }
  return { parts, codeLines };
}

function calculateGuideReadingTime(page) {
  const intro = [
    page.tagline,
    ...(Array.isArray(page.summary) ? page.summary : []),
    ...(Array.isArray(page.tags) ? page.tags : []),
  ];
  const { parts, codeLines } = collectGuideSectionText(page, { includeCode: true });
  const prose = [...intro, ...parts].reduce((total, item) => total + words(item), 0);
  return Math.max(1, Math.ceil(prose / 185 + codeLines / 65));
}

function calculateReadingTime(page) {
  if (page.kind === "guide") return calculateGuideReadingTime(page);

  const proseItems = [
    page.tagline,
    ...page.summary,
    ...page.problem.text,
    ...page.problem.symptoms,
    page.bad.title,
    page.bad.description,
    ...page.bad.problems.flatMap((item) => [item.title, item.text]),
    page.solution.title,
    ...page.solution.description,
    ...page.solution.points.flatMap((item) => [item.title, item.text]),
    ...page.whenToUse,
    ...page.whenNotToUse,
    ...page.pros,
    ...page.cons,
    ...page.tags,
  ];

  if (page.plainSolution) {
    proseItems.push(
      page.plainSolution.title,
      ...page.plainSolution.description,
      ...page.plainSolution.points.flatMap((item) => [item.title, item.text]),
    );
  }

  const prose = proseItems.reduce((total, item) => total + words(item), 0);

  const codeLines =
    countCodeLines(page.bad.code) +
    page.solution.files.reduce((total, file) => total + countCodeLines(file.code), 0) +
    (page.plainSolution
      ? page.plainSolution.files.reduce((total, file) => total + countCodeLines(file.code), 0)
      : 0);

  return Math.max(1, Math.ceil(prose / 185 + codeLines / 65));
}

function validatePlainSolution(slug, page, errors) {
  if (page.kind === "guide") {
    if (page.plainSolution !== undefined) {
      errors.push(`${slug}: plainSolution не используется для guide-страниц.`);
    }
    return;
  }

  if (page.categorySlug === "microservices") {
    if (page.plainSolution !== undefined) {
      errors.push(`${slug}: plainSolution допустим только для страниц вне микросервисной категории.`);
    }
    return;
  }

  if (page.plainSolution === undefined) {
    errors.push(`${slug}: для страницы вне микросервисов обязателен plainSolution — второй вариант без Spring.`);
    return;
  }

  const plain = page.plainSolution;
  if (!plain || typeof plain !== "object" || Array.isArray(plain)) {
    errors.push(`${slug}: plainSolution должен быть объектом.`);
    return;
  }

  if (!isNonEmptyString(plain.title)) {
    errors.push(`${slug}: plainSolution.title обязателен.`);
  }
  if (!isStringArray(plain.description)) {
    errors.push(`${slug}: plainSolution.description должен быть массивом непустых строк.`);
  }
  if (plain.framework !== "Java 21 · без Spring") {
    errors.push(`${slug}: plainSolution.framework должен быть «Java 21 · без Spring».`);
  }
  if (!Array.isArray(plain.files) || plain.files.length === 0 || plain.files.length > 4) {
    errors.push(`${slug}: plainSolution.files должен содержать от одного до четырёх файлов.`);
  } else {
    for (const [index, file] of plain.files.entries()) {
      if (!file || typeof file !== "object") {
        errors.push(`${slug}: plainSolution.files[${index}] должен быть объектом.`);
        continue;
      }
      if (!isNonEmptyString(file.filename) || !file.filename.endsWith(".java")) {
        errors.push(`${slug}: plainSolution.files[${index}].filename должен быть Java-файлом.`);
      }
      if (file.language !== "java") {
        errors.push(`${slug}: в plainSolution допустим только language "java".`);
      }
      if (!isNonEmptyString(file.code)) {
        errors.push(`${slug}: plainSolution.files[${index}].code должен быть непустым.`);
      } else {
        const forbidden = PLAIN_FORBIDDEN_TOKENS.find((token) => file.code.includes(token));
        if (forbidden) {
          errors.push(
            `${slug}: в plainSolution.files[${index}] найден запрещённый след «${forbidden}» — пример должен быть на чистой Java без Spring и внешних библиотек.`,
          );
        }
      }
    }
  }
  if (!isPointArray(plain.points, 3)) {
    errors.push(`${slug}: plainSolution.points должен содержать минимум три пункта с title и text.`);
  }
}

function validateIntroFields(slug, page, errors) {
  if (!isNonEmptyString(page.tagline)) {
    errors.push(`${slug}: отсутствует tagline.`);
  } else if (page.tagline.length < 60 || page.tagline.length > 260) {
    errors.push(`${slug}: tagline должен быть длиной 60–260 символов (сейчас ${page.tagline.length}).`);
  }

  if (!isStringArray(page.summary, 2)) {
    errors.push(`${slug}: summary должен содержать минимум два непустых абзаца.`);
  }

  if (!isStringArray(page.tags, 2) || page.tags.length > 5) {
    errors.push(`${slug}: tags должен содержать 2–5 непустых тегов.`);
  }
}

function validateTextFields(slug, page, errors) {
  const requireText = (value, field, min = 1) => {
    if (!isNonEmptyString(value)) {
      errors.push(`${slug}: поле «${field}» должно быть непустой строкой.`);
    } else if (value.trim().length < min) {
      errors.push(`${slug}: поле «${field}» слишком короткое.`);
    }
  };

  validateIntroFields(slug, page, errors);

  if (!page.problem || typeof page.problem !== "object") {
    errors.push(`${slug}: отсутствует блок problem.`);
  } else {
    if (!isStringArray(page.problem.text)) {
      errors.push(`${slug}: problem.text должен быть массивом непустых строк.`);
    }
    if (!isStringArray(page.problem.symptoms, 3)) {
      errors.push(`${slug}: problem.symptoms должен содержать минимум три пункта.`);
    }
  }

  if (!page.bad || typeof page.bad !== "object") {
    errors.push(`${slug}: отсутствует блок bad.`);
  } else {
    requireText(page.bad.title, "bad.title");
    requireText(page.bad.description, "bad.description");
    requireText(page.bad.filename, "bad.filename");
    requireText(page.bad.code, "bad.code");
    if (!ALLOWED_LANGUAGES.has(page.bad.language)) {
      errors.push(`${slug}: bad.language должен быть одним из допустимых значений.`);
    }
    if (!isPointArray(page.bad.problems, 3)) {
      errors.push(`${slug}: bad.problems должен содержать минимум три пункта с title и text.`);
    }
  }

  if (!page.solution || typeof page.solution !== "object") {
    errors.push(`${slug}: отсутствует блок solution.`);
  } else {
    requireText(page.solution.title, "solution.title");
    requireText(page.solution.framework, "solution.framework");
    if (!isStringArray(page.solution.description)) {
      errors.push(`${slug}: solution.description должен быть массивом непустых строк.`);
    }
    if (!Array.isArray(page.solution.files) || page.solution.files.length === 0) {
      errors.push(`${slug}: solution.files должен быть непустым массивом.`);
    } else {
      if (page.solution.files.length > 4) {
        errors.push(`${slug}: solution.files должен содержать не больше четырёх файлов.`);
      }
      for (const [index, file] of page.solution.files.entries()) {
        if (!file || typeof file !== "object") {
          errors.push(`${slug}: solution.files[${index}] должен быть объектом.`);
          continue;
        }
        requireText(file.filename, `solution.files[${index}].filename`);
        requireText(file.code, `solution.files[${index}].code`);
        if (!ALLOWED_LANGUAGES.has(file.language)) {
          errors.push(
            `${slug}: solution.files[${index}].language имеет недопустимое значение «${file.language}».`,
          );
        }
      }
      if (!page.solution.files.some((file) => file.language === "java")) {
        errors.push(`${slug}: в solution.files должен быть хотя бы один файл на Java.`);
      }
    }
    if (!isPointArray(page.solution.points, 3)) {
      errors.push(`${slug}: solution.points должен содержать минимум три пункта с title и text.`);
    }
  }

  if (!isStringArray(page.whenToUse, 3)) {
    errors.push(`${slug}: whenToUse должен содержать минимум три пункта.`);
  }
  if (!isStringArray(page.whenNotToUse, 3)) {
    errors.push(`${slug}: whenNotToUse должен содержать минимум три пункта.`);
  }
  if (!isStringArray(page.pros, 3)) {
    errors.push(`${slug}: pros должен содержать минимум три пункта.`);
  }
  if (!isStringArray(page.cons, 3)) {
    errors.push(`${slug}: cons должен содержать минимум три пункта.`);
  }
}

const DIAGRAM_CATEGORIES = new Set([
  "creational",
  "structural",
  "behavioral",
  "architectural",
  "microservices",
]);

function validateDiagram(slug, diagram, errors) {
  if (diagram === undefined || diagram === null) return;
  if (!diagram || typeof diagram !== "object" || Array.isArray(diagram)) {
    errors.push(`${slug}: diagram должен быть объектом.`);
    return;
  }
  if (!isNonEmptyString(diagram.title)) {
    errors.push(`${slug}: diagram.title должен быть непустой строкой.`);
  }
  if (!isNonEmptyString(diagram.caption)) {
    errors.push(`${slug}: diagram.caption должен быть непустой строкой.`);
  }
  if (!Array.isArray(diagram.nodes) || diagram.nodes.length === 0) {
    errors.push(`${slug}: diagram.nodes должен содержать хотя бы один узел.`);
  }
  if (!Number.isFinite(Number(diagram.height)) || Number(diagram.height) < 200) {
    errors.push(`${slug}: diagram.height должен быть числом не меньше 200.`);
  }
}

function validateGuideBlock(slug, sectionId, block, index, errors) {
  const where = `${slug}: section «${sectionId}», блок ${index + 1}`;
  if (!block || typeof block !== "object" || Array.isArray(block)) {
    errors.push(`${where}: блок должен быть объектом.`);
    return;
  }
  if (block.title !== undefined && !isNonEmptyString(block.title)) {
    errors.push(`${where}: title должен быть непустой строкой.`);
  }

  switch (block.type) {
    case "paragraphs":
      if (!isStringArray(block.items, 1)) {
        errors.push(`${where}: paragraphs.items должен быть непустым массивом строк.`);
      }
      break;
    case "bullets":
    case "checklist":
      if (!isStringArray(block.items, 2)) {
        errors.push(`${where}: ${block.type}.items должен содержать минимум два пункта.`);
      }
      break;
    case "steps":
      if (!isPointArray(block.items, 2)) {
        errors.push(`${where}: steps.items должен содержать минимум два шага с title и text.`);
      }
      break;
    case "table": {
      const columnsValid =
        Array.isArray(block.columns) &&
        block.columns.length >= 2 &&
        block.columns.length <= 6 &&
        block.columns.every(isNonEmptyString);
      if (!columnsValid) {
        errors.push(`${where}: table.columns должен содержать от двух до шести непустых заголовков.`);
      }
      if (block.caption !== undefined && !isNonEmptyString(block.caption)) {
        errors.push(`${where}: table.caption должен быть непустой строкой.`);
      }
      if (!Array.isArray(block.rows) || block.rows.length < 2) {
        errors.push(`${where}: table.rows должен содержать минимум две строки.`);
      } else if (columnsValid) {
        for (const [rowIndex, row] of block.rows.entries()) {
          if (
            !Array.isArray(row) ||
            row.length !== block.columns.length ||
            !row.every(isNonEmptyString)
          ) {
            errors.push(
              `${where}: table.rows[${rowIndex}] должен содержать ${block.columns.length} непустых ячеек.`,
            );
          }
        }
      }
      break;
    }
    case "callout":
      if (!["note", "tip", "warning"].includes(block.tone)) {
        errors.push(`${where}: callout.tone должен быть note, tip или warning.`);
      }
      if (!isNonEmptyString(block.text)) {
        errors.push(`${where}: callout.text должен быть непустой строкой.`);
      }
      break;
    case "terms":
      if (
        !Array.isArray(block.items) ||
        block.items.length < 2 ||
        !block.items.every(
          (item) =>
            item &&
            typeof item === "object" &&
            isNonEmptyString(item.term) &&
            isNonEmptyString(item.definition),
        )
      ) {
        errors.push(`${where}: terms.items должен содержать минимум два термина с term и definition.`);
      }
      break;
    case "code":
      if (!isNonEmptyString(block.filename)) {
        errors.push(`${where}: code.filename обязателен.`);
      }
      if (!ALLOWED_LANGUAGES.has(block.language)) {
        errors.push(`${where}: code.language имеет недопустимое значение «${block.language}».`);
      }
      if (!isNonEmptyString(block.code)) {
        errors.push(`${where}: code.code обязателен.`);
      }
      if (block.label !== undefined && !isNonEmptyString(block.label)) {
        errors.push(`${where}: code.label должен быть непустой строкой.`);
      }
      break;
    default:
      errors.push(`${where}: неизвестный тип блока «${block.type}».`);
  }
}

function validateGuideFields(slug, page, errors) {
  validateIntroFields(slug, page, errors);

  if (!Array.isArray(page.sections) || page.sections.length < 3 || page.sections.length > 8) {
    errors.push(`${slug}: sections должен содержать от трёх до восьми разделов.`);
    return;
  }

  const sectionIds = new Set();
  for (const [index, section] of page.sections.entries()) {
    const where = `${slug}: sections[${index}]`;
    if (!section || typeof section !== "object" || Array.isArray(section)) {
      errors.push(`${where}: раздел должен быть объектом.`);
      continue;
    }
    if (!isNonEmptyString(section.id) || !/^[a-z0-9]+(?:-[a-z0-9]+)*$/.test(section.id)) {
      errors.push(`${where}: id должен быть непустым kebab-case идентификатором.`);
    } else if (section.id === "related") {
      errors.push(`${where}: id «related» зарезервирован для раздела связанных материалов.`);
    } else if (sectionIds.has(section.id)) {
      errors.push(`${where}: id «${section.id}» повторяется.`);
    } else {
      sectionIds.add(section.id);
    }
    if (!isNonEmptyString(section.title)) {
      errors.push(`${where}: title обязателен.`);
    }
    if (section.lede !== undefined && !isNonEmptyString(section.lede)) {
      errors.push(`${where}: lede должен быть непустой строкой.`);
    }
    if (!Array.isArray(section.blocks) || section.blocks.length === 0) {
      errors.push(`${where}: blocks должен быть непустым массивом.`);
      continue;
    }
    for (const [blockIndex, block] of section.blocks.entries()) {
      validateGuideBlock(slug, section.id, block, blockIndex, errors);
    }
  }
}

function validatePillars(slug, page, errors, manifestBySlug) {
  if (slug === "solid") {
    if (!Array.isArray(page.pillars) || page.pillars.length !== 5) {
      errors.push(`${slug}: pillars должен содержать ровно пять принципов.`);
      return;
    }
    for (const [index, pillar] of page.pillars.entries()) {
      if (
        !pillar ||
        typeof pillar !== "object" ||
        !isNonEmptyString(pillar.letter) ||
        !isNonEmptyString(pillar.title) ||
        !isNonEmptyString(pillar.description) ||
        !isNonEmptyString(pillar.slug)
      ) {
        errors.push(`${slug}: pillars[${index}] должен содержать letter, title, description и slug.`);
      } else if (!manifestBySlug.has(pillar.slug) || pillar.slug === slug) {
        errors.push(`${slug}: pillars[${index}] ссылается на неизвестную страницу «${pillar.slug}».`);
      }
    }
  } else if (page.pillars !== undefined) {
    errors.push(`${slug}: поле pillars допустимо только для страницы solid.`);
  }
}

export function loadSite() {
  const manifest = JSON.parse(fs.readFileSync(MANIFEST_PATH, "utf8"));
  const errors = [];
  const warnings = [];

  if (!Array.isArray(manifest)) {
    throw new Error("src/manifest.json должен содержать массив страниц.");
  }

  const manifestBySlug = new Map();
  for (const entry of manifest) {
    if (!entry || !isNonEmptyString(entry.slug)) {
      errors.push("manifest: у каждой записи должен быть slug.");
      continue;
    }
    if (manifestBySlug.has(entry.slug)) {
      errors.push(`manifest: дубликат slug «${entry.slug}».`);
      continue;
    }
    manifestBySlug.set(entry.slug, entry);

    const category = categoryBySlug[entry.category];
    if (!category) {
      errors.push(`manifest: ${entry.slug} ссылается на неизвестную категорию «${entry.category}».`);
    } else if (entry.subcategory) {
      const subcategory = category.subcategories.find((item) => item.id === entry.subcategory);
      if (!subcategory) {
        errors.push(
          `manifest: ${entry.slug} ссылается на неизвестную подкатегорию «${entry.subcategory}».`,
        );
      }
    }
    if (!isNonEmptyString(entry.title)) {
      errors.push(`manifest: у страницы ${entry.slug} нет title.`);
    }
    if (!catalog.levels.includes(entry.level)) {
      errors.push(`manifest: у страницы ${entry.slug} недопустимый level «${entry.level}».`);
    }
    if (typeof entry.order !== "number") {
      errors.push(`manifest: у страницы ${entry.slug} должен быть числовой order.`);
    }
    const kind = entry.kind ?? "pattern";
    if (!["pattern", "guide"].includes(kind)) {
      errors.push(`manifest: у страницы ${entry.slug} недопустимый kind «${kind}».`);
    }
    if (category?.slug === "teamlead" && kind !== "guide") {
      errors.push(`manifest: страница ${entry.slug} из раздела teamlead должна иметь kind «guide».`);
    }
  }

  if (!fs.existsSync(CONTENT_DIR)) {
    throw new Error("Папка content отсутствует.");
  }

  const contentBySlug = new Map();
  const contentFiles = fs
    .readdirSync(CONTENT_DIR)
    .filter((name) => name.endsWith(".json"))
    .sort();

  for (const filename of contentFiles) {
    const raw = fs.readFileSync(path.join(CONTENT_DIR, filename), "utf8");
    let parsed;
    try {
      parsed = JSON.parse(raw);
    } catch (error) {
      errors.push(`content/${filename}: некорректный JSON — ${error.message}`);
      continue;
    }
    if (!Array.isArray(parsed)) {
      errors.push(`content/${filename}: ожидался массив страниц.`);
      continue;
    }
    for (const [index, page] of parsed.entries()) {
      if (!page || !isNonEmptyString(page.slug)) {
        errors.push(`content/${filename}[${index}]: отсутствует slug.`);
        continue;
      }
      if (contentBySlug.has(page.slug)) {
        errors.push(
          `content/${filename}[${index}]: slug «${page.slug}» уже определён в другом файле.`,
        );
        continue;
      }
      contentBySlug.set(page.slug, { ...page, __file: filename });
    }
  }

  for (const slug of manifestBySlug.keys()) {
    if (!contentBySlug.has(slug)) {
      errors.push(`Нет контента для страницы «${slug}».`);
    }
  }

  for (const slug of contentBySlug.keys()) {
    if (!manifestBySlug.has(slug)) {
      errors.push(`Контент со slug «${slug}» отсутствует в src/manifest.json.`);
    }
  }

  const pages = [];
  for (const entry of manifest) {
    const content = contentBySlug.get(entry.slug);
    if (!content) continue;

    const category = categoryBySlug[entry.category];
    if (!category) continue;

    const subcategory = entry.subcategory
      ? category.subcategories.find((item) => item.id === entry.subcategory)
      : null;

    if (entry.subcategory && !subcategory) continue;

    const kind = entry.kind ?? "pattern";
    const page = {
      ...content,
      slug: entry.slug,
      title: entry.title,
      kind,
      categorySlug: entry.category,
      subcategoryId: entry.subcategory ?? null,
      subcategory: subcategory ?? null,
      category,
      order: entry.order,
      level: entry.level,
      focus: entry.focus ?? "",
      sourceFile: content.__file,
      diagram: diagrams[entry.slug] ?? null,
      __file: undefined,
    };

    delete page.__file;

    if (kind === "guide") {
      validateGuideFields(entry.slug, page, errors);
    } else {
      validateTextFields(entry.slug, page, errors);
    }
    validateDiagram(entry.slug, page.diagram, errors);
    if (DIAGRAM_CATEGORIES.has(entry.category) && !page.diagram) {
      warnings.push(`${entry.slug}: для технического паттерна не задана схема.`);
    }
    validatePlainSolution(entry.slug, page, errors);
    validatePillars(entry.slug, page, errors, manifestBySlug);

    if (!isStringArray(page.related, 2) || page.related.length > 5) {
      errors.push(`${entry.slug}: related должен содержать 2–5 ссылок.`);
    } else {
      if (page.related.includes(entry.slug)) {
        errors.push(`${entry.slug}: related не должен ссылаться на саму страницу.`);
      }
      for (const relatedSlug of page.related) {
        if (!manifestBySlug.has(relatedSlug)) {
          errors.push(`${entry.slug}: related содержит неизвестный slug «${relatedSlug}».`);
        }
      }
      if (new Set(page.related).size !== page.related.length) {
        errors.push(`${entry.slug}: related содержит дубликаты.`);
      }
    }

    if (
      page.solution?.files?.some((file) => {
        if (!isNonEmptyString(file.filename) || !file.language || file.language === "text") return false;
        const extension = file.filename.toLowerCase().split(".").pop();
        if (file.language === "yaml") return extension !== "yml" && extension !== "yaml";
        return extension !== file.language;
      })
    ) {
      warnings.push(`${entry.slug}: расширение файла не совпадает с language — проверьте вручную.`);
    }

    if (content.title && content.title !== entry.title) {
      warnings.push(
        `${entry.slug}: title в контенте («${content.title}») отличается от manifest — используется manifest.`,
      );
    }

    pages.push(page);
  }

  const categoryPages = new Map(categories.map((category) => [category.slug, []]));
  for (const page of pages) {
    categoryPages.get(page.categorySlug)?.push(page);
  }

  for (const list of categoryPages.values()) {
    list.sort((a, b) => a.order - b.order);
  }

  for (const page of pages) {
    const list = categoryPages.get(page.categorySlug) ?? [];
    const index = list.findIndex((item) => item.slug === page.slug);
    page.categoryIndex = index + 1;
    page.categoryCount = list.length;
    page.previous = index > 0 ? list[index - 1] : null;
    page.next = index >= 0 && index < list.length - 1 ? list[index + 1] : null;
    page.readingTime = calculateReadingTime(page);
    const searchParts = [
      page.title,
      page.tagline,
      page.category.title,
      page.subcategory?.title ?? "",
      ...page.tags,
      ...page.summary,
      page.diagram?.title ?? "",
      page.diagram?.caption ?? "",
    ];
    if (page.kind === "guide") {
      searchParts.push(...collectGuideSectionText(page).parts);
    }
    page.searchText = normalizeText(searchParts.map(stripMarkup).join(" "));
    page.featured = featuredSlugs.has(page.slug);
  }

  for (const category of categories) {
    const list = categoryPages.get(category.slug) ?? [];
    if (list.length === 0) {
      errors.push(`Категория «${category.title}» осталась без страниц.`);
    }
    for (const subcategory of category.subcategories) {
      if (!list.some((page) => page.subcategoryId === subcategory.id)) {
        errors.push(
          `Подкатегория «${subcategory.title}» в категории «${category.title}» осталась без страниц.`,
        );
      }
    }
  }

  const pageBySlug = new Map(pages.map((page) => [page.slug, page]));

  for (const page of pages) {
    if (Array.isArray(page.related)) {
      page.relatedPages = page.related
        .map((slug) => pageBySlug.get(slug))
        .filter(Boolean);
    } else {
      page.relatedPages = [];
    }
  }

  const pagesByCategory = new Map(
    categories.map((category) => [
      category.slug,
      {
        category,
        pages: categoryPages.get(category.slug) ?? [],
        groups: category.subcategories.map((subcategory, index) => ({
          index: index + 1,
          subcategory,
          pages: (categoryPages.get(category.slug) ?? []).filter(
            (page) => page.subcategoryId === subcategory.id,
          ),
        })),
      },
    ]),
  );

  for (const category of categories) {
    const value = pagesByCategory.get(category.slug);
    for (const group of value.groups) {
      group.count = group.pages.length;
    }
    value.count = value.pages.length;
  }

  const standardGofCount = pages.filter(
    (page) =>
      ["creational", "structural", "behavioral"].includes(page.categorySlug) &&
      !standardGofExtras.has(page.slug),
  ).length;

  const stats = {
    total: pages.length,
    categories: categories.length,
    gof: standardGofCount,
    microservices: pagesByCategory.get("microservices")?.count ?? 0,
    guides: pages.filter((page) => page.kind === "guide").length,
    patterns: pages.filter(
      (page) =>
        page.kind === "pattern" &&
        !["principles", "architectural"].includes(page.categorySlug),
    ).length,
    principles: pagesByCategory.get("principles")?.count ?? 0,
    diagrams: pages.filter((page) => page.diagram).length,
  };

  const searchIndex = pages.map((page) => ({
    slug: page.slug,
    title: page.title,
    kind: page.kind,
    searchText: page.searchText,
    category: page.categorySlug,
    categoryTitle: page.category.title,
    subcategoryTitle: page.subcategory?.title ?? null,
    level: page.level,
    tagline: stripMarkup(page.tagline),
    tags: page.tags,
    summary: page.summary.map(stripMarkup).join(" "),
    url: `patterns/${page.slug}.html`,
    categoryUrl: `categories/${page.categorySlug}.html`,
    readingTime: page.readingTime,
    featured: page.featured,
  }));

  if (errors.length > 0) {
    const error = new Error(
      `Контент не прошёл проверку (${errors.length}):\n${errors.map((item) => `  - ${item}`).join("\n")}`,
    );
    error.validationErrors = errors;
    error.validationWarnings = warnings;
    throw error;
  }

  return {
    manifest,
    pages,
    pageBySlug,
    pagesByCategory,
    categories,
    site,
    stats,
    searchIndex,
    warnings,
  };
}
