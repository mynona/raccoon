# Rendering pipeline internals and cost model

Read this when you need to understand *why* a pattern is slow, when a measurement surprises you,
or before touching `Templates/Core/` or `Builder+Extensions.swift`.

Verified against `swift-web-standards` **1.0.0-beta.4** (`.build/checkouts/swift-web-standards`).
Re-check the files listed below after a dependency upgrade — several costs live upstream.

## Contents

1. [The nested pipeline](#1-the-nested-pipeline)
2. [Phase 1 — build](#2-phase-1--build-render--element)
3. [Phase 2 — convert](#3-phase-2--convert-element--dom-node)
4. [Phase 3 — serialize](#4-phase-3--serialize-node--string)
5. [Raccoon-specific glue](#5-raccoon-specific-glue)
6. [Measured costs](#6-measured-costs)
7. [What is cheap (do not optimize)](#7-what-is-cheap-do-not-optimize)

---

## 1. The nested pipeline

```
Route handler → page view (TemplateRepresentable)
  └─ components: PageHeader → Nav → LinkList → HyperLink → Svg.icon …
renderString / TemplateRenderer.renderHtml → Document(type: .html, root:).render(indent: 0)
```

Every component conforms to `TemplateRepresentable` and returns `[Element]` from
`render()`. A parent embeds a child by calling `Child(data).render()` inside its
own builder. Nothing is cached between requests, so each element is paid for on every request,
once per instance. A `HyperLink` inside a `LinkList` inside a nav is
paid for as many times as it appears on the page.

Every element goes through three phases:

| Phase | What happens | Share of time (measured) |
|---|---|---|
| 1 build | `render()` creates value-type tag structs and applies modifiers | ~55–60 % |
| 2 convert | `Document.render` walks `.node` and builds a second tree of `DOM.Node` | ~20 % |
| 3 serialize | `DOMRenderer.renderInline` turns the node tree into a `String` | ~20 % |

A `static let` tree skips phase 1 only. A pre-rendered `String` skips all three phases.

## 2. Phase 1 — build (`render()` → `[Element]`)

**Result builder** — `WebBuilders/Builder.swift`

- `buildExpression(_ e: Element)` wraps every statement in a one-element array `[e]`.
- `buildBlock(_ components: [Element]...)` flattens with `flatMap { $0 }`. Each statement costs
  one small array plus a copy during the flatten.
- `buildEither`, `buildOptional`, `buildArray` simply return or flatten `[Element]`. There are
  no nested generic types, so `if/else` in a builder costs about the same as a plain statement.

**Modifiers** — `SGML/Traits/Mutable.swift`, `SGML/Traits/Attributes.swift`

```swift
public func modify(_ block: (inout Self) -> Void) -> Self {
    var mutableSelf = self      // copy of the struct
    block(&mutableSelf)         // mutating a shared AttributeStore buffer → copy-on-write
    return mutableSelf
}
```

Every `.setAttribute`, `.addClass`, `.id`, `.ariaLabel`, … goes through `modify`. The
`AttributeStore` (`OrderedDictionary<String, [String?]>`) is still referenced by the original
value, so the mutation copies the whole store. The cost per modifier therefore grows with the
number of attributes already set:

| Chained `.setAttribute` calls | ns per modifier |
|---|---|
| 5 | 229 |
| 10 | 249 |
| 20 | 335 |
| 40 | 445 |

**Class helpers** — `HTML/Attributes/Global/ClassAttributeModifier.swift`

- `.class("a", "b", "c")` (variadic) calls `addClass` once per value. That means N `modify`
  copies, and `AttributeStore.add` also runs a `contains` duplicate check each time.
- `.class("a b c")` with one string is one `addClass` call: **2× fewer mallocs, 4.4× faster**.
- `addClass(nil)` is a cheap no-op (`value?.attributeValue`), but it still runs `modify`.

**`.if(_:_:else:)`** — `Mutable.swift`

The true-closure is non-escaping. The `else:` closure is optional, so it is formally escaping,
but no context is captured in practice. With a `false` condition, eight chained `.if` calls cost
~70 ns in total. **`.if` is not a meaningful cost. The modifiers inside it are.**

## 3. Phase 2 — convert (`Element` → DOM `Node`)

`SGML/Tags/StandardTag.swift`:

```swift
public var node: Node {
    StandardNode(name: Self.name, properties: attributes.properties, children: children.map(\.node))
}
```

- `Tag.name` defaults to `String(describing: self).lowercased()` (`SGML/Tags/Tag.swift`). This
  uses runtime reflection plus a lowercase allocation **for every element, on every request**.
  HTML tags in beta.4 do not override it.
- `AttributeStore.properties` maps every attribute and runs `joined(separator: " ")` on each
  value list. That is one new `String` per multi-value attribute (`class`).
- `children.map(\.node)` allocates a new array per element.

So every element pays for its tag name and its attributes again, after it was built. This is
why a `static let` tree still costs 739 mallocs per request (20 nested `Div`+`Span`).

## 4. Phase 3 — serialize (`Node` → `String`)

`DOM/DOMRenderer.swift`, `renderInline`:

```swift
case let node as StandardNode:
    let openingTag = renderStandardOpening(node)        // attributes map + joined + interpolation
    let closingTag = renderStandardClosing(node)
    let childrenInline = node.children.map { renderInline($0) }.joined()
    return openingTag + childrenInline + closingTag
```

- Each level builds the full string of its subtree and returns it, and the parent copies it
  again. Every byte is copied once per ancestor. Depth costs about 1 µs per extra wrapper level
  for 50 leaves. That is moderate, but it adds up for wrappers inside high-frequency components.
- Dispatch is a chain of `as?` casts on an existential `Node`.
- **No escaping happens anywhere.** Text and attribute values are written verbatim. Escaping is
  the component's job (`JavaScriptEscaper`). Performance work must never remove escaping, and
  raw pre-rendered strings may only contain trusted, constant markup.

`indent > 0` (`minify: false`) uses `renderWithIndentation`, which is slower and produces more
bytes. Production must render with `minify: true` (the default).

## 5. Raccoon-specific glue

`Sources/Raccoon/Templates/Core/Builder+Extensions.swift` bridges `[Element]` into the
`FlowContent` builders (`Body`, `Li`, `A`, `P`, `Section`, …) and the `MetadataContent` builder
(`Head`):

```swift
expression.compactMap { $0 as? any FlowContent }
```

- This adds one dynamic existential cast per element, at every place a component's
  `render()` output is embedded in a FlowContent parent.
- **Correctness trap:** elements that are not `FlowContent` / `MetadataContent` are **silently
  dropped**. For example, `InlineText` is `FlowContent` but not `MetadataContent`, so it
  disappears inside `Head {}`.
- `Div`, `Span`, `Button` take `@Builder<Element>` and need no cast. Do not swap a semantic
  element (`Li`, `Nav`, `A`) for a `Div` to avoid the cast. Semantics and accessibility come
  first, and the cast is cheap compared with an extra element.

`InlineText(_:isRaw:)` conforms to `FlowContent` and `PhrasingContent`. A pre-rendered string
can therefore be embedded anywhere in `Body`, `Div`, `Span`, `Button`, `Li`, `A`, … but not in
`Head`.

## 6. Measured costs

Release build, Apple Silicon, `package-benchmark` + jemalloc (`assets/performance-package`, `Pattern/*`
benchmarks). Malloc counts are deterministic. Time is indicative only. The `html()` helper adds
one allocation; `Pattern/*` rows marked "in `Div`" include a wrapper `Div` (+17).

| Scenario | mallocs | instructions |
|---|---|---|
| `Span("x")`, full pipeline | 12 | 27 K |
| `Div { Span("x") }` (one wrapper) | 29 | 64 K |
| `Div { Comment("Button"); Span("x") }` | 34 | 76 K |
| `Div {}.class("a","b","c","d","e","f")` | 41 | 79 K |
| `Div {}.class("a b c d e f")` | 21 | 43 K |
| `Div` + 10 `.setAttribute` | 58 | 116 K |
| `Svg.icon(.check)` → html (486 bytes), old modifier chain | 119 | 234 K |
| `Svg.icon(.check)` current (prebuilt attributes, raw paths) | 53 | 109 K |
| `Svg.icon(.check)` in `Div` | 70 | 145 K |
| cached rendered icon `String` (raw, in `Div`) | 18 | 43 K |
| `static let` tree of 20 `Div`+`Span` | 739 | 1 404 K |
| same tree pre-rendered to `String` (raw, in `Div`) | 18 | 42 K |
| `renderMarkdownAsHTML` (one sentence) | 109 | 407 K |
| `"tooltip-\(UUID()…)"` | 2 | 6 K |
| `HyperLink` label only | 156 | 323 K |
| `ActionButton` label + icon | 285 | 581 K |
| `ActionButton` label + icon + tooltip | 715 | 1 553 K |
| 100 × `ActionButton` in one `Div` | ~19 000 | 39 M |

Rules of thumb:

- One element costs ~12–17 mallocs.
- One modifier costs ~2–3 mallocs, and more on elements that already have many attributes.
- An inline SVG icon built as a DOM tree costs about as much as 8–10 elements. Its 12
  modifiers on one element hit the copy-on-write growth described in §2.
- Markdown parsing is the single most expensive thing you can do in `render`.

## 7. What is cheap (do not optimize)

- `if / else` / `if let` / `switch` inside builders. Prefer `??` for readability and to avoid
  duplicated tags, not for speed.
- `.if(condition) { … }` itself.
- A `switch` that selects a style constant.
- `StableIdentifier.hash` (FNV-1a over a short string). `StableIdentifier.unique` (UUID) costs
  only ~2 mallocs, but keep it lazy anyway.

Spend the effort on **element count, modifier count, repeated heavy sub-renders (icons,
Markdown), and constant subtrees.**
