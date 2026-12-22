import { esc, inline } from "./html.mjs";
import { icon } from "./icons.mjs";

const VIEW_WIDTH = 820;
const TONES = ["ink", "accent", "muted", "good", "warn", "danger"];

function safeId(value) {
  return String(value).replace(/[^a-zA-Z0-9_-]/g, "-");
}

function num(value, fallback = 0) {
  return Number.isFinite(Number(value)) ? Number(value) : fallback;
}

function center(node) {
  return {
    x: num(node.x) + num(node.w) / 2,
    y: num(node.y) + num(node.h) / 2,
  };
}

function sideForVector(dx, dy) {
  if (Math.abs(dx) >= Math.abs(dy)) return dx >= 0 ? "right" : "left";
  return dy >= 0 ? "bottom" : "top";
}

function anchor(node, side) {
  const x = num(node.x);
  const y = num(node.y);
  const w = num(node.w);
  const h = num(node.h);
  if (side === "left") return { x, y: y + h / 2 };
  if (side === "right") return { x: x + w, y: y + h / 2 };
  if (side === "top") return { x: x + w / 2, y };
  return { x: x + w / 2, y: y + h };
}

function polyline(points) {
  return points
    .map((point, index) => `${index === 0 ? "M" : "L"} ${round(point.x)} ${round(point.y)}`)
    .join(" ");
}

function round(value) {
  return Math.round(value * 10) / 10;
}

function pointAtHalf(points) {
  const segments = [];
  let total = 0;
  for (let index = 0; index < points.length - 1; index += 1) {
    const a = points[index];
    const b = points[index + 1];
    const length = Math.hypot(b.x - a.x, b.y - a.y);
    segments.push({ a, b, length });
    total += length;
  }
  let remaining = total / 2;
  for (const segment of segments) {
    if (remaining <= segment.length) {
      const t = segment.length === 0 ? 0 : remaining / segment.length;
      return {
        x: segment.a.x + (segment.b.x - segment.a.x) * t,
        y: segment.a.y + (segment.b.y - segment.a.y) * t,
      };
    }
    remaining -= segment.length;
  }
  return points[Math.floor(points.length / 2)] ?? { x: 0, y: 0 };
}

function fitFontSize(lines, maxWidth, base, options = {}) {
  const longest = Math.max(...lines.map((line) => line.length), 1);
  const factor = options.factor ?? 0.56;
  const fitted = maxWidth / (longest * factor);
  return Math.max(options.min ?? 9.5, Math.min(base, fitted));
}

function textLines(value) {
  return String(value ?? "")
    .split("\n")
    .map((line) => line.trim())
    .filter(Boolean);
}

function renderNodeText(node) {
  const x = num(node.x);
  const y = num(node.y);
  const w = num(node.w);
  const h = num(node.h);
  const left = node.align === "left";
  const textX = left ? x + 16 : x + w / 2;
  const anchorAttr = left ? "start" : "middle";
  const maxWidth = w - (left ? 28 : 24);
  const baseTitle = num(node.fontSize, h < 50 ? 12.2 : 14.2);
  const titleLines = textLines(node.title);
  const subtitleLines = textLines(node.subtitle);
  const tag = node.tag ? String(node.tag) : "";
  const hasTag = Boolean(tag);

  if (titleLines.length === 0 && subtitleLines.length === 0) return "";

  const titleSize = fitFontSize(titleLines, maxWidth, baseTitle, { factor: 0.58, min: 9.5 });
  const subtitleSize = fitFontSize(subtitleLines, maxWidth, 10.9, { factor: 0.55, min: 9 });
  const titleLineHeight = titleSize * 1.18;
  const subtitleLineHeight = subtitleSize * 1.24;
  const tagHeight = hasTag ? 13 : 0;
  const subtitleGap = subtitleLines.length ? 4 : 0;
  const blockHeight =
    tagHeight +
    titleLines.length * titleLineHeight +
    subtitleGap +
    subtitleLines.length * subtitleLineHeight;

  let cursor = y + (h - blockHeight) / 2;
  const parts = [];

  if (hasTag) {
    parts.push(
      `<text class="diagram-node__tag" x="${round(textX)}" y="${round(cursor + 8.5)}" text-anchor="${anchorAttr}">${esc(tag.toUpperCase())}</text>`,
    );
    cursor += tagHeight;
  }

  for (const line of titleLines) {
    parts.push(
      `<text class="diagram-node__title" x="${round(textX)}" y="${round(cursor + titleSize * 0.93)}" text-anchor="${anchorAttr}" font-size="${round(titleSize)}">${esc(line)}</text>`,
    );
    cursor += titleLineHeight;
  }

  if (subtitleLines.length) {
    cursor += subtitleGap;
    for (const line of subtitleLines) {
      parts.push(
        `<text class="diagram-node__subtitle" x="${round(textX)}" y="${round(cursor + subtitleSize * 0.92)}" text-anchor="${anchorAttr}" font-size="${round(subtitleSize)}">${esc(line)}</text>`,
      );
      cursor += subtitleLineHeight;
    }
  }

  return parts.join("");
}

function renderNodeShape(node) {
  const x = num(node.x);
  const y = num(node.y);
  const w = num(node.w);
  const h = num(node.h);
  const shape = node.shape ?? "box";
  const shapeClass = `diagram-node__shape diagram-node__shape--${shape}`;

  if (shape === "hex") {
    const inset = Math.min(h * 0.23, w * 0.18);
    const points = [
      [x + inset, y],
      [x + w - inset, y],
      [x + w, y + h / 2],
      [x + w - inset, y + h],
      [x + inset, y + h],
      [x, y + h / 2],
    ]
      .map(([px, py]) => `${round(px)},${round(py)}`)
      .join(" ");
    return `<polygon class="${shapeClass}" points="${points}"/>`;
  }

  if (shape === "hexVertical") {
    const inset = Math.min(w * 0.2, h * 0.18);
    const points = [
      [x + w / 2, y],
      [x + w, y + inset],
      [x + w, y + h - inset],
      [x + w / 2, y + h],
      [x, y + h - inset],
      [x, y + inset],
    ]
      .map(([px, py]) => `${round(px)},${round(py)}`)
      .join(" ");
    return `<polygon class="${shapeClass}" points="${points}"/>`;
  }

  if (shape === "pill") {
    return `<rect class="${shapeClass}" x="${round(x)}" y="${round(y)}" width="${round(w)}" height="${round(h)}" rx="${round(h / 2)}"/>`;
  }

  if (shape === "circle") {
    return `<ellipse class="${shapeClass}" cx="${round(x + w / 2)}" cy="${round(y + h / 2)}" rx="${round(w / 2)}" ry="${round(h / 2)}"/>`;
  }

  if (shape === "cylinder") {
    const ry = Math.min(h * 0.16, 13);
    const d = [
      `M ${round(x)} ${round(y + ry)}`,
      `C ${round(x)} ${round(y - ry * 0.35)} ${round(x + w)} ${round(y - ry * 0.35)} ${round(x + w)} ${round(y + ry)}`,
      `L ${round(x + w)} ${round(y + h - ry)}`,
      `C ${round(x + w)} ${round(y + h + ry * 0.35)} ${round(x)} ${round(y + h + ry * 0.35)} ${round(x)} ${round(y + h - ry)}`,
      "Z",
    ].join(" ");
    return `<g class="${shapeClass}"><path d="${d}"/><ellipse cx="${round(x + w / 2)}" cy="${round(y + ry)}" rx="${round(w / 2)}" ry="${round(ry)}"/></g>`;
  }

  if (shape === "document") {
    const fold = Math.min(18, w * 0.16);
    const d = [
      `M ${round(x)} ${round(y + 5)}`,
      `Q ${round(x)} ${round(y)} ${round(x + 5)} ${round(y)}`,
      `L ${round(x + w - fold)} ${round(y)}`,
      `L ${round(x + w)} ${round(y + fold)}`,
      `L ${round(x + w)} ${round(y + h - 5)}`,
      `Q ${round(x + w)} ${round(y + h)} ${round(x + w - 5)} ${round(y + h)}`,
      `L ${round(x + 5)} ${round(y + h)}`,
      `Q ${round(x)} ${round(y + h)} ${round(x)} ${round(y + h - 5)}`,
      "Z",
    ].join(" ");
    return `<g class="${shapeClass}"><path d="${d}"/><path class="diagram-node__fold" d="M ${round(x + w - fold)} ${round(y)} L ${round(x + w - fold)} ${round(y + fold)} L ${round(x + w)} ${round(y + fold)}"/></g>`;
  }

  if (shape === "note") {
    return `<rect class="${shapeClass}" x="${round(x)}" y="${round(y)}" width="${round(w)}" height="${round(h)}" rx="10"/>`;
  }

  return `<rect class="${shapeClass}" x="${round(x)}" y="${round(y)}" width="${round(w)}" height="${round(h)}" rx="${round(node.radius ?? 14)}"/>`;
}

function renderNode(node) {
  const tone = node.tone ?? "paper";
  const badge = node.badge
    ? `<g class="diagram-node__badge"><circle cx="${round(num(node.x) + 1)}" cy="${round(num(node.y) + 1)}" r="11"/><text x="${round(num(node.x) + 1)}" y="${round(num(node.y) + 4.5)}" text-anchor="middle">${esc(String(node.badge))}</text></g>`
    : "";
  return `<g class="diagram-node diagram-node--${tone}">
    ${renderNodeShape(node)}
    ${badge}
    ${renderNodeText(node)}
  </g>`;
}

function renderPanel(panel) {
  const x = num(panel.x);
  const y = num(panel.y);
  const w = num(panel.w);
  const h = num(panel.h);
  const tone = panel.tone ?? "tint";
  const shape = panel.shape ?? "box";
  const dashed = panel.dashed ? " diagram-panel--dashed" : "";
  let shapeMarkup;

  if (shape === "hex") {
    const inset = Math.min(h * 0.23, w * 0.18);
    const points = [
      [x + inset, y],
      [x + w - inset, y],
      [x + w, y + h / 2],
      [x + w - inset, y + h],
      [x + inset, y + h],
      [x, y + h / 2],
    ]
      .map(([px, py]) => `${round(px)},${round(py)}`)
      .join(" ");
    shapeMarkup = `<polygon class="diagram-panel__shape" points="${points}"/>`;
  } else if (shape === "hexVertical") {
    const inset = Math.min(w * 0.2, h * 0.18);
    const points = [
      [x + w / 2, y],
      [x + w, y + inset],
      [x + w, y + h - inset],
      [x + w / 2, y + h],
      [x, y + h - inset],
      [x, y + inset],
    ]
      .map(([px, py]) => `${round(px)},${round(py)}`)
      .join(" ");
    shapeMarkup = `<polygon class="diagram-panel__shape" points="${points}"/>`;
  } else if (shape === "ellipse") {
    shapeMarkup = `<ellipse class="diagram-panel__shape" cx="${round(x + w / 2)}" cy="${round(y + h / 2)}" rx="${round(w / 2)}" ry="${round(h / 2)}"/>`;
  } else {
    shapeMarkup = `<rect class="diagram-panel__shape" x="${round(x)}" y="${round(y)}" width="${round(w)}" height="${round(h)}" rx="${round(panel.radius ?? 20)}"/>`;
  }

  return `<g class="diagram-panel diagram-panel--${tone}${dashed}">
    ${shapeMarkup}
    ${
      panel.label
        ? `<text class="diagram-panel__label" x="${round(x + 18)}" y="${round(y + 23)}">${esc(String(panel.label).toUpperCase())}</text>`
        : ""
    }
  </g>`;
}

function renderText(item) {
  const x = num(item.x);
  const y = num(item.y);
  const size = num(item.size, 11);
  const weight = item.weight ?? 500;
  const lines = textLines(item.text);
  if (lines.length === 0) return "";
  const classes = ["diagram-text"];
  if (item.tone) classes.push(`diagram-text--${item.tone}`);
  if (item.mono) classes.push("diagram-text--mono");
  const anchor = item.anchor ?? "middle";
  const lineHeight = num(item.lineHeight, size * 1.22);
  return `<text class="${classes.join(" ")}" x="${round(x)}" y="${round(y)}" text-anchor="${anchor}" font-size="${round(size)}" font-weight="${weight}"${item.letterSpacing ? ` letter-spacing="${num(item.letterSpacing)}"` : ""}>${lines
    .map((line, index) => `<tspan x="${round(x)}" dy="${round(index === 0 ? 0 : lineHeight)}">${esc(line)}</tspan>`)
    .join("")}</text>`;
}

function markerDefs(seed) {
  return TONES.map(
    (tone) =>
      `<marker id="arrow-${seed}-${tone}" class="diagram-marker diagram-marker--${tone}" viewBox="0 0 10 10" refX="8.5" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M 0 1 L 9 5 L 0 9 z"/></marker>`,
  ).join("");
}

function renderEdge(edge, nodesById, seed) {
  const from = nodesById.get(edge.from);
  const to = nodesById.get(edge.to);
  if (!from || !to) return "";

  const via = Array.isArray(edge.via)
    ? edge.via.map((point) => (Array.isArray(point) ? { x: num(point[0]), y: num(point[1]) } : { x: num(point.x), y: num(point.y) }))
    : [];
  const fromCenter = center(from);
  const toCenter = center(to);
  const firstTarget = via[0] ?? toCenter;
  const lastOrigin = via[via.length - 1] ?? fromCenter;
  const fromSide = edge.fromSide ?? sideForVector(firstTarget.x - fromCenter.x, firstTarget.y - fromCenter.y);
  const toSide = edge.toSide ?? sideForVector(lastOrigin.x - toCenter.x, lastOrigin.y - toCenter.y);
  const start = anchor(from, fromSide);
  const end = anchor(to, toSide);
  const points = [start, ...via, end];
  const tone = edge.tone ?? "ink";
  const style = edge.style === "dashed" ? " diagram-edge--dashed" : "";
  const arrow = edge.arrow ?? "end";
  const markerStart = arrow === "both" || arrow === "start" ? ` marker-start="url(#arrow-${seed}-${tone})"` : "";
  const markerEnd = arrow === "end" || arrow === "both" ? ` marker-end="url(#arrow-${seed}-${tone})"` : "";

  const path = `<path class="diagram-edge diagram-edge--${tone}${style}" d="${polyline(points)}"${markerStart}${markerEnd}/>`;
  let label = "";
  if (edge.label) {
    const labelPoint = edge.labelPos
      ? { x: num(edge.labelPos[0]), y: num(edge.labelPos[1]) }
      : pointAtHalf(points);
    const lx = labelPoint.x + num(edge.labelDx);
    const ly = labelPoint.y + num(edge.labelDy);
    const lines = textLines(edge.label);
    const fontSize = 10.6;
    const lineHeight = 12.4;
    const startY = ly - ((lines.length - 1) * lineHeight) / 2;
    const monoClass = edge.mono ? " diagram-edge-label--mono" : "";
    label = `<text class="diagram-edge-label${monoClass}" x="${round(lx)}" y="${round(startY)}" text-anchor="middle">${lines
      .map((line, index) => `<tspan x="${round(lx)}" dy="${round(index === 0 ? 0 : lineHeight)}">${esc(line)}</tspan>`)
      .join("")}</text>`;
  }
  return { path, label };
}

export function renderDiagramSvg(diagram, seed) {
  const safeSeed = safeId(seed);
  const height = num(diagram.height, 400);
  const nodes = Array.isArray(diagram.nodes) ? diagram.nodes : [];
  const panels = Array.isArray(diagram.panels) ? diagram.panels : [];
  const edges = Array.isArray(diagram.edges) ? diagram.edges : [];
  const texts = Array.isArray(diagram.texts) ? diagram.texts : [];
  const nodesById = new Map(nodes.filter((node) => node.id).map((node) => [node.id, node]));

  const edgeParts = edges.map((edge) => renderEdge(edge, nodesById, safeSeed));
  const titleId = `svg-title-${safeSeed}`;
  const descId = `svg-desc-${safeSeed}`;
  const title = diagram.svgTitle ?? diagram.title ?? "";
  const desc = diagram.svgDesc ?? diagram.caption ?? "";

  return `<svg class="pattern-diagram__svg" viewBox="0 0 ${VIEW_WIDTH} ${height}" role="img" aria-labelledby="${titleId} ${descId}" preserveAspectRatio="xMidYMid meet">
    <title id="${titleId}">${esc(title)}</title>
    <desc id="${descId}">${esc(desc)}</desc>
    <defs>${markerDefs(safeSeed)}</defs>
    <g class="diagram-panels">${panels.map(renderPanel).join("")}</g>
    <g class="diagram-edges">${edgeParts.map((part) => part.path).join("")}</g>
    <g class="diagram-nodes">${nodes.map(renderNode).join("")}</g>
    <g class="diagram-edge-labels">${edgeParts.map((part) => part.label).join("")}</g>
    <g class="diagram-texts">${texts.map(renderText).join("")}</g>
  </svg>`;
}

export function renderPatternDiagram(page) {
  const diagram = page.diagram;
  if (!diagram) return "";
  const eyebrowIcon = icon("grid", { size: 14 });
  const caption = diagram.caption ? `<figcaption class="pattern-diagram__caption">${inline(diagram.caption)}</figcaption>` : "";
  return `<figure class="pattern-diagram" id="diagram" aria-labelledby="diagram-title">
    <div class="pattern-diagram__head">
      <div>
        <p class="pattern-diagram__eyebrow">${eyebrowIcon}<span>Схема</span></p>
        <h2 class="pattern-diagram__title" id="diagram-title">${esc(diagram.title ?? "Как устроен паттерн")}</h2>
      </div>
      <span class="pattern-diagram__category">${esc(page.category.shortTitle)}</span>
    </div>
    <div class="pattern-diagram__canvas">${renderDiagramSvg(diagram, page.slug)}</div>
    ${caption}
  </figure>`;
}
