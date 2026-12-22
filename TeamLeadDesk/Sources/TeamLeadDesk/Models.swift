import Foundation

struct AppData: Codable {
    var schemaVersion: Int = 1
    var teamName: String
    var members: [TeamMember]
    var oneOnOnes: [OneOnOne]
    var meetings: [Meeting]
    var actions: [ActionItem]
    var metricDefinitions: [MetricDefinition]
    var metricEntries: [MetricEntry]
    var notes: [Note]
}

struct TeamMember: Codable, Identifiable, Hashable {
    var id: UUID
    var name: String
    var role: String
    var level: String
    var email: String
    var avatarData: Data?
    var joinedAt: Date
    var notes: String
    var isActive: Bool

    init(
        id: UUID = UUID(),
        name: String = "",
        role: String = "",
        level: String = "Средний",
        email: String = "",
        avatarData: Data? = nil,
        joinedAt: Date = Date(),
        notes: String = "",
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.role = role
        self.level = level
        self.email = email
        self.avatarData = avatarData
        self.joinedAt = joinedAt
        self.notes = notes
        self.isActive = isActive
    }

    var initials: String {
        let letters = name
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
        return letters.isEmpty ? "?" : String(letters).uppercased()
    }
}

struct OneOnOne: Codable, Identifiable, Hashable {
    var id: UUID
    var memberID: UUID
    var date: Date
    var durationMinutes: Int
    var mood: Int
    var checkIn: String
    var progress: String
    var blockers: String
    var feedback: String
    var growth: String
    var agreements: String
    var nextSteps: String
    var followUpDate: Date?
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        memberID: UUID,
        date: Date = Date(),
        durationMinutes: Int = 45,
        mood: Int = 3,
        checkIn: String = "",
        progress: String = "",
        blockers: String = "",
        feedback: String = "",
        growth: String = "",
        agreements: String = "",
        nextSteps: String = "",
        followUpDate: Date? = nil,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.memberID = memberID
        self.date = date
        self.durationMinutes = durationMinutes
        self.mood = mood
        self.checkIn = checkIn
        self.progress = progress
        self.blockers = blockers
        self.feedback = feedback
        self.growth = growth
        self.agreements = agreements
        self.nextSteps = nextSteps
        self.followUpDate = followUpDate
        self.updatedAt = updatedAt
    }
}

enum MeetingStatus: String, Codable, CaseIterable, Identifiable {
    case planned
    case done
    case cancelled

    var id: String { rawValue }

    var title: String {
        switch self {
        case .planned: return "Запланирована"
        case .done: return "Проведена"
        case .cancelled: return "Отменена"
        }
    }
}

struct Meeting: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var templateID: String
    var date: Date
    var durationMinutes: Int
    var attendeeIDs: [UUID]
    var externalAttendees: String
    var notes: String
    var decisions: String
    var status: MeetingStatus
    var calendarEventUID: String?
    var calendarEventCalendarID: String?
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String = "",
        templateID: String = MeetingTemplate.defaultTemplate.id,
        date: Date = Date(),
        durationMinutes: Int = 60,
        attendeeIDs: [UUID] = [],
        externalAttendees: String = "",
        notes: String = "",
        decisions: String = "",
        status: MeetingStatus = .planned,
        calendarEventUID: String? = nil,
        calendarEventCalendarID: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.templateID = templateID
        self.date = date
        self.durationMinutes = durationMinutes
        self.attendeeIDs = attendeeIDs
        self.externalAttendees = externalAttendees
        self.notes = notes
        self.decisions = decisions
        self.status = status
        self.calendarEventUID = calendarEventUID
        self.calendarEventCalendarID = calendarEventCalendarID
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum ActionPriority: String, Codable, CaseIterable, Identifiable {
    case low
    case medium
    case high

    var id: String { rawValue }

    var title: String {
        switch self {
        case .low: return "Низкий"
        case .medium: return "Средний"
        case .high: return "Высокий"
        }
    }
}

struct ActionItem: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var detail: String
    var owner: String
    var dueDate: Date?
    var priority: ActionPriority
    var isDone: Bool
    var completedAt: Date?
    var createdAt: Date
    var meetingID: UUID?
    var oneOnOneID: UUID?

    init(
        id: UUID = UUID(),
        title: String = "",
        detail: String = "",
        owner: String = "",
        dueDate: Date? = nil,
        priority: ActionPriority = .medium,
        isDone: Bool = false,
        completedAt: Date? = nil,
        createdAt: Date = Date(),
        meetingID: UUID? = nil,
        oneOnOneID: UUID? = nil
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.owner = owner
        self.dueDate = dueDate
        self.priority = priority
        self.isDone = isDone
        self.completedAt = completedAt
        self.createdAt = createdAt
        self.meetingID = meetingID
        self.oneOnOneID = oneOnOneID
    }
}

enum MetricCategory: String, Codable, CaseIterable, Identifiable {
    case delivery
    case flow
    case quality
    case team

    var id: String { rawValue }

    var title: String {
        switch self {
        case .delivery: return "Доставка"
        case .flow: return "Поток"
        case .quality: return "Качество"
        case .team: return "Команда"
        }
    }

    var icon: String {
        switch self {
        case .delivery: return "paperplane"
        case .flow: return "arrow.triangle.branch"
        case .quality: return "checkmark.shield"
        case .team: return "person.3"
        }
    }
}

struct MetricDefinition: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var unit: String
    var category: MetricCategory
    var summary: String
    var howToMeasure: String
    var target: String
    var isBuiltIn: Bool

    init(
        id: String = UUID().uuidString,
        name: String = "",
        unit: String = "",
        category: MetricCategory = .delivery,
        summary: String = "",
        howToMeasure: String = "",
        target: String = "",
        isBuiltIn: Bool = false
    ) {
        self.id = id
        self.name = name
        self.unit = unit
        self.category = category
        self.summary = summary
        self.howToMeasure = howToMeasure
        self.target = target
        self.isBuiltIn = isBuiltIn
    }
}

struct MetricEntry: Codable, Identifiable, Hashable {
    var id: UUID
    var metricID: String
    var date: Date
    var value: Double
    var note: String

    init(
        id: UUID = UUID(),
        metricID: String,
        date: Date = Date(),
        value: Double = 0,
        note: String = ""
    ) {
        self.id = id
        self.metricID = metricID
        self.date = date
        self.value = value
        self.note = note
    }
}

struct Note: Codable, Identifiable, Hashable {
    var id: UUID
    var title: String
    var body: String
    var folder: String
    var tags: [String]
    var isPinned: Bool
    var createdAt: Date
    var updatedAt: Date

    init(
        id: UUID = UUID(),
        title: String = "",
        body: String = "",
        folder: String = "Заметки",
        tags: [String] = [],
        isPinned: Bool = false,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.folder = folder
        self.tags = tags
        self.isPinned = isPinned
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

enum AppSection: String, CaseIterable, Identifiable, Hashable {
    case dashboard
    case team
    case oneOnOnes
    case meetings
    case actions
    case metrics
    case notes
    case templates
    case search

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dashboard: return "Обзор"
        case .team: return "Команда"
        case .oneOnOnes: return "1-on-1"
        case .meetings: return "Встречи"
        case .actions: return "Действия"
        case .metrics: return "Метрики"
        case .notes: return "Заметки"
        case .templates: return "Шаблоны"
        case .search: return "Поиск"
        }
    }

    var icon: String {
        switch self {
        case .dashboard: return "rectangle.grid.2x2"
        case .team: return "person.3"
        case .oneOnOnes: return "bubble.left.and.bubble.right"
        case .meetings: return "calendar"
        case .actions: return "checklist"
        case .metrics: return "chart.xyaxis.line"
        case .notes: return "note.text"
        case .templates: return "square.grid.2x2"
        case .search: return "magnifyingglass"
        }
    }
}

struct EditorRoute: Identifiable {
    let id = UUID()
    let kind: Kind

    enum Kind {
        case teamMember(TeamMember?)
        case oneOnOne(OneOnOne?, memberID: UUID?)
        case meeting(Meeting?, templateID: String?)
        case action(ActionItem?, meetingID: UUID?, oneOnOneID: UUID?)
        case note(Note?)
        case metricDefinition(MetricDefinition?)
        case metricEntry(MetricDefinition)
    }
}
