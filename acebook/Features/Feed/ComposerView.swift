import SwiftUI

struct ComposerView: View {
    let onPost: (String) async throws -> Void

    @State private var text = ""
    @State private var isPosting = false
    @State private var errorMessage: String?
    private let limit = 300

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canPost: Bool { !trimmed.isEmpty && text.count <= limit && !isPosting }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.s) {
            TextField("What's on your mind?", text: $text, axis: .vertical)
                .lineLimit(2...6)
                .font(Theme.Fonts.body)
                .padding(Theme.Spacing.s)
                .background(Theme.Colors.background,
                            in: RoundedRectangle(cornerRadius: Theme.Radius.field))

            if let errorMessage {
                Text(errorMessage).font(Theme.Fonts.caption).foregroundStyle(.red)
            }

            HStack {
                Text("\(text.count) / \(limit)")
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(text.count > limit ? .red : Theme.Colors.textSecondary)
                Spacer()
                Button {
                    Task { await submit() }
                } label: {
                    HStack(spacing: 8) {
                        if isPosting {
                            ProgressView()
                                .tint(.white)
                        } else {
                            Text("Post")
                        }
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 14)
                    .frame(minHeight: 32)
                }
                .buttonStyle(.glassProminent)
                .tint(Color.acebookPurple)
                .disabled(!canPost)
                .opacity(canPost ? 1 : 0.45)
            }
        }
        .card()
    }

    private func submit() async {
        isPosting = true
        errorMessage = nil
        do {
            try await onPost(trimmed)
            text = ""
        } catch {
            errorMessage = error.localizedDescription
        }
        isPosting = false
    }
}
