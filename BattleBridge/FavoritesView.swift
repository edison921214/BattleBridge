import SwiftUI
import SwiftData

struct FavoritesView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \FavoriteItem.createdAt, order: .reverse) private var favorites: [FavoriteItem]

    var body: some View {
        List {
            if favorites.isEmpty {
                ContentUnavailableView(
                    "尚無收藏",
                    systemImage: "bookmark",
                    description: Text("可以收藏街舞活動、海外見習文章及舞蹈學習資源。")
                )
            } else {
                ForEach(favorites) { favorite in
                    NavigationLink {
                        FavoriteDestination(favorite: favorite)
                    } label: {
                        FavoriteRow(favorite: favorite)
                    }
                }
                .onDelete(perform: deleteFavorites)
            }

            Section {
                Text("收藏資料儲存在此裝置。未來如導入帳號或雲端同步，會再規劃資料移轉方式。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("我的收藏")
        .toolbar {
            if !favorites.isEmpty {
                EditButton()
            }
        }
    }

    private func deleteFavorites(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(favorites[index])
        }
        try? modelContext.save()
    }
}

private struct FavoriteRow: View {
    let favorite: FavoriteItem

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: iconName)
                .foregroundStyle(AppPalette.gold)
                .frame(width: 34, height: 34)
                .background(AppPalette.gold.opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text(favorite.title)
                    .font(.headline)
                Text(favorite.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(kindLabel)
                    .font(.caption)
                    .foregroundStyle(AppPalette.gold)
            }
        }
        .padding(.vertical, 4)
    }

    private var iconName: String {
        switch favorite.kind {
        case FavoriteKind.event:
            "calendar"
        case FavoriteKind.article:
            "doc.text"
        default:
            "link"
        }
    }

    private var kindLabel: String {
        switch favorite.kind {
        case FavoriteKind.event:
            "街舞活動"
        case FavoriteKind.article:
            "專題文章"
        default:
            "學習資源"
        }
    }
}

private struct FavoriteDestination: View {
    let favorite: FavoriteItem

    var body: some View {
        if favorite.kind == FavoriteKind.event,
           let event = ContentCatalog.sampleEvents.first(where: { $0.id == favorite.targetID }) {
            DanceEventDetailView(event: event)
        } else if favorite.kind == FavoriteKind.article,
                  let article = ContentCatalog.knowledgeArticles.first(
                    where: { $0.id == favorite.targetID }
                  ) {
            KnowledgeArticleView(article: article)
        } else {
            ContentUnavailableView(
                "內容暫時無法顯示",
                systemImage: "exclamationmark.triangle",
                description: Text("資料來源可能已更新，可以先移除此收藏。")
            )
            .navigationTitle("收藏內容")
        }
    }
}
