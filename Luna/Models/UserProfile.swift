import Foundation

struct UserProfile: Codable {
    var id: UUID = UUID()
    var name: String?
    var age: Int?
    var gender: String?
    var datingGenderPreference: String?
    var datingIntentions: String?
    var photoFileNames: [String] = []
    var pushNotificationsEnabled: Bool = false
    var onboardingState: OnboardingState = .notStarted
    var city: String?
    var phoneNumber: String?
    var phoneVerified: Bool = false
    var createdAt: Date = Date()

    // Demo mode progress (mock match intros after onboarding)
    var demoStage: DemoStage?
    var demoMatchIndex: Int?

    var onboardingComplete: Bool {
        onboardingState == .completed
    }
}
