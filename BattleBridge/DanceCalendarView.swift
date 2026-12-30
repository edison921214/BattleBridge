import SwiftUI

struct DanceCalendarView: View {
    private enum DisplayMode: String, CaseIterable, Identifiable {
        case month = "月曆"
        case list = "活動列表"

        var id: String { rawValue }
    }

    private let events = ContentCatalog.sampleEvents
    private let calendar = Calendar(identifier: .gregorian)

    @State private var displayedMonth = Calendar(identifier: .gregorian).date(
        from: DateComponents(year: 2027, month: 11, day: 1)
    ) ?? .now
    @State private var selectedDate = Calendar(identifier: .gregorian).date(
        from: DateComponents(year: 2027, month: 11, day: 14)
    )
    @State private var displayMode: DisplayMode = .month
    @State private var selectedStyle = "全部"
    @State private var selectedCity = "全部"
    @State private var selectedCategory = "全部"
    @State private var searchText = ""

    var body: some View {
        List {
            Section {
                StatusBadge(text: "第一版・本機示範資料", color: .orange)
                Text("下列活動名稱、日期及場地皆為虛構測試資料，用於驗證日曆、搜尋、篩選與收藏功能。正式版本需建立可靠的活動資料來源及更新機制。")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                Picker("顯示模式", selection: $displayMode) {
                    ForEach(DisplayMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)

                EventFilterBar(
                    selectedStyle: $selectedStyle,
                    selectedCity: $selectedCity,
                    selectedCategory: $selectedCategory,
                    styles: filterValues(\.danceStyle),
                    cities: filterValues(\.city),
                    categories: filterValues(\.category)
                )
            }

            if displayMode == .month {
                Section {
                    MonthCalendarGrid(
                        displayedMonth: $displayedMonth,
                        selectedDate: $selectedDate,
                        events: filteredEvents
                    )
                }

                Section(selectedDayTitle) {
                    if selectedDayEvents.isEmpty {
                        ContentUnavailableView(
                            "這一天沒有符合條件的活動",
                            systemImage: "calendar.badge.exclamationmark"
                        )
                    } else {
                        ForEach(selectedDayEvents) { event in
                            NavigationLink {
                                DanceEventDetailView(event: event)
                            } label: {
                                DanceEventRow(event: event)
                            }
                        }
                    }
                }
            } else {
                Section("符合條件的活動") {
                    if filteredEvents.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                    } else {
                        ForEach(filteredEvents) { event in
                            NavigationLink {
                                DanceEventDetailView(event: event)
                            } label: {
                                DanceEventRow(event: event)
                            }
                        }
                    }
                }
            }

            CalendarRoadmapSection()
        }
        .navigationTitle("街舞活動日曆")
        .searchable(text: $searchText, prompt: "搜尋活動、舞種或縣市")
    }

    private var filteredEvents: [DanceEvent] {
        events.filter { event in
            let matchesStyle = selectedStyle == "全部" || event.danceStyle == selectedStyle
            let matchesCity = selectedCity == "全部" || event.city == selectedCity
            let matchesCategory = selectedCategory == "全部" || event.category == selectedCategory
            let searchSource = "\(event.title) \(event.danceStyle) \(event.city) \(event.category)"
            let matchesSearch = searchText.isEmpty
                || searchSource.localizedCaseInsensitiveContains(searchText)
            return matchesStyle && matchesCity && matchesCategory && matchesSearch
        }
        .sorted { $0.date < $1.date }
    }

    private var selectedDayEvents: [DanceEvent] {
        guard let selectedDate else { return [] }
        return filteredEvents.filter { calendar.isDate($0.date, inSameDayAs: selectedDate) }
    }

    private var selectedDayTitle: String {
        guard let selectedDate else { return "選擇日期" }
        return selectedDate.formatted(.dateTime.month().day()) + "活動"
    }

    private func filterValues(_ keyPath: KeyPath<DanceEvent, String>) -> [String] {
        ["全部"] + Set(events.map { $0[keyPath: keyPath] }).sorted()
    }
}

private struct EventFilterBar: View {
    @Binding var selectedStyle: String
    @Binding var selectedCity: String
    @Binding var selectedCategory: String

    let styles: [String]
    let cities: [String]
    let categories: [String]

    var body: some View {
        ViewThatFits {
            HStack {
                filterPicker("舞種", selection: $selectedStyle, values: styles)
                filterPicker("縣市", selection: $selectedCity, values: cities)
                filterPicker("類型", selection: $selectedCategory, values: categories)
            }

            VStack {
                filterPicker("舞種", selection: $selectedStyle, values: styles)
                filterPicker("縣市", selection: $selectedCity, values: cities)
                filterPicker("類型", selection: $selectedCategory, values: categories)
            }
        }
    }

    private func filterPicker(
        _ title: LocalizedStringKey,
        selection: Binding<String>,
        values: [String]
    ) -> some View {
        Picker(title, selection: selection) {
            ForEach(values, id: \.self) { value in
                Text(value).tag(value)
            }
        }
        .pickerStyle(.menu)
    }
}

private struct MonthCalendarGrid: View {
    @Binding var displayedMonth: Date
    @Binding var selectedDate: Date?

    let events: [DanceEvent]

    private let calendar = Calendar(identifier: .gregorian)
    private let columns = Array(repeating: GridItem(.flexible()), count: 7)

    var body: some View {
        VStack(spacing: 14) {
            HStack {
                Button("上個月", systemImage: "chevron.left") {
                    moveMonth(by: -1)
                }
                .labelStyle(.iconOnly)

                Spacer()

                Text(displayedMonth, format: .dateTime.year().month())
                    .font(.headline)

                Spacer()

                Button("下個月", systemImage: "chevron.right") {
                    moveMonth(by: 1)
                }
                .labelStyle(.iconOnly)
            }

            LazyVGrid(columns: columns, spacing: 10) {
                ForEach(["日", "一", "二", "三", "四", "五", "六"], id: \.self) { weekday in
                    Text(weekday)
                        .font(.caption.bold())
                        .foregroundStyle(.secondary)
                }

                ForEach(monthCells) { cell in
                    if let date = cell.date {
                        CalendarDayButton(
                            date: date,
                            isSelected: selectedDate.map {
                                calendar.isDate($0, inSameDayAs: date)
                            } ?? false,
                            hasEvents: events.contains {
                                calendar.isDate($0.date, inSameDayAs: date)
                            }
                        ) {
                            selectedDate = date
                        }
                    } else {
                        Color.clear
                            .frame(height: 42)
                    }
                }
            }
        }
        .padding(.vertical, 6)
    }

    private var monthCells: [MonthCell] {
        guard let dayRange = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstDay = calendar.date(
                from: calendar.dateComponents([.year, .month], from: displayedMonth)
              ) else {
            return []
        }

        let leadingCount = calendar.component(.weekday, from: firstDay) - 1
        let leading = (0..<leadingCount).map { MonthCell(id: "empty-\($0)", date: nil) }
        let days = dayRange.compactMap { day -> MonthCell? in
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) else {
                return nil
            }
            return MonthCell(id: date.formatted(.iso8601), date: date)
        }
        return leading + days
    }

    private func moveMonth(by value: Int) {
        guard let newMonth = calendar.date(byAdding: .month, value: value, to: displayedMonth) else {
            return
        }
        displayedMonth = newMonth
        selectedDate = calendar.date(
            from: calendar.dateComponents([.year, .month], from: newMonth)
        )
    }
}

private struct MonthCell: Identifiable {
    let id: String
    let date: Date?
}

private struct CalendarDayButton: View {
    let date: Date
    let isSelected: Bool
    let hasEvents: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Text(date, format: .dateTime.day())
                    .font(.subheadline)
                Circle()
                    .fill(hasEvents ? AppPalette.gold : .clear)
                    .frame(width: 5, height: 5)
            }
            .frame(maxWidth: .infinity, minHeight: 42)
            .background(
                isSelected ? AppPalette.deepGreen : .clear,
                in: RoundedRectangle(cornerRadius: 9)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct DanceEventRow: View {
    let event: DanceEvent

    var body: some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(event.title)
                .font(.headline)
            Text(event.date, format: .dateTime.month().day().hour().minute())
                .font(.subheadline)
                .foregroundStyle(.secondary)
            HStack {
                StatusBadge(text: event.danceStyle, color: AppPalette.gold)
                StatusBadge(text: event.category, color: .secondary)
                Text(event.city)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
}

struct DanceEventDetailView: View {
    let event: DanceEvent

    var body: some View {
        List {
            Section {
                if event.isSample {
                    StatusBadge(text: "虛構測試資料", color: .orange)
                }
                Text(event.title)
                    .font(.title2.bold())
                LabeledContent("日期") {
                    Text(event.date, format: .dateTime.year().month().day().hour().minute())
                }
                LabeledContent("地點", value: "\(event.city)・\(event.venue)")
                LabeledContent("舞種", value: event.danceStyle)
                LabeledContent("類型", value: event.category)
                Text(event.summary)
                    .foregroundStyle(.secondary)
            }

            Section("活動操作") {
                FavoriteToggleButton(
                    targetID: event.id,
                    kind: FavoriteKind.event,
                    title: event.title,
                    subtitle: "\(event.city)・\(event.category)"
                )

                if let registrationURL = event.registrationURL {
                    Link("前往官方報名頁面", destination: registrationURL)
                } else {
                    LabeledContent("官方報名連結", value: "示範資料未提供")
                }

                LabeledContent("加入手機行事曆", value: "第二階段")
            }
        }
        .navigationTitle("活動資訊")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private struct CalendarRoadmapSection: View {
    var body: some View {
        Section("後續開發") {
            LabeledContent("正式活動資料來源", value: "回國後建立")
            LabeledContent("加入手機行事曆", value: "第二階段")
            LabeledContent("活動提醒通知", value: "第二階段")
            Text("正式上架前必須確認活動資訊的授權、更新頻率與長期維護成本。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
