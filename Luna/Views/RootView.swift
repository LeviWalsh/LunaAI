import SwiftUI

struct RootView: View {
    @StateObject private var viewModel = ChatViewModel()
    @State private var showMenu = false
    @State private var selectedPage: AppPage = .chat

    var body: some View {
        Group {
            if !viewModel.profile.phoneVerified && !DemoMode.isEnabled {
                // Phone verification gate
                PhoneVerificationView { phoneNumber in
                    viewModel.completePhoneVerification(phoneNumber: phoneNumber)
                }
            } else {
                // Main app
                ZStack(alignment: .leading) {
                    // Main content
                    VStack(spacing: 0) {
                        // Shared header
                        sharedHeader

                        // Content area
                        mainContent
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .offset(x: showMenu ? 280 : 0)

                    // Dim overlay when menu is open
                    if showMenu {
                        Color.black.opacity(0.5)
                            .edgesIgnoringSafeArea(.all)
                            .offset(x: showMenu ? 280 : 0)
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    showMenu = false
                                }
                            }
                    }

                    // Side menu
                    if showMenu {
                        SideMenuView(
                            selectedPage: $selectedPage,
                            onClose: {
                                withAnimation(.easeInOut(duration: 0.25)) {
                                    showMenu = false
                                }
                            },
                            onRestartDemo: DemoMode.isEnabled ? viewModel.restartDemo : nil
                        )
                        .transition(.move(edge: .leading))
                    }
                }
                .onAppear {
                    viewModel.onAppear()
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Only the background bleeds under the Dynamic Island and home
        // indicator. Content stays inside the safe area (and above the keyboard).
        .background(Theme.background.ignoresSafeArea())
    }

    // MARK: - Shared Header

    private var sharedHeader: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                // Hamburger menu button
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        showMenu.toggle()
                    }
                }) {
                    Image(systemName: "line.horizontal.3")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(Theme.gold)
                        .frame(width: 36, height: 36)
                }

                // Luna avatar
                ZStack {
                    Circle()
                        .fill(Theme.goldGradient)
                        .frame(width: 32, height: 32)
                    Text("L")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.black)
                }

                VStack(alignment: .leading, spacing: 1) {
                    Text("Luna")
                        .font(.headline)
                        .foregroundColor(Theme.textPrimary)
                    Text("Your matchmaker")
                        .font(.caption)
                        .foregroundColor(Theme.textSecondary)
                }

                Spacer()

                // Voice / Text mode toggle
                modeToggle
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)

            Theme.divider.frame(height: 0.5)
        }
        .background(Theme.background)
    }

    // MARK: - Mode Toggle

    private var modeToggle: some View {
        HStack(spacing: 0) {
            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.isVoiceMode = true
                }
            }) {
                Image(systemName: "mic.fill")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(viewModel.isVoiceMode ? .black : Theme.textMuted)
                    .frame(width: 36, height: 30)
                    .background(
                        RoundedRectangle(cornerRadius: 7)
                            .fill(viewModel.isVoiceMode ? Theme.gold : Color.clear)
                    )
            }
            .buttonStyle(PlainButtonStyle())

            Button(action: {
                withAnimation(.easeInOut(duration: 0.2)) {
                    viewModel.isVoiceMode = false
                }
            }) {
                Image(systemName: "keyboard")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(!viewModel.isVoiceMode ? .black : Theme.textMuted)
                    .frame(width: 36, height: 30)
                    .background(
                        RoundedRectangle(cornerRadius: 7)
                            .fill(!viewModel.isVoiceMode ? Theme.gold : Color.clear)
                    )
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(2)
        .background(
            RoundedRectangle(cornerRadius: 9)
                .fill(Theme.surface)
        )
    }

    // MARK: - Main Content

    @ViewBuilder
    private var mainContent: some View {
        if viewModel.isVoiceMode {
            VoiceView(viewModel: viewModel)
        } else {
            ChatView(viewModel: viewModel)
        }
    }
}
