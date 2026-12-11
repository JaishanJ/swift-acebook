import SwiftUI

struct MainView: View {

    let api: APIClient

    @EnvironmentObject private var session: SessionStore

    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {

            NavigationStack {
                FeedView(api: api, session: session)
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)

            NavigationStack {
                ProfileView(api: api, session: session)
            }
            .tabItem {
                Label("Profile", systemImage: "person.crop.circle")
            }
            .tag(1)
        }
        .tint(Color.acebookPurple)
    }
}
