import Foundation

struct Message: Identifiable, Codable {
    let id: UUID
    let sender: Sender
    let content: String
    let imageData: Data?
    let quickReplies: [QuickReply]?
    let timestamp: Date
    /// Demo: a match profile card Luna shares when introducing someone.
    let matchCard: DemoMatch?
    /// Demo: a centered divider note (e.g. "2 days later") instead of a bubble.
    let systemNote: String?

    init(
        id: UUID = UUID(),
        sender: Sender,
        content: String,
        imageData: Data? = nil,
        quickReplies: [QuickReply]? = nil,
        timestamp: Date = Date(),
        matchCard: DemoMatch? = nil,
        systemNote: String? = nil
    ) {
        self.id = id
        self.sender = sender
        self.content = content
        self.imageData = imageData
        self.quickReplies = quickReplies
        self.timestamp = timestamp
        self.matchCard = matchCard
        self.systemNote = systemNote
    }

    var isImageMessage: Bool {
        imageData != nil
    }
}
