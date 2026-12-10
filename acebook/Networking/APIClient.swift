import Foundation

struct APIError: LocalizedError {
    let errorDescription: String?
}

private struct TokenEnvelope: Decodable { let token: String? }
private struct MessageEnvelope: Decodable { let message: String? }

// One place that talks to the backend: adds the token to every request,
// saves the fresh token from every response, and turns errors into messages.
@MainActor
final class APIClient {
    static let baseURL = URL(string: "http://localhost:3000")!

    private let session: SessionStore
    private let decoder = JSONDecoder()

    init(session: SessionStore) {
        self.session = session
        decoder.dateDecodingStrategy = .custom { d in
            let container = try d.singleValueContainer()
            let text = try container.decode(String.self)

            let withFraction = ISO8601DateFormatter()
            withFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            if let date = withFraction.date(from: text)
                ?? ISO8601DateFormatter().date(from: text) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container, debugDescription: "Bad date: \(text)")
        }
    }

    // Turns "/uploads/123.jpg" into a full address. Full addresses pass through.
    static func imageURL(_ path: String?) -> URL? {
        guard let path, !path.isEmpty else { return nil }
        if path.hasPrefix("http") { return URL(string: path) }
        return URL(string: path, relativeTo: baseURL)?.absoluteURL
    }

    func send<T: Decodable>(
        _ method: String,
        _ path: String,
        query: [URLQueryItem] = [],
        json: [String: Any]? = nil,
        as type: T.Type
    ) async throws -> T {
        var components = URLComponents(
            url: Self.baseURL.appendingPathComponent(path),
            resolvingAgainstBaseURL: false)!
        if !query.isEmpty { components.queryItems = query }

        var request = URLRequest(url: components.url!)
        request.httpMethod = method
        if let token = session.token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let json {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: json)
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        if let http = response as? HTTPURLResponse {
            print("API request:", request.url?.absoluteString ?? "unknown")
            print("API status code:", http.statusCode)
        }
        guard let http = response as? HTTPURLResponse else {
            throw APIError(errorDescription: "No response from the server")
        }

        if http.statusCode == 401 {
            print("API request rejected: 401 unauthorised")
            session.logOut()
            throw APIError(errorDescription: "Your session has expired. Please log in again.")
        }
        
        guard (200..<300).contains(http.statusCode) else {
            let message = try? decoder.decode(MessageEnvelope.self, from: data)
            throw APIError(
                errorDescription: message?.message ?? "Something went wrong (\(http.statusCode))")
        }

        // Every successful response includes a fresh token: keep it.
        if let envelope = try? decoder.decode(TokenEnvelope.self, from: data),
           let newToken = envelope.token {
            session.updateToken(newToken)
        }
        return try decoder.decode(T.self, from: data)
    }
}
