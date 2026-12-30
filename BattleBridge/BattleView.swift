import SwiftUI

struct Dancer: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var checked: Bool

    init(id: UUID = UUID(), name: String, checked: Bool = false) {
        self.id = id
        self.name = name
        self.checked = checked
    }
}

struct Match: Identifiable, Codable {
    let id: UUID
    var a: Dancer
    var b: Dancer?
    var winner: Dancer?

    init(id: UUID = UUID(), a: Dancer, b: Dancer?, winner: Dancer?) {
        self.id = id
        self.a = a
        self.b = b
        self.winner = winner
    }
}

struct TournamentRound: Identifiable, Codable {
    let id: UUID
    var matches: [Match]

    init(id: UUID = UUID(), matches: [Match]) {
        self.id = id
        self.matches = matches
    }
}

struct Tournament: Codable {
    var name = "Popping 1v1 流程測試"
    var dancers: [Dancer] = []
    var rounds: [TournamentRound] = []
    var champion: Dancer?
}

struct BattleView: View {
    @AppStorage("tournament.v2") private var savedTournament = Data()
    @State private var tournament = Tournament()
    @State private var newName = ""
    @State private var showsResetConfirmation = false

    private var checkedDancers: [Dancer] {
        tournament.dancers.filter(\.checked)
    }

    var body: some View {
        Form {
            BattlePrototypeNotice()

            Section("賽事原型") {
                TextField("賽事名稱", text: $tournament.name)
                LabeledContent("目前範圍", value: "單淘汰流程")
            }

            Section("選手名單與模擬檢錄") {
                Text("報名 \(tournament.dancers.count) 人｜已檢錄 \(checkedDancers.count) 人")

                HStack {
                    TextField("舞者名稱", text: $newName)
                    Button("新增") {
                        addDancer()
                    }
                    .buttonStyle(.bordered)
                    .disabled(!tournament.rounds.isEmpty)
                }

                ForEach($tournament.dancers) { $dancer in
                    Toggle(dancer.name, isOn: $dancer.checked)
                        .disabled(!tournament.rounds.isEmpty)
                }
                .onDelete(perform: deleteDancers)

                Button("加入四位示範選手") {
                    tournament.dancers += ["Demo A", "Demo B", "Demo C", "Demo D"].map {
                        Dancer(name: $0)
                    }
                }
                .disabled(!tournament.rounds.isEmpty)
            }

            Section("單淘汰對戰流程") {
                Button("產生示範對戰表") {
                    tournament.rounds = [
                        TournamentRound(matches: makeMatches(from: checkedDancers.shuffled()))
                    ]
                }
                .disabled(checkedDancers.count < 2 || !tournament.rounds.isEmpty)

                ForEach($tournament.rounds) { $round in
                    RoundSection(
                        round: $round,
                        roundNumber: roundNumber(for: round.id),
                        isActive: round.id == tournament.rounds.last?.id && tournament.champion == nil
                    )
                }

                if let champion = tournament.champion {
                    Label("示範冠軍：\(champion.name)", systemImage: "trophy.fill")
                } else if let lastRound = tournament.rounds.last {
                    Button("下一輪／確認冠軍") {
                        advance(from: lastRound)
                    }
                    .disabled(lastRound.matches.contains { $0.winner == nil })
                }

                Button("重設對戰（保留名單）", role: .destructive) {
                    showsResetConfirmation = true
                }
                .disabled(tournament.rounds.isEmpty)
            }

            BattleObservationSection()
            BattleRoadmapSection()
        }
        .navigationTitle("賽事流程原型")
        .onAppear(perform: restoreTournament)
        .onChange(of: encodedTournament) { _, value in
            savedTournament = value
        }
        .confirmationDialog("確定清除對戰結果？", isPresented: $showsResetConfirmation) {
            Button("清除", role: .destructive) {
                tournament.rounds = []
                tournament.champion = nil
            }
        }
    }

    private var encodedTournament: Data {
        (try? JSONEncoder().encode(tournament)) ?? Data()
    }

    private func restoreTournament() {
        guard let value = try? JSONDecoder().decode(Tournament.self, from: savedTournament) else {
            return
        }
        tournament = value
    }

    private func addDancer() {
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else { return }
        tournament.dancers.append(Dancer(name: trimmedName))
        newName = ""
    }

    private func deleteDancers(at offsets: IndexSet) {
        guard tournament.rounds.isEmpty else { return }
        tournament.dancers.remove(atOffsets: offsets)
    }

    private func makeMatches(from dancers: [Dancer]) -> [Match] {
        stride(from: 0, to: dancers.count, by: 2).map { index in
            let opponent = index + 1 < dancers.count ? dancers[index + 1] : nil
            return Match(
                a: dancers[index],
                b: opponent,
                winner: opponent == nil ? dancers[index] : nil
            )
        }
    }

    private func roundNumber(for id: UUID) -> Int {
        guard let index = tournament.rounds.firstIndex(where: { $0.id == id }) else {
            return 1
        }
        return index + 1
    }

    private func advance(from round: TournamentRound) {
        let winners = round.matches.compactMap(\.winner)
        if winners.count == 1 {
            tournament.champion = winners[0]
        } else {
            tournament.rounds.append(TournamentRound(matches: makeMatches(from: winners)))
        }
    }
}

private struct BattlePrototypeNotice: View {
    var body: some View {
        Section {
            StatusBadge(text: "自行開發・出國前功能原型", color: .orange)
            Text("用來測試臺灣校園及中小型 Battle 的基本需求，不代表 The World Battle、AND8 或任何主辦單位的正式系統。")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

private struct RoundSection: View {
    @Binding var round: TournamentRound
    let roundNumber: Int
    let isActive: Bool

    var body: some View {
        Text("第 \(roundNumber) 輪")
            .font(.headline)

        ForEach($round.matches) { $match in
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Button(match.a.name) {
                        match.winner = match.a
                    }
                    .buttonStyle(.bordered)

                    Text("VS")
                        .font(.caption)

                    if let opponent = match.b {
                        Button(opponent.name) {
                            match.winner = opponent
                        }
                        .buttonStyle(.bordered)
                    } else {
                        Text("輪空")
                    }
                }
                .disabled(!isActive)

                Text("勝者：\(match.winner?.name ?? "待決定")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

private struct BattleObservationSection: View {
    var body: some View {
        Section("海外見習待驗證") {
            Label("報名與現場檢錄的真實工作流程", systemImage: "person.text.rectangle")
            Label("主辦人、選手及工作人員的介面需求", systemImage: "person.3")
            Label("賽程異動、資訊同步與人工備援方式", systemImage: "arrow.triangle.2.circlepath")
            Label("哪些國際經驗適合臺灣中小型 Battle", systemImage: "questionmark.bubble")
        }
    }
}

private struct BattleRoadmapSection: View {
    var body: some View {
        Section("尚未實作") {
            LabeledContent("QR Code 檢錄", value: "規劃中")
            LabeledContent("循環賽與自訂回合", value: "規劃中")
            LabeledContent("賽程時間與資料匯出", value: "規劃中")
            LabeledContent("多裝置同步", value: "待評估")
        }
    }
}
