import Foundation
import FirebaseCore
import FirebaseAuth
import FirebaseFirestore

class FirebaseService {
    static let shared = FirebaseService()

    private var db: Firestore!
    private(set) var uid: String?

    // Phone auth verification ID — stored in UserDefaults for resilience across app restarts
    private let verificationIDKey = "firebase_phone_verification_id"

    private init() {}

    // MARK: - Configuration

    func configure() {
        FirebaseApp.configure()
        db = Firestore.firestore()
    }

    // MARK: - Phone Auth

    func sendVerificationCode(phoneNumber: String, completion: @escaping (Result<Void, Error>) -> Void) {
        Task {
            do {
                let verificationID = try await PhoneAuthProvider.provider().verifyPhoneNumber(phoneNumber, uiDelegate: nil)
                UserDefaults.standard.set(verificationID, forKey: self.verificationIDKey)
                print("FirebaseService: Verification code sent to \(phoneNumber)")
                DispatchQueue.main.async {
                    completion(.success(()))
                }
            } catch {
                print("FirebaseService: Phone verification send error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    func verifyCode(_ code: String, completion: @escaping (Result<String, Error>) -> Void) {
        guard let verificationID = UserDefaults.standard.string(forKey: verificationIDKey) else {
            let err = NSError(domain: "FirebaseService", code: -2,
                              userInfo: [NSLocalizedDescriptionKey: "No verification ID found. Please request a new code."])
            completion(.failure(err))
            return
        }

        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationID,
            verificationCode: code
        )

        Task {
            do {
                let result = try await Auth.auth().signIn(with: credential)
                self.uid = result.user.uid
                print("FirebaseService: Phone auth successful, UID: \(result.user.uid)")
                DispatchQueue.main.async {
                    completion(.success(result.user.uid))
                }
            } catch {
                print("FirebaseService: Code verification error: \(error.localizedDescription)")
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    // MARK: - Anonymous Auth (fallback for existing verified users)

    func ensureAuth(completion: @escaping (String?) -> Void) {
        // If we already have a signed-in user (phone or anonymous), use that
        if let currentUser = Auth.auth().currentUser {
            self.uid = currentUser.uid
            completion(currentUser.uid)
            return
        }

        // Sign in anonymously as fallback
        Auth.auth().signInAnonymously { [weak self] result, error in
            if let error = error {
                print("FirebaseService: Anonymous auth error: \(error.localizedDescription)")
                completion(nil)
                return
            }

            let uid = result?.user.uid
            self?.uid = uid
            print("FirebaseService: Authenticated anonymously with UID: \(uid ?? "nil")")
            completion(uid)
        }
    }

    // MARK: - Sync All

    func syncAll(profile: UserProfile, messages: [Message]) {
        guard let uid = uid else {
            print("FirebaseService: No UID, skipping sync")
            return
        }

        syncProfile(profile, uid: uid)
        syncMessages(messages, uid: uid)
    }

    // MARK: - Sync Profile

    private func syncProfile(_ profile: UserProfile, uid: String) {
        var data: [String: Any] = [
            "id": profile.id.uuidString,
            "onboardingState": profile.onboardingState.rawValue,
            "pushNotificationsEnabled": profile.pushNotificationsEnabled,
            "phoneVerified": profile.phoneVerified,
            "photoCount": profile.photoFileNames.count,
            "createdAt": Timestamp(date: profile.createdAt),
            "lastSyncedAt": FieldValue.serverTimestamp()
        ]

        // Add optional fields only if they exist
        if let name = profile.name { data["name"] = name }
        if let age = profile.age { data["age"] = age }
        if let gender = profile.gender { data["gender"] = gender }
        if let pref = profile.datingGenderPreference { data["datingGenderPreference"] = pref }
        if let intentions = profile.datingIntentions { data["datingIntentions"] = intentions }
        if let city = profile.city { data["city"] = city }
        if let phone = profile.phoneNumber { data["phoneNumber"] = phone }

        db.collection("users").document(uid).setData(data, merge: true) { error in
            if let error = error {
                print("FirebaseService: Profile sync error: \(error.localizedDescription)")
            } else {
                print("FirebaseService: Profile synced for \(uid)")
            }
        }
    }

    // MARK: - Sync Messages

    private func syncMessages(_ messages: [Message], uid: String) {
        guard !messages.isEmpty else { return }

        let messagesRef = db.collection("users").document(uid).collection("messages")

        // Firestore batches support up to 500 operations
        let chunks = stride(from: 0, to: messages.count, by: 450).map {
            Array(messages[$0..<min($0 + 450, messages.count)])
        }

        for chunk in chunks {
            let batch = db.batch()

            for message in chunk {
                let docRef = messagesRef.document(message.id.uuidString)
                var data: [String: Any] = [
                    "id": message.id.uuidString,
                    "sender": message.sender.rawValue,
                    "content": message.content,
                    "timestamp": Timestamp(date: message.timestamp),
                    "hasImage": message.isImageMessage
                ]

                if let replies = message.quickReplies, !replies.isEmpty {
                    data["quickReplies"] = replies.map { ["label": $0.label, "value": $0.value] }
                }

                batch.setData(data, forDocument: docRef)
            }

            batch.commit { error in
                if let error = error {
                    print("FirebaseService: Message batch sync error: \(error.localizedDescription)")
                } else {
                    print("FirebaseService: Synced \(chunk.count) messages for \(uid)")
                }
            }
        }
    }
}
