import Foundation

struct QuickReply: Identifiable, Codable, Hashable {
    let id: UUID
    let label: String
    let value: String

    init(label: String, value: String? = nil) {
        self.id = UUID()
        self.label = label
        self.value = value ?? label
    }
}
