import SwiftUI
import SwiftData
import PhotosUI

struct JournalListView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \JournalEntry.date, order: .reverse) private var entries: [JournalEntry]
    @State private var editingEntry: JournalEntry?

    var body: some View {
        List {
            if entries.isEmpty {
                ContentUnavailableView(
                    "尚無見習紀錄",
                    systemImage: "book.closed",
                    description: Text("抵達葡萄牙後，可每天新增觀察、心得、照片與回臺實踐構想。")
                )
            } else {
                ForEach(entries) { entry in
                    Button {
                        editingEntry = entry
                    } label: {
                        JournalRow(
                            title: entry.title.isEmpty ? "未命名紀錄" : entry.title,
                            date: entry.date,
                            observation: entry.observation
                        )
                    }
                    .buttonStyle(.plain)
                }
                .onDelete(perform: deleteEntries)
            }
        }
        .navigationTitle("每日見習紀錄")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("新增紀錄", systemImage: "plus") {
                    let entry = JournalEntry()
                    modelContext.insert(entry)
                    editingEntry = entry
                }
            }
        }
        .sheet(item: $editingEntry) { entry in
            NavigationStack {
                JournalEditorView(entry: entry)
            }
        }
    }

    private func deleteEntries(at offsets: IndexSet) {
        for index in offsets {
            modelContext.delete(entries[index])
        }
    }
}

private struct JournalRow: View {
    let title: String
    let date: Date
    let observation: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
            Text(date, format: .dateTime.year().month().day())
                .font(.caption)
                .foregroundStyle(.secondary)
            if !observation.isEmpty {
                Text(observation)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

struct JournalEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var entry: JournalEntry
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var photoErrorMessage: String?

    var body: some View {
        Form {
            Section("基本資料") {
                DatePicker("日期", selection: $entry.date, displayedComponents: .date)
                TextField("標題", text: $entry.title)
            }

            JournalTextSection(title: "實地觀察", text: $entry.observation, minimumHeight: 140)
            JournalTextSection(title: "個人心得", text: $entry.reflection, minimumHeight: 120)
            JournalTextSection(title: "與臺灣的比較", text: $entry.taiwanComparison, minimumHeight: 100)
            JournalTextSection(title: "未來可實踐的構想", text: $entry.futureIdea, minimumHeight: 100)

            Section("照片") {
                if let data = entry.photoData, let image = UIImage(data: data) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }

                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Label(entry.photoData == nil ? "選擇照片" : "更換照片", systemImage: "photo")
                }

                if entry.photoData != nil {
                    Button("移除照片", role: .destructive) {
                        entry.photoData = nil
                    }
                }

                if let photoErrorMessage {
                    Text(photoErrorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            Section("影片或資料連結") {
                TextField("https://", text: $entry.mediaLink, axis: .vertical)
                    .keyboardType(.URL)
                    .textInputAutocapitalization(.never)
            }
        }
        .navigationTitle("見習紀錄")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("完成") {
                    try? modelContext.save()
                    dismiss()
                }
            }
        }
        .task(id: selectedPhoto) {
            guard let selectedPhoto else { return }
            do {
                entry.photoData = try await selectedPhoto.loadTransferable(type: Data.self)
                photoErrorMessage = nil
            } catch {
                photoErrorMessage = "照片讀取失敗，請重新選擇。"
            }
        }
    }
}

private struct JournalTextSection: View {
    let title: String
    @Binding var text: String
    let minimumHeight: CGFloat

    var body: some View {
        Section(title) {
            TextEditor(text: $text)
                .frame(minHeight: minimumHeight)
        }
    }
}
