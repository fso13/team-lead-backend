import SwiftUI

struct DashboardView: View {
    @EnvironmentObject private var store: AppStore

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Доброе утро"
        case 12..<18: return "Добрый день"
        default: return "Добрый вечер"
        }
    }

    private var eventsThisWeekCount: Int {
        let now = Date()
        let end = Calendar.current.date(byAdding: .day, value: 7, to: now) ?? now
        return store.upcomingEvents(limit: 100).filter { $0.date <= end }.count
    }

    private var featuredDefinitions: [MetricDefinition] {
        let preferred = ["deployment_frequency", "lead_time_changes", "change_failure_rate", "time_to_restore"]
        return preferred.compactMap { id in
            store.data.metricDefinitions.first { $0.id == id }
        }
    }

    private var topActions: [ActionItem] {
        store.openActions
            .sorted { lhs, rhs in
                if lhs.priority != rhs.priority {
                    return priorityIndex(lhs.priority) < priorityIndex(rhs.priority)
                }
                switch (lhs.dueDate, rhs.dueDate) {
                case let (l?, r?): return l < r
                case (nil, _?): return false
                case (_?, nil): return true
                default: return lhs.createdAt > rhs.createdAt
                }
            }
            .prefix(4)
            .map { $0 }
    }

    private var recentNotes: [Note] {
        store.data.notes.sorted { lhs, rhs in
            if lhs.isPinned != rhs.isPinned { return lhs.isPinned && !rhs.isPinned }
            return lhs.updatedAt > rhs.updatedAt
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                hero
                summaryRow
                eventAndActions
                metricsSection
                notesSection
            }
            .padding(26)
        }
    }

    private var hero: some View {
        ZStack(alignment: .leading) {
            LinearGradient(
                colors: [
                    Color(red: 0.06, green: 0.09, blue: 0.14),
                    Color(red: 0.17, green: 0.24, blue: 0.34),
                    Color(red: 0.24, green: 0.31, blue: 0.41)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(AppTheme.accent.opacity(0.25))
                .frame(width: 280, height: 280)
                .blur(radius: 36)
                .offset(x: 190, y: -150)

            Circle()
                .fill(Color.white.opacity(0.07))
                .frame(width: 190, height: 190)
                .offset(x: 500, y: 110)

            HStack(alignment: .top, spacing: 20) {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 6) {
                        Text("РАБОЧИЙ СТОЛ")
                            .font(.system(size: 10, weight: .bold))
                            .tracking(1.6)
                        Text("·")
                        Text(RUDate.longDay(Date()))
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(.white.opacity(0.75))

                    Text(greeting)
                        .font(.system(size: 35, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)

                    Text("Команда «\(store.displayTeamName)». Сначала люди и договорённости, потом цифры.")
                        .font(.system(size: 13))
                        .foregroundStyle(.white.opacity(0.78))
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        Button { store.newMeeting() } label: {
                            Label("Новая встреча", systemImage: "calendar")
                        }
                        .buttonStyle(HeroButtonStyle(emphasized: true))
                        Button { store.newOneOnOne() } label: {
                            Label("1-on-1", systemImage: "bubble.left.and.bubble.right")
                        }
                        .buttonStyle(HeroButtonStyle())
                        Button { store.newAction() } label: {
                            Label("Действие", systemImage: "checklist")
                        }
                        .buttonStyle(HeroButtonStyle())
                        Button { store.newNote() } label: {
                            Label("Заметка", systemImage: "note.text")
                        }
                        .buttonStyle(HeroButtonStyle())
                    }
                    .padding(.top, 4)
                }
                Spacer(minLength: 0)
            }
            .padding(26)
        }
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.15), radius: 16, x: 0, y: 8)
    }

    private var summaryRow: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 215), spacing: 16)], spacing: 16) {
            SummaryCard(
                icon: "person.3",
                title: "В команде",
                value: "\(store.activeMembers.count)",
                detail: store.activeMembers.isEmpty
                    ? "Добавьте участников"
                    : "\(store.data.members.count == store.activeMembers.count ? "активных" : "активных из \(store.data.members.count)")",
                tint: AppTheme.blue
            )
            SummaryCard(
                icon: "checklist",
                title: "Открытых действий",
                value: "\(store.openActions.count)",
                detail: store.overdueActionCount > 0
                    ? "\(store.overdueActionCount) просрочено"
                    : "сроки под контролем",
                tint: store.overdueActionCount > 0 ? AppTheme.red : AppTheme.accent
            )
            SummaryCard(
                icon: "calendar",
                title: "Событий на неделе",
                value: "\(eventsThisWeekCount)",
                detail: "встречи и 1-on-1",
                tint: AppTheme.teal
            )
        }
    }

    private var eventAndActions: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Label("Ближайшие события", systemImage: "calendar.badge.clock")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                    Spacer()
                    Text("Смотрите вперёд")
                        .font(.system(size: 10.5))
                        .foregroundStyle(.tertiary)
                }
                let events = store.upcomingEvents(limit: 5)
                if events.isEmpty {
                    Text("Пока ничего не запланировано")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 8)
                } else {
                    VStack(spacing: 0) {
                        ForEach(events) { event in
                            eventRow(event)
                            if event.id != events.last?.id {
                                Divider()
                            }
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .appCard(padding: 18)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("Открытые действия", systemImage: "checklist")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                    Spacer()
                    Button("Все действия") { store.section = .actions }
                        .buttonStyle(.link)
                        .font(.system(size: 11, weight: .semibold))
                }
                if topActions.isEmpty {
                    Text("Открытых действий нет")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .padding(.vertical, 8)
                } else {
                    ForEach(topActions) { action in
                        ActionRowView(
                            action: action,
                            source: actionSourceLabel(for: action, store: store),
                            onToggle: { store.toggleAction(action.id) },
                            onEdit: { store.editAction(action) }
                        )
                        if action.id != topActions.last?.id {
                            Divider()
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .appCard(padding: 18)
        }
    }

    private var metricsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Ключевые метрики", systemImage: "chart.xyaxis.line")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Spacer()
                Button("Все метрики") { store.section = .metrics }
                    .buttonStyle(.link)
                    .font(.system(size: 11, weight: .semibold))
            }
            if featuredDefinitions.isEmpty {
                Text("Метрики не настроены")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 185), spacing: 12)], spacing: 12) {
                    ForEach(featuredDefinitions) { definition in
                        MetricTile(
                            definition: definition,
                            entries: store.data.metricEntries.filter { $0.metricID == definition.id },
                            tint: definition.category.tint
                        )
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 18)
    }

    private var notesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Заметки", systemImage: "note.text")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                Spacer()
                Button("Все заметки") { store.section = .notes }
                    .buttonStyle(.link)
                    .font(.system(size: 11, weight: .semibold))
            }
            if recentNotes.isEmpty {
                Text("Заметок пока нет")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .padding(.vertical, 8)
            } else {
                ForEach(recentNotes.prefix(3)) { note in
                    Button {
                        store.editNote(note)
                    } label: {
                        HStack(spacing: 9) {
                            Image(systemName: note.isPinned ? "pin.fill" : "note.text")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(note.isPinned ? AppTheme.accent : .secondary)
                                .frame(width: 16)
                            VStack(alignment: .leading, spacing: 1) {
                                Text(note.title.isEmpty ? "Без названия" : note.title)
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundStyle(.primary)
                                    .lineLimit(1)
                                Text(note.folder)
                                    .font(.system(size: 10.5))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Text(RUDate.day(note.updatedAt))
                                .font(.system(size: 10.5))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.vertical, 6)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if note.id != recentNotes.prefix(3).last?.id {
                        Divider()
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 18)
    }

    private func eventRow(_ event: UpcomingEvent) -> some View {
        Button {
            switch event.kind {
            case .meeting:
                if let meetingID = event.meetingID,
                   let meeting = store.data.meetings.first(where: { $0.id == meetingID }) {
                    store.editMeeting(meeting)
                }
            case .oneOnOne:
                store.newOneOnOne(memberID: event.id)
            }
        } label: {
            HStack(spacing: 10) {
                if event.kind == .oneOnOne, let member = store.member(for: event.id) {
                    InitialsAvatar(
                        initials: member.initials,
                        imageData: member.avatarData,
                        color: event.color.color,
                        size: 34
                    )
                } else {
                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(event.color.color.opacity(0.12))
                        Image(systemName: event.icon)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(event.color.color)
                    }
                    .frame(width: 34, height: 34)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(event.title)
                        .font(.system(size: 12.5, weight: .semibold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                    Text(event.subtitle)
                        .font(.system(size: 10.5))
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Text(RUDate.dayTime(event.date))
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func priorityIndex(_ priority: ActionPriority) -> Int {
        switch priority {
        case .high: return 0
        case .medium: return 1
        case .low: return 2
        }
    }
}

struct SummaryCard: View {
    let icon: String
    let title: String
    let value: String
    let detail: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                Spacer()
            }
            Text(value)
                .font(.system(size: 29, weight: .bold, design: .rounded))
                .monospacedDigit()
            Text(detail)
                .font(.system(size: 10.5))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 16)
    }
}

struct HeroButtonStyle: ButtonStyle {
    var emphasized: Bool = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 11.5, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 7)
            .padding(.horizontal, 11)
            .background(
                emphasized ? AppTheme.accent : Color.white.opacity(0.13),
                in: Capsule()
            )
            .overlay(
                Capsule().strokeBorder(Color.white.opacity(emphasized ? 0 : 0.12), lineWidth: 1)
            )
            .opacity(configuration.isPressed ? 0.68 : 1)
    }
}
