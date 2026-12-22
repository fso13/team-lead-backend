import SwiftUI

struct NoteEditor: View {
    @EnvironmentObject private var store: AppStore

    private let id: UUID
    private let createdAt: Date
    @State private var title: String
    @State private var bodyText: String
    @State private var folder: String
    @State private var tags: [String]
    @State private var isPinned: Bool
    @State private var updatedAt: Date

    init(note: Note?) {
        self.id = note?.id ?? UUID()
        self.createdAt = note?.createdAt ?? Date()
        _title = State(initialValue: note?.title ?? "")
        _bodyText = State(initialValue: note?.body ?? "")
        _folder = State(initialValue: note?.folder ?? "Заметки")
        _tags = State(initialValue: note?.tags ?? [])
        _isPinned = State(initialValue: note?.isPinned ?? false)
        _updatedAt = State(initialValue: note?.updatedAt ?? Date())
    }

    private var isExisting: Bool {
        store.data.notes.contains { $0.id == id }
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            || !bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        EditorScaffold(
            title: isExisting ? "Заметка" : "Новая заметка",
            subtitle: "Заметка сохраняет контекст. Решения и договорённости лучше дублировать в действия.",
            width: 780,
            height: 740,
            canSave: canSave,
            deleteTitle: isExisting ? "Удалить заметку?" : nil,
            deleteMessage: isExisting ? "Восстановить заметку после удаления будет нельзя." : nil,
            onDelete: isExisting ? { store.deleteNote(id) } : nil,
            onSave: {
                let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
                let firstLine = bodyText.split(separator: "\n").first.map(String.init) ?? ""
                let finalTitle = cleanTitle.isEmpty ? String(firstLine.trimmingCharacters(in: .whitespacesAndNewlines).prefix(80)) : cleanTitle
                store.saveNote(
                    Note(
                        id: id,
                        title: finalTitle.isEmpty ? "Без названия" : finalTitle,
                        body: bodyText,
                        folder: folder.trimmingCharacters(in: .whitespacesAndNewlines),
                        tags: tags,
                        isPinned: isPinned,
                        createdAt: createdAt,
                        updatedAt: Date()
                    )
                )
            }
        ) {
            VStack(alignment: .leading, spacing: 18) {
                LabeledTextField(title: "Заголовок", text: $title, prompt: "О чём заметка?")
                LabeledTextEditor(
                    title: "Текст",
                    text: $bodyText,
                    placeholder: "Пишите свободно. Если заголовок пуст, первая строка станет им.",
                    height: 310
                )

                Divider()

                HStack(alignment: .top, spacing: 14) {
                    LabeledTextField(title: "Папка", text: $folder, prompt: "Заметки, Решения, 1-on-1...")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Закрепить")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Toggle("Показывать сверху", isOn: $isPinned)
                            .toggleStyle(.switch)
                    }
                }

                TagEditor(label: "Теги", tags: $tags)
            }
        }
    }
}
