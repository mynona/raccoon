import Foundation

public enum WorkshopFormat: String, Sendable, Encodable {
    case onsite
    case remote
}

public struct WorkshopPlannerData: Sendable {
    public let id: String?
    public let storageKey: String
    public let defaultFormat: WorkshopFormat
    public let defaultStartTime: String
    public let defaultParticipants: Int
    public let buttonLabel: LocalizedText?
    public let buttonType: ActionButtonType
    public let size: ComponentSize
    public let hasFullWidth: Bool
    public let contentTracker: MatomoContentTracker?

    public init(
        id: String? = nil,
        storageKey: String = "raccoon.workshopPlanner",
        defaultFormat: WorkshopFormat = .onsite,
        defaultStartTime: String = "09:00",
        defaultParticipants: Int = 8,
        buttonLabel: LocalizedText? = nil,
        buttonType: ActionButtonType = .primary,
        size: ComponentSize = .base,
        hasFullWidth: Bool = false,
        contentTracker: MatomoContentTracker? = nil
    ) {
        self.id = id
        self.storageKey = storageKey
        self.defaultFormat = defaultFormat
        self.defaultStartTime = defaultStartTime
        self.defaultParticipants = max(1, defaultParticipants)
        self.buttonLabel = buttonLabel
        self.buttonType = buttonType
        self.size = size
        self.hasFullWidth = hasFullWidth
        self.contentTracker = contentTracker
    }

    var jsonConfig: String {
        struct Config: Encodable {
            let storageKey: String
            let defaultFormat: String
            let defaultStartTime: String
            let defaultParticipants: Int
        }
        let config = Config(
            storageKey: storageKey,
            defaultFormat: defaultFormat.rawValue,
            defaultStartTime: defaultStartTime,
            defaultParticipants: defaultParticipants
        )
        guard let data = try? JSONEncoder().encode(config),
              let json = String(data: data, encoding: .utf8)
        else {
            return "{}"
        }
        return json
    }
}
