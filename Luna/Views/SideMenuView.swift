import SwiftUI

struct SideMenuView: View {
    @Binding var selectedPage: AppPage
    let onClose: () -> Void
    var onRestartDemo: (() -> Void)? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Menu header
            VStack(alignment: .leading, spacing: 4) {
                ZStack {
                    Circle()
                        .fill(Theme.goldGradient)
                        .frame(width: 48, height: 48)
                    Text("L")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                }
                .padding(.bottom, 8)

                Text("Luna")
                    .font(.title2.weight(.bold))
                    .foregroundColor(Theme.textPrimary)

                Text("Your matchmaker")
                    .font(.subheadline)
                    .foregroundColor(Theme.textSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            .padding(.bottom, 24)

            Theme.divider.frame(height: 0.5)
                .padding(.horizontal, 16)

            // Menu items
            VStack(alignment: .leading, spacing: 4) {
                menuItem(
                    icon: "bubble.left.fill",
                    title: "Luna",
                    page: .chat
                )
            }
            .padding(.top, 12)
            .padding(.horizontal, 8)

            Spacer()

            if let onRestartDemo = onRestartDemo {
                Button(action: {
                    onRestartDemo()
                    onClose()
                }) {
                    HStack(spacing: 14) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 18))
                            .frame(width: 24)
                        Text("Restart demo")
                            .font(.system(size: 17))
                        Spacer()
                    }
                    .foregroundColor(Theme.textSecondary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.horizontal, 8)
                .padding(.bottom, 40)
            }
        }
        .frame(width: 280)
        .background(Theme.background)
        .edgesIgnoringSafeArea(.vertical)
    }

    private func menuItem(icon: String, title: String, page: AppPage) -> some View {
        Button(action: {
            selectedPage = page
            onClose()
        }) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .frame(width: 24)
                    .foregroundColor(selectedPage == page ? Theme.gold : Theme.textSecondary)

                Text(title)
                    .font(.system(size: 17, weight: selectedPage == page ? .semibold : .regular))
                    .foregroundColor(selectedPage == page ? Theme.gold : Theme.textPrimary)

                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(selectedPage == page ? Theme.gold.opacity(0.1) : Color.clear)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

enum AppPage: String, CaseIterable {
    case chat
}
