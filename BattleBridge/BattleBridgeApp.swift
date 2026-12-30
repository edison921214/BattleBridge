import SwiftUI
import SwiftData

@main
struct BattleBridgeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
                .tint(AppPalette.gold)
        }
        .modelContainer(
            for: [
                JournalEntry.self,
                ImpactRecord.self,
                FavoriteItem.self
            ]
        )
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("首頁", systemImage: "house.fill")
            }

            NavigationStack {
                PortugalView()
            }
            .tabItem {
                Label("國際見習", systemImage: "globe.europe.africa")
            }

            NavigationStack {
                KnowledgeView()
            }
            .tabItem {
                Label("街舞知識", systemImage: "book.pages.fill")
            }

            NavigationStack {
                DanceCalendarView()
            }
            .tabItem {
                Label("活動日曆", systemImage: "calendar")
            }

            NavigationStack {
                FavoritesView()
            }
            .tabItem {
                Label("我的收藏", systemImage: "bookmark.fill")
            }
        }
    }
}
