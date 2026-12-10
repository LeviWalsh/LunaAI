import SwiftUI

struct VoiceView: View {
    @ObservedObject var viewModel: ChatViewModel
    @StateObject private var speechService = SpeechService()
    @StateObject private var ttsService = TTSService()

    @State private var showTranscript = false
    @State private var isHoldingMic = false
    @State private var hasRequestedPermission = false
    @State private var lastSpokenMessageId: String?

    var body: some View {
        ZStack {
            Theme.voiceBackgroundGradient
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 0) {
                lunaResponseArea

                Spacer()

                userTranscriptionArea

                Spacer()

                if let quickReplies = viewModel.currentQuickReplies {
                    QuickReplyChipsView(replies: quickReplies) { reply in
                        viewModel.sendQuickReply(reply)
                        speakLastLunaMessageAfterDelay()
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .padding(.bottom, 8)
                }

                if viewModel.shouldShowPhotoButton && viewModel.currentQuickReplies == nil {
                    Button(action: {
                        viewModel.showPhotoPicker = true
                    }) {
                        HStack(spacing: 8) {
                            Image(systemName: "photo.fill")
                                .font(.system(size: 16))
                            Text("Add Photos")
                                .font(.system(size: 16, weight: .medium))
                        }
                        .foregroundColor(.black)
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Capsule().fill(Theme.goldGradient))
                    }
                    .buttonStyle(PlainButtonStyle())
                    .padding(.bottom, 8)
                }

                if speechService.isRecording {
                    WaveformView(audioLevel: speechService.audioLevel)
                        .frame(height: 40)
                        .padding(.bottom, 12)
                        .transition(.opacity)
                }

                micButton
                    .padding(.bottom, 20)

                Button(action: { showTranscript = true }) {
                    HStack(spacing: 6) {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 14))
                        Text("Transcript")
                            .font(.system(size: 14, weight: .medium))
                    }
                    .foregroundColor(Theme.textMuted)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Capsule().fill(Color.white.opacity(0.08)))
                }
                .buttonStyle(PlainButtonStyle())
                .padding(.bottom, 16)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .sheet(isPresented: $showTranscript) {
            VoiceTranscriptView(
                messages: viewModel.messages,
                onDismiss: { showTranscript = false }
            )
        }
        .sheet(isPresented: $viewModel.showPhotoPicker) {
            PhotoPickerView(maxSelection: 4) { images in
                viewModel.handlePickedPhotos(images)
            }
        }
        .onAppear {
            requestPermissionIfNeeded()
            speakLastLunaMessageIfNew()
        }
        .onChange(of: viewModel.messages.count) { _ in
            speakLastLunaMessageIfNew()
        }
        .onChange(of: viewModel.isLunaTyping) { typing in
            if !typing {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    speakLastLunaMessageIfNew()
                }
            }
        }
    }

    private var lunaResponseArea: some View {
        VStack(spacing: 8) {
            if viewModel.isLunaTyping {
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { _ in
                        Circle()
                            .fill(Theme.gold.opacity(0.6))
                            .frame(width: 8, height: 8)
                    }
                }
                .padding(.top, 20)
            } else if let lunaText = viewModel.lastLunaMessageText {
                ScrollView {
                    Text(lunaText)
                        .font(.system(size: 18, weight: .regular))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 32)
                        .padding(.top, 20)
                }
                .frame(maxHeight: 200)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }

    private var userTranscriptionArea: some View {
        VStack(spacing: 8) {
            if speechService.isRecording && !speechService.transcribedText.isEmpty {
                Text(speechService.transcribedText)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 40)
                    .transition(.opacity)
            } else if speechService.isRecording {
                Text("Listening...")
                    .font(.system(size: 16))
                    .foregroundColor(Theme.textMuted)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 100)
    }

    private var micButton: some View {
        ZStack {
            if isHoldingMic {
                Circle()
                    .fill(Theme.gold.opacity(0.15))
                    .frame(width: 120, height: 120)
            }

            Circle()
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: isHoldingMic
                            ? [Theme.goldLight, Theme.gold]
                            : [Theme.gold, Theme.goldDark]
                        ),
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: isHoldingMic ? 90 : 80, height: isHoldingMic ? 90 : 80)
                .shadow(color: Theme.gold.opacity(0.4), radius: isHoldingMic ? 20 : 10)
                .overlay(
                    Image(systemName: isHoldingMic ? "waveform" : "mic.fill")
                        .font(.system(size: isHoldingMic ? 32 : 28, weight: .medium))
                        .foregroundColor(.black)
                )
        }
        .animation(.easeInOut(duration: 0.15), value: isHoldingMic)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if !isHoldingMic { startRecording() }
                }
                .onEnded { _ in
                    stopRecordingAndSend()
                }
        )
    }

    private func startRecording() {
        ttsService.stop()
        guard speechService.isAuthorized else {
            requestPermissionIfNeeded()
            return
        }
        isHoldingMic = true
        speechService.startRecording()
    }

    private func stopRecordingAndSend() {
        guard isHoldingMic else { return }
        isHoldingMic = false
        let finalText = speechService.stopRecording()
        guard !finalText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        viewModel.sendVoiceMessage(finalText)
    }

    private func speakLastLunaMessageIfNew() {
        guard let lastLuna = viewModel.messages.last(where: { $0.sender == .luna }) else { return }
        guard lastLuna.id.uuidString != lastSpokenMessageId else { return }
        guard !lastLuna.content.isEmpty else { return }
        guard !viewModel.isLunaTyping else { return }
        lastSpokenMessageId = lastLuna.id.uuidString
        ttsService.speak(lastLuna.content)
    }

    private func speakLastLunaMessageAfterDelay() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
            speakLastLunaMessageIfNew()
        }
    }

    private func requestPermissionIfNeeded() {
        guard !hasRequestedPermission else { return }
        hasRequestedPermission = true
        speechService.requestAuthorization { _ in }
    }
}
