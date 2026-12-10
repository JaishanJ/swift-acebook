import SwiftUI
import Combine

// The logged-in app. For now just the feed; a tab bar comes when Profile is ready.
struct MainView: View {
    let api: APIClient
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        NavigationStack {
            FeedView(api: api, session: session)
        }
    }
}
