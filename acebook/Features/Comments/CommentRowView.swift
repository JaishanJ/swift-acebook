import SwiftUI

struct CommentRowView: View {
    let comment: Comment

    var body: some View {
        Squircle(
            cornerRadius: Theme.Radius.field,
            backgroundColor: Theme.Colors.card,
            borderColor: Theme.Colors.border,
            borderWidth: 1
        ) {
            HStack(alignment: .top, spacing: Theme.Spacing.s) {
                AvatarView(
                    avatar: comment.author?.avatar,
                    avatarUrl: comment.author?.avatarUrl,
                    size: 36
                )

                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(comment.author?.name ?? "Unknown")
                            .font(Theme.Fonts.headline)
                            .foregroundStyle(Theme.Colors.textPrimary)
                        if let createdAt = comment.createdAt {
                            Text(createdAt.relativeText)
                                .font(Theme.Fonts.caption)
                                .foregroundStyle(Theme.Colors.textSecondary)
                        }
                    }

                    Text(comment.content)
                        .font(Theme.Fonts.body)
                        .foregroundStyle(Theme.Colors.textPrimary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(Theme.Spacing.m)
        }
        .accessibilityElement(children: .combine)
    }
}
