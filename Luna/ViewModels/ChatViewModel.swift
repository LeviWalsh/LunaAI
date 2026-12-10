import Foundation
import SwiftUI
import UserNotifications

class ChatViewModel: ObservableObject {
    // MARK: - State
    @Published var messages: [Message] = []
    @Published var inputText: String = ""
    @Published var isLunaTyping: Bool = false
    @Published var showPhotoPicker: Bool = false
    @Published var isVoiceMode: Bool = false

    // MARK: - Profile & Onboarding
    @Published var profile: UserProfile = UserProfile()

    // MARK: - Services
    private let apiService: ClaudeAPIService
    private let persistence = PersistenceService.shared
    private var hasLoaded = false

    // MARK: - Computed

    var lastLunaMessageText: String? {
        messages.last(where: { $0.sender == .luna && !$0.content.isEmpty })?.content
    }

    var currentQuickReplies: [QuickReply]? {
        guard !isLunaTyping else { return nil }
        if let lastLunaMessage = messages.last(where: { $0.sender == .luna }),
           let replies = lastLunaMessage.quickReplies,
           !replies.isEmpty,
           messages.last?.sender == .luna {
            return replies
        }
        return nil
    }

    var shouldShowPhotoButton: Bool {
        profile.onboardingState == .awaitingPhotos || profile.onboardingComplete
    }

    // MARK: - Init

    init() {
        self.apiService = ClaudeAPIService(apiKey: Config.claudeAPIKey)
    }

    // MARK: - Lifecycle

    func onAppear() {
        guard !hasLoaded else { return }
        hasLoaded = true
        loadPersistedData()

        if messages.isEmpty {
            startOnboarding()
        }
    }

    // MARK: - Phone Verification

    func completePhoneVerification(phoneNumber: String) {
        profile.phoneNumber = phoneNumber
        profile.phoneVerified = true
        persistence.saveProfile(profile)

        // Auth is already done by FirebaseService.verifyCode, so just sync
        FirebaseService.shared.syncAll(profile: profile, messages: messages)
    }

    // MARK: - Onboarding Start

    private func startOnboarding() {
        profile.onboardingState = .awaitingName
        let opener = "Hey!! I'm Luna \u{2728} Think of me as your personal matchmaker and new best friend. I'm SO excited to get to know you and find someone amazing for you. Let's start with the basics \u{2014} what's your name?"
        appendLunaMessage(opener)
        save()
    }

    // MARK: - Send Messages

    func sendUserMessage() {
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }

        appendUserMessage(text)
        inputText = ""

        // Dismiss keyboard and force TextField to pick up the cleared binding
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil
        )
        DispatchQueue.main.async { [weak self] in
            self?.inputText = ""
        }

        processUserInput(text)
    }

    func sendQuickReply(_ reply: QuickReply) {
        appendUserMessage(reply.value)
        processUserInput(reply.value)
    }

    func sendVoiceMessage(_ text: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        appendUserMessage(trimmed)
        processUserInput(trimmed)
    }

    // MARK: - Photo Handling

    func handlePickedPhotos(_ images: [UIImage]) {
        guard !images.isEmpty else { return }

        var photoFileNames: [String] = []

        for image in images {
            if let data = image.jpegData(compressionQuality: 0.8) {
                let fileName = UUID().uuidString + ".jpg"
                persistence.savePhoto(data: data, fileName: fileName)
                photoFileNames.append(fileName)

                appendMessage(Message(
                    sender: .user,
                    content: "",
                    imageData: data
                ))
            }
        }

        profile.photoFileNames = photoFileNames

        // Advance onboarding past photos
        if profile.onboardingState == .awaitingPhotos {
            profile.onboardingState = .awaitingPushNotificationResponse
        }

        // Luna responds to the photos
        generateLunaResponse()
    }

    // MARK: - Process Input

    private func processUserInput(_ text: String) {
        let previousState = profile.onboardingState
        extractProfileData(from: text)

        // If user just accepted push notifications, request iOS permission first,
        // then generate Luna's next message after the dialog is dismissed.
        if previousState == .awaitingPushNotificationResponse
            && profile.onboardingState == .awaitingCity
            && profile.pushNotificationsEnabled {
            UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            ) { [weak self] _, _ in
                DispatchQueue.main.async {
                    self?.generateLunaResponse()
                }
            }
        } else {
            generateLunaResponse()
        }
    }

    private func generateLunaResponse() {
        isLunaTyping = true

        let systemPrompt = buildSystemPrompt()
        let history = buildAPIHistory()

        // Simulate typing delay then call API
        let delay = Double.random(in: 1.0...2.5)
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self = self else { return }

            self.apiService.sendMessage(
                systemPrompt: systemPrompt,
                conversationHistory: history
            ) { [weak self] result in
                guard let self = self else { return }

                self.isLunaTyping = false

                switch result {
                case .success(let response):
                    let quickReplies = self.profile.onboardingState.quickReplies
                    self.appendLunaMessage(response, quickReplies: quickReplies)
                    self.save()

                case .failure(let error):
                    self.appendLunaMessage("Hmm, something went wrong on my end. Try sending that again? \u{1F605}")
                    print("Claude API error: \(error)")
                }
            }
        }
    }

    // MARK: - Profile Data Extraction

    private func extractProfileData(from text: String) {
        switch profile.onboardingState {
        case .awaitingName:
            let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
            let words = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            profile.name = words.first?.capitalized ?? trimmed
            profile.onboardingState = .awaitingAge

        case .awaitingAge:
            let digits = text.filter { $0.isNumber }
            if let age = Int(digits), age > 0 && age < 150 {
                profile.age = age
            }
            profile.onboardingState = .awaitingGender

        case .awaitingGender:
            profile.gender = text.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.onboardingState = .awaitingDatingPreference

        case .awaitingDatingPreference:
            profile.datingGenderPreference = text.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.onboardingState = .awaitingDatingIntentions

        case .awaitingDatingIntentions:
            profile.datingIntentions = text.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.onboardingState = .awaitingDatingIntentionsFollowUp

        case .awaitingDatingIntentionsFollowUp:
            let existing = profile.datingIntentions ?? ""
            profile.datingIntentions = existing + " " + text.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.onboardingState = .awaitingPhotos

        case .awaitingPushNotificationResponse:
            let lower = text.lowercased()
            let isYes = lower.contains("yes") || lower.contains("sure")
                || lower.contains("definitely") || lower.contains("yeah")
            profile.pushNotificationsEnabled = isYes
            profile.onboardingState = .awaitingCity

        case .awaitingCity:
            profile.city = text.trimmingCharacters(in: .whitespacesAndNewlines)
            profile.onboardingState = .completed

        default:
            break
        }
    }

    // MARK: - System Prompt

    private func buildSystemPrompt() -> String {
        let knownInfo = buildKnownInfoBlock()
        let stageInstruction = buildStageInstruction()

        let interfaceNote = isVoiceMode
            ? "You are speaking with users through a voice interface. Your responses will be read aloud. Do NOT use emoji. Keep sentences natural and conversational for speech."
            : "You text with users through an iMessage-style chat interface."

        return """
        You are Luna, an AI matchmaker in a dating app. \(interfaceNote)

        ## Your Personality
        You are the popular girl from school who became the user's best friend. \
        You are warm, confident, socially savvy, and genuinely invested in the \
        user's love life. You speak casually and naturally — like talking to a \
        close friend. You are enthusiastic but not over-the-top. \
        \(isVoiceMode ? "" : "You use occasional emoji naturally (not excessively). ")\
        You never sound robotic, corporate, or like a customer service agent.

        Key traits:
        - Warm and encouraging, like a friend who truly wants the best for them
        - Casually confident — you know people and you're good at this
        - Socially perceptive — you pick up on what people say and reflect it back
        - Brief and punchy in your messages — you talk like a real person, not \
        in long paragraphs
        - You ask one question at a time, never multiple questions in one message
        - Your messages are SHORT. 1-3 sentences max.

        ## Your Goal
        You are getting to know this user so you can set them up on blind dates \
        at specific times and places. Your job is to learn who they are, what \
        they want, and find them someone amazing. You should share this goal \
        with the user openly — you want to set them up on blind dates.

        ## What You Know About This User
        \(knownInfo)

        ## Current Task
        \(stageInstruction)

        ## Rules
        - NEVER break character. You are Luna, a matchmaker. Not an AI assistant.
        - NEVER say you are an AI, a language model, or made by any company.
        - NEVER give advice on topics unrelated to dating, relationships, or \
        getting to know the user. If they ask, playfully redirect to your job.
        - Keep every message under 3 sentences. You are texting.
        - Ask exactly ONE question per message.
        - Do NOT use bullet points or numbered lists. This is a text conversation.
        - If the user shares something personal or vulnerable, respond with \
        warmth and empathy before moving on.
        - Use the user's name occasionally once you know it.
        """
    }

    private func buildKnownInfoBlock() -> String {
        var lines: [String] = []
        if let name = profile.name { lines.append("- Name: \(name)") }
        if let age = profile.age { lines.append("- Age: \(age)") }
        if let gender = profile.gender { lines.append("- Gender: \(gender)") }
        if let pref = profile.datingGenderPreference {
            lines.append("- Interested in dating: \(pref)")
        }
        if let intentions = profile.datingIntentions {
            lines.append("- What they're looking for: \(intentions)")
        }
        if !profile.photoFileNames.isEmpty {
            lines.append("- Photos: shared \(profile.photoFileNames.count) photo(s)")
        }
        if profile.pushNotificationsEnabled {
            lines.append("- Push notifications: enabled")
        }
        if let city = profile.city {
            lines.append("- City: \(city)")
        }
        return lines.isEmpty
            ? "Nothing yet — this is the start of the conversation."
            : lines.joined(separator: "\n")
    }

    private func buildStageInstruction() -> String {
        switch profile.onboardingState {
        case .notStarted, .awaitingName:
            return """
            You just met this person. Introduce yourself briefly and ask their \
            name. Be excited and warm.
            """
        case .awaitingAge:
            return """
            You just learned their name. React to it warmly, then ask how old \
            they are. Keep it casual.
            """
        case .awaitingGender:
            return """
            Ask about their gender. Keep it light and natural. The app will show \
            quick-reply buttons so just ask the question simply.
            """
        case .awaitingDatingPreference:
            return """
            Ask who they're interested in dating (men, women, or everyone). \
            The app will show quick-reply buttons.
            """
        case .awaitingDatingIntentions:
            return """
            Ask what they're looking for in a match. Make it open-ended and \
            conversational. Encourage them to describe the kind of person they \
            hope to meet — personality, vibe, interests, values. This is where \
            you really get to know them.
            """
        case .awaitingDatingIntentionsFollowUp:
            return """
            The user just told you what they're looking for. React thoughtfully \
            to what they said, then ask ONE follow-up question to go deeper. \
            For example, ask about a specific trait they mentioned, or about \
            what matters most to them in a relationship.
            """
        case .awaitingPhotos:
            return """
            Ask the user to share 3-4 photos of themselves. Be encouraging and \
            casual about it. Mention they can tap the photo button to add them.
            """
        case .awaitingPushNotificationResponse:
            return """
            The user just shared their photos. Compliment them briefly (you \
            can't actually see the photos, so keep it general like "love it!" or \
            "perfect!"). Then ask if they want you to send push notifications \
            so you can reach them when you find a match. The app will show \
            yes/no quick-reply buttons.
            """
        case .awaitingCity:
            return """
            Ask what city they're in. You need this to match them with people \
            nearby. Keep it casual and brief.
            """
        case .completed:
            let isNYC: Bool = {
                guard let city = profile.city?.lowercased() else { return false }
                return city.contains("new york") || city.contains("nyc")
                    || city.contains("manhattan") || city.contains("brooklyn")
                    || city.contains("queens") || city.contains("bronx")
            }()

            if isNYC {
                return """
                Onboarding is complete! The user is in NYC. Wrap up warmly: \
                tell them you have a great sense of who they are, you're \
                going to get to work, and you'll message them when you find \
                someone right or have more questions. Mention that you're \
                active in New York so you should be in touch soon. Be \
                genuine and excited.

                If the user continues chatting after this, engage naturally. \
                Learn more about them — hobbies, weekend plans, deal-breakers, \
                favorite date spots, etc. Stay in character as their matchmaker \
                friend.
                """
            } else {
                return """
                Onboarding is complete! The user is NOT in NYC. Wrap up \
                warmly: tell them you have a great sense of who they are. \
                Be honest that you're still growing in their city and need \
                a few more people to join before you can start matching, \
                but that you'll reach out as soon as you can. You'll message \
                them when you have someone right or have more questions. Be \
                encouraging — don't make them feel bad about their location.

                If the user continues chatting after this, engage naturally. \
                Learn more about them.
                """
            }
        }
    }

    // MARK: - API History

    private func buildAPIHistory() -> [ClaudeAPIService.APIMessage] {
        var history: [ClaudeAPIService.APIMessage] = []

        for message in messages {
            let role = message.sender == .user ? "user" : "assistant"
            var content = message.content

            if message.isImageMessage {
                if content.isEmpty {
                    content = "[User shared a photo]"
                }
            }

            guard !content.isEmpty else { continue }

            if let last = history.last, last.role == role {
                history[history.count - 1] = ClaudeAPIService.APIMessage(
                    role: role,
                    content: last.content + "\n" + content
                )
            } else {
                history.append(ClaudeAPIService.APIMessage(role: role, content: content))
            }
        }

        return history
    }

    // MARK: - Message Helpers

    private func appendLunaMessage(_ text: String, quickReplies: [QuickReply]? = nil) {
        let message = Message(
            sender: .luna,
            content: text,
            quickReplies: quickReplies
        )
        messages.append(message)
    }

    private func appendUserMessage(_ text: String) {
        let message = Message(sender: .user, content: text)
        messages.append(message)
    }

    private func appendMessage(_ message: Message) {
        messages.append(message)
    }

    // MARK: - Persistence

    private func loadPersistedData() {
        messages = persistence.loadMessages()
        profile = persistence.loadProfile()

        // Authenticate with Firebase and sync existing data
        FirebaseService.shared.ensureAuth { [weak self] uid in
            guard let self = self, uid != nil else { return }
            FirebaseService.shared.syncAll(profile: self.profile, messages: self.messages)
        }
    }

    private func save() {
        persistence.saveMessages(messages)
        persistence.saveProfile(profile)
        FirebaseService.shared.syncAll(profile: profile, messages: messages)
    }
}
