import Foundation

struct APIError: LocalizedError {
    let errorDescription: String?
}

private struct TokenEnvelope: Decodable { let token: String? }
private struct MessageEnvelope: Decodable { let message: String? }

private extension Data {
    mutating func append(_ string: String) {
        append(Data(string.utf8))
    }
}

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

    // A normal request with an optional JSON body.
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
        if let json {
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try JSONSerialization.data(withJSONObject: json)
        }
        return try await execute(request, as: type)
    }

    // A form with text fields and an optional JPEG file (multipart/form-data).
    // The server reads the file from a field named "image".
    func upload<T: Decodable>(
        _ method: String,
        _ path: String,
        fields: [String: String],
        image: Data? = nil,
        as type: T.Type
    ) async throws -> T {
        var request = URLRequest(url: Self.baseURL.appendingPathComponent(path))
        request.httpMethod = method

        let boundary = "Boundary-\(UUID().uuidString)"
        request.setValue(
            "multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")

        var body = Data()
        for (name, value) in fields {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(name)\"\r\n\r\n")
            body.append("\(value)\r\n")
        }
        if let image {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"image\"; filename=\"photo.jpg\"\r\n")
            body.append("Content-Type: image/jpeg\r\n\r\n")
            body.append(image)
            body.append("\r\n")
        }
        body.append("--\(boundary)--\r\n")
        request.httpBody = body

        return try await execute(request, as: type)
    }

    // Adds the token, sends the request, saves the refreshed token, reports errors.
    private func execute<T: Decodable>(_ original: URLRequest, as type: T.Type) async throws -> T {
        var request = original
        if let token = session.token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw APIError(errorDescription: "No response from the server")
        }
        print("API request:", request.url?.absoluteString ?? "unknown", http.statusCode)

        if http.statusCode == 401 {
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
