import SwiftUI

struct PostCardView: View {
    let post: Post
    let onReact: (Reaction) -> Void
    var onComments: (() -> Void)? = nil
    // Called with the tag's name when a #hashtag is tapped.
    var onTag: ((String) -> Void)? = nil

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
                    Text(Hashtags.attributed(
                        content, color: Theme.Colors.accent, linked: onTag != nil))
                        .font(Theme.Fonts.body)
                        .foregroundStyle(Theme.Colors.textPrimary)
                        .tint(Theme.Colors.accent)
                        .environment(\.openURL, OpenURLAction { url in
                            guard let tag = Hashtags.tag(from: url), let onTag else {
                                return .discarded
                            }
                            onTag(tag)
                            return .handled
                        })
                }
                
                if let url = APIClient.imageURL(post.imageUrl) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image.resizable().scaledToFit()
                        case .failure:
                            Label("Photo couldn't be loaded", systemImage: "photo")
                                .font(Theme.Fonts.caption)
                                .foregroundStyle(Theme.Colors.textSecondary)
                        default:
                            ProgressView().frame(maxWidth: .infinity, minHeight: 160)
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: 420)
                    .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.field))
                    .accessibilityLabel("Photo attached to the post")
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
                    
                    commentButton
                    
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.m)
        }
    }
    
    private var commentCount: Int { post.comments?.count ?? 0 }

    private var commentLabel: some View {
        Squircle(cornerRadius: 10, backgroundColor: Theme.Colors.background) {
            Label("\(commentCount)", systemImage: "text.bubble")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Theme.Colors.textSecondary)
                .padding(.horizontal, 10)
                .frame(minHeight: 34)
        }
        .accessibilityLabel(commentCount == 1 ? "1 comment" : "\(commentCount) comments")
    }

    // A button in the feed, plain display on the post screen itself.
    @ViewBuilder
    private var commentButton: some View {
        if let onComments {
            Button(action: onComments) { commentLabel }
                .accessibilityHint("Opens the comments")
        } else {
            commentLabel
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
