import SwiftUI
public import Combine

// Who is logged in. The whole app reads this to decide what to show.
@MainActor
final class SessionStore: ObservableObject {
    @Published private(set) var token: String?
    @Published private(set) var username: String?
    @Published var userId: String?

    var isLoggedIn: Bool { token != nil }

    init() {
        token = Keychain.read("token")
        username = UserDefaults.standard.string(forKey: "username")

        print("Session token exists:", token != nil)
        print("Session username:", username ?? "nil")
    }

    func logIn(token: String, username: String) {
        Keychain.save(token, for: "token")
        UserDefaults.standard.set(username, forKey: "username")
        self.token = token
        self.username = username
    }

    // Every API response carries a fresh token (they expire after 10 minutes).
    func updateToken(_ newToken: String) {
        Keychain.save(newToken, for: "token")
        token = newToken
    }

    func logOut() {
        Keychain.delete("token")
        UserDefaults.standard.removeObject(forKey: "username")
        token = nil
        username = nil
        userId = nil
    }
}
