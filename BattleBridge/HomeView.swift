import SwiftUI
import UIKit

enum AppPalette {
    static let background = Color(red: 0.045, green: 0.075, blue: 0.065)
    static let deepGreen = Color(red: 0.075, green: 0.15, blue: 0.12)
    static let red = Color(red: 0.46, green: 0.12, blue: 0.15)
    static let gold = Color(red: 0.72, green: 0.64, blue: 0.42)
    static let card = Color(red: 0.08, green: 0.125, blue: 0.105)
}

struct HomeView: View {
    private let featuredArticles = Array(ContentCatalog.knowledgeArticles.prefix(3))
    private let upcomingEvents = Array(ContentCatalog.sampleEvents.sorted { $0.date < $1.date }.prefix(3))

    var body: some View {
        ZStack {
            AppPalette.background.ignoresSafeArea()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 24) {
                    HomeHero()
                    ExploreStudyResultsSection()
                    FeaturedKnowledgeSection(articles: featuredArticles)
                    UpcomingEventsSection(events: upcomingEvents)
                    HomeProjectPositioning()
                }
                .padding()
            }
        }
        .navigationTitle("Battle Bridge")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppPalette.deepGreen, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

private struct HomeHero: View {
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            Image("WorldBattleEvent")
                .resizable()
                .scaledToFill()
                .saturation(0.68)
                .contrast(0.9)
                .frame(height: 490)
                .frame(maxWidth: .infinity)
                .clipped()
                .accessibilityLabel("The World Battle 官方賽事中的 Breaking 舞者")

            LinearGradient(
                colors: [.clear, AppPalette.deepGreen.opacity(0.32), AppPalette.deepGreen],
                startPoint: .top,
                endPoint: .bottom
            )

            Rectangle()
                .fill(AppPalette.red)
                .frame(width: 7)
                .frame(maxHeight: .infinity)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(alignment: .leading, spacing: 12) {
                HomeLogo()

                Text("TAIWAN × PORTUGAL")
                    .font(.caption.bold())
                    .tracking(2)
                    .foregroundStyle(AppPalette.gold)

                Text("2027 海外圓夢計畫")
                    .font(.headline)
                    .foregroundStyle(.white)

                Text("從葡萄牙看見\n世界街舞文化")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("The World Battle 海外見習專題")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.76))

                NavigationLink {
                    PortugalView()
                } label: {
                    Label("探索國際街舞文化", systemImage: "arrow.right")
                }
                .buttonStyle(.borderedProminent)
                .tint(AppPalette.red)
            }
            .padding(24)
        }
        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(AppPalette.gold.opacity(0.4), lineWidth: 1)
        }
    }
}

private struct HomeLogo: View {
    var body: some View {
        Group {
            if let logo = UIImage(named: "WorldBattleLogo") {
                Image(uiImage: logo)
                    .resizable()
                    .scaledToFit()
                    .colorInvert()
                    .accessibilityLabel("The World Battle 官方 Logo")
            } else {
                Text("BATTLE BRIDGE")
                    .font(.title2)
                    .fontWeight(.black)
                    .foregroundStyle(.white)
            }
        }
        .frame(width: 210, height: 92, alignment: .leading)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.black.opacity(0.5), in: RoundedRectangle(cornerRadius: 12))
    }
}

private struct ExploreStudyResultsSection: View {
    private let items = [
        HomeExploreItem(
            icon: "globe.europe.africa",
            title: "國際文化",
            detail: "文化差異與交流"
        ),
        HomeExploreItem(
            icon: "figure.dance",
            title: "舞蹈學習",
            detail: "私人課程與訓練"
        ),
        HomeExploreItem(
            icon: "trophy",
            title: "賽事觀察",
            detail: "國內外賽事比較"
        ),
        HomeExploreItem(
            icon: "location.fill",
            title: "在地實踐",
            detail: "回國後的行動成果"
        )
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("探索見習成果")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Spacer()
                NavigationLink("查看全部") {
                    KnowledgeView()
                }
                .font(.caption.bold())
                .foregroundStyle(AppPalette.gold)
            }

            LazyVGrid(
                columns: [GridItem(.flexible()), GridItem(.flexible())],
                spacing: 12
            ) {
                ForEach(items) { item in
                    NavigationLink {
                        KnowledgeView()
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            Image(systemName: item.icon)
                                .foregroundStyle(AppPalette.gold)
                            Text(item.title)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text(item.detail)
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.62))
                        }
                        .padding(16)
                        .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
                        .background(AppPalette.card, in: RoundedRectangle(cornerRadius: 16))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct HomeExploreItem: Identifiable {
    let icon: String
    let title: String
    let detail: String

    var id: String { title }
}

private struct FeaturedKnowledgeSection: View {
    let articles: [KnowledgeArticle]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("精選街舞知識")
                .font(.title2.bold())
                .foregroundStyle(.white)

            ForEach(articles) { article in
                NavigationLink {
                    KnowledgeArticleView(article: article)
                } label: {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(article.category)
                            .font(.caption.bold())
                            .foregroundStyle(AppPalette.gold)
                        Text(article.title)
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(article.summary)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.62))
                            .lineLimit(2)
                    }
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(AppPalette.card, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct UpcomingEventsSection: View {
    let events: [DanceEvent]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("近期街舞活動")
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Spacer()
                NavigationLink("查看日曆") {
                    DanceCalendarView()
                }
                .font(.caption.bold())
                .foregroundStyle(AppPalette.gold)
            }

            Text("目前顯示虛構測試資料")
                .font(.caption)
                .foregroundStyle(.orange)

            ForEach(events) { event in
                NavigationLink {
                    DanceEventDetailView(event: event)
                } label: {
                    HStack(spacing: 14) {
                        VStack(spacing: 2) {
                            Text(event.date, format: .dateTime.month(.abbreviated))
                                .font(.caption)
                            Text(event.date, format: .dateTime.day())
                                .font(.title2.bold())
                        }
                        .foregroundStyle(AppPalette.gold)
                        .frame(width: 48)

                        VStack(alignment: .leading, spacing: 5) {
                            Text(event.title)
                                .font(.headline)
                                .foregroundStyle(.white)
                            Text("\(event.danceStyle)・\(event.category)・\(event.city)")
                                .font(.caption)
                                .foregroundStyle(.white.opacity(0.62))
                        }

                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.white.opacity(0.35))
                    }
                    .padding(14)
                    .background(AppPalette.card, in: RoundedRectangle(cornerRadius: 16))
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct HomeProjectPositioning: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("國際街舞文化共享與活動資訊整合平台", systemImage: "point.3.connected.trianglepath.dotted")
                .font(.headline)
                .foregroundStyle(AppPalette.gold)
            Text("讓舞者因為需要查詢活動而持續使用，並在使用過程中接觸國際街舞文化與葡萄牙海外見習成果。")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
            Text("本 App 為個人開發及海外見習研究專案，非 The World Battle 或其他機構的官方合作產品。")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.48))
        }
        .padding(18)
        .background(AppPalette.card, in: RoundedRectangle(cornerRadius: 18))
    }
}

struct StatusBadge: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.caption2.bold())
            .foregroundStyle(color)
            .padding(.horizontal, 9)
            .padding(.vertical, 5)
            .background(color.opacity(0.14), in: Capsule())
    }
}
