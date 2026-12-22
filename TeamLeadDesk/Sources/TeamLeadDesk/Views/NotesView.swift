import SwiftUI

struct NotesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var searchText = ""
    @State private var selectedFolder: String? = nil

    private var folders: [String] {
        Array(Set(store.data.notes.map(\.folder).filter { !$0.isEmpty })).sorted()
    }

    private var filteredNotes: [Note] {
        let filtered = store.data.notes.filter { note in
            if let selectedFolder, note.folder != selectedFolder { return false }
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
            return [note.title, note.body, note.folder, note.tags.joined(separator: " ")]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(searchText)
        }
        return filtered.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned { return lhs.isPinned && !rhs.isPinned }
            return lhs.updatedAt > rhs.updatedAt
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(
                    title: "Заметки",
                    subtitle: "Решение, итоги встречи, вопросы и всё, что нельзя потерять. Заметки не заменяют действия, но помогают помнить контекст."
                ) {
                    Menu {
                        Button {
                            store.newNote()
                        } label: {
                            Label("Пустая заметка", systemImage: "note.text")
                        }
                        Divider()
                        ForEach(NoteTemplate.all) { template in
                            Button {
                                store.newNote(template: template)
                            } label: {
                                Label(template.title, systemImage: "doc.text")
                            }
                        }
                    } label: {
                        Label("Новая заметка", systemImage: "plus")
                    }
                    .menuStyle(.button)
                    .buttonStyle(PrimaryButtonStyle())
                    .fixedSize()
                }

                HStack(spacing: 12) {
                    SearchField(text: $searchText, placeholder: "Текст, теги, папка")
                    Menu {
                        Button("Все папки") { selectedFolder = nil }
                        Divider()
                        ForEach(folders, id: \.self) { folder in
                            Button(folder) { selectedFolder = folder }
                        }
                    } label: {
                        Label(selectedFolder ?? "Все папки", systemImage: "folder")
                            .frame(minWidth: 120, alignment: .leading)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .padding(.vertical, 7)
                    .padding(.horizontal, 10)
                    .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color.primary.opacity(0.08)))
                    Spacer()
                    Text("\(filteredNotes.count) из \(store.data.notes.count)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                }

                if filteredNotes.isEmpty {
                    EmptyStateView(
                        icon: "note.text",
                        title: searchText.isEmpty && selectedFolder == nil ? "Заметок пока нет" : "Ничего не найдено",
                        message: searchText.isEmpty && selectedFolder == nil
                            ? "Сохраните сюда решение, итоги встречи или вопросы для следующего разговора."
                            : "Попробуйте изменить запрос или выбрать другую папку.",
                        actionTitle: searchText.isEmpty && selectedFolder == nil ? "Новая заметка" : nil,
                        action: searchText.isEmpty && selectedFolder == nil ? { store.newNote() } : nil
                    )
                    .appCard(padding: 20)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 285), spacing: 16)], spacing: 16) {
                        ForEach(filteredNotes) { note in
                            noteCard(note)
                        }
                    }
                }
            }
            .padding(26)
        }
    }

    private func noteCard(_ note: Note) -> some View {
        Button {
            store.editNote(note)
        } label: {
            VStack(alignment: .leading, spacing: 11) {
                HStack(alignment: .top, spacing: 8) {
                    if note.isPinned {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 10))
                            .foregroundStyle(AppTheme.accent)
                    }
                    Text(note.title.isEmpty ? "Без названия" : note.title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }

                if !note.body.isEmpty {
                    Text(note.body)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(5)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 2)

                if !note.tags.isEmpty {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 78), alignment: .leading)], spacing: 6) {
                        ForEach(note.tags, id: \.self) { tag in
                            TagChip(text: tag, tint: AppTheme.slate)
                        }
                    }
                }

                Divider()

                HStack(spacing: 6) {
                    Image(systemName: "folder")
                    Text(note.folder.isEmpty ? "Без папки" : note.folder)
                    Spacer()
                    Text(RUDate.day(note.updatedAt))
                }
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .appCard(padding: 16)
        }
        .buttonStyle(.plain)
    }
}
