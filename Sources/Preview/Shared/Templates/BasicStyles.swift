import Raccoon

/// Styling for the `Basic` preview template.
/// Encapsulates all Tailwind classes and CommonStyles references.
public struct BasicStyles {

    // MARK: - HTML & Body
    public static let html: String = "h-full"

    public static let body: String = [
        "h-full min-h-screen",
        CommonStyles.backgroundLight,
        CommonStyles.textColorDefault,
        CommonStyles.fontSans,
    ]
    .joined(separator: " ")

    // MARK: - Top Bar (Header)
    public static let banner: String = [
        "flex-initial sticky top-0 print:hidden shadow-2xs z-30",
        CommonStyles.backgroundLight,
    ]
    .joined(separator: " ")

    public static let headerContainer: String = "pr-4 pl-4"

    public static let headerContent: String = [
        SidebarStyles.headerPadding,
        "border-b-2",
        CommonStyles.borderColorTheme,
    ]
    .joined(separator: " ")

    public static let headerRow: String = "flex items-center justify-between w-full"

    // The controls line up with the title of the content (p-6 md:p-8 lg:p-10, header px-4)
    public static let topBarControls: String =
        "flex-initial flex items-center gap-x-4 pl-2 md:pl-4 lg:pl-6"

    public static let topBarRight: String =
        "flex-initial flex items-center"

    // MARK: - Main
    public static let main: String = "w-full min-w-0"

    public static let mainNoPadding: String = "w-full min-w-0"

    public static let contentContainer: String =
        "p-6 md:p-8 lg:p-10 max-w-6xl mx-auto"
}
