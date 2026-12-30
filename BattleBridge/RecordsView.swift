import SwiftUI
import SwiftData

struct RecordsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ImpactRecord.date, order: .reverse) private var records: [ImpactRecord]
    @State private var editingRecord: ImpactRecord?

    var body: some View {
        List {
            Section {
                StatusBadge(text: "未來實地測試與成效驗證", color: .orange)
                Text("記錄每場賽事的檢錄效率、賽程延誤及參與者回饋，未來可比較導入數位工具前後的差異。現階段尚無法宣稱 App 已提升賽事效率。")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            ImpactEvaluationMethodSection()

            Section("數位化成效") {
                if records.isEmpty {
                    ContentUnavailableView(
                        "尚無成效紀錄",
                        systemImage: "chart.bar",
                        description: Text("新增一場賽事，開始建立可比較的量化資料。")
                    )
                } else {
                    ForEach(records) { record in
                        Button {
                            editingRecord = record
                        } label: {
                            ImpactRecordRow(record: record)
                        }
                        .buttonStyle(.plain)
                    }
                    .onDelete(perform: deleteRecords)
                }
            }

            DevelopmentRoadmapSection()
        }
        .navigationTitle("成果與紀錄")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("新增成效紀錄", systemImage: "plus") {
                    let record = ImpactRecord()
                    modelContext.insert(record)
                    editingRecord = record
                }
            }
        }
        .sheet(item: $editingRecord) { record in
            NavigationStack {
                ImpactRecordEditor(record: record)
            }
        }
    }

    private func deleteRecords(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(records[index])
        }
    }
}

private struct ImpactRecordRow: View {
    let record: ImpactRecord

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(record.eventName.isEmpty ? "未命名賽事" : record.eventName)
                    .font(.headline)
                Spacer()
                Text(record.date, format: .dateTime.year().month().day())
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 16) {
                HStack(spacing: 3) {
                    Text("檢錄率")
                    Text(record.checkInRate, format: .percent.precision(.fractionLength(0)))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
                Label("\(record.delayMinutes) 分", systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack(spacing: 3) {
                    Text("滿意度")
                    Text(record.satisfactionScore, format: .number.precision(.fractionLength(1)))
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct ImpactRecordEditor: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var record: ImpactRecord

    var body: some View {
        Form {
            Section("賽事") {
                TextField("賽事名稱", text: $record.eventName)
                DatePicker("日期", selection: $record.date, displayedComponents: .date)
            }

            Section("報名與檢錄") {
                Stepper("報名人數：\(record.registrationCount)", value: $record.registrationCount, in: 0...10000)
                Stepper("完成檢錄：\(record.checkInCount)", value: $record.checkInCount, in: 0...record.registrationCount)
                TextField("平均檢錄時間（分鐘）", value: $record.averageCheckInMinutes, format: .number)
                    .keyboardType(.decimalPad)
                Stepper("工作人員：\(record.staffCount)", value: $record.staffCount, in: 0...500)
            }

            Section("賽程時間") {
                TextField("預定總時間（分鐘）", value: $record.plannedDurationMinutes, format: .number)
                    .keyboardType(.numberPad)
                TextField("實際總時間（分鐘）", value: $record.actualDurationMinutes, format: .number)
                    .keyboardType(.numberPad)
                LabeledContent("延誤時間", value: "\(record.delayMinutes) 分鐘")
            }

            Section("使用者回饋") {
                Slider(value: $record.satisfactionScore, in: 0...5, step: 0.5)
                LabeledContent("滿意度", value: record.satisfactionScore.formatted(.number.precision(.fractionLength(1))))
                TextEditor(text: $record.feedback)
                    .frame(minHeight: 120)
            }
        }
        .navigationTitle("賽事成效")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("完成") {
                    record.checkInCount = min(record.checkInCount, record.registrationCount)
                    try? modelContext.save()
                    dismiss()
                }
            }
        }
    }
}

private struct ImpactEvaluationMethodSection: View {
    var body: some View {
        Section("未來驗證方式") {
            Label("記錄導入前的基準資料", systemImage: "1.circle")
            Label("於自辦街舞賽事測試調整後的原型", systemImage: "2.circle")
            Label("蒐集參賽者、評審及工作人員回饋", systemImage: "3.circle")
            Label("比較檢錄時間、賽程效率與滿意度", systemImage: "4.circle")
        }
    }
}

private struct DevelopmentRoadmapSection: View {
    var body: some View {
        Section("開發進度") {
            RoadmapRow(title: "出國前原型", detail: "見習紀錄、名單、模擬檢錄、單淘汰流程與彈性評分概念", status: "可測試", color: .orange)
            RoadmapRow(title: "海外見習", detail: "觀察國際流程、角色需求、數位工具與人工備援", status: "待進行", color: .secondary)
            RoadmapRow(title: "回國後驗證", detail: "依觀察結果改版，於自辦賽事蒐集量化指標與回饋", status: "長期規劃", color: .secondary)
        }
    }
}

private struct RoadmapRow: View {
    let title: String
    let detail: String
    let status: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title).font(.headline)
                Spacer()
                StatusBadge(text: status, color: color)
            }
            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}
