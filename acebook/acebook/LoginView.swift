import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var message = ""
    @State private var isLoading = false

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Color.acebookPurple
                    .frame(height: 325)
                    .ignoresSafeArea(edges: .top)
                VStack {
                    AcebookLogo()
                        .foregroundStyle(.white)
                    
                    Text("Less Noise.\nMore your people.")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 26)
                        .padding(.top)
                }
                
                VStack(spacing: 16) {
                    Text("Welcome back.")
                        .font(.system(size: 30, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    
                    Squircle(
                        borderColor: .gray.opacity(0.3),
                        borderWidth: 1
                    ) {
                        TextField("Email", text: $email)
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .padding()
                        
                        SecureField("Password", text: $password)
                            .padding()
                            .background(Color.white)
                    }
                    
                    Button {
                        Task { await logIn() }
                    } label: {
                        Squircle(
                            backgroundColor: .acebookPurple
                        ) {
                            Text("Log in")
                                .fontWeight(.semibold)
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(isLoading || email.isEmpty || password.isEmpty)
                    
                    Text(message)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 26)
                .padding(.top, 300)
            }
        }
    }

    private func logIn() async {
        isLoading = true
        message = ""
        do {
            let result = try await login(email: email, password: password)
            message = "Logged in as \(result.username)"
        } catch {
            message = error.localizedDescription
        }
        isLoading = false
    }
}

#Preview {
    LoginView()
}
