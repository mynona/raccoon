public struct ByMeACoffeeStyles {

    // MARK: - Container
    public static let container: String = [
        "flex flex-initial",
        "justify-center sm:justify-start",
        "w-full sm:w-auto",
    ]
    .joined(separator: " ")

    // MARK: - Link
    public static let link: String = [
        CommonStyles.cornerRadiusMedium,
        CommonStyles.focusReset,
        CommonStyles.focusDefault,
        CommonStyles.hoverDefault,
    ]
    .joined(separator: " ")

    // MARK: corner radius
    public static let cornerRadiusMedium: String = CommonStyles
        .cornerRadiusMedium

    // MARK: focus
    public static let focusReset: String = CommonStyles.focusReset
    public static let focusDefault: String = CommonStyles.focusDefault

    // MARK: hover
    public static let hoverDefault: String = CommonStyles.hoverDefault
}
