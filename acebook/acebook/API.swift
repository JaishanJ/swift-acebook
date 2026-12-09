import Foundation

enum API {
    // The simulator can reach your Mac's backend through localhost.
    static let baseURL = URL(string: "http://localhost:3000")!
}

struct LoginResponse: Decodable {
    let token: String
    let username: String
    let avatar: String?
    let avatarUrl: String?
}

struct ServerMessage: Decodable {
    let message: String
}

struct LoginError: LocalizedError {
    let errorDescription: String?
}

func login(email: String, password: String) async throws -> LoginResponse {
    var request = URLRequest(url: API.baseURL.appendingPathComponent("tokens"))
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONSerialization.data(
        withJSONObject: ["email": email, "password": password]
    )

    let (data, response) = try await URLSession.shared.data(for: request)

    // The backend answers 201 when the login works.
    guard let http = response as? HTTPURLResponse, http.statusCode == 201 else {
        let serverMessage = try? JSONDecoder().decode(ServerMessage.self, from: data)
        throw LoginError(errorDescription: serverMessage?.message ?? "Login failed")
    }

    return try JSONDecoder().decode(LoginResponse.self, from: data)
}

func signUp(email: String, password: String, username: String, avatar: String) async throws {
    var request = URLRequest(url: API.baseURL.appendingPathComponent("users"))
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.httpBody = try JSONSerialization.data(withJSONObject: [
        "email": email, "password": password, "username": username, "avatar": avatar,
    ])

    let (data, response) = try await URLSession.shared.data(for: request)

    // The backend answers 201 when the account is created.
    guard let http = response as? HTTPURLResponse, http.statusCode == 201 else {
        let serverMessage = try? JSONDecoder().decode(ServerMessage.self, from: data)
        throw LoginError(errorDescription: serverMessage?.message ?? "Sign up failed")
    }
}
