import SwiftUI
import Combine

// One post with its comments. It reads the post from the feed's data by id,
// so a new comment shows up here and in the feed's comment count at once.
struct PostDetailView: View {
    let postID: String
    @ObservedObject var viewModel: FeedViewModel

    private var post: Post? { viewModel.posts.first { $0.id == postID } }
    private var comments: [Comment] { post?.comments ?? [] }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Theme.Spacing.m) {
                    if let post {
                        PostCardView(
                            post: post,
                            onReact: { reaction in
                                Task { await viewModel.react(reaction, to: post.id) }
                            }
                        )

                        Text("Comments (\(comments.count))")
                            .font(Theme.Fonts.headline)
                            .foregroundStyle(Theme.Colors.textPrimary)
                            .padding(.top, Theme.Spacing.s)

                        if comments.isEmpty {
                            Text("No comments yet. Start the conversation!")
                                .font(Theme.Fonts.body)
                                .foregroundStyle(Theme.Colors.textSecondary)
                        }

                        ForEach(comments) { comment in
                            CommentRowView(comment: comment)
                        }
                    } else {
                        Text("This post is no longer available.")
                            .font(Theme.Fonts.body)
                            .foregroundStyle(Theme.Colors.textSecondary)
                    }
                }
                .padding(Theme.Spacing.m)
            }
            .scrollDismissesKeyboard(.interactively)
            // After a comment is added, scroll down to it.
            .onChange(of: comments.count) { oldCount, newCount in
                guard newCount > oldCount, let last = comments.last else { return }
                withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
            }
        }
        .background(Theme.Colors.background.ignoresSafeArea())
        .navigationTitle("Post")
        .navigationBarTitleDisplayMode(.inline)
        .tint(Color.acebookPurple)
        .safeAreaInset(edge: .bottom) {
            if post != nil {
                CommentComposerView { text in
                    try await viewModel.addComment(text, to: postID)
                }
            }
        }
    }
}
