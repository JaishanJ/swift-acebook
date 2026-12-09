import SwiftUI

struct FeedView: View {
    @EnvironmentObject private var session: SessionStore
    @StateObject private var viewModel: FeedViewModel

    init(api: APIClient, session: SessionStore) {
        _viewModel = StateObject(wrappedValue: FeedViewModel(api: api, session: session))
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: Theme.Spacing.m) {
                ComposerView { text in
                    try await viewModel.createPost(content: text)
                }

                if let message = viewModel.errorMessage {
                    Text(message)
                        .font(Theme.Fonts.caption)
                        .foregroundStyle(.red)
                }

                ForEach(viewModel.posts) { post in
                    PostCardView(post: post) { reaction in
                        Task { await viewModel.react(reaction, to: post.id) }
                    }
                }

                if viewModel.posts.isEmpty && viewModel.hasLoaded
                    {
                    Text("No posts yet. Be the first to post!")
                        .font(Theme.Fonts.body)
                        .foregroundStyle(Theme.Colors.textSecondary)
                        .padding(.top, Theme.Spacing.l)
                }
            }
            .padding(Theme.Spacing.m)
        }
        .background(Theme.Colors.background.ignoresSafeArea())
        .navigationTitle("Acebook")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Log out") { session.logOut() }
            }
        }
        .refreshable { await viewModel.load() }
        .task { await viewModel.load() }
    }
}

private struct FeedPreview: View {
    @StateObject private var session = SessionStore()

    var body: some View {
        NavigationStack {
            if session.isLoggedIn {
                FeedView(
                    api: APIClient(session: session),
                    session: session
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
