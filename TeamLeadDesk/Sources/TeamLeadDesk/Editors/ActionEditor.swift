import SwiftUI

struct ActionEditor: View {
    @EnvironmentObject private var store: AppStore

    enum SourceType: String, CaseIterable, Identifiable {
        case none
        case meeting
        case oneOnOne

        var id: String { rawValue }

        var title: String {
            switch self {
            case .none: return "Без источника"
            case .meeting: return "Встреча"
            case .oneOnOne: return "1-on-1"
            }
        }
    }

    private let id: UUID
    private let isExisting: Bool
    private let createdAt: Date
    @State private var title: String
    @State private var detail: String
    @State private var owner: String
    @State private var hasDueDate: Bool
    @State private var dueDate: Date
    @State private var priority: ActionPriority
    @State private var isDone: Bool
    @State private var completedAt: Date?
    @State private var sourceType: SourceType
    @State private var linkedMeetingID: UUID?
    @State private var linkedOneOnOneID: UUID?

    init(action: ActionItem?, meetingID: UUID?, oneOnOneID: UUID?) {
        self.id = action?.id ?? UUID()
        self.isExisting = action != nil
        self.createdAt = action?.createdAt ?? Date()
        _title = State(initialValue: action?.title ?? "")
        _detail = State(initialValue: action?.detail ?? "")
        _owner = State(initialValue: action?.owner ?? "")
        _hasDueDate = State(initialValue: action?.dueDate != nil)
        _dueDate = State(initialValue: action?.dueDate ?? Calendar.current.date(byAdding: .day, value: 7, to: Date()) ?? Date())
        _priority = State(initialValue: action?.priority ?? .medium)
        _isDone = State(initialValue: action?.isDone ?? false)
        _completedAt = State(initialValue: action?.completedAt)
        _linkedMeetingID = State(initialValue: action?.meetingID ?? meetingID)
        _linkedOneOnOneID = State(initialValue: action?.oneOnOneID ?? oneOnOneID)

        let sourceType: SourceType
        if action?.meetingID != nil || meetingID != nil {
            sourceType = .meeting
        } else if action?.oneOnOneID != nil || oneOnOneID != nil {
            sourceType = .oneOnOne
        } else {
            sourceType = .none
        }
        _sourceType = State(initialValue: sourceType)
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        EditorScaffold(
            title: isExisting ? "Действие" : "Новое действие",
            subtitle: "Одно действие — один владелец и один срок. Если владельца нет, это ещё не действие.",
            width: 700,
            height: 720,
            canSave: canSave,
            deleteTitle: isExisting ? "Удалить действие?" : nil,
            deleteMessage: isExisting ? "Действие исчезнет из списка и из связанных встреч." : nil,
            onDelete: isExisting ? { store.deleteAction(id) } : nil,
            onSave: {
                let finalDueDate = hasDueDate ? dueDate : nil
                let finalCompletedAt: Date? = isDone ? (completedAt ?? Date()) : nil
                store.saveAction(
                    ActionItem(
                        id: id,
                        title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                        detail: detail,
                        owner: owner.trimmingCharacters(in: .whitespacesAndNewlines),
                        dueDate: finalDueDate,
                        priority: priority,
                        isDone: isDone,
                        completedAt: finalCompletedAt,
                        createdAt: createdAt,
                        meetingID: sourceType == .meeting ? linkedMeetingID : nil,
                        oneOnOneID: sourceType == .oneOnOne ? linkedOneOnOneID : nil
                    )
                )
            }
        ) {
            VStack(alignment: .leading, spacing: 18) {
                EditorSection("Что сделать") {
                    LabeledTextField(title: "Название", text: $title, prompt: "Например, добавить проверку контракта в пайплайн")
                    LabeledTextEditor(
                        title: "Описание",
                        text: $detail,
                        placeholder: "Что именно должно быть сделано и как поймём, что готово?",
                        height: 86
                    )
                }

                Divider()

                EditorSection("Кто и когда") {
                    HStack(alignment: .top, spacing: 14) {
                        LabeledTextField(title: "Владелец", text: $owner, prompt: "Имя или роль")
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Приоритет")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Picker("Приоритет", selection: $priority) {
                                ForEach(ActionPriority.allCases) { value in
                                    Text(value.title).tag(value)
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.segmented)
                        }
                    }
                    Toggle("Установить срок", isOn: $hasDueDate)
                        .toggleStyle(.switch)
                    if hasDueDate {
                        DatePicker("Срок", selection: $dueDate, displayedComponents: .date)
                            .datePickerStyle(.compact)
                    }
                    Toggle("Выполнено", isOn: $isDone)
                        .toggleStyle(.switch)
                }

                Divider()

                EditorSection("Связь") {
                    Picker("Источник", selection: $sourceType) {
                        ForEach(SourceType.allCases) { type in
                            Text(type.title).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                    switch sourceType {
                    case .none:
                        Text("Можно оставить без источника. Действие всё равно попадёт в общий список.")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    case .meeting:
                        Picker("Встреча", selection: $linkedMeetingID) {
                            Text("Не выбрана").tag(UUID?.none)
                            ForEach(store.data.meetings.sorted { $0.date > $1.date }) { meeting in
                                Text("\(meeting.title) · \(RUDate.day(meeting.date))").tag(Optional(meeting.id))
                            }
                        }
                        .labelsHidden()
                    case .oneOnOne:
                        Picker("1-on-1", selection: $linkedOneOnOneID) {
                            Text("Не выбран").tag(UUID?.none)
                            ForEach(store.data.oneOnOnes.sorted { $0.date > $1.date }) { record in
                                let memberName = store.member(for: record.memberID)?.name ?? "Неизвестный участник"
                                Text("\(memberName) · \(RUDate.day(record.date))").tag(Optional(record.id))
                            }
                        }
                        .labelsHidden()
                    }
                }
            }
        }
    }
}
