import SwiftUI

struct FeedView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel: FeedViewModel
    @Environment(\.colorScheme) private var colorScheme
    @State private var openedPostID: String?
    @State private var openedTag: TagRoute?
    private let api: APIClient

    init(api: APIClient, session: SessionStore) {
        self.api = api
        _viewModel = StateObject(wrappedValue: FeedViewModel(api: api, session: session))
    }

    var body: some View {
        VStack(spacing: 0) {

            // Header
            HStack {
                AcebookLogo()
                    .foregroundStyle(colorScheme == .dark ? .white: .black)

                Spacer()

                Button("Log out") {
                    session.logOut()
                }
                .buttonStyle(.glassProminent)
                .tint(Color.acebookPurple)
                .padding(.horizontal, 26)
            }
            .frame(height: 80, alignment: .top)
            .frame(maxWidth: .infinity)
            .background(Theme.Colors.background)

            // Feed content
            ScrollView {
                LazyVStack(spacing: Theme.Spacing.m) {
                    ComposerView { text, imageData in
                        try await viewModel.createPost(content: text, imageData: imageData)
                    }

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

                    if viewModel.posts.isEmpty && viewModel.hasLoaded {
                        Text("No posts yet. Be the first to post!")
                            .font(Theme.Fonts.body)
                            .foregroundStyle(Theme.Colors.textSecondary)
                            .padding(.top, Theme.Spacing.l)
                    }
                }
                .padding(Theme.Spacing.m)
                .frame(maxWidth: .infinity)
            }
            .frame(maxHeight: .infinity)
            .refreshable {
                await viewModel.load()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(item: $openedPostID) { postID in
            PostDetailView(postID: postID, viewModel: viewModel)
        }
        .navigationDestination(item: $openedTag) { route in
            TagFeedView(tag: route.name, api: api, session: session)
        }
        .task {
            await viewModel.load()
        }
    }

}

private struct FeedPreview: View {
    @StateObject private var session = SessionStore()

    var body: some View {
        NavigationStack {
            if session.isLoggedIn {
                MainView(
                    api: APIClient(session: session),
                )
            } else {
                LoginView()
            }
        }
        .environmentObject(session)
    }
}

#Preview {
    FeedPreview()
}
