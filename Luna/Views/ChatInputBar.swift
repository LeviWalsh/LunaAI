import SwiftUI

struct ChatInputBar: View {
    @Binding var text: String
    let onSend: () -> Void
    let onPhotoTap: () -> Void
    let showPhotoButton: Bool
    let isEnabled: Bool

    var body: some View {
        VStack(spacing: 0) {
            Theme.divider.frame(height: 0.5)
            HStack(spacing: 12) {
                if showPhotoButton {
                    Button(action: onPhotoTap) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 22))
                            .foregroundColor(Theme.gold)
                    }
                    .disabled(!isEnabled)
                }

                HStack {
                    TextField("Message...", text: $text)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .disabled(!isEnabled)
                        .foregroundColor(Theme.textPrimary)
                }
                .background(Theme.inputBackground)
                .clipShape(RoundedRectangle(cornerRadius: 20))

                Button(action: {
                    onSend()
                }) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 30))
                        .foregroundColor(
                            text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !isEnabled
                            ? Theme.textMuted
                            : Theme.gold
                        )
                }
                .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !isEnabled)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Theme.background)
    }
}
