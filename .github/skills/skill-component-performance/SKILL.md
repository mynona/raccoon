---
name: skill-component-performance
description: Performance rules, cost model, and measurement workflow for Raccoon's nested server-side rendering (swift-web-standards → DOM → HTML string). Use this skill whenever you create, edit, refactor, or review anything that renders HTML in Sources/Raccoon/Components, Sources/Raccoon/Templates, Sources/Raccoon/Theme, or Sources/Raccoon/Svg, including *Styles.swift class strings. Also use it when someone asks whether a component is fast, why a page is slow, how many allocations or how much memory a render costs, or how to benchmark, profile, or set performance budgets, even if they do not say "performance".
---

# Raccoon rendering performance

Pages are rendered on every request and nothing is cached between requests. Components nest (page view → composite → `LinkList` → `HyperLink` → `Svg.icon`), so **a component's cost is paid once per instance, on every request**. A leaf such as `ActionButton` that appears 100 times matters more than the template around it.

> **cost per page ≈ cost per render × instances per page.** Rank work by this product.

Every component conforms to `TemplateRepresentable` (`render() -> [Element]`, no request parameter) and a parent embeds a child with `Child(data).render()`.

## Cost model

Three phases per element (details: `references/rendering-pipeline.md`):

| Phase | What it does | ~Share |
|---|---|---|
| 1 build | `render()` creates tag structs; **every modifier copies the attribute store** | 55–60 % |
| 2 convert | `.node` builds a second tree; tag name via reflection, attributes re-joined | ~20 % |
| 3 serialize | `DOMRenderer` concatenates strings recursively; each ancestor re-copies its subtree | ~20 % |

Measured anchors (release, `package-benchmark`, full pipeline, mallocs):

| Thing | mallocs |
|---|---|
| one element (`Span("x")`) | 12 |
| wrapper `Div` around it | +17 |
| one `Comment` node | +5 |
| `.class("a","b","c","d","e","f")` vs `.class("a b c d e f")` | 41 vs 21 |
| 10 chained `.setAttribute` on a `Div` | 58 |
| `Svg.icon(.check)`: old modifier chain / current (prebuilt attributes, raw paths) | 119 / 53 |
| `static let` tree (20 nested `Div`+`Span`) vs the same pre-rendered to a `String` | 739 vs 18 |
| `renderMarkdownAsHTML`, one sentence | 109 (407 K instructions) |
| `HyperLink` label only / `ActionButton` label+icon / + tooltip | 156 / 285 / 715 |
| 100 × `ActionButton` in a `Div` | ~19 000 |

## Rules, ordered by impact

### 1. Fewer elements per instance

Each element costs ~12–17 mallocs and depth adds re-copying in phase 3. Put classes, ARIA and Alpine attributes on an element that already exists instead of wrapping it (icon in `Div` + `Span`, layout `Div` that only forwards `flex`, `Div` hosting one child).

Semantics and accessibility win over element count: never replace `Button`/`A`/`Li`/`Nav` with `Div`.

### 2. Fewer modifiers per element

`modify { var copy = self }` copies the `AttributeStore` on every `.setAttribute`/`.addClass`/`.id`/…, and the cost grows with the attribute count.

- One class string per element: combine static classes into a literal or `*Styles` constant, pick variant/size classes with a `switch` into a `String`, apply with one `.class(...)`. Variadic `.class("a", "b")` is one `addClass` per argument.
- `.if(cond) { … }` is cheap (~10 ns); the modifiers inside cost. Don't rewrite working `.if` code for speed.
- Don't emit attributes without information: empty `x-data="{ }"`, `x-ref` without a tooltip, duplicate `id`.

### 3. Pre-render constant markup; generate constant-shaped markup directly

- A `static let` element tree skips phase 1 only. A `static let html: String` embedded with `InlineText(html, isRaw: true)` skips all three.
- Constant-shaped markup with few varying values (**SVG icons**) can be written straight into a `String` with byte-identical output (`references/svg-icons.md`).
- Only for **trusted** constant markup. The renderer escapes nothing: escape interpolated values yourself (`JavaScriptEscaper`).
- `InlineText` is `FlowContent`/`PhrasingContent`, not `MetadataContent`: inside `Head {}` it is **silently dropped** (`Builder+Extensions.swift`).

### 4. Keep heavy work out of `render`

- **Markdown:** `renderMarkdownAsHTML` is the most expensive call on the render path. Convert at save time or in the data layer and pass pre-rendered HTML where the component accepts it (`ComponentContent.html` in `Accordion`, `TabGroup` and `PopOver`).
- Create `DateFormatter`, `JSONEncoder`, regexes and environment lookups once (`static let`), never per render.
- Cache a sub-render only with a bounded `Hashable` struct key in a `Mutex` (`Synchronization`), never with unbounded user content.

### 5. Do work only when the feature is on

Compute fallback IDs (`StableIdentifier.unique`), tooltip wiring, escaping and `trimmingCharacters` inside the branch that needs them, once. Optional features cost **zero elements and zero attributes** when unused. `ActionButton` is the reference:

```swift
let tooltipReference: String? =
    if data.tooltip != nil {
        data.tooltipId ?? "tooltip-\(StableIdentifier.unique(...))"
    } else {
        nil
    }
```

### 6. Strings: allocate once

Pass an existing `String` directly (no `"\(label)"`). Build values shared by several attributes once into a `let`. Keep `replacingOccurrences` chains out of hot leaves.

### 7. No `Comment` nodes in leaf components

Each `Comment` is +5 mallocs ×100 per page. Use `// MARK:` comments, or `DebugComment("…")`, which compiles to nothing in release.

### 8. Builder hygiene

- `if/else`, `if let`, `switch` in builders are cheap; prefer `??` for clarity, not speed.
- Embedding `[Element]` in `FlowContent` builders (`Body`, `Li`, `A`, `P`, `Section`) runs a `compactMap` cast per element and drops non-`FlowContent`. `Div`/`Span`/`Button` take `Element` directly.

### 9. Pages

- Render with `minify: true` (the default of `renderString`). The indented renderer is slower and larger.
- Don't render the same subtree twice (desktop and mobile nav) if CSS can reposition one copy. Paginate long lists. Peak memory per request is ~3× page size (element structs, DOM nodes and output string alive together).

## Workflow: creating or changing a component

1. **Classify frequency:** leaf rendered many times per page (button, link, badge, icon, list row), composite rendered a few times, or once per page. Leaves get the strictest budget.
2. **Sketch the DOM first** and count elements and attributes of the plain variant. Starting budgets for new leaves: ≤ 4 elements, ≤ 200 mallocs (≤ 350 with icon).
3. **Write `render()`** following the rules above. Styles come from `*Styles` (`skill-component-styles`), data shape follows `skill-component-data`.
4. **Measure** (`references/measuring-performance.md`): add a render-budget test (`assets/RenderBudgetTests.swift`, deterministic, CI-safe). For leaves or any optimization claim run the `package-benchmark` suite (`assets/performance-package/`) and compare `mallocCountTotal` and `instructions` against a baseline.
5. **Refactors must render identical HTML** unless markup is removed on purpose. Assert byte equality first, then compare numbers. Removing markup needs an accessibility check.
6. **Lock in gains:** lower the budget in the same change.

## Review checklist

- [ ] Frequency classified; cost per page considered.
- [ ] No wrapper element that attributes on an existing element could replace.
- [ ] One class string per element; variant and size from a `switch`.
- [ ] Optional features add **zero** elements/attributes when unused.
- [ ] Fallback IDs and escaping computed lazily and once.
- [ ] No `Comment` nodes in leaf components.
- [ ] No Markdown parsing, formatter/encoder creation, regex compilation or environment lookup per render.
- [ ] Constant markup pre-rendered; no raw `InlineText` inside `Head {}`; escaping never removed.
- [ ] Budget test added or updated; benchmark numbers attached for optimization claims.

## References

- `references/rendering-pipeline.md`: how builder, modifiers, DOM conversion and serializer work in swift-web-standards beta.4, with the cost table. Read after a dependency upgrade or when a rule seems surprising.
- `references/measuring-performance.md`: tool choice, budget tests, package-benchmark (baselines, CI thresholds), Instruments, allocation playbook.
- `references/svg-icons.md`: `Svg.icon` analysis and improvement options.
- `assets/RenderBudgetTests.swift`: Swift Testing template for structural budgets (copy to `Tests/RaccoonTests/`).
- `assets/performance-package/`: standalone `package-benchmark` package (copy to `raccoon/Performance`).
