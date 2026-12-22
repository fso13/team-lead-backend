export function n(id, x, y, w, h, title, extra = {}) {
  return { id, x, y, w, h, title, ...extra };
}

export function e(from, to, extra = {}) {
  return { from, to, ...extra };
}

export function p(x, y, w, h, extra = {}) {
  return { x, y, w, h, ...extra };
}

export function t(x, y, text, extra = {}) {
  return { x, y, text, ...extra };
}
