import Foundation

enum OnboardingState: String, Codable, CaseIterable {
    case notStarted
    case awaitingName
    case awaitingAge
    case awaitingGender
    case awaitingDatingPreference
    case awaitingDatingIntentions
    case awaitingDatingIntentionsFollowUp
    case awaitingPhotos
    case awaitingPushNotificationResponse
    case awaitingCity
    case completed

    var next: OnboardingState {
        switch self {
        case .notStarted: return .awaitingName
        case .awaitingName: return .awaitingAge
        case .awaitingAge: return .awaitingGender
        case .awaitingGender: return .awaitingDatingPreference
        case .awaitingDatingPreference: return .awaitingDatingIntentions
        case .awaitingDatingIntentions: return .awaitingDatingIntentionsFollowUp
        case .awaitingDatingIntentionsFollowUp: return .awaitingPhotos
        case .awaitingPhotos: return .awaitingPushNotificationResponse
        case .awaitingPushNotificationResponse: return .awaitingCity
        case .awaitingCity: return .completed
        case .completed: return .completed
        }
    }

    var quickReplies: [QuickReply]? {
        switch self {
        case .awaitingGender:
            return [
                QuickReply(label: "Woman"),
                QuickReply(label: "Man"),
                QuickReply(label: "Non-binary"),
                QuickReply(label: "Other")
            ]
        case .awaitingDatingPreference:
            return [
                QuickReply(label: "Women"),
                QuickReply(label: "Men"),
                QuickReply(label: "Everyone")
            ]
        case .awaitingPushNotificationResponse:
            return [
                QuickReply(label: "Yes, definitely!", value: "Yes, definitely!"),
                QuickReply(label: "Maybe later", value: "Maybe later")
            ]
        default:
            return nil
        }
    }

    var expectsPhotos: Bool {
        self == .awaitingPhotos
    }
}
