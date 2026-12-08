import SwiftUI

struct SignUpView: View {
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var isLoading = false

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .top) {
                Color.acebookPurple
                    .frame(height: 260)
                    .ignoresSafeArea(edges: .top)
                VStack {
                    AcebookLogo()
                        .foregroundStyle(.white)
                    
                    Text("Your people.\nYour kind of place.")
                        .font(.system(size: 37, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 26)
                        .padding(.top, 5)
                    
                    Text("Find your circle.")
                        .font(.system(size: 30, weight: .bold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 26)
                        .padding(.top, 20)
                       
                    Text("A fresh start, with familiar faces.")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 26)
                        .foregroundStyle(.gray)
                        
                }
                
                VStack(spacing: 20) {
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Username")
                            .font(.system(size: 16, weight: .semibold))

                        Squircle(
                            borderColor: .gray.opacity(0.3),
                            borderWidth: 1
                        ) {
                            TextField("", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled()
                                .padding()
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email")
                            .font(.system(size: 16, weight: .semibold))

                        Squircle(
                            borderColor: .gray.opacity(0.3),
                            borderWidth: 1
                        ) {
                            TextField("", text: $email)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled()
                                .padding()
                        }
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.system(size: 16, weight: .semibold))

                        Squircle(
                            borderColor: .gray.opacity(0.3),
                            borderWidth: 1
                        ) {
                            SecureField("", text: $password)
                                .padding()
                        }
                    }

                    Button {
                    } label: {
                        Squircle(
                            backgroundColor: .acebookPurple
                        ) {
                            HStack {
                                Spacer()

                                Text("Sign up")
                                    .fontWeight(.semibold)

                                Spacer()

                                Image(systemName: "arrow.right")
                            }
                            .foregroundStyle(.white)
                            .padding()
                        }
                    }
                    .buttonStyle(.plain)
                    .disabled(isLoading || username.isEmpty || email.isEmpty || password.isEmpty)
                    
                    //Text(message)
                        //.foregroundStyle(.secondary)
                        //.multilineTextAlignment(.center)
                    
                }
                .padding(.horizontal, 26)
                .padding(.top, 300)
                
                NavigationLink {
                    LoginView()
                } label: {
                    HStack(spacing: 4) {
                        Text("Already have an account?")
                            .foregroundStyle(.gray)

                        Text("Log in")
                            .foregroundStyle(Color.acebookPurple)
                            .fontWeight(.semibold)
                    }
                    .font(.system(size: 15))
                }
                .padding(.top, 740)
            }
            .toolbar(.hidden, for: .navigationBar)
        }
    }
    //Log in function goes here

}

#Preview {
    SignUpView()
}
