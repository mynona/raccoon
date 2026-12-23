public struct WorkshopPlannerStyles {
    public static let backdrop: String = CarouselStyles.carouselBackdrop

    public static let panel: String = [
        CommonStyles.backgroundLight,
        CommonStyles.textColorDefault,
        CommonStyles.cornerRadiusLarge,
        "border border-outline-variant shadow-xl w-full max-w-6xl mx-auto p-6",
    ].joined(separator: " ")

    public static let textColorKeyboardKeys: String = CarouselStyles.textColorKeyboardKeys
    public static let backgroundColorIcon: String = CarouselStyles.backgroundColorIcon
}
