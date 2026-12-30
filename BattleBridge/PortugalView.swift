import SwiftUI

struct InternshipTopic: Identifiable {
    let id: String
    let title: String
    let publicInformation: String
    let observationPrompts: [String]
    let officialLinks: [OfficialLink]
}

struct OfficialLink: Identifiable {
    let id: String
    let title: String
    let url: URL

    init(title: String, url: String) {
        self.id = url
        self.title = title
        self.url = URL(string: url)!
    }
}

struct PortugalView: View {
    private let topics = InternshipTopic.catalog

    var body: some View {
        ZStack {
            AppPalette.background.ignoresSafeArea()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                    InternshipHeader()

                    ForEach(topics) { topic in
                        NavigationLink {
                            InternshipTopicDetail(topic: topic)
                        } label: {
                            InternshipTopicRow(title: topic.title)
                        }
                        .buttonStyle(.plain)
                    }

                    NavigationLink {
                        JournalListView()
                    } label: {
                        JournalEntryRow()
                    }
                    .buttonStyle(.plain)

                    InformationBoundaryNotice()
                }
                .padding()
            }
        }
        .navigationTitle("國際見習")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(AppPalette.deepGreen, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
    }
}

private struct InternshipHeader: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("OVERSEAS FIELD STUDY")
                .font(.caption.bold())
                .tracking(2)
                .foregroundStyle(AppPalette.gold)
            Text("葡萄牙街舞文化\n七大觀察專題")
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
            Text("每個專題將官方公開資訊與未來實地紀錄分開保存，避免把尚未確認的內容當成事實。")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.7))
        }
        .padding(22)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(
                colors: [AppPalette.deepGreen, AppPalette.red.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
    }
}

private struct InternshipTopicRow: View {
    let title: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "binoculars.fill")
                .foregroundStyle(AppPalette.gold)
                .frame(width: 38, height: 38)
                .background(AppPalette.gold.opacity(0.12), in: Circle())
            Text(title)
                .font(.headline)
                .foregroundStyle(.white)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.white.opacity(0.35))
        }
        .padding(16)
        .background(AppPalette.card, in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct JournalEntryRow: View {
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: "book.pages.fill")
                .foregroundStyle(.white)
                .frame(width: 38, height: 38)
                .background(AppPalette.red, in: Circle())
            VStack(alignment: .leading, spacing: 3) {
                Text("G. 個人海外見習紀錄與學習反思")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("可新增、編輯、刪除每日紀錄與照片")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.white.opacity(0.35))
        }
        .padding(16)
        .background(AppPalette.card, in: RoundedRectangle(cornerRadius: 16))
    }
}

private struct InformationBoundaryNotice: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("資料界線", systemImage: "checkmark.shield.fill")
                .font(.headline)
                .foregroundStyle(AppPalette.gold)
            Text("「公開資料」僅整理官方已發布內容；「實地觀察」由使用者自行記錄。2027 年實際課程、交流方式、賽制及數位系統採用情形皆待確認。")
                .font(.caption)
                .foregroundStyle(.white.opacity(0.65))
        }
        .padding(16)
        .background(AppPalette.gold.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
    }
}

struct InternshipTopicDetail: View {
    let topic: InternshipTopic
    @AppStorage private var observation: String
    @AppStorage private var reflection: String
    @AppStorage private var taiwanApplication: String

    init(topic: InternshipTopic) {
        self.topic = topic
        _observation = AppStorage(wrappedValue: "", "internship.observation.\(topic.id)")
        _reflection = AppStorage(wrappedValue: "", "internship.reflection.\(topic.id)")
        _taiwanApplication = AppStorage(wrappedValue: "", "internship.application.\(topic.id)")
    }

    var body: some View {
        Form {
            Section {
                StatusBadge(text: "已確認公開資料", color: .green)
                Text(topic.publicInformation)
            } header: {
                Text("公開資料")
            }

            if !topic.officialLinks.isEmpty {
                Section("官方來源") {
                    ForEach(topic.officialLinks) { link in
                        Link(link.title, destination: link.url)
                    }
                }
            }

            Section {
                StatusBadge(text: "待實地觀察", color: .orange)
                ForEach(topic.observationPrompts, id: \.self) { prompt in
                    Label(prompt, systemImage: "circle")
                }
            } header: {
                Text("預留觀察重點")
            }

            Section("實地觀察紀錄") {
                TextEditor(text: $observation)
                    .frame(minHeight: 150)
            }

            Section("個人反思") {
                TextEditor(text: $reflection)
                    .frame(minHeight: 100)
            }

            Section("臺灣可借鏡與實踐") {
                TextEditor(text: $taiwanApplication)
                    .frame(minHeight: 120)
            }
        }
        .navigationTitle(topic.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

private extension InternshipTopic {
    static let catalog: [InternshipTopic] = [
        InternshipTopic(
            id: "culture",
            title: "A. 國內外街舞文化差異",
            publicInformation: "The World Battle 是於葡萄牙波多舉辦、結合競賽、課程與文化交流的國際街舞活動。",
            observationPrompts: ["國際舞者的交流方式", "競賽現場文化及氛圍", "不同國家舞者的舞蹈風格", "葡萄牙與臺灣街舞文化的異同", "值得臺灣學習的文化經營方式"],
            officialLinks: [OfficialLink(title: "The World Battle 官方網站", url: "https://theworldbattle.com/")]
        ),
        InternshipTopic(
            id: "training",
            title: "B. 國際舞蹈專業訓練與私人課程",
            publicInformation: "MXM Art Center 與 The World Battle 及街舞教育、文化活動相關；私人課程安排、訓練內容與教學模式待實地見習後補充。",
            observationPrompts: ["國際師資與私人課程的教學方式", "舞蹈訓練方法與課程節奏", "音樂性、創造力及個人風格培養", "教師如何提供個別回饋", "個人專業能力的反思", "回國後可融入教學的內容"],
            officialLinks: []
        ),
        InternshipTopic(
            id: "exchange",
            title: "C. 國際舞者交流與創作思維",
            publicInformation: "The World Battle 結合國際競賽、專業課程與文化交流；舞者之間的互動方式及創作經驗仍待現場觀察與訪談。",
            observationPrompts: ["不同國家舞者的交流方式", "舞者如何發展個人風格", "音樂理解與即興創作思維", "跨舞種及跨文化合作經驗", "語言差異下的溝通方式", "可帶回臺灣分享的創作觀念"],
            officialLinks: [OfficialLink(title: "The World Battle 官方網站", url: "https://theworldbattle.com/")]
        ),
        InternshipTopic(
            id: "battle-comparison",
            title: "D. 國內外 Battle 賽制與評審制度比較",
            publicInformation: "2026 年公開賽事資料可作為初步參考；2027 年各舞種的實際賽制、評審方式及評分標準仍以主辦單位公告與現場觀察為準。",
            observationPrompts: ["海選、晉級與淘汰制度", "回合數及時間安排", "不同舞種的賽制差異", "評審投票、評分及同分處理", "結果公布與選手回饋方式", "與臺灣 Battle 賽制的比較", "值得臺灣借鏡的制度"],
            officialLinks: [
                OfficialLink(title: "2026 賽事紀錄", url: "https://and8.dance/en/e/5245"),
                OfficialLink(title: "2026 評審及活動陣容", url: "https://and8.dance/en/e/5245/line_up")
            ]
        ),
        InternshipTopic(
            id: "cultural-promotion",
            title: "E. 國際街舞活動規劃與文化推廣",
            publicInformation: "The World Battle 將競賽、課程與文化交流整合為國際街舞活動；具體策展方式、社群連結及文化推廣策略待實地觀察。",
            observationPrompts: ["活動主題與內容如何規劃", "競賽、課程及交流活動的整合方式", "在地社群與國際舞者的連結", "街舞文化的公共呈現方式", "宣傳、影像及社群媒體運用", "活動如何建立長期文化影響", "可在臺灣實踐的推廣方式"],
            officialLinks: [OfficialLink(title: "The World Battle 官方網站", url: "https://theworldbattle.com/")]
        ),
        InternshipTopic(
            id: "staff",
            title: "F. 賽事幕後工作、人員配置及執行效率",
            publicInformation: "2026 年官方網站要求參賽者購買 Full Pass 後透過 AND8 報名。AND8 平台本身提供報名、檢錄、賽事管理與數位評分工具，但不代表所有功能均由 The World Battle 實際採用；實際工作流程與執行方式待現場觀察。",
            observationPrompts: ["工作人員分工與溝通方式", "選手服務、報到及檢錄流程", "場地、設備及後台安排", "MC、DJ、評審與主辦單位的協調", "場控、時間管理及緊急狀況處理", "AND8 在現場實際使用的功能", "數位工具對執行效率的影響與限制", "臺灣街舞活動可借鏡的工作方式"],
            officialLinks: [
                OfficialLink(title: "AND8 Tools", url: "https://and8.dance/en/tools"),
                OfficialLink(title: "Registration Tool", url: "https://and8.dance/en/tools/regtool"),
                OfficialLink(title: "Judge Tool", url: "https://and8.dance/en/tools/judge")
            ]
        )
    ]
}
