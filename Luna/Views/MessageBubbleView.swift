import SwiftUI

struct MessageBubbleView: View {
    let message: Message

    var body: some View {
        if let note = message.systemNote {
            SystemNoteView(text: note)
        } else {
            bubbleRow
        }
    }

    private var bubbleRow: some View {
        HStack(alignment: .bottom, spacing: 8) {
            if message.sender == .luna {
                lunaAvatar
            } else {
                Spacer(minLength: 60)
            }

            if let match = message.matchCard {
                MatchCardView(match: match)
            } else if message.isImageMessage, let imageData = message.imageData,
               let uiImage = UIImage(data: imageData) {
                imageBubble(uiImage: uiImage)
            } else {
                textBubble
            }

            if message.sender == .user {
                // No avatar for user side
            } else {
                Spacer(minLength: 60)
            }
        }
        .padding(.vertical, 2)
    }

    private var lunaAvatar: some View {
        ZStack {
            Circle()
                .fill(Theme.goldGradient)
                .frame(width: 32, height: 32)
            Text("L")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.black)
        }
    }

    @ViewBuilder
    private var textBubble: some View {
        if message.sender == .user {
            Text(message.content)
                .font(.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .foregroundColor(.black)
                .background(Theme.userBubbleGradient)
                .clipShape(RoundedRectangle(cornerRadius: 18))
        } else {
            Text(message.content)
                .font(.body)
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .foregroundColor(Theme.textPrimary)
                .background(Theme.surface)
                .clipShape(RoundedRectangle(cornerRadius: 18))
        }
    }

    private func imageBubble(uiImage: UIImage) -> some View {
        Image(uiImage: uiImage)
            .resizable()
            .aspectRatio(contentMode: .fill)
            .frame(maxWidth: 200, maxHeight: 200)
            .clipShape(RoundedRectangle(cornerRadius: 16))
    }
}
