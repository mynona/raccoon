/// Styles for `EntryList`: large, light entries separated by thin lines, like the lists of the about page.
public struct EntryListStyles {

    // MARK: - Reusable Primitives
    private static let textSize = "text-lg md:text-2xl print:text-base"

    // MARK: - Composed Variants
    public static let container: String = "w-full pt-16"

    public static let heading: String = [
        CommonStyles.fontSans,
        CommonStyles.fontWeightSemibold,
        CommonStyles.textColorDefault,
        textSize,
        "py-4 pr-3",
    ]
    .joined(separator: " ")

    public static let list: String = [
        "border-t border-outline divide-y",
        CommonStyles.divideColorDefault,
    ]
    .joined(separator: " ")

    public static let entry: String = [
        CommonStyles.fontSans,
        "font-light",
        CommonStyles.textColorDefault,
        textSize,
        "py-3.5 pr-3",
    ]
    .joined(separator: " ")
}
