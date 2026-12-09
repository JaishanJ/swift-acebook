import SwiftUI
import Combine

// Login screen or the app, depending on whether we have a token.
struct RootView: View {
    let api: APIClient
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        if session.isLoggedIn {
            MainView(api: api)
        } else {
            NavigationStack {
                LoginView()
            }
        }
    }
}
