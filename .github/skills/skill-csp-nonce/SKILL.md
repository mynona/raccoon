---
name: skill-csp-nonce
description: Content-Security-Policy rules for Raccoon, raccoon-raumnebenan and the apps (blog, cms, oauth_server, oauth_client, mcp, Preview apps). Always use this skill when adding or changing any `Script(...)`, inline `<script>`, `onerror`/`on...=` attribute, JSON data block, a `SecurityHeadersMiddleware`, a template or layout `<head>`, or any JS file that a page loads.
---

# CSP: no inline scripts, nonce only where unavoidable

Policy: `script-src 'self' 'nonce-<per request>' <hosts>`. **No `'unsafe-inline'`, no `'unsafe-eval'`**: Alpine runs as the `@alpinejs/csp` build, so expressions must stay CSP-safe (see `skill-csp-alpine`). `unpkg.com` is for Mermaid. `style-src` keeps `'unsafe-inline'` (styles are out of scope).

## Raccoon (public library)

- **A component never renders an inline script**, only `Script().src("/js/...")`. `NoInlineScriptTests` fails on any `Script(<content>)` in `Sources/Raccoon`. Only `I18n.swift` is allowed: its `<script type="application/json" data-raccoon-i18n>` is data, never executed.
- **No CSP or nonce code in Raccoon.** No nonce parameter on components.
- **Per-page values go into `data-*` attributes** of the external script (`MatomoTracker` → `raccoon-matomo-tracker.js` with `data-site-id`). The HTML renderer does **not** escape attribute values: pass each one through `JavaScriptEscaper.htmlAttributeEscape`.
- **No inline event handlers** (`onerror`, `onclick`, ...): a nonce does not cover attributes. Use Alpine (`x-on:error="method($event)"`, `@click`) with the method in the component's JS, or one capturing listener in a JS file (`raccoon-picture-fallback.js`).
- `DarkLightModeToggle.detectModeScript` and `ThemeSwitcher.detectThemeScript` are public **strings** that consumers render inline in `<head>` (must run before first paint). Raccoon does not render them.

## JavaScript files

- **`raccoon/Public/js` is the single source of every JS file**, also app-specific ones (`raccoon-redirect.js`, `raccoon-anchor-header-offset.js`). Names: kebab-case with prefix `raccoon-`. Preview-only JS lives in `Public/js-preview` with prefix `preview-`. Exception: `webmcp.js`. `NoInlineScriptTests` checks that every `"/js/..."` / `"/js-preview/..."` reference in `Sources/Raccoon` and `Sources/Preview` exists and has the prefix. A renamed file gets a new URL, which avoids stale cached copies.
- Edit there first. `npm run build` in `tailwind` copies **all** `Public/js/*.js` to `cms`, `oauth_server`, `blog` and `raccoon-raumnebenan` (`Public/js`). It never deletes: remove renamed or deleted files in the targets by hand.
- New HTML that needs a new JS file or method ships **together** with the copied JS in every repo, or the feature breaks silently.

## The nonce (`raccoon-raumnebenan`, `Templates/Core/CSPNonce.swift`)

Inline scripts exist only in the raumnebenan layouts: dark mode and theme detection in `MasterHead`, the Alpine `modal` store and `callerPage` in `TemplateBlog`, `returnToCallerPage` in `TemplateAuth`.

- `Request.cspNonce`: random 16-byte base64, created lazily, stored on the `Request`. **Keep it there**: a task-local set in the middleware is lost, because future-based Vapor middleware (sessions) runs `next.respond` outside the task.
- `TemplateRenderer.renderHtml` binds the task-local `CSPNonce.current` around the **synchronous** render.
- `Script.inline(_ code:)` adds `nonce="..."` when `CSPNonce.current` is set. Use it for every inline script in layouts and templates. It only works inside `renderHtml`: page content built earlier in a controller (builder closures) does not see the nonce, so page-level scripts must be external files.
- Every app has its own `SecurityHeadersMiddleware` (cms, oauth_server, blog, oauth_client, mcp) with its own host list and puts `'nonce-\(request.cspNonce)'` into `script-src`. Do not merge them. Register it before `ErrorMiddlewareHelper`, so error pages get the header too.
- **Heads must be computed, not stored.** `MasterHead.commonMetadata`, `cmsHead` and `systemHead` are `static var`; a `static let` would share one nonce across requests.
- `application/ld+json` and other non-JS `<script type>` need no nonce.

## Exceptions

- `oauth_client` does not use Raccoon. It has its own `Request.cspNonce` (`Middleware/Request+CSPNonce.swift`) and sets `nonce` on the one inline script in `Testflow/Views/ViewRedirect.swift`.
- `mcp` is API-only: its `SecurityHeadersMiddleware` sets no script nonce.
- `raccoon`'s Preview middleware allows no inline script at all (`script-src 'self' https://unpkg.com`, scripts in `Public/js-preview`). `raccoon-raumnebenan`'s Preview uses the request nonce.

## Checklist

1. Can it be an external JS file with `data-*` config? Do that, in `raccoon/Public/js`.
2. Handler attribute? Use `x-on:` or a JS listener.
3. Unavoidable inline script in a layout (before first paint)? `Script.inline` in `raccoon-raumnebenan`, only inside `renderHtml`.
4. Never add `'unsafe-inline'` to `script-src` (browsers ignore it when a nonce is present anyway).
5. Copy changed JS (`npm run build` in `tailwind`) and bump the git `revision:` of `raccoon` / `raccoon-raumnebenan` in each dependent `Package.swift`.
