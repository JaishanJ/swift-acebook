
import SwiftUI

private struct UserProfileResponse: Decodable {
    let user: Author
}

struct ProfileView: View {

    @EnvironmentObject private var session: SessionStore

    @StateObject private var viewModel: FeedViewModel
    @State private var profile: Author?
    @State private var isLoadingProfile = true
    @State private var openedPostID: String?

    private let api: APIClient
    private let isPreview: Bool

    init(
        api: APIClient,
        session: SessionStore,
        previewProfile: Author? = nil,
        previewPosts: [Post] = [],
        isPreview: Bool = false
    ) {
        self.api = api
        self.isPreview = isPreview

        _profile = State(initialValue: previewProfile)
        _isLoadingProfile = State(initialValue: !isPreview)

        let model = FeedViewModel(api: api, session: session)
        model.posts = previewPosts
        model.hasLoaded = isPreview

        _viewModel = StateObject(wrappedValue: model)
    }

    private var userPosts: [Post] {
        if isPreview, let profile {
            return viewModel.posts.filter {
                $0.author?.id == profile.id
            }
        }

        return viewModel.posts.filter { post in
            if let userId = session.userId {
                return post.author?.id == userId
            }

            return post.author?.username == session.username
        }
    }

    private func loadProfile() async {
        guard let username = session.username else {
            isLoadingProfile = false
            return
        }

        isLoadingProfile = true

        do {
            let response = try await api.send(
                "GET",
                "users/\(username)",
                as: UserProfileResponse.self
            )

            profile = response.user
        } catch {
            print("Could not load profile:", error.localizedDescription)
            profile = nil
        }

        isLoadingProfile = false
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Theme.Spacing.m) {

                // Profile header
                Squircle(
                    cornerRadius: Theme.Radius.card,
                    backgroundColor: Theme.Colors.card,
                    borderColor: Theme.Colors.border,
                    borderWidth: 1
                ) {
                    Group {
                        if let profile {
                            HStack(spacing: Theme.Spacing.m) {
                                AvatarView(
                                    avatar: profile.avatar,
                                    avatarUrl: profile.avatarUrl,
                                    size: 88
                                )

                                VStack(alignment: .leading, spacing: 5) {
                                    Text(profile.name)
                                        .font(.system(size: 25, weight: .bold))
                                        .foregroundStyle(Theme.Colors.textPrimary)

                                    Text("@\(profile.username)")
                                        .font(Theme.Fonts.body)
                                        .foregroundStyle(Theme.Colors.textSecondary)
                                }

                                Spacer()
                            }
                        } else if isLoadingProfile {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                        } else {
                            Text("User not found")
                                .font(Theme.Fonts.body)
                                .foregroundStyle(Theme.Colors.textSecondary)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                    .padding(Theme.Spacing.m)
                }
                .padding(.horizontal, Theme.Spacing.m)
                .padding(.top, Theme.Spacing.m)

                // User posts
                ForEach(userPosts) { post in
                    PostCardView(
                        post: post,
                        onReact: { reaction in
                            Task {
                                await viewModel.react(reaction, to: post.id)
                            }
                        },
                        onComments: {
                            openedPostID = post.id
                        }
                    )
                    .padding(.horizontal, Theme.Spacing.m)
                }
            }
        }
        .refreshable {
            if !isPreview {
                await loadProfile()
                await viewModel.load()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.Colors.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .navigationDestination(item: $openedPostID) { postID in
            PostDetailView(postID: postID, viewModel: viewModel)
        }
        .task {
            if !isPreview {
                await loadProfile()
                await viewModel.load()
            }
        }
    }
}
