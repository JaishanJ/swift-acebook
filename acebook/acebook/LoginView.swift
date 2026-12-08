import SwiftUI
import Combine

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var message = ""
    @State private var isLoading = false
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        VStack(spacing: 16) {
            Text("Acebook")
                .font(Theme.Fonts.title)
                .foregroundStyle(Theme.Colors.textPrimary)
            
            TextField("Email", text: $email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)

            SecureField("Password", text: $password)
                .textFieldStyle(.roundedBorder)

            Button {
                Task { await logIn() }
            } label: {
                if isLoading {
                    ProgressView()
                } else {
                    Text("Log in").frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.primary)
            .disabled(isLoading || email.isEmpty || password.isEmpty)

            Text(message)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }

    private func logIn() async {
        isLoading = true
        message = ""
        do {
            let result = try await login(email: email, password: password)
            session.logIn(token: result.token, username: result.username)
        } catch {
            message = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    LoginView().environmentObject(SessionStore())
}
