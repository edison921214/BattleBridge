import Foundation

enum FavoriteKind {
    static let event = "event"
    static let article = "article"
    static let resource = "resource"
}

struct KnowledgeArticle: Identifiable, Hashable {
    let id: String
    let title: String
    let category: String
    let summary: String
    let observation: String
    let comparison: String
    let reflection: String
    let localAction: String
    let result: String
    let status: String
}

struct DanceEvent: Identifiable, Hashable {
    let id: String
    let title: String
    let date: Date
    let city: String
    let danceStyle: String
    let category: String
    let venue: String
    let summary: String
    let registrationURL: URL?
    let isSample: Bool
}

enum ContentCatalog {
    static let knowledgeArticles: [KnowledgeArticle] = [
        KnowledgeArticle(
            id: "culture-portugal-taiwan",
            title: "臺灣與葡萄牙街舞文化比較",
            category: "國際文化",
            summary: "建立文化差異與交流方式的觀察架構，實際內容將於海外見習後補充。",
            observation: "待記錄葡萄牙街舞社群、活動氛圍及不同國家舞者的互動方式。",
            comparison: "待與臺灣校園、舞蹈教室及 Battle 社群的文化環境進行比較。",
            reflection: "出國前先避免以單一活動代表整個國家的街舞文化。",
            localAction: "將可借鏡的交流方式轉化為臺灣活動或教學實踐。",
            result: "待回國後實際執行並蒐集參與者回饋。",
            status: "待海外觀察"
        ),
        KnowledgeArticle(
            id: "training-creative-thinking",
            title: "舞蹈訓練與創作思維",
            category: "舞蹈學習",
            summary: "整理國際 Workshop、私人課程與個人練習中可轉化的訓練方法。",
            observation: "待記錄師資教學方式、音樂性、創造力與 Battle 策略。",
            comparison: "比較國內外教學節奏、回饋方式與自主練習文化。",
            reflection: "區分個人心得、教師觀點與可被驗證的教學效果。",
            localAction: "選擇適合臺灣學生的內容融入回國後課程。",
            result: "透過課後回饋與學生學習狀況持續調整。",
            status: "待海外觀察"
        ),
        KnowledgeArticle(
            id: "battle-levels",
            title: "不同層級街舞賽事比較",
            category: "賽事觀察",
            summary: "從校園、中小型活動到國際賽事，比較規模、流程與文化目的。",
            observation: "待觀察 The World Battle 的競賽現場、幕後人員與資訊傳遞。",
            comparison: "比較臺灣活動的資源、人力、選手需求與觀眾體驗。",
            reflection: "大型賽事經驗不一定能直接套用到臺灣中小型活動。",
            localAction: "挑選符合在地資源與需求的做法進行小規模測試。",
            result: "以流程時間、工作人員及參與者回饋評估成果。",
            status: "待海外觀察"
        ),
        KnowledgeArticle(
            id: "event-operation",
            title: "賽事流程與活動經營",
            category: "在地實踐",
            summary: "把幕後觀察轉化為主辦人、舞者與工作人員可理解的活動知識。",
            observation: "待記錄場控、MC、DJ、評審、選手服務及緊急處理方式。",
            comparison: "比較不同規模活動在人力、時間及工具上的差異。",
            reflection: "工具必須服務現場需求，而不是增加工作負擔。",
            localAction: "回國後於自辦活動測試可行的流程改善。",
            result: "記錄實際改善與限制，作為後續文章及 App 更新依據。",
            status: "待海外觀察"
        )
    ]

    static let sampleEvents: [DanceEvent] = [
        DanceEvent(
            id: "sample-hiphop-battle-2027-11-14",
            title: "臺北 Hip Hop Freestyle Battle",
            date: makeDate(2027, 11, 14, 14),
            city: "臺北市",
            danceStyle: "Hip Hop",
            category: "Battle",
            venue: "示範場地 A",
            summary: "用於展示活動日曆、篩選與收藏功能。",
            registrationURL: nil,
            isSample: true
        ),
        DanceEvent(
            id: "sample-popping-workshop-2027-11-14",
            title: "新北 Popping Special Workshop",
            date: makeDate(2027, 11, 14, 18),
            city: "新北市",
            danceStyle: "Popping",
            category: "Workshop",
            venue: "示範教室 B",
            summary: "用於展示同一天多場活動的呈現方式。",
            registrationURL: nil,
            isSample: true
        ),
        DanceEvent(
            id: "sample-breaking-session-2027-11-21",
            title: "臺中 Breaking Culture Session",
            date: makeDate(2027, 11, 21, 15),
            city: "臺中市",
            danceStyle: "Breaking",
            category: "文化交流",
            venue: "示範空間 C",
            summary: "展示文化交流活動與舞種篩選。",
            registrationURL: nil,
            isSample: true
        ),
        DanceEvent(
            id: "sample-locking-class-2027-11-27",
            title: "高雄 Locking Open Class",
            date: makeDate(2027, 11, 27, 19),
            city: "高雄市",
            danceStyle: "Locking",
            category: "排舞／課程",
            venue: "示範教室 D",
            summary: "展示不同縣市及活動類型篩選。",
            registrationURL: nil,
            isSample: true
        )
    ]

    private static func makeDate(_ year: Int, _ month: Int, _ day: Int, _ hour: Int) -> Date {
        Calendar(identifier: .gregorian).date(
            from: DateComponents(year: year, month: month, day: day, hour: hour)
        ) ?? .now
    }
}
