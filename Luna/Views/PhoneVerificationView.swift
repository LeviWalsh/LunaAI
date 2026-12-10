import SwiftUI

struct PhoneVerificationView: View {
    let onVerified: (String) -> Void

    @State private var phoneNumber: String = ""
    @State private var verificationCode: String = ""
    @State private var codeSent: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            Theme.background
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 0) {
                Spacer()

                // Luna avatar
                ZStack {
                    Circle()
                        .fill(Theme.goldGradient)
                        .frame(width: 72, height: 72)
                    Text("L")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black)
                }
                .padding(.bottom, 32)

                if !codeSent {
                    phoneInputPhase
                } else {
                    codeEntryPhase
                }

                Spacer()
                Spacer()
            }
            .padding(.horizontal, 32)
        }
    }

    // MARK: - Phase 1: Phone Input

    private var phoneInputPhase: some View {
        VStack(spacing: 16) {
            Text("What's your number?")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Theme.gold)

            Text("We'll text you a code to verify")
                .font(.system(size: 16))
                .foregroundColor(Theme.textSecondary)
                .padding(.bottom, 8)

            // Phone number field
            HStack(spacing: 8) {
                Text("+1")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(Theme.textSecondary)
                    .padding(.leading, 16)

                TextField("(555) 555-1234", text: $phoneNumber)
                    .font(.system(size: 18))
                    .foregroundColor(Theme.textPrimary)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
            }
            .frame(height: 52)
            .background(Theme.inputBackground)
            .cornerRadius(14)

            // Error message
            if let error = errorMessage {
                Text(error)
                    .font(.system(size: 14))
                    .foregroundColor(.red.opacity(0.9))
                    .multilineTextAlignment(.center)
            }

            // Send Code button
            Button(action: sendCode) {
                Group {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .black))
                    } else {
                        Text("Send Code")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(phoneNumber.count >= 10 ? Theme.goldGradient : LinearGradient(
                    gradient: Gradient(colors: [Theme.gold.opacity(0.3), Theme.goldLight.opacity(0.3)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .cornerRadius(14)
            }
            .disabled(phoneNumber.count < 10 || isLoading)
            .padding(.top, 8)
        }
    }

    // MARK: - Phase 2: Code Entry

    private var codeEntryPhase: some View {
        VStack(spacing: 16) {
            Text("Enter the code")
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(Theme.gold)

            Text("We sent a 6-digit code to +1\(phoneNumber)")
                .font(.system(size: 16))
                .foregroundColor(Theme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.bottom, 8)

            // Code input field
            TextField("000000", text: $verificationCode)
                .font(.system(size: 28, weight: .bold, design: .monospaced))
                .foregroundColor(Theme.textPrimary)
                .multilineTextAlignment(.center)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .frame(height: 56)
                .background(Theme.inputBackground)
                .cornerRadius(14)

            // Error message
            if let error = errorMessage {
                Text(error)
                    .font(.system(size: 14))
                    .foregroundColor(.red.opacity(0.9))
                    .multilineTextAlignment(.center)
            }

            // Verify button
            Button(action: verifyCode) {
                Group {
                    if isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .black))
                    } else {
                        Text("Verify")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 52)
                .background(verificationCode.count == 6 ? Theme.goldGradient : LinearGradient(
                    gradient: Gradient(colors: [Theme.gold.opacity(0.3), Theme.goldLight.opacity(0.3)]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
                .cornerRadius(14)
            }
            .disabled(verificationCode.count != 6 || isLoading)
            .padding(.top, 8)

            // Resend / change number
            HStack(spacing: 16) {
                Button(action: {
                    withAnimation {
                        codeSent = false
                        verificationCode = ""
                        errorMessage = nil
                    }
                }) {
                    Text("Change number")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.textMuted)
                }

                Button(action: sendCode) {
                    Text("Resend code")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(Theme.gold)
                }
                .disabled(isLoading)
            }
            .padding(.top, 8)
        }
    }

    // MARK: - Actions

    private func sendCode() {
        let digits = phoneNumber.filter { $0.isNumber }
        guard digits.count >= 10 else {
            errorMessage = "Please enter a valid phone number"
            return
        }

        let formattedNumber = "+1\(digits)"
        isLoading = true
        errorMessage = nil

        FirebaseService.shared.sendVerificationCode(phoneNumber: formattedNumber) { result in
            isLoading = false
            switch result {
            case .success:
                withAnimation {
                    codeSent = true
                    errorMessage = nil
                }
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
    }

    private func verifyCode() {
        let code = verificationCode.filter { $0.isNumber }
        guard code.count == 6 else {
            errorMessage = "Please enter the 6-digit code"
            return
        }

        isLoading = true
        errorMessage = nil

        FirebaseService.shared.verifyCode(code) { result in
            isLoading = false
            switch result {
            case .success:
                let digits = phoneNumber.filter { $0.isNumber }
                onVerified("+1\(digits)")
            case .failure(let error):
                errorMessage = error.localizedDescription
            }
        }
    }
}
