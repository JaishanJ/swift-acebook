import SwiftUI
import Combine

@main
struct acebookApp: App {
    @StateObject private var session: SessionStore
    private let api: APIClient

    init() {
        let session = SessionStore()
        _session = StateObject(wrappedValue: session)
        api = APIClient(session: session)
    }

    var body: some Scene {
        WindowGroup {
            RootView(api: api)
                .environmentObject(session)
        }
    }
}
