public struct InputListStyles {
    public static let divideColorDefault: String = CommonStyles
        .divideColorDefault

    public static let rowActions = "flex items-center \(CommonStyles.gapInteractive)"
    public static let reorderMenu = "flex flex-col items-start \(CommonStyles.gapInteractive) mt-3"
    public static let dragHandle = "\(ActionButtonStyles.iconButton) inline-flex items-center justify-center !cursor-grab touch-none size-12"
    public static let moveButton = "\(ActionButtonStyles.tertiaryButton) min-h-11"
}
