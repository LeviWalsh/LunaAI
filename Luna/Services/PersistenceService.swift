import Foundation

class PersistenceService {
    static let shared = PersistenceService()

    let documentsURL: URL = {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }()

    private var messagesURL: URL {
        documentsURL.appendingPathComponent("messages.json")
    }

    private var profileURL: URL {
        documentsURL.appendingPathComponent("profile.json")
    }

    private let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    // MARK: - Messages

    func saveMessages(_ messages: [Message]) {
        guard let data = try? encoder.encode(messages) else { return }
        try? data.write(to: messagesURL, options: .atomic)
    }

    func loadMessages() -> [Message] {
        guard let data = try? Data(contentsOf: messagesURL),
              let messages = try? decoder.decode([Message].self, from: data) else {
            return []
        }
        return messages
    }

    // MARK: - Profile

    func saveProfile(_ profile: UserProfile) {
        guard let data = try? encoder.encode(profile) else { return }
        try? data.write(to: profileURL, options: .atomic)
    }

    func loadProfile() -> UserProfile {
        guard let data = try? Data(contentsOf: profileURL),
              let profile = try? decoder.decode(UserProfile.self, from: data) else {
            return UserProfile()
        }
        return profile
    }

    // MARK: - Photos

    func savePhoto(data: Data, fileName: String) {
        let url = documentsURL.appendingPathComponent(fileName)
        try? data.write(to: url, options: .atomic)
    }

    func loadPhoto(fileName: String) -> Data? {
        let url = documentsURL.appendingPathComponent(fileName)
        return try? Data(contentsOf: url)
    }

    // MARK: - Reset

    func clearAll() {
        try? FileManager.default.removeItem(at: messagesURL)
        try? FileManager.default.removeItem(at: profileURL)
    }
}
