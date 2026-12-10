import SwiftUI

/// The profile card Luna shares when she introduces a match (demo mode).
struct MatchCardView: View {
    let match: DemoMatch
    private let cardWidth: CGFloat = 230

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                Image(uiImage: match.image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: cardWidth, height: 288)
                    .clipped()

                LinearGradient(
                    gradient: Gradient(colors: [.clear, .black.opacity(0.75)]),
                    startPoint: .center,
                    endPoint: .bottom
                )
                .frame(width: cardWidth, height: 288)

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(match.name), \(match.age)")
                        .font(.title2.weight(.bold))
                        .foregroundColor(.white)
                    Text(match.job)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.85))
                }
                .padding(14)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text(match.tagline)
                    .font(.subheadline)
                    .foregroundColor(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 6) {
                    Image(systemName: "mappin.and.ellipse")
                        .font(.caption)
                    Text(match.distance)
                        .font(.caption)
                    Spacer()
                    Image(systemName: "sparkles")
                        .font(.caption)
                    Text("Luna's pick")
                        .font(.caption.weight(.semibold))
                }
                .foregroundColor(Theme.gold)
            }
            .padding(14)
            .frame(width: cardWidth, alignment: .leading)
            .background(Theme.surface)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Theme.gold.opacity(0.4), lineWidth: 1)
        )
    }
}

/// A centered divider note in the chat, e.g. "2 days later".
struct SystemNoteView: View {
    let text: String

    var body: some View {
        HStack(spacing: 10) {
            Theme.divider.frame(height: 0.5)
            Text(text)
                .font(.caption.weight(.medium))
                .foregroundColor(Theme.textMuted)
                .fixedSize()
            Theme.divider.frame(height: 0.5)
        }
        .padding(.vertical, 14)
    }
}
