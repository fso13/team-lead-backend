import SwiftUI

struct SearchView: View {
    @EnvironmentObject private var store: AppStore
    @State private var query = ""

    private var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var members: [TeamMember] {
        guard !trimmedQuery.isEmpty else { return [] }
        return store.data.members.filter { member in
            [member.name, member.role, member.level, member.email, member.notes]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    private var meetings: [Meeting] {
        guard !trimmedQuery.isEmpty else { return [] }
        return store.data.meetings.filter { meeting in
            let attendees = meeting.attendeeIDs.compactMap { store.member(for: $0)?.name }.joined(separator: " ")
            let template = MeetingTemplate.template(id: meeting.templateID)?.title ?? ""
            return [meeting.title, meeting.notes, meeting.decisions, meeting.externalAttendees, attendees, template]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    private var oneOnOnes: [OneOnOne] {
        guard !trimmedQuery.isEmpty else { return [] }
        return store.data.oneOnOnes.filter { record in
            let member = store.member(for: record.memberID)?.name ?? ""
            return [member, record.checkIn, record.progress, record.blockers, record.feedback, record.growth, record.agreements, record.nextSteps]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    private var actions: [ActionItem] {
        guard !trimmedQuery.isEmpty else { return [] }
        return store.data.actions.filter { action in
            [action.title, action.detail, action.owner]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    private var notes: [Note] {
        guard !trimmedQuery.isEmpty else { return [] }
        return store.data.notes.filter { note in
            [note.title, note.body, note.folder, note.tags.joined(separator: " ")]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    private var metrics: [MetricDefinition] {
        guard !trimmedQuery.isEmpty else { return [] }
        return store.data.metricDefinitions.filter { definition in
            [definition.name, definition.summary, definition.howToMeasure, definition.unit, definition.category.title]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    private var totalResults: Int {
        members.count + meetings.count + oneOnOnes.count + actions.count + notes.count + metrics.count
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(
                    title: "Поиск",
                    subtitle: "Все, что есть в приложении: люди, встречи, 1-on-1, действия, заметки и метрики."
                )

                SearchField(text: $query, placeholder: "Например: контракт, Иван, ретро, SLO")
                    .font(.system(size: 18))

                if trimmedQuery.isEmpty {
                    EmptyStateView(
                        icon: "magnifyingglass",
                        title: "Начните печатать",
                        message: "Поиск работает по названиям, заметкам, решениям, владельцам и тегам."
                    )
                    .appCard(padding: 20)
                } else if totalResults == 0 {
                    EmptyStateView(
                        icon: "magnifyingglass",
                        title: "Ничего не найдено",
                        message: "Попробуйте другое слово или проверьте раскладку клавиатуры."
                    )
                    .appCard(padding: 20)
                } else {
                    Text("Найдено: \(totalResults)")
                        .font(.system(size: 11.5, weight: .semibold))
                        .foregroundStyle(.secondary)

                    if !members.isEmpty {
                        resultSection("Команда", icon: "person.3", count: members.count) {
                            ForEach(members) { member in
                                resultRow(
                                    icon: "person",
                                    title: member.name,
                                    subtitle: [member.role, member.level].filter { !$0.isEmpty }.joined(separator: " · "),
                                    action: { store.editTeamMember(member) }
                                )
                            }
                        }
                    }

                    if !meetings.isEmpty {
                        resultSection("Встречи", icon: "calendar", count: meetings.count) {
                            ForEach(meetings) { meeting in
                                resultRow(
                                    icon: "calendar",
                                    title: meeting.title,
                                    subtitle: "\(RUDate.day(meeting.date)) · \(meeting.status.title)",
                                    action: { store.editMeeting(meeting) }
                                )
                            }
                        }
                    }

                    if !oneOnOnes.isEmpty {
                        resultSection("1-on-1", icon: "bubble.left.and.bubble.right", count: oneOnOnes.count) {
                            ForEach(oneOnOnes) { record in
                                resultRow(
                                    icon: "bubble.left.and.bubble.right",
                                    title: store.member(for: record.memberID)?.name ?? "1-on-1",
                                    subtitle: "\(RUDate.day(record.date)) · \(record.progress.isEmpty ? record.checkIn : record.progress)",
                                    action: { store.editOneOnOne(record) }
                                )
                            }
                        }
                    }

                    if !actions.isEmpty {
                        resultSection("Действия", icon: "checklist", count: actions.count) {
                            ForEach(actions) { action in
                                resultRow(
                                    icon: action.isDone ? "checkmark.circle" : "circle",
                                    title: action.title,
                                    subtitle: [action.owner, action.dueDate.map { RUDate.day($0) }].compactMap { $0 }.joined(separator: " · "),
                                    action: { store.editAction(action) }
                                )
                            }
                        }
                    }

                    if !notes.isEmpty {
                        resultSection("Заметки", icon: "note.text", count: notes.count) {
                            ForEach(notes) { note in
                                resultRow(
                                    icon: note.isPinned ? "pin" : "note.text",
                                    title: note.title,
                                    subtitle: [note.folder, RUDate.day(note.updatedAt)].filter { !$0.isEmpty }.joined(separator: " · "),
                                    action: { store.editNote(note) }
                                )
                            }
                        }
                    }

                    if !metrics.isEmpty {
                        resultSection("Метрики", icon: "chart.xyaxis.line", count: metrics.count) {
                            ForEach(metrics) { metric in
                                resultRow(
                                    icon: metric.category.icon,
                                    title: metric.name,
                                    subtitle: "\(metric.category.title) · \(metric.unit)",
                                    action: { store.editMetricDefinition(metric) }
                                )
                            }
                        }
                    }
                }
            }
            .padding(26)
        }
    }

    private func resultSection<Content: View>(_ title: String, icon: String, count: Int, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 7) {
                Image(systemName: icon)
                    .foregroundStyle(AppTheme.accent)
                Text(title)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                Text("\(count)")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.secondary)
            }
            VStack(spacing: 0) {
                content()
            }
            .appCard(padding: 8)
        }
    }

    private func resultRow(icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(AppTheme.slate)
                    .frame(width: 19)
                    .padding(.top, 1)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title.isEmpty ? "Без названия" : title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.primary)
                    if !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                            .multilineTextAlignment(.leading)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 9)
            .padding(.horizontal, 6)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
