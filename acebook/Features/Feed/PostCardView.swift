import SwiftUI

struct PostCardView: View {
    let post: Post
    let onReact: (Reaction) -> Void

    var body: some View {
        Squircle(
            cornerRadius: Theme.Radius.card,
            backgroundColor: Theme.Colors.card,
            borderColor: Theme.Colors.border,
            borderWidth: 1
        ) {
            VStack(alignment: .leading, spacing: Theme.Spacing.s) {

                HStack(spacing: Theme.Spacing.s) {
                    AvatarView(
                        avatar: post.author?.avatar,
                        avatarUrl: post.author?.avatarUrl
                    )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(post.author?.name ?? "Unknown")
                            .font(Theme.Fonts.headline)
                            .foregroundStyle(Theme.Colors.textPrimary)

                        Text("@\(post.author?.username ?? "unknown") · \(post.createdAt.relativeText)")
                            .font(Theme.Fonts.caption)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                }

                if let content = post.content, !content.isEmpty {
                    Text(content)
                        .font(Theme.Fonts.body)
                        .foregroundStyle(Theme.Colors.textPrimary)
                }

                HStack(spacing: Theme.Spacing.s) {
                    reactionButton(
                        on: post.likedByMe, count: post.likeCount,
                        symbol: "hand.thumbsup", onSymbol: "hand.thumbsup.fill",
                        label: post.likedByMe ? "Remove like" : "Like"
                    ) { onReact(.like) }

                    reactionButton(
                        on: post.dislikedByMe, count: post.dislikeCount,
                        symbol: "hand.thumbsdown", onSymbol: "hand.thumbsdown.fill",
                        label: post.dislikedByMe ? "Remove dislike" : "Dislike"
                    ) { onReact(.dislike) }
                    
                    // TODO: Add functionality to view comments.
                    Button {
                    } label: {
                        Squircle(
                            cornerRadius: 10,
                            backgroundColor: Theme.Colors.background
                        ) {
                            Image(systemName: "text.bubble")
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Theme.Colors.textSecondary)
                                .padding(.horizontal, 10)
                                .frame(minHeight: 34)
                        }
                    }
                    
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.m)
        }
    }

    private func reactionButton(
        on: Bool, count: Int, symbol: String, onSymbol: String,
        label: String, action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Squircle(
                cornerRadius: 10,
                backgroundColor: on ? Theme.Colors.accent.opacity(0.15) : Theme.Colors.background
            ) {
                Label("\(count)", systemImage: on ? onSymbol : symbol)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(on ? Theme.Colors.accent : Theme.Colors.textSecondary)
                .padding(.horizontal, 10)
                    .frame(minHeight: 34)
            }
        }
        .accessibilityLabel(label)
    }
}
