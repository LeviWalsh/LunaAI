import SwiftUI

struct ChatView: View {
    @ObservedObject var viewModel: ChatViewModel

    var body: some View {
        VStack(spacing: 0) {
            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 4) {
                        ForEach(viewModel.messages) { message in
                            MessageBubbleView(message: message)
                                .id(message.id)
                        }

                        if viewModel.isLunaTyping {
                            TypingIndicatorView()
                                .id("typing")
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 12)
                    .padding(.bottom, 8)
                }
                .onChange(of: viewModel.messages.count) { _ in
                    withAnimation(.easeOut(duration: 0.3)) {
                        if let lastMessage = viewModel.messages.last {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                .onChange(of: viewModel.isLunaTyping) { typing in
                    if typing {
                        withAnimation(.easeOut(duration: 0.3)) {
                            proxy.scrollTo("typing", anchor: .bottom)
                        }
                    }
                }
            }

            // Quick reply chips
            if let quickReplies = viewModel.currentQuickReplies {
                QuickReplyChipsView(replies: quickReplies) { reply in
                    viewModel.sendQuickReply(reply)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }

            // Input bar
            ChatInputBar(
                text: $viewModel.inputText,
                onSend: { viewModel.sendUserMessage() },
                onPhotoTap: { viewModel.showPhotoPicker = true },
                showPhotoButton: viewModel.shouldShowPhotoButton,
                isEnabled: !viewModel.isLunaTyping
            )
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .sheet(isPresented: $viewModel.showPhotoPicker) {
            PhotoPickerView(maxSelection: 4) { images in
                viewModel.handlePickedPhotos(images)
            }
        }
        .background(Theme.background)
    }
}
