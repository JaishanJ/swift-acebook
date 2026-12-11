import SwiftUI
import Combine

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var message = ""
    @State private var isLoading = false
    @EnvironmentObject private var session: SessionStore
    @Environment(\.colorScheme) private var colorScheme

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
                        .padding(.top, 20)
                    
                    Text("Welcome back.")
                        .font(.system(size: 30, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 26)
                        .padding(.top, 55)
                       
                    Text("Your corner of the internet is waiting.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 26)
                        .foregroundStyle(.gray)
                        
                }
                
                VStack(spacing: 20) {

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email")
                            .font(.system(size: 16, weight: .semibold))

                        Squircle(
                            backgroundColor: Theme.Colors.background,
                            borderColor: .gray.opacity(0.3),
                            borderWidth: 1
                        ) {
                            TextField("", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled()
                                .foregroundStyle(colorScheme == .dark ? .white : .black)
                                .padding()
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.system(size: 16, weight: .semibold))

                        Squircle(
                            backgroundColor: Theme.Colors.background,
                            borderColor: .gray.opacity(0.3),
                            borderWidth: 1
                        ) {
                            SecureField("", text: $password)
                                .foregroundStyle(colorScheme == .dark ? .white : .black)
                                .padding()
                        }
                    }

                    Button {
                        Task { await logIn() }
                    } label: {
                        HStack {
                            Spacer()

                            Text("Log in")
                                .fontWeight(.semibold)

                            Spacer()

                            Image(systemName: "arrow.right")
                        }
                        .foregroundStyle(.white)
                        .padding()
                    }
                    .buttonStyle(.glassProminent)
                    .tint(Color.acebookPurple)
                    .disabled(isLoading || email.isEmpty || password.isEmpty)

                    Text(message)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, 26)
                .padding(.top, 370)
                
                // Click sign up to navigate to sign up page functionality goes here
                VStack {
                    Spacer()

                    NavigationLink {
                        SignUpView()
                    } label: {
                        HStack(spacing: 4) {
                            Text("New around here?")
                                .foregroundStyle(.gray)

                            Text("Sign Up")
                                .foregroundStyle(Color.acebookPurple)
                                .fontWeight(.semibold)
                        }
                        .font(.system(size: 15))
                    }
                    .padding(.bottom, 20)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .background(Theme.Colors.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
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
