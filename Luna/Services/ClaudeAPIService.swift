import Foundation

class ClaudeAPIService {
    private let apiKey: String
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let model = "claude-sonnet-5-5"
    private let anthropicVersion = "2023-06-01"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    struct APIRequest: Encodable {
        let model: String
        let max_tokens: Int
        let system: String
        let messages: [APIMessage]
    }

    struct APIMessage: Codable {
        let role: String
        let content: String
    }

    struct APIResponse: Decodable {
        let content: [ContentBlock]

        struct ContentBlock: Decodable {
            let type: String
            let text: String?
        }
    }

    func sendMessage(
        systemPrompt: String,
        conversationHistory: [APIMessage],
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue(anthropicVersion, forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "content-type")

        let body = APIRequest(
            model: model,
            max_tokens: 1024,
            system: systemPrompt,
            messages: conversationHistory
        )

        do {
            request.httpBody = try JSONEncoder().encode(body)
        } catch {
            completion(.failure(error))
            return
        }

        URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }

            guard let data = data,
                  let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                let statusCode = (response as? HTTPURLResponse)?.statusCode ?? -1
                let body = data.flatMap { String(data: $0, encoding: .utf8) } ?? "no body"
                DispatchQueue.main.async {
                    completion(.failure(APIError.badResponse(statusCode: statusCode, body: body)))
                }
                return
            }

            do {
                let decoded = try JSONDecoder().decode(APIResponse.self, from: data)
                guard let text = decoded.content.first(where: { $0.type == "text" })?.text else {
                    DispatchQueue.main.async { completion(.failure(APIError.noContent)) }
                    return
                }
                DispatchQueue.main.async { completion(.success(text)) }
            } catch {
                DispatchQueue.main.async { completion(.failure(error)) }
            }
        }.resume()
    }

    enum APIError: LocalizedError {
        case badResponse(statusCode: Int, body: String)
        case noContent

        var errorDescription: String? {
            switch self {
            case .badResponse(let code, let body):
                return "API error \(code): \(body)"
            case .noContent:
                return "No content in API response"
            }
        }
    }
}
