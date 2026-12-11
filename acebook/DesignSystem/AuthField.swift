import SwiftUI

// A labelled text or password field in the auth screens' Squircle style.
struct AuthField: View {
    
    @Environment(\.colorScheme) private var colorScheme
    
    let title: String
    @Binding var text: String
    var isSecure = false
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))

            Squircle(
                backgroundColor: Theme.Colors.background,
                borderColor: .gray.opacity(0.3),
                borderWidth: 1
            ) {
                Group {
                    if isSecure {
                        SecureField("", text: $text)
                    } else {
                        TextField("", text: $text)
                            .keyboardType(keyboard)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                }
                .foregroundStyle(Theme.Colors.textPrimary)
                .padding()
                .accessibilityLabel(title)
            }
        }
    }
}
