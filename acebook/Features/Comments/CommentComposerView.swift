import SwiftUI

// The text box pinned to the bottom of the post screen.
struct CommentComposerView: View {
    let onSend: (String) async throws -> Void

    @State private var text = ""
    @State private var isSending = false
    @State private var errorMessage: String?
    private let limit = 300

    private var trimmed: String { text.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canSend: Bool { !trimmed.isEmpty && text.count <= limit && !isSending }

    var body: some View {
        VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
            if let errorMessage {
                Text(errorMessage)
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(.red)
            }

            HStack(alignment: .bottom, spacing: Theme.Spacing.s) {
                Squircle(
                    cornerRadius: Theme.Radius.field,
                    backgroundColor: Theme.Colors.background,
                    borderColor: Theme.Colors.border,
                    borderWidth: 1
                ) {
                    TextField("Add a comment", text: $text, axis: .vertical)
                        .lineLimit(1...4)
                        .font(Theme.Fonts.body)
                        .foregroundStyle(Theme.Colors.textPrimary)
                        .padding(Theme.Spacing.s)
                }

                Button {
                    Task { await send() }
                } label: {
                    Group {
                        if isSending {
                            ProgressView().tint(.white)
                        } else {
                            Image(systemName: "arrow.up").fontWeight(.bold)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(minWidth: 20, minHeight: 32)
                }
                .buttonStyle(.glassProminent)
                .tint(Color.acebookPurple)
                .disabled(!canSend)
                .opacity(canSend ? 1 : 0.45)
                .accessibilityLabel("Send comment")
            }

            // Only shown when the limit is getting close.
            if text.count > limit - 60 {
                Text("\(text.count) / \(limit)")
                    .font(Theme.Fonts.caption)
                    .foregroundStyle(text.count > limit ? .red : Theme.Colors.textSecondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
        .padding(Theme.Spacing.m)
        .background(Theme.Colors.card.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { Divider() }
    }

    private func send() async {
        isSending = true
        errorMessage = nil
        do {
            try await onSend(trimmed)
            text = ""
        } catch {
            errorMessage = error.localizedDescription
        }
        isSending = false
    }
}
