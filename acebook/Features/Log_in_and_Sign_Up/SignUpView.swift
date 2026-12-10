import SwiftUI
import Combine

struct SignUpView: View {
    @EnvironmentObject private var session: SessionStore
    @Environment(\.dismiss) private var dismiss

    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var avatar = SignUpView.avatarOptions[0]
    @State private var message = ""
    @State private var isLoading = false

    // The same emoji choices as the web app.
    static let avatarOptions = [
        "🙂", "😎", "🤖", "👾", "🐱", "🐶", "🦊", "🐼",
        "🦁", "🐸", "🦄", "🌟", "🌈", "🍕", "🎸", "🧙",
    ]

    // A problem with what's been typed so far, shown before the user submits.
    private var problem: String? {
        if !username.isEmpty && username.range(of: "^\\w+$", options: .regularExpression) == nil {
            return "Username can only contain letters, numbers, and underscores."
        }
        if username.count > 30 { return "Username must be 30 characters or fewer." }
        if !email.isEmpty && !email.contains("@") { return "Please enter a valid email address." }
        if !confirmPassword.isEmpty && password != confirmPassword { return "Passwords don't match." }
        return nil
    }

    private var canSubmit: Bool {
        !username.isEmpty && !email.isEmpty && !password.isEmpty
            && !confirmPassword.isEmpty && problem == nil && !isLoading
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Color("BrandBackground")
                    .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {
                        header
                        form
                        footer
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
    }
    
    private var header: some View {
        VStack {
            AcebookLogo()
                .foregroundStyle(.white)

            Text("Your people.\nYour kind of place.")
                .font(.system(size: 37, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 26)
                .padding(.top, 5)
        }
        .padding(.bottom, 28)
        .frame(maxWidth: .infinity)
        .background {
            Color.acebookPurple
                .ignoresSafeArea(edges: .top)
        }
    }

    private var form: some View {
        VStack(spacing: 20) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Find your circle.")
                    .font(.system(size: 30, weight: .bold))
                Text("A fresh start, with familiar faces.")
                    .foregroundStyle(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 24)

            AuthField(title: "Username", text: $username)
            AuthField(title: "Email", text: $email, keyboard: .emailAddress)
            AuthField(title: "Password", text: $password, isSecure: true)
            AuthField(title: "Confirm password", text: $confirmPassword, isSecure: true)
            avatarPicker

            if let text = problem ?? (message.isEmpty ? nil : message) {
                Text(text)
                    .font(.callout)
                    .foregroundStyle(.red)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }

            Button {
                Task { await submit() }
            } label: {
                HStack {
                    Spacer()

                    if isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Create account")
                            .fontWeight(.semibold)
                    }

                    Spacer()

                    Image(systemName: "arrow.right")
                }
                .foregroundStyle(.white)
                .padding()
            }
            .buttonStyle(.glassProminent)
            .tint(Color.acebookPurple)
            .disabled(!canSubmit)
            }
            .padding(.horizontal, 26)
            }

    private var avatarPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Choose an avatar")
                .font(.system(size: 16, weight: .semibold))

            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 4),
                spacing: 8
            ) {
                ForEach(Self.avatarOptions, id: \.self) { option in
                    let isSelected = avatar == option
                    Button {
                        avatar = option
                    } label: {
                        Text(option)
                            .font(.system(size: 26))
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(isSelected ? Color.acebookPurple.opacity(0.15) : .clear)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(
                                        isSelected ? Color.acebookPurple : .gray.opacity(0.3),
                                        lineWidth: isSelected ? 2 : 1)
                            )
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }

    private var footer: some View {
        Button {
            dismiss()
        } label: {
            HStack(spacing: 4) {
                Text("Already have an account?")
                    .foregroundStyle(.gray)
                Text("Log in")
                    .foregroundStyle(Color.acebookPurple)
                    .fontWeight(.semibold)
            }
            .font(.system(size: 15))
            .frame(minHeight: 44)
        }
        .padding(.vertical, 20)
    }

    private func submit() async {
        isLoading = true
        message = ""
        do {
            try await signUp(
                email: email.trimmingCharacters(in: .whitespaces),
                password: password,
                username: username.trimmingCharacters(in: .whitespaces),
                avatar: avatar)
        } catch {
            message = error.localizedDescription
            isLoading = false
            return
        }

        // The account exists, so log straight in.
        do {
            let result = try await login(email: email, password: password)
            session.logIn(token: result.token, username: result.username)
        } catch {
            // Account created but the automatic login failed: go back to log in.
            isLoading = false
            dismiss()
            return
        }
        isLoading = false
    }
}

#Preview {
    NavigationStack {
        SignUpView().environmentObject(SessionStore())
    }
}
