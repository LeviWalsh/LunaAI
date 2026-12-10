import SwiftUI

struct Theme {
    // MARK: - Accent Colors
    static let gold = Color(red: 0.82, green: 0.68, blue: 0.25)
    static let goldLight = Color(red: 0.90, green: 0.78, blue: 0.38)
    static let goldDark = Color(red: 0.65, green: 0.52, blue: 0.15)

    // MARK: - Backgrounds
    static let background = Color(red: 0.07, green: 0.07, blue: 0.09)
    static let surface = Color(red: 0.13, green: 0.13, blue: 0.16)
    static let surfaceLight = Color(red: 0.18, green: 0.18, blue: 0.21)
    static let inputBackground = Color(red: 0.15, green: 0.15, blue: 0.18)

    // MARK: - Text
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textMuted = Color.white.opacity(0.35)

    // MARK: - Gradients
    static let goldGradient = LinearGradient(
        gradient: Gradient(colors: [gold, goldLight]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let userBubbleGradient = LinearGradient(
        gradient: Gradient(colors: [gold, goldLight]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let voiceBackgroundGradient = LinearGradient(
        gradient: Gradient(colors: [
            Color.black,
            gold.opacity(0.2),
            Color.black
        ]),
        startPoint: .top,
        endPoint: .bottom
    )

    // MARK: - Divider
    static let divider = Color.white.opacity(0.1)
}
