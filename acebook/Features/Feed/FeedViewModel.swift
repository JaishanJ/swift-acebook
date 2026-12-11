import SwiftUI
import Combine

private struct FeedResponse: Decodable {
    let posts: [Post]
    let userId: String?

    enum CodingKeys: String, CodingKey {
        case posts
        case userId = "user_id"
    }
}

private struct ReactionResponse: Decodable {
    let likeCount: Int
    let dislikeCount: Int
    let likedByMe: Bool
    let dislikedByMe: Bool
}

private struct CommentResponse: Decodable {
    let comment: Comment
}

private struct EmptyResponse: Decodable {}

enum Reaction { case like, dislike }

@MainActor
final class FeedViewModel: ObservableObject {
    @Published var posts: [Post] = []
    @Published var hasLoaded = false
    @Published var errorMessage: String?

    private let api: APIClient
    private let session: SessionStore
    // When set, only posts with this hashtag are loaded.
    private let tag: String?

    init(api: APIClient, session: SessionStore, tag: String? = nil) {
        self.api = api
        self.session = session
        self.tag = tag
    }

    func load() async {
        // The request runs in its own task, so the pull-to-refresh gesture
        // finishing (or the screen redrawing) can't cancel it half way.
        await Task { await fetchPosts() }.value
    }

    private func fetchPosts() async {
        do {
            let query = tag.map { [URLQueryItem(name: "tag", value: $0)] } ?? []
            let response = try await api.send(
                "GET", "posts", query: query, as: FeedResponse.self)
            posts = response.posts
            session.userId = response.userId
            errorMessage = nil
            hasLoaded = true
        } catch {
            // A cancelled request isn't a real failure, so don't show it.
            if (error as? URLError)?.code == .cancelled || error is CancellationError {
                return
            }
            errorMessage = error.localizedDescription
            hasLoaded = true
        }
    }

    func createPost(content: String, imageData: Data? = nil) async throws {
        if let imageData {
            // A photo is sent as a form: text in "content", the file in "image".
            _ = try await api.upload(
                "POST", "posts",
                fields: ["content": content], image: imageData,
                as: EmptyResponse.self)
        } else {
            _ = try await api.send(
                "POST", "posts", json: ["content": content], as: EmptyResponse.self)
        }
        // The server's reply doesn't include everything a feed post has,
        // so reload to show the post exactly as it is stored.
        await load()
    }

    func react(_ reaction: Reaction, to postID: String) async {
        guard let post = posts.first(where: { $0.id == postID }) else { return }
        let isOn = reaction == .like ? post.likedByMe : post.dislikedByMe
        let kind = reaction == .like ? "likes" : "dislikes"
        do {
            let result = try await api.send(
                isOn ? "DELETE" : "POST", "posts/\(postID)/\(kind)",
                as: ReactionResponse.self)
            guard let index = posts.firstIndex(where: { $0.id == postID }) else { return }
            posts[index].likeCount = result.likeCount
            posts[index].dislikeCount = result.dislikeCount
            posts[index].likedByMe = result.likedByMe
            posts[index].dislikedByMe = result.dislikedByMe
        } catch {
            if (error as? URLError)?.code == .cancelled || error is CancellationError {
                return
            }
            errorMessage = error.localizedDescription
        }
    }
    
    func addComment(_ content: String, to postID: String) async throws {
        let response = try await api.send(
            "POST", "posts/\(postID)/comments",
            json: ["content": content], as: CommentResponse.self)
        // Add it to the post we already have, so no reload is needed.
        guard let index = posts.firstIndex(where: { $0.id == postID }) else { return }
        posts[index].comments = (posts[index].comments ?? []) + [response.comment]
    }
}
