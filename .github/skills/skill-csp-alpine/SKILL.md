---
name: skill-csp-alpine
description: How Raccoon runs Alpine.js under a strict Content-Security-Policy without 'unsafe-eval' (the `@alpinejs/csp` build). Always use this skill when writing or changing any Alpine attribute (`x-data`, `x-show`, `x-text`, `:attr`, `@event`, `x-model`, `x-for`, `x-if`, ...), an expression that a component builds in Swift or accepts from a caller (`clickAction`, `bindAction`, `bindId`, `xhtml`, ...), an `Alpine.data` / `Alpine.magic` / `Alpine.directive` in `Public/js`, the Alpine bundle, or when a console shows `CSP Parser Error` or `Undefined variable`.
---

# Alpine under CSP: no `eval`, restricted expressions

`script-src` has no `'unsafe-eval'`, so Alpine runs as the **`@alpinejs/csp` build** with its own, much smaller expression parser. An expression it cannot parse fails **at runtime in the browser**, never at build time, and only that binding stops working. Nonce side: `skill-csp-nonce`.

## The bundle

- Source: `tailwind/index.js` (`raccoon/Theming/index.js` is its copy) imports `@alpinejs/csp` (not `alpinejs`) plus `@alpinejs/focus`, `@alpinejs/sort`, `@alpinejs/ui`. Keep `window.Alpine = Alpine`: `@alpinejs/ui` reads the global.
- Build: `npm run build` in `tailwind` writes `raccoon/Public/js/raccoon-alpine-csp-bundle.js` and copies all `Public/js/*.js` to `cms`, `oauth_server`, `blog`, `raccoon-raumnebenan`.
- Load order: `raccoon-i18n.js`, `raccoon-alpine-helper.js` (both written by `I18n.scripts()`), any script that registers `Alpine.data`, then the bundle. Such a script listens to `alpine:init` (or checks `window.Alpine`) and must load **before** the bundle starts Alpine.
- Never add an Alpine build that needs `eval`, never add `'unsafe-eval'` to a `SecurityHeadersMiddleware`.

## What an attribute may contain

Allowed subset, tested with `@alpinejs/csp` 3.17.x:

| Allowed | Not allowed: move into the component's JS file |
| --- | --- |
| Property access `a.b`, `a[0]`, `$el.dataset.x`, `$event.target.value` | Several statements (`a; b`), `if`, `const`, `let` |
| Literals: strings, numbers, booleans, `null`, `{ }`, `[ ]` | `?.`, `??`, `typeof`, `new`, `in`, `instanceof`, `**` |
| `+ - * / % ! && \|\| === !== < > <= >=`, ternary | Arrow functions, `function` |
| Assignment `open = false`, `n++`, `$store.x = v` | Template literals (use `'a' + b`) |
| `(a = 1) \|\| (b = 2)` for two assignments | Comma operator, `n += 1`, spread, destructuring |
| Method calls with simple arguments `close()`, `list.includes(x)` | Regex literals (pass a string, build the `RegExp` in JS) |
| Literal arguments to a factory `x-data="field({ max: 5, tags: ['a'] })"` | Globals: `window`, `document`, `Math`, `JSON`, `console`, `RaccoonI18n` |
| Magics `$el $refs $event $dispatch $id $store $nextTick $root` | `x-html`, assigning to a DOM property (`$el.value = ''`) |

Prefer **one method call** in the attribute (`@click="toggle()"`, `:class="classes"`) and put the logic in the component. Logic never lives in a Swift string.

## Where logic goes

1. A component with state or a non-trivial expression gets an `Alpine.data('name', ...)` factory in its own `Public/js/raccoon-<name>.js`. Swift passes **literal arguments**: `x-data="name({ ... })"`. The name must be registered with `Alpine.data`; a bare `window.*` function does not work.
2. Shared behaviour goes into `raccoon-alpine-helper.js`: magics `$t`, `$pick`, `$navigate`, `$postForm`, `$isDesktop`, `$returnToCallerPage`, `$clickFirstNavLink`; the `x-safe-html` directive (replaces `x-html`, server-sanitised HTML only); layout components `dashboardLayout`, `frontendLayout`.
3. Localised text in an expression is `$t('key', vars, 'Fallback')` or `$pick({...}, vars, 'Fallback')`; `LocalizedText.alpineExpression` emits exactly that. Never read `window.RaccoonI18n` in an attribute.
4. Events between components: `$dispatch('name', { detail })` plus a `.window` listener, not `window.dispatchEvent(new CustomEvent(...))`.
5. JS source and copy rules: `skill-csp-nonce`. A new Swift attribute that calls a new method ships **together** with the JS, or the binding breaks silently.

## Expressions that callers pass in

These component parameters take a raw Alpine expression and follow the same rules: `clickAction`, `bindAction`, `bindId`, `bindTooltipId`, `bindAriaExpanded`, `bindAriaPressed`, `bindShow`, `bindTitle`, `bindAriaLabel`, `visibleWhen`, `xhtml`, the `DataTableAction` fields. Document the rule on the parameter; write callers CSP-safe (`(open = false) || ($store.modal = false)`, not `open = false, $store.modal = false`).

## Expressions that Swift assembles

Expressions built from variables at runtime (`"'\(label): ' + (row['\(key)'] ?? '')"`) escape any static check. Write them in the allowed subset (`||` not `??`, `+` not a template literal) and add a unit test that renders the component and asserts the output contains none of `??`, `?.`, `=>` and a backtick.

## Verify a change

Nothing checks Alpine expressions at build time; verify under the real policy.

1. `swift test`. Add a render test for every component that builds an expression; update tests that assert old attribute strings.
2. Run the Preview: `swift run Preview` (or `swift build --product Preview`). Its `SecurityHeadersMiddleware` sends `script-src 'self' https://unpkg.com` (no `'unsafe-eval'`), so the browser rejects anything the CSP parser cannot handle.
3. Open the changed page with the console visible and use the component (open, type, submit, sort, close, switch language). Look for `CSP Parser Error`, `Undefined variable`, `Refused to ...`.
4. Scan the page for forbidden syntax. Paste into the console:

   ```js
   const bad = /\?\?|\?\.|=>|`|\btypeof\b|\bnew\s+[A-Z]|\b(window|document|navigator|Math|JSON|Promise)\b|;\s*\S/;
   [...document.querySelectorAll('*')].flatMap((el) =>
     [...el.attributes]
       .filter((a) => /^(x-|:|@)/.test(a.name) && bad.test(a.value))
       .map((a) => `${a.name}=${a.value}`)
   );
   ```

   An empty array means no known-bad syntax. A word inside a string literal (e.g. a URL) also matches: read each hit. Repeat on pages with lists and tables, whose expressions are built from data.
5. Check every page type that uses the component (table, form, dialog, edit page): they pass different expressions. Expressions inside `x-for`, `x-if` and `x-show="false"` are only parsed when they render.

## Reading the errors

| Console message | Cause | Fix |
| --- | --- | --- |
| `CSP Parser Error: Unexpected token: PUNCTUATION "?"` | `?.` or `??` | `\|\|`, a ternary, or a getter |
| `CSP Parser Error: Unexpected token` on `;`, `=>`, a backtick | Statement list, arrow function, template literal | Method, or string concatenation |
| `Undefined variable: window` (or `document`, `Math`, ...) | Global used in an expression | Method or getter in the JS file |
| `x is not defined` for an `Alpine.data` name | The factory script loads after Alpine started, or is missing | Load order; copy the JS file |
| A binding does nothing and no error | The error was swallowed in a `x-for` or a `:attr` | Look at the first error in the console, then read the attribute in the DOM |

Each row of a list logs its own error: one bad expression in a 20-row table gives 20 identical errors.

## Plugins

`focus` (`x-trap`), `sort` (`x-sort`, `x-sort:handle`) and `ui` (`x-switch`, `x-combobox`) run no `eval`; only the expressions in their attributes are parsed. Give `x-sort` a method name (`x-sort="sortItem"`), not an inline function; write combobox helpers (`display-value`, `aria-activedescendant`) as methods or getters.

`x-combobox` rewrites:

| Breaks | Use instead |
| --- | --- |
| `:display-value="f => f ? f.name : ''"` | `:display-value="displayValue"` with `displayValue(f) { return f ? f.name : '' }` in the JS |
| `:aria-activedescendant="isOpen && $combobox.activeIndex !== null ? \`${id}-option-${$combobox.activeIndex}\` : null"` | A getter `activeDescendant` in the JS, reading `this.$combobox` |
| `:id="\`${$root.id}-option-${idx}\`"` | `:id="$root.id + '-option-' + idx"` |

If a plugin directive needs an expression the parser rejects, move the logic into a method or getter; only for small cases (a focus trap) replace the directive with plain JS in the component file.

## Checklist

1. One call, literal, property or simple operator? Otherwise make it a method.
2. `window`, `document`, `Math`, `RaccoonI18n`? Move to JS or use `$t` / `$pick`.
3. Built from variables in Swift? Allowed subset plus a render test.
4. JS changed? `npm run build` in `tailwind` (copies it) and bump the git `revision:` of `raccoon` in each dependent `Package.swift`.
5. `swift test` green; page opened under the real header, attribute scan done, console empty.
