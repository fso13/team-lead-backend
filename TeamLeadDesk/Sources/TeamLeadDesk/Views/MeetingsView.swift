import SwiftUI

struct MeetingsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var searchText = ""
    @State private var filter: Filter = .all

    enum Filter: String, CaseIterable, Identifiable {
        case all
        case planned
        case done
        case cancelled

        var id: String { rawValue }

        var title: String {
            switch self {
            case .all: return "Все"
            case .planned: return "Планы"
            case .done: return "Прошли"
            case .cancelled: return "Отменены"
            }
        }
    }

    private var filteredMeetings: [Meeting] {
        store.data.meetings.filter { meeting in
            switch filter {
            case .all: break
            case .planned: guard meeting.status == .planned else { return false }
            case .done: guard meeting.status == .done else { return false }
            case .cancelled: guard meeting.status == .cancelled else { return false }
            }
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
            let attendeeNames = meeting.attendeeIDs.compactMap { store.member(for: $0)?.name }.joined(separator: " ")
            return [meeting.title, meeting.notes, meeting.decisions, meeting.externalAttendees, attendeeNames]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(searchText)
        }
    }

    private var upcoming: [Meeting] {
        let now = Date()
        return filteredMeetings
            .filter { $0.status == .planned && $0.date >= now }
            .sorted { $0.date < $1.date }
    }

    private var archive: [Meeting] {
        let now = Date()
        return filteredMeetings
            .filter { !($0.status == .planned && $0.date >= now) }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(
                    title: "Встречи",
                    subtitle: "Шаблоны, повестка, решения и следующие шаги. Встреча не заканчивается, пока у действий нет владельцев."
                ) {
                    HStack(spacing: 8) {
                        ExportMenuButton(
                            document: {
                                ExportService.meetingsDocument(filteredMeetings, store: store)
                            },
                            isEnabled: !filteredMeetings.isEmpty
                        )

                        Button {
                            store.newMeeting()
                        } label: {
                            Label("Новая встреча", systemImage: "plus")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .tint(AppTheme.accent)
                    }
                }

                HStack(spacing: 12) {
                    SearchField(text: $searchText, placeholder: "Название, заметки, участники")
                    Picker("Фильтр", selection: $filter) {
                        ForEach(Filter.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)
                    .labelsHidden()
                    .frame(width: 330)
                }

                if filteredMeetings.isEmpty {
                    EmptyStateView(
                        icon: "calendar",
                        title: searchText.isEmpty ? "Встреч пока нет" : "Ничего не найдено",
                        message: searchText.isEmpty
                            ? "Создайте встречу из шаблона: planning, ретро, 1-on-1, постмортем и другие."
                            : "Попробуйте изменить запрос или фильтр.",
                        actionTitle: searchText.isEmpty && filter == .all ? "Новая встреча" : nil,
                        action: searchText.isEmpty && filter == .all ? { store.newMeeting() } : nil
                    )
                    .appCard(padding: 20)
                } else {
                    if !upcoming.isEmpty {
                        sectionHeader("Впереди", count: upcoming.count)
                        LazyVStack(spacing: 14) {
                            ForEach(upcoming) { meeting in
                                meetingCard(meeting)
                            }
                        }
                    }
                    if !archive.isEmpty {
                        sectionHeader("Архив", count: archive.count)
                        LazyVStack(spacing: 14) {
                            ForEach(archive) { meeting in
                                meetingCard(meeting)
                            }
                        }
                    }
                }
            }
            .padding(26)
        }
    }

    private func sectionHeader(_ title: String, count: Int) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .bold, design: .rounded))
            Text("\(count)")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.top, 4)
    }

    private func meetingCard(_ meeting: Meeting) -> some View {
        let template = MeetingTemplate.template(id: meeting.templateID)
        let attendeeNames = meeting.attendeeIDs.compactMap { store.member(for: $0)?.name }
        let linkedActions = store.data.actions.filter { $0.meetingID == meeting.id }

        return VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(meeting.status.tint.opacity(0.12))
                    Image(systemName: template?.icon ?? "calendar")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(meeting.status.tint)
                }
                .frame(width: 40, height: 40)

                VStack(alignment: .leading, spacing: 4) {
                    Text(meeting.title.isEmpty ? "Без названия" : meeting.title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.leading)
                    HStack(spacing: 6) {
                        StatusPill(text: meeting.status.title, tint: meeting.status.tint, systemImage: meeting.status.icon)
                        if let template {
                            TagChip(text: template.title, tint: AppTheme.slate)
                        }
                        if meeting.calendarEventUID != nil {
                            StatusPill(text: "В календаре", tint: AppTheme.green, systemImage: "calendar")
                        }
                    }
                }
                Spacer(minLength: 4)
                Text(RUDate.dayTime(meeting.date))
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
            }

            HStack(spacing: 16) {
                Label("\(meeting.durationMinutes) мин", systemImage: "clock")
                if !attendeeNames.isEmpty {
                    Label(attendeeNames.joined(separator: ", "), systemImage: "person.3")
                        .lineLimit(1)
                }
                if !meeting.externalAttendees.isEmpty {
                    Label(meeting.externalAttendees, systemImage: "person.2")
                        .lineLimit(1)
                }
            }
            .font(.system(size: 11.5))
            .foregroundStyle(.secondary)

            if !meeting.notes.isEmpty {
                Text(meeting.notes)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }
            if !meeting.decisions.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "checkmark.seal")
                        .font(.system(size: 10))
                        .foregroundStyle(AppTheme.green)
                        .padding(.top, 2)
                    Text("Решение: \(meeting.decisions)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }

            HStack(spacing: 8) {
                Button {
                    store.editMeeting(meeting)
                } label: {
                    Label("Открыть", systemImage: "pencil")
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.accent)

                Button {
                    store.newAction(meetingID: meeting.id)
                } label: {
                    Label("Добавить действие", systemImage: "plus")
                }
                .buttonStyle(.bordered)
                .tint(.secondary)

                if !linkedActions.isEmpty {
                    Label("действий: \(linkedActions.count)", systemImage: "checklist")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 16)
        .contextMenu {
            Button("Редактировать") { store.editMeeting(meeting) }
            Button("Добавить действие") { store.newAction(meetingID: meeting.id) }
            Divider()
            Menu("Экспортировать") {
                Button("Markdown (.md)") {
                    store.exportMarkdown(ExportService.meetingDocument(meeting, store: store))
                }
                Button("PDF (.pdf)") {
                    store.exportPDF(ExportService.meetingDocument(meeting, store: store))
                }
            }
        }
    }
}
