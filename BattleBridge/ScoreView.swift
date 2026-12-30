import SwiftUI

struct Criterion: Identifiable, Codable {
    let id: UUID
    var name: String
    var weight: Int
    var redScore: Double
    var blueScore: Double

    init(
        id: UUID = UUID(),
        name: String,
        weight: Int,
        redScore: Double = 80,
        blueScore: Double = 80
    ) {
        self.id = id
        self.name = name
        self.weight = weight
        self.redScore = redScore
        self.blueScore = blueScore
    }
}

struct ScoreView: View {
    @State private var criteria = [
        Criterion(name: "示範項目 A", weight: 20),
        Criterion(name: "示範項目 B", weight: 20),
        Criterion(name: "示範項目 C", weight: 20),
        Criterion(name: "示範項目 D", weight: 20),
        Criterion(name: "示範項目 E", weight: 20)
    ]

    private var totalWeight: Int {
        criteria.reduce(0) { $0 + $1.weight }
    }

    private var redTotal: Double {
        criteria.reduce(0) {
            $0 + $1.redScore * Double($1.weight) / 100
        }
    }

    private var blueTotal: Double {
        criteria.reduce(0) {
            $0 + $1.blueScore * Double($1.weight) / 100
        }
    }

    var body: some View {
        Form {
            ScorePrototypeNotice(totalWeight: totalWeight)

            Section("自訂評分項目") {
                ForEach($criteria) { $criterion in
                    CriterionEditor(criterion: $criterion)
                }
                .onDelete { offsets in
                    criteria.remove(atOffsets: offsets)
                }

                Button("新增評分項目") {
                    criteria.append(Criterion(name: "新項目", weight: 0))
                }
            }

            ScoreResultSection(
                totalWeight: totalWeight,
                redTotal: redTotal,
                blueTotal: blueTotal
            )

            ScoreObservationSection()
        }
        .navigationTitle("彈性評分原型")
        .toolbar {
            EditButton()
        }
    }
}

private struct ScorePrototypeNotice: View {
    let totalWeight: Int

    var body: some View {
        Section {
            StatusBadge(text: "自行開發・概念測試", color: .orange)
            Text("此頁僅驗證「由主辦單位自訂項目與權重」的技術概念，不是 The World Battle、AND8 或任何舞種的官方評分標準。")
                .font(.caption)
                .foregroundStyle(.secondary)
            LabeledContent("權重合計", value: "\(totalWeight)%")
                .foregroundStyle(totalWeight == 100 ? Color.green : Color.orange)
        }
    }
}

private struct CriterionEditor: View {
    @Binding var criterion: Criterion

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            TextField("評分項目", text: $criterion.name)
            Stepper("權重 \(criterion.weight)%", value: $criterion.weight, in: 0...100)

            Text("紅方 \(criterion.redScore, format: .number.precision(.fractionLength(0)))")
                .foregroundStyle(.red)
            Slider(value: $criterion.redScore, in: 0...100, step: 1)
                .tint(.red)

            Text("藍方 \(criterion.blueScore, format: .number.precision(.fractionLength(0)))")
                .foregroundStyle(.blue)
            Slider(value: $criterion.blueScore, in: 0...100, step: 1)
                .tint(.blue)
        }
        .padding(.vertical, 6)
    }
}

private struct ScoreResultSection: View {
    let totalWeight: Int
    let redTotal: Double
    let blueTotal: Double

    var body: some View {
        Section("原型計算結果") {
            if totalWeight == 100 {
                LabeledContent(
                    "紅方",
                    value: redTotal.formatted(.number.precision(.fractionLength(2)))
                )
                LabeledContent(
                    "藍方",
                    value: blueTotal.formatted(.number.precision(.fractionLength(2)))
                )
                Text(resultText)
                    .font(.headline)
            } else {
                Text("請先將總權重設定為 100%。")
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var resultText: String {
        if abs(redTotal - blueTotal) < 0.00001 {
            return "平手，實際裁決方式待主辦單位設定"
        }
        return redTotal > blueTotal ? "紅方數值較高" : "藍方數值較高"
    }
}

private struct ScoreObservationSection: View {
    var body: some View {
        Section("海外見習待觀察") {
            Label("不同舞種實際採用的判斷方式", systemImage: "list.clipboard")
            Label("評審投票、同分及結果公布流程", systemImage: "person.2.badge.gearshape")
            Label("評審與主辦單位的溝通需求", systemImage: "bubble.left.and.bubble.right")
            Label("選手是否需要更透明的賽後回饋", systemImage: "text.bubble")
            Text("是否繼續開發數位評分功能，將依實地觀察及使用者需求決定。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
