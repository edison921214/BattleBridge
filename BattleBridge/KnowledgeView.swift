import SwiftUI
import SwiftData

struct KnowledgeView: View {
    private let articles = ContentCatalog.knowledgeArticles

    var body: some View {
        List {
            Section {
                Text("將葡萄牙海外見習轉化為其他舞者可以閱讀、比較與實踐的街舞知識。出國前文章以觀察架構為主，不以預設結論取代真實經驗。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            ForEach(groupedCategories, id: \.name) { group in
                Section(group.name) {
                    ForEach(group.articles) { article in
                        NavigationLink {
                            KnowledgeArticleView(article: article)
                        } label: {
                            KnowledgeArticleRow(article: article)
                        }
                    }
                }
            }
        }
        .navigationTitle("街舞知識")
    }

    private var groupedCategories: [(name: String, articles: [KnowledgeArticle])] {
        ["國際文化", "舞蹈學習", "賽事觀察", "在地實踐"].compactMap { category in
            let matchingArticles = articles.filter { $0.category == category }
            return matchingArticles.isEmpty ? nil : (category, matchingArticles)
        }
    }
}

private struct KnowledgeArticleRow: View {
    let article: KnowledgeArticle

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(article.title)
                    .font(.headline)
                Spacer()
                StatusBadge(text: article.status, color: .orange)
            }
            Text(article.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(3)
        }
        .padding(.vertical, 4)
    }
}

struct KnowledgeArticleView: View {
    let article: KnowledgeArticle

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                ArticleHeader(article: article)
                ArticleStage(number: "01", title: "海外觀察", text: article.observation)
                ArticleStage(number: "02", title: "國內外比較", text: article.comparison)
                ArticleStage(number: "03", title: "學習與反思", text: article.reflection)
                ArticleStage(number: "04", title: "在地實踐", text: article.localAction)
                ArticleStage(number: "05", title: "成果與回饋", text: article.result)
            }
            .padding()
        }
        .background(AppPalette.background)
        .navigationTitle("專題文章")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct ArticleHeader: View {
    let article: KnowledgeArticle

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            StatusBadge(text: article.status, color: .orange)
            Text(article.title)
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text(article.summary)
                .font(.body)
                .foregroundStyle(.white.opacity(0.72))
            FavoriteToggleButton(
                targetID: article.id,
                kind: FavoriteKind.article,
                title: article.title,
                subtitle: article.category
            )
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppPalette.card, in: RoundedRectangle(cornerRadius: 20))
    }
}

private struct ArticleStage: View {
    let number: String
    let title: String
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text(number)
                .font(.headline.monospacedDigit())
                .foregroundStyle(AppPalette.gold)
                .frame(width: 34, alignment: .leading)

            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.white)
                Text(text)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppPalette.card, in: RoundedRectangle(cornerRadius: 16))
    }
}

struct FavoriteToggleButton: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var favorites: [FavoriteItem]

    let targetID: String
    let kind: String
    let title: String
    let subtitle: String

    private var matchingFavorite: FavoriteItem? {
        favorites.first { $0.targetID == targetID && $0.kind == kind }
    }

    var body: some View {
        Button {
            toggleFavorite()
        } label: {
            Label(
                matchingFavorite == nil ? "加入收藏" : "已收藏",
                systemImage: matchingFavorite == nil ? "bookmark" : "bookmark.fill"
            )
        }
        .buttonStyle(.bordered)
        .tint(AppPalette.gold)
    }

    private func toggleFavorite() {
        if let matchingFavorite {
            modelContext.delete(matchingFavorite)
        } else {
            modelContext.insert(
                FavoriteItem(
                    targetID: targetID,
                    kind: kind,
                    title: title,
                    subtitle: subtitle
                )
            )
        }
        try? modelContext.save()
    }
}
