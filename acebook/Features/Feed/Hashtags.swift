import SwiftUI

// A tag the user tapped. Wrapping the name lets it be used as a navigation value.
struct TagRoute: Hashable {
    let name: String
}

// Finds #hashtags in post text. The rule matches the server's: a "#" followed
// by letters and numbers. The server keeps the tag's capitals, so we do too.
enum Hashtags {
    private static let regex = try! NSRegularExpression(pattern: "(?<=#)[a-zA-Z0-9]+")

    // A tag becomes a link like acebook://tag/swift, so a tap can be told apart
    // from a normal web link.
    private static func url(for tag: String) -> URL? {
        var components = URLComponents()
        components.scheme = "acebook"
        components.host = "tag"
        components.path = "/" + tag
        return components.url
    }

    // Reads the tag back out of one of our links. Other links give nil.
    static func tag(from url: URL) -> String? {
        guard url.scheme == "acebook", url.host == "tag" else { return nil }
        let name = url.lastPathComponent
        return name.isEmpty || name == "/" ? nil : name
    }

    // The text with every #hashtag coloured, and tappable when `linked` is true.
    static func attributed(_ text: String, color: Color, linked: Bool) -> AttributedString {
        var result = AttributedString(text)
        let whole = NSRange(location: 0, length: (text as NSString).length)

        for match in regex.matches(in: text, range: whole) {
            let tag = (text as NSString).substring(with: match.range)
            // Start one character earlier so the "#" is part of the highlight.
            let withHash = NSRange(location: match.range.location - 1,
                                   length: match.range.length + 1)
            guard let range = Range(withHash, in: result) else { continue }
            result[range].foregroundColor = color
            if linked { result[range].link = url(for: tag) }
        }
        return result
    }
}
