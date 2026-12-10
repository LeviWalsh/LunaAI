import Foundation

enum Config {
    static var claudeAPIKey: String {
        guard let path = Bundle.main.path(forResource: "Config", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path),
              let key = dict["CLAUDE_API_KEY"] as? String else {
            fatalError("Config.plist missing or CLAUDE_API_KEY not set")
        }
        return key
    }
}
