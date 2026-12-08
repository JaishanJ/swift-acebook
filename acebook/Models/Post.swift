import Foundation

struct Author: Decodable, Hashable {
    let id: String
    let username: String
    let displayName: String?
    let avatar: String?
    let avatarUrl: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id", username, displayName, avatar, avatarUrl
    }

    // The display name if they set one, else the username.
    var name: String {
        if let displayName, !displayName.isEmpty { return displayName }
        return username
    }
}

struct Comment: Decodable, Identifiable {
    let id: String
    let content: String
    let createdAt: Date?
    let author: Author?

    enum CodingKeys: String, CodingKey {
        case id = "_id", content, createdAt, author
    }
}

struct PollOption: Decodable, Hashable {
    let text: String
    let votes: Int
}

struct PollVote: Decodable, Hashable {
    let user: String
    let option: Int
}

struct Poll: Decodable {
    let question: String
    let options: [PollOption]
    let voters: [PollVote]?
    let closesAt: Date?
}

// The original post inside a repost (kept separate to avoid a post containing a post).
struct EmbeddedPost: Decodable {
    let id: String
    let content: String?
    let createdAt: Date?
    let author: Author?
    let imageUrl: String?

    enum CodingKeys: String, CodingKey {
        case id = "_id", content, createdAt, author, imageUrl
    }
}

struct Post: Decodable, Identifiable {
    let id: String
    let content: String?
    let createdAt: Date
    let author: Author?
    let imageUrl: String?
    let tags: [String]?
    let comments: [Comment]?
    let poll: Poll?
    let resharedPostId: String?
    let resharedPost: EmbeddedPost?
    var likeCount: Int
    var dislikeCount: Int
    var likedByMe: Bool
    var dislikedByMe: Bool

    enum CodingKeys: String, CodingKey {
        case id = "_id", content, createdAt, author, imageUrl, tags, comments, poll
        case resharedPostId, resharedPost, likeCount, dislikeCount, likedByMe, dislikedByMe
    }
}

extension Date {
    var relativeText: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: self, relativeTo: Date())
    }
}
