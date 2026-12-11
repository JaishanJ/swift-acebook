import SwiftUI

// All the posts that use one hashtag.
struct TagFeedView: View {
    let tag: String
    let api: APIClient
    let session: SessionStore

    @StateObject private var viewModel: FeedViewModel
    @State private var openedPostID: String?
    @State private var openedTag: TagRoute?

    init(tag: String, api: APIClient, session: SessionStore) {
        self.tag = tag
        self.api = api
        self.session = session
        _viewModel = StateObject(
            wrappedValue: FeedViewModel(api: api, session: session, tag: tag))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.m) {
                if let message = viewModel.errorMessage {
                    Text(message)
                        .font(Theme.Fonts.caption)
                        .foregroundStyle(.red)
                }

                ForEach(viewModel.posts) { post in
                    PostCardView(
                        post: post,
                        onReact: { reaction in
                            Task { await viewModel.react(reaction, to: post.id) }
                        },
                        onComments: { openedPostID = post.id },
                        onTag: { openedTag = TagRoute(name: $0) }
                    )
                }

                if viewModel.posts.isEmpty && viewModel.hasLoaded && viewModel.errorMessage == nil {
                    Text("No posts with #\(tag) yet.")
                        .font(Theme.Fonts.body)
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .padding(.top, Theme.Spacing.l)
                }
            }
            .padding(Theme.Spacing.m)
            .frame(maxWidth: .infinity)
        }
        .background(Theme.Colors.background.ignoresSafeArea())
        .navigationTitle("#\(tag)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .tint(Color.acebookPurple)
        .refreshable { await viewModel.load() }
        .navigationDestination(item: $openedPostID) { postID in
            PostDetailView(postID: postID, viewModel: viewModel)
        }
        .navigationDestination(item: $openedTag) { route in
            TagFeedView(tag: route.name, api: api, session: session)
        }
        .task { await viewModel.load() }
    }
}
