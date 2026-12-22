import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct TeamMemberEditor: View {
    @EnvironmentObject private var store: AppStore

    private let id: UUID
    private let isExisting: Bool
    @State private var name: String
    @State private var role: String
    @State private var level: String
    @State private var email: String
    @State private var avatarData: Data?
    @State private var avatarError: String?
    @State private var joinedAt: Date
    @State private var notes: String
    @State private var isActive: Bool

    init(member: TeamMember?) {
        self.id = member?.id ?? UUID()
        self.isExisting = member != nil
        _name = State(initialValue: member?.name ?? "")
        _role = State(initialValue: member?.role ?? "")
        _level = State(initialValue: member?.level ?? "Средний")
        _email = State(initialValue: member?.email ?? "")
        _avatarData = State(initialValue: member?.avatarData)
        _joinedAt = State(initialValue: member?.joinedAt ?? Date())
        _notes = State(initialValue: member?.notes ?? "")
        _isActive = State(initialValue: member?.isActive ?? true)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var previewInitials: String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }

    var body: some View {
        EditorScaffold(
            title: isExisting ? "Профиль участника" : "Новый участник",
            subtitle: "Карточка человека: роль, контекст и заметки, которые помогают расти.",
            width: 650,
            height: 780,
            canSave: canSave,
            deleteTitle: isExisting ? "Удалить участника?" : nil,
            deleteMessage: isExisting ? "Его 1-on-1 тоже будут удалены. Встречи и действия останутся в системе." : nil,
            onDelete: isExisting ? { store.deleteTeamMember(id) } : nil,
            onSave: {
                store.saveTeamMember(
                    TeamMember(
                        id: id,
                        name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                        role: role.trimmingCharacters(in: .whitespacesAndNewlines),
                        level: level.trimmingCharacters(in: .whitespacesAndNewlines),
                        email: email.trimmingCharacters(in: .whitespacesAndNewlines),
                        avatarData: avatarData,
                        joinedAt: joinedAt,
                        notes: notes,
                        isActive: isActive
                    )
                )
            }
        ) {
            VStack(alignment: .leading, spacing: 18) {
                EditorSection("Фото") {
                    HStack(alignment: .center, spacing: 16) {
                        InitialsAvatar(
                            initials: previewInitials,
                            imageData: avatarData,
                            color: AppTheme.blue,
                            size: 92
                        )

                        VStack(alignment: .leading, spacing: 9) {
                            HStack(spacing: 8) {
                                Button {
                                    chooseAvatar()
                                } label: {
                                    Label("Загрузить фото", systemImage: "photo")
                                }
                                .buttonStyle(.bordered)

                                if avatarData != nil {
                                    Button(role: .destructive) {
                                        avatarData = nil
                                        avatarError = nil
                                    } label: {
                                        Label("Удалить фото", systemImage: "trash")
                                    }
                                    .buttonStyle(.bordered)
                                    .tint(AppTheme.red)
                                }
                            }
                            Text("JPG, PNG или HEIC. Фото обрежется по центру и сохранится в размере 512×512.")
                                .font(.system(size: 10.5))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                            if let avatarError {
                                Text(avatarError)
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(AppTheme.red)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }

                Divider()

                EditorSection("Основное") {
                    LabeledTextField(title: "Имя и фамилия", text: $name, prompt: "Например, Анна Орлова")
                    HStack(alignment: .top, spacing: 14) {
                        LabeledTextField(title: "Роль", text: $role, prompt: "Backend-разработчик")
                        LabeledTextField(title: "Уровень", text: $level, prompt: "Junior / Middle / Senior")
                    }
                    HStack(alignment: .top, spacing: 14) {
                        LabeledTextField(title: "Email", text: $email, prompt: "name@example.com")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("В команде с")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                            DatePicker("", selection: $joinedAt, displayedComponents: .date)
                                .labelsHidden()
                                .datePickerStyle(.compact)
                        }
                    }
                    Toggle(isOn: $isActive) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Активен")
                                .font(.system(size: 12.5, weight: .semibold))
                            Text("Неактивные участники остаются в истории, но не появляются в выборе для новых встреч.")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .toggleStyle(.switch)
                }

                Divider()

                EditorSection("Контекст") {
                    LabeledTextEditor(
                        title: "Заметки о человеке",
                        text: $notes,
                        placeholder: "Сильные стороны, интересы, зоны роста, важный контекст...",
                        height: 140
                    )
                }
            }
        }
    }

    private func chooseAvatar() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = false
        panel.title = "Фото сотрудника"
        panel.message = "Выберите изображение для аватара"
        guard panel.runModal() == .OK, let url = panel.url else { return }

        if let data = AvatarProcessor.load(from: url) {
            avatarData = data
            avatarError = nil
        } else {
            avatarError = "Не удалось прочитать изображение. Попробуйте JPG, PNG или HEIC."
        }
    }
}
