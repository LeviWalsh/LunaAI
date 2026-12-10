import Foundation

struct Message: Identifiable, Codable {
    let id: UUID
    let sender: Sender
    let content: String
    let imageData: Data?
    let quickReplies: [QuickReply]?
    let timestamp: Date

    init(
        id: UUID = UUID(),
        sender: Sender,
        content: String,
        imageData: Data? = nil,
        quickReplies: [QuickReply]? = nil,
        timestamp: Date = Date()
    ) {
        self.id = id
        self.sender = sender
        self.content = content
        self.imageData = imageData
        self.quickReplies = quickReplies
        self.timestamp = timestamp
    }

    var isImageMessage: Bool {
        imageData != nil
    }
}
