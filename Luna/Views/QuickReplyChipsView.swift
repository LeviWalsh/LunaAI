import SwiftUI

struct QuickReplyChipsView: View {
    let replies: [QuickReply]
    let onTap: (QuickReply) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(replies) { reply in
                    Button(action: {
                        onTap(reply)
                    }) {
                        Text(reply.label)
                            .font(.system(size: 15, weight: .medium))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .foregroundColor(Theme.gold)
                            .background(
                                Capsule()
                                    .stroke(Theme.gold, lineWidth: 1.5)
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
        }
    }
}
