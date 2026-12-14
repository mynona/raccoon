/// Styles for `Statement`: the large serif statements of the about page, with a semibold title.
public struct StatementStyles {

    // MARK: - Composed Variants
    public static let container: String = [
        CommonStyles.fontSerif,
        CommonStyles.textColorDefault,
        "text-2xl md:text-3xl lg:text-4xl print:text-lg",
        "my-10",
    ]
    .joined(separator: " ")

    public static let title: String = CommonStyles.fontWeightSemibold
    public static let content: String = "space-y-4"
    public static let contentSpacing: String = "mt-4"
}
