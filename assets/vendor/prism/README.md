# Prism.js

В проекте используется [Prism.js](https://prismjs.com/) 1.29.0 под лицензией MIT (см. `LICENSE`).

`prism-bundle.js` собран из ядра Prism и компонентов `java`, `yaml`, `properties`, `sql`, `bash`, `json`, `markup`, а также плагина `line-numbers`. Файлы объединены в один бандл, чтобы страницы не делали десяток отдельных запросов. `prism-line-numbers.min.css` подключён как отдельный стиль.

Исходные файлы можно получить из пакета [prismjs@1.29.0](https://www.npmjs.com/package/prismjs/v/1.29.0).
