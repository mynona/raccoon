/// Styles for `PopOver`. The panel looks like the `Dropdown` and `SimpleMenu` panels.
///
/// The panel is placed with CSS anchor positioning. Browsers without it show the panel centered
/// on the screen, without an arrow.
public struct PopOverStyles {

    // MARK: - Container
    /// Scopes the anchor name, so every popover on a page anchors to its own button.
    /// The trigger is an `ActionButton`, so the anchor name is set from here.
    public static let container: String =
        "inline-block [anchor-scope:--popover] [&>div>[popovertarget]]:[anchor-name:--popover]"

    // MARK: - Panel
    // The distance to the button (`m-4.5`) leaves a gap between the arrow and the button's focus ring.
    // Never add a display class (block, flex, grid) without `open:`: it would show the closed panel.
    // `border-solid` and the literal box-shadow are needed for Safari: when the panel flips, WebKit loses
    // the `@property` defaults behind `border` and `shadow-md`, so border and shadow disappear.
    public static let panel: String = [
        // `m-auto` centers the panel in browsers without anchor positioning
        "m-auto max-w-[calc(100vw-2rem)] overflow-visible border border-solid p-0 text-left [box-shadow:var(--shadow-md)]",
        "supports-[position-area:bottom]:inset-auto supports-[position-area:bottom]:m-4.5 [position-anchor:--popover]",
        "transition-opacity duration-150 starting:open:opacity-0 motion-reduce:transition-none",
        CommonStyles.fontSans,
        CommonStyles.textSizeSmall,
        CommonStyles.textColorDefault,
        CommonStyles.backgroundLight,
        CommonStyles.borderColorDefault,
        CommonStyles.cornerRadiusMedium,
    ]
    .joined(separator: " ")

    /// The preferred side. Without enough room there, the browser flips the panel to the opposite
    /// side, then tries the other two sides. It does this again while the page is scrolled.
    public static func position(_ position: ComponentPosition) -> String {
        switch position {
        case .bottom, .center:
            "[position-area:bottom] [position-try-fallbacks:flip-block,right,left]"
        case .top:
            "[position-area:top] [position-try-fallbacks:flip-block,right,left]"
        case .left:
            "[position-area:left] [position-try-fallbacks:flip-inline,bottom,top]"
        case .right:
            "[position-area:right] [position-try-fallbacks:flip-inline,bottom,top]"
        }
    }

    public static func width(_ size: ComponentSize) -> String {
        switch size {
        case .sm: "w-56"
        case .base: "w-72"
        case .xl: "w-96"
        }
    }

    // MARK: - Arrow
    // Hidden until `raccoon-pop-over.js` sets `data-side` on the panel.
    public static let arrow: String = [
        "absolute hidden size-3 rotate-45 [[data-side]>&]:block",
        "[[data-side=bottom]>&]:-top-[7px] [[data-side=bottom]>&]:border-t [[data-side=bottom]>&]:border-l",
        "[[data-side=top]>&]:-bottom-[7px] [[data-side=top]>&]:border-b [[data-side=top]>&]:border-r",
        "[[data-side=left]>&]:-right-[7px] [[data-side=left]>&]:border-t [[data-side=left]>&]:border-r",
        "[[data-side=right]>&]:-left-[7px] [[data-side=right]>&]:border-b [[data-side=right]>&]:border-l",
        CommonStyles.backgroundLight,
        CommonStyles.borderColorDefault,
    ]
    .joined(separator: " ")

    // MARK: - Panel content
    /// Scrolls long content. The panel itself cannot, or it would clip the arrow.
    public static let body: String = "max-h-[min(70vh,30rem)] overflow-y-auto p-4"

    /// The close button is an `ActionButton`; its wrapper sits at the end of the header.
    public static let header: String =
        "flex items-center justify-between gap-3 [&>div]:-my-1.5 [&>div]:-mr-1.5 [&>div]:ml-auto [&>div]:flex-none"

    public static let title: String = [
        "m-0",
        CommonStyles.fontWeightBold,
        CommonStyles.textSizeBase,
        CommonStyles.textColorEmphasized,
    ]
    .joined(separator: " ")

    /// Distance between header and content.
    public static let contentSpacing: String = "mt-3"

    public static let contentProse: String = CommonStyles.proseSmall
}
