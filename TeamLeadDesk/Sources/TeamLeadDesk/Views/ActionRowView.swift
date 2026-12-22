import SwiftUI

@MainActor
func actionSourceLabel(for action: ActionItem, store: AppStore) -> String? {
    if let meetingID = action.meetingID,
       let meeting = store.data.meetings.first(where: { $0.id == meetingID }) {
        return "Встреча: \(meeting.title)"
    }
    if let oneOnOneID = action.oneOnOneID,
       let record = store.data.oneOnOnes.first(where: { $0.id == oneOnOneID }),
       let member = store.member(for: record.memberID) {
        return "1-on-1: \(member.name)"
    }
    return nil
}

struct ActionRowView: View {
    let action: ActionItem
    let source: String?
    var onToggle: () -> Void
    var onEdit: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Button(action: onToggle) {
                Image(systemName: action.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 19, weight: .regular))
                    .foregroundStyle(action.isDone ? AppTheme.green : Color.secondary)
            }
            .buttonStyle(.plain)
            .help(action.isDone ? "Вернуть в работу" : "Отметить выполненным")
            .accessibilityLabel(action.isDone ? "Вернуть в работу" : "Отметить выполненным")

            VStack(alignment: .leading, spacing: 6) {
                Button(action: onEdit) {
                    Text(action.title.isEmpty ? "Без названия" : action.title)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(action.isDone ? .secondary : .primary)
                        .strikethrough(action.isDone, color: .secondary)
                        .multilineTextAlignment(.leading)
                }
                .buttonStyle(.plain)

                if !action.detail.isEmpty {
                    Text(action.detail)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }

                HStack(spacing: 8) {
                    if !action.owner.isEmpty {
                        Label(action.owner, systemImage: "person")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    if let dueDate = action.dueDate {
                        let overdue = !action.isDone && dueDate.isOverdue()
                        Label("срок \(RUDate.day(dueDate))", systemImage: "calendar")
                            .font(.system(size: 11))
                            .foregroundStyle(overdue ? AppTheme.red : .secondary)
                    }
                    if let source {
                        TagChip(text: source, tint: AppTheme.slate)
                            .lineLimit(1)
                    }
                }
            }

            Spacer(minLength: 4)

            VStack(alignment: .trailing, spacing: 8) {
                priorityPill
                if !action.owner.isEmpty {
                    Text(action.isDone ? "готово" : "открыто")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(action.isDone ? AppTheme.green : .secondary)
                }
            }
        }
        .padding(.vertical, 11)
        .padding(.horizontal, 4)
    }

    private var priorityPill: some View {
        let tint: Color = {
            switch action.priority {
            case .high: return AppTheme.red
            case .medium: return AppTheme.accent
            case .low: return .secondary
            }
        }()
        return TagChip(text: action.priority.title, tint: tint)
    }
}

struct ActionsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var searchText = ""
    @State private var filter: Filter = .open

    enum Filter: String, CaseIterable, Identifiable {
        case open
        case all
        case overdue
        case done

        var id: String { rawValue }

        var title: String {
            switch self {
            case .open: return "Открытые"
            case .all: return "Все"
            case .overdue: return "Просроченные"
            case .done: return "Выполненные"
            }
        }
    }

    private var filteredActions: [ActionItem] {
        let today = Date()
        let filtered = store.data.actions.filter { action in
            switch filter {
            case .open:
                guard !action.isDone else { return false }
            case .done:
                guard action.isDone else { return false }
            case .overdue:
                guard !action.isDone, let dueDate = action.dueDate, dueDate.isOverdue(relativeTo: today) else { return false }
            case .all:
                break
            }
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
            return [action.title, action.detail, action.owner]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(searchText)
        }

        return filtered.sorted { lhs, rhs in
            if lhs.isDone != rhs.isDone { return !lhs.isDone && rhs.isDone }
            switch (lhs.dueDate, rhs.dueDate) {
            case let (l?, r?): return l < r
            case (nil, _?): return false
            case (_?, nil): return true
            default:
                return lhs.createdAt > rhs.createdAt
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(
                    title: "Действия",
                    subtitle: "Договорённости из встреч, 1-on-1 и личные задачи. У каждого действия есть владелец и срок."
                ) {
                    Button {
                        store.newAction()
                    } label: {
                        Label("Новое действие", systemImage: "plus")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .tint(AppTheme.accent)
                }

                HStack(spacing: 12) {
                    SearchField(text: $searchText, placeholder: "Название, описание, владелец")
                    Picker("Фильтр", selection: $filter) {
                        ForEach(Filter.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .frame(width: 390)
                }

                if filteredActions.isEmpty {
                    EmptyStateView(
                        icon: "checklist",
                        title: emptyTitle,
                        message: emptyMessage,
                        actionTitle: filter == .open && searchText.isEmpty ? "Добавить действие" : nil,
                        action: filter == .open && searchText.isEmpty ? { store.newAction() } : nil
                    )
                    .appCard(padding: 20)
                } else {
                    VStack(spacing: 0) {
                        ForEach(filteredActions) { action in
                            ActionRowView(
                                action: action,
                                source: actionSourceLabel(for: action, store: store),
                                onToggle: { store.toggleAction(action.id) },
                                onEdit: { store.editAction(action) }
                            )
                            if action.id != filteredActions.last?.id {
                                Divider()
                            }
                        }
                    }
                    .padding(.horizontal, 12)
                    .appCard(padding: 8)
                }
            }
            .padding(26)
        }
    }

    private var emptyTitle: String {
        if !searchText.isEmpty { return "Ничего не найдено" }
        switch filter {
        case .open: return "Открытых действий нет"
        case .all: return "Действий пока нет"
        case .overdue: return "Просроченных действий нет"
        case .done: return "Выполненных действий нет"
        }
    }

    private var emptyMessage: String {
        if !searchText.isEmpty { return "Попробуйте изменить запрос." }
        switch filter {
        case .open: return "Добавьте действие из встречи или вручную — оно появится здесь."
        case .all: return "Действия помогают не потерять договорённости после встреч."
        case .overdue: return "Сроки под контролем."
        case .done: return "Здесь появятся выполненные действия."
        }
    }
}
