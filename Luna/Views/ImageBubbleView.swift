import SwiftUI

struct ImageBubbleView: View {
    let imageData: Data
    let isFromUser: Bool

    var body: some View {
        if let uiImage = UIImage(data: imageData) {
            HStack {
                if isFromUser { Spacer(minLength: 60) }

                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(maxWidth: 200, maxHeight: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                    .shadow(color: .black.opacity(0.1), radius: 2, y: 1)

                if !isFromUser { Spacer(minLength: 60) }
            }
        }
    }
}
