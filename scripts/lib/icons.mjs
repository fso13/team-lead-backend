const paths = {
  compass:
    '<circle cx="12" cy="12" r="9"/><path d="m15.8 8.2-2.1 5.5-5.5 2.1 2.1-5.5z"/>',
  cube:
    '<path d="M12 2.5 20.5 7v10L12 21.5 3.5 17V7z"/><path d="m3.8 7 8.2 4.5L20.2 7M12 11.5v10"/>',
  layers:
    '<path d="m12 2.5 9 4.8-9 4.8-9-4.8z"/><path d="m3.5 11.6 8.5 4.5 8.5-4.5M3.5 16.2l8.5 4.5 8.5-4.5"/>',
  flow:
    '<rect x="3" y="3" width="7" height="7" rx="1.8"/><path d="M6.5 10v4.2A2.8 2.8 0 0 0 9.3 17h4.4"/><rect x="14" y="14" width="7" height="7" rx="1.8"/><path d="M17.5 14V9.8A2.8 2.8 0 0 0 14.7 7h-1.2"/>',
  building:
    '<path d="M4 21h16M6 21V5.5A1.5 1.5 0 0 1 7.5 4h9A1.5 1.5 0 0 1 18 5.5V21"/><path d="M9 8h1.5M13.5 8H15M9 12h1.5M13.5 12H15M9 16h1.5M13.5 16H15"/>',
  network:
    '<circle cx="12" cy="5" r="2.4"/><circle cx="5" cy="18" r="2.4"/><circle cx="19" cy="18" r="2.4"/><path d="m12 7.4-5.6 8.3M12 7.4l5.6 8.3M7.4 18h9.2"/>',
  users:
    '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M22 21v-2a4 4 0 0 0-3-3.87M16 3.13a4 4 0 0 1 0 7.75"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m16.3 16.3 4.2 4.2"/>',
  "arrow-right": '<path d="M4 12h15M13 6l6 6-6 6"/>',
  "arrow-up-right": '<path d="M7 17 17 7M8 7h9v9"/>',
  "arrow-left": '<path d="M20 12H5M11 6l-6 6 6 6"/>',
  "chevron-right": '<path d="m9 5 7 7-7 7"/>',
  "chevron-down": '<path d="m5 9 7 7 7-7"/>',
  check: '<path d="m20 6.5-10.3 11L4 12.2"/>',
  x: '<path d="M6 6l12 12M18 6 6 18"/>',
  minus: '<path d="M5 12h14"/>',
  plus: '<path d="M12 5v14M5 12h14"/>',
  copy:
    '<rect x="9" y="9" width="11" height="11" rx="2"/><path d="M5 15.5V5.8A1.8 1.8 0 0 1 6.8 4h9.7"/>',
  link:
    '<path d="M10 13.5a4 4 0 0 0 5.7 0l2.2-2.2a4 4 0 0 0-5.7-5.7l-1 1"/><path d="M14 10.5a4 4 0 0 0-5.7 0l-2.2 2.2a4 4 0 0 0 5.7 5.7l1-1"/>',
  clock: '<circle cx="12" cy="12" r="8.5"/><path d="M12 7.2V12l3.2 2"/>',
  menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
  book:
    '<path d="M4 19.3A2.3 2.3 0 0 1 6.3 17H20"/><path d="M6.3 3H20v18H6.3A2.3 2.3 0 0 1 4 18.7V5.3A2.3 2.3 0 0 1 6.3 3z"/>',
  external: '<path d="M14 4h6v6M20 4 10 14"/><path d="M18 13v5.2a1.8 1.8 0 0 1-1.8 1.8H5.8A1.8 1.8 0 0 1 4 18.2V7.8A1.8 1.8 0 0 1 5.8 6H11"/>',
  spark:
    '<path d="m12 3 1.6 5.4L19 10l-5.4 1.6L12 17l-1.6-5.4L5 10l5.4-1.6z"/><path d="m19 16 .7 2.3L22 19l-2.3.7L19 22l-.7-2.3L16 19l2.3-.7z"/>',
  terminal:
    '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="m7 9 3 3-3 3M13 15h4"/>',
  code: '<path d="m8 7-5 5 5 5M16 7l5 5-5 5M13.5 4l-3 16"/>',
  dot: '<circle cx="12" cy="12" r="3" fill="currentColor" stroke="none"/>',
  grid:
    '<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
};

export function icon(name, { size = 20, className = "" } = {}) {
  const inner = paths[name] ?? paths.dot;
  return `<svg class="icon${className ? ` ${className}` : ""}" width="${size}" height="${size}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false">${inner}</svg>`;
}

export function logoMark({ inverse = false, className = "" } = {}) {
  const background = inverse ? "#F8F3E9" : "#171A1F";
  const line = inverse ? "#171A1F" : "#FBF8F1";
  return `<svg class="brand-mark${className ? ` ${className}` : ""}" viewBox="0 0 40 40" aria-hidden="true" focusable="false"><rect width="40" height="40" rx="12" fill="${background}"/><path d="M11 28.6 19.2 11l8.3 17.6M14.7 22h9.2" fill="none" stroke="${line}" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"/><path d="M14.7 22h9.2" fill="none" stroke="#E2542C" stroke-width="2.5" stroke-linecap="round"/></svg>`;
}
