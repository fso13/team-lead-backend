import Foundation
import Combine
import AppKit
import UniformTypeIdentifiers

@MainActor
final class AppStore: ObservableObject {
    @Published var data: AppData {
        didSet { save() }
    }
    @Published var section: AppSection? = .dashboard
    @Published var editor: EditorRoute?
    @Published var calendarAlert: CalendarAlert?
    @Published var exportAlert: ExportAlert?

    private var pendingCalendarMeetingIDs = Set<UUID>()

    let fileURL: URL

    private static let encoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    private static let decoder: JSONDecoder = {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return decoder
    }()

    init(fileURL: URL? = nil) {
        let resolvedURL: URL
        if let fileURL {
            resolvedURL = fileURL
        } else {
            let fileManager = FileManager.default
            let supportDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
            let directory = supportDirectory.appendingPathComponent("TeamLeadDesk", isDirectory: true)
            resolvedURL = directory.appendingPathComponent("data.json")
        }
        self.fileURL = resolvedURL

        if let raw = try? Data(contentsOf: resolvedURL),
           let decoded = try? Self.decoder.decode(AppData.self, from: raw) {
            let merged = Self.mergingBuiltIns(into: decoded)
            self.data = merged
            if merged.metricDefinitions.count != decoded.metricDefinitions.count {
                self.save()
            }
        } else {
            self.data = SampleData.make()
            self.save()
        }
    }

    private static func mergingBuiltIns(into data: AppData) -> AppData {
        var merged = data
        let existingIDs = Set(merged.metricDefinitions.map(\.id))
        for definition in MetricDefinition.builtIns where !existingIDs.contains(definition.id) {
            merged.metricDefinitions.append(definition)
        }
        return merged
    }

    // MARK: - Persistence

    func save() {
        do {
            let directory = fileURL.deletingLastPathComponent()
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            let raw = try Self.encoder.encode(data)
            try raw.write(to: fileURL, options: [.atomic])
        } catch {
            NSLog("TeamLeadDesk: не удалось сохранить данные: \(error.localizedDescription)")
        }
    }

    func exportData(to url: URL) throws {
        try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let raw = try Self.encoder.encode(data)
        try raw.write(to: url, options: [.atomic])
    }

    func importData(from url: URL) throws {
        let raw = try Data(contentsOf: url)
        let decoded = try Self.decoder.decode(AppData.self, from: raw)
        self.data = Self.mergingBuiltIns(into: decoded)
    }

    // MARK: - Report export

    func exportMarkdown(_ document: ExportDocument) {
        export(document, format: .markdown)
    }

    func exportPDF(_ document: ExportDocument) {
        export(document, format: .pdf)
    }

    private func export(_ document: ExportDocument, format: ExportFormat) {
        guard let url = exportDestination(for: document, format: format) else { return }
        do {
            let data: Data
            switch format {
            case .markdown:
                data = Data(ExportService.markdown(document).utf8)
            case .pdf:
                data = try PDFRenderer().render(document)
            }
            try data.write(to: url, options: .atomic)
            exportAlert = ExportAlert(
                title: "\(format.title)-файл сохранён",
                message: "Файл: \(url.path)",
                revealURL: url
            )
        } catch {
            exportAlert = ExportAlert(
                title: "Не удалось экспортировать \(format.title)",
                message: error.localizedDescription,
                revealURL: nil
            )
        }
    }

    private func exportDestination(for document: ExportDocument, format: ExportFormat) -> URL? {
        let panel = NSSavePanel()
        panel.title = "Экспорт в \(format.title)"
        panel.nameFieldStringValue = ExportService.suggestedFilename(for: document, format: format)
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false
        switch format {
        case .markdown:
            panel.allowedContentTypes = [UTType(filenameExtension: "md") ?? .plainText]
        case .pdf:
            panel.allowedContentTypes = [.pdf]
        }
        return panel.runModal() == .OK ? panel.url : nil
    }

    func resetToSample() {
        data = SampleData.make()
    }

    func clearAll() {
        data = SampleData.empty(teamName: "Моя команда")
    }

    // MARK: - Editors

    func newTeamMember() {
        editor = EditorRoute(kind: .teamMember(nil))
    }

    func editTeamMember(_ member: TeamMember) {
        editor = EditorRoute(kind: .teamMember(member))
    }

    func newOneOnOne(memberID: UUID? = nil) {
        let defaultMemberID = memberID ?? activeMembers.first?.id
        editor = EditorRoute(kind: .oneOnOne(nil, memberID: defaultMemberID))
    }

    func editOneOnOne(_ record: OneOnOne) {
        editor = EditorRoute(kind: .oneOnOne(record, memberID: nil))
    }

    func newMeeting(templateID: String? = nil) {
        editor = EditorRoute(kind: .meeting(nil, templateID: templateID))
    }

    func editMeeting(_ meeting: Meeting) {
        editor = EditorRoute(kind: .meeting(meeting, templateID: nil))
    }

    func newAction(meetingID: UUID? = nil, oneOnOneID: UUID? = nil) {
        editor = EditorRoute(kind: .action(nil, meetingID: meetingID, oneOnOneID: oneOnOneID))
    }

    func editAction(_ action: ActionItem) {
        editor = EditorRoute(kind: .action(action, meetingID: nil, oneOnOneID: nil))
    }

    func newNote(template: NoteTemplate? = nil) {
        if let template {
            let note = Note(title: template.title, body: template.body, folder: template.folder)
            editor = EditorRoute(kind: .note(note))
        } else {
            editor = EditorRoute(kind: .note(nil))
        }
    }

    func editNote(_ note: Note) {
        editor = EditorRoute(kind: .note(note))
    }

    func newMetricDefinition() {
        editor = EditorRoute(kind: .metricDefinition(nil))
    }

    func editMetricDefinition(_ definition: MetricDefinition) {
        editor = EditorRoute(kind: .metricDefinition(definition))
    }

    func newMetricEntry(for definition: MetricDefinition) {
        editor = EditorRoute(kind: .metricEntry(definition))
    }

    // MARK: - Team members

    func saveTeamMember(_ member: TeamMember) {
        if let index = data.members.firstIndex(where: { $0.id == member.id }) {
            let oldName = data.members[index].name
            data.members[index] = member
            if oldName != member.name {
                for actionIndex in data.actions.indices where data.actions[actionIndex].owner == oldName {
                    data.actions[actionIndex].owner = member.name
                }
            }
        } else {
            data.members.append(member)
        }
    }

    func deleteTeamMember(_ id: UUID) {
        let removedOneOnOneIDs = Set(data.oneOnOnes.filter { $0.memberID == id }.map(\.id))
        data.members.removeAll { $0.id == id }
        data.oneOnOnes.removeAll { $0.memberID == id }
        for index in data.meetings.indices {
            data.meetings[index].attendeeIDs.removeAll { $0 == id }
        }
        for index in data.actions.indices {
            if let oneOnOneID = data.actions[index].oneOnOneID, removedOneOnOneIDs.contains(oneOnOneID) {
                data.actions[index].oneOnOneID = nil
            }
        }
    }

    // MARK: - One-on-ones

    func saveOneOnOne(_ record: OneOnOne) {
        var record = record
        record.updatedAt = Date()
        if let index = data.oneOnOnes.firstIndex(where: { $0.id == record.id }) {
            data.oneOnOnes[index] = record
        } else {
            data.oneOnOnes.append(record)
        }
    }

    func deleteOneOnOne(_ id: UUID) {
        data.oneOnOnes.removeAll { $0.id == id }
        for index in data.actions.indices where data.actions[index].oneOnOneID == id {
            data.actions[index].oneOnOneID = nil
        }
    }

    // MARK: - Meetings

    func saveMeeting(_ meeting: Meeting) {
        var meeting = meeting
        meeting.updatedAt = Date()
        if let index = data.meetings.firstIndex(where: { $0.id == meeting.id }) {
            data.meetings[index] = meeting
        } else {
            data.meetings.append(meeting)
        }
        scheduleCalendarCreationIfNeeded(for: meeting.id)
    }

    private func scheduleCalendarCreationIfNeeded(for meetingID: UUID) {
        guard CalendarPreferences.isEnabled,
              let meeting = data.meetings.first(where: { $0.id == meetingID }),
              meeting.status == .planned,
              meeting.calendarEventUID == nil,
              !pendingCalendarMeetingIDs.contains(meetingID) else {
            return
        }

        pendingCalendarMeetingIDs.insert(meetingID)
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 250_000_000)
            self.createCalendarEventIfNeeded(for: meetingID)
            self.pendingCalendarMeetingIDs.remove(meetingID)
        }
    }

    private func createCalendarEventIfNeeded(for meetingID: UUID) {
        guard CalendarPreferences.isEnabled,
              let index = data.meetings.firstIndex(where: { $0.id == meetingID }),
              data.meetings[index].status == .planned,
              data.meetings[index].calendarEventUID == nil else {
            return
        }

        let meeting = data.meetings[index]
        do {
            let service = CalendarService.shared
            let calendars = try service.fetchCalendars().filter(\.writable)
            guard let calendar = calendars.first(where: { $0.id == CalendarPreferences.calendarID }) ?? calendars.first else {
                throw CalendarServiceError.noWritableCalendars
            }
            if calendar.id != CalendarPreferences.calendarID || calendar.name != CalendarPreferences.calendarName {
                CalendarPreferences.save(calendar: calendar)
            }

            let emails = calendarInviteeEmails(for: meeting)
            let notes = calendarEventNotes(for: meeting)
            let result = try service.createEvent(
                for: meeting,
                calendarID: calendar.id,
                notes: notes,
                attendeeEmails: emails
            )

            var updated = data.meetings[index]
            updated.calendarEventUID = result.eventUID
            updated.calendarEventCalendarID = calendar.id
            data.meetings[index] = updated

            if let inviteError = result.inviteError {
                calendarAlert = CalendarAlert(
                    title: "Событие создано, но приглашения не отправлены",
                    message: inviteError,
                    openAutomationSettings: false
                )
            }
        } catch {
            let automationDenied: Bool
            if case CalendarServiceError.automationDenied = error {
                automationDenied = true
            } else {
                automationDenied = false
            }
            calendarAlert = CalendarAlert(
                title: automationDenied ? "Нет доступа к Apple Calendar" : "Не удалось создать событие в календаре",
                message: error.localizedDescription,
                openAutomationSettings: automationDenied
            )
        }
    }

    private func calendarInviteeEmails(for meeting: Meeting) -> [String] {
        guard CalendarPreferences.inviteAttendees else { return [] }

        var result: [String] = []
        var seen = Set<String>()

        func appendIfValid(_ rawEmail: String) {
            let email = rawEmail.trimmingCharacters(in: .whitespacesAndNewlines)
            guard CalendarService.isValidEmail(email) else { return }
            let key = email.lowercased()
            guard !seen.contains(key) else { return }
            seen.insert(key)
            result.append(email)
        }

        for memberID in meeting.attendeeIDs {
            if let member = member(for: memberID) {
                appendIfValid(member.email)
            }
        }

        for email in CalendarService.extractEmails(from: meeting.externalAttendees) {
            appendIfValid(email)
        }

        return result
    }

    private func calendarEventNotes(for meeting: Meeting) -> String {
        var parts: [String] = []
        let notes = meeting.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let decisions = meeting.decisions.trimmingCharacters(in: .whitespacesAndNewlines)
        let external = meeting.externalAttendees.trimmingCharacters(in: .whitespacesAndNewlines)

        if !notes.isEmpty {
            parts.append(notes)
        }
        if !decisions.isEmpty {
            parts.append("Решения:\n\(decisions)")
        }

        let teamMembers = meeting.attendeeIDs.compactMap { member(for: $0) }
        if !teamMembers.isEmpty {
            let lines = teamMembers.map { member -> String in
                let email = member.email.trimmingCharacters(in: .whitespacesAndNewlines)
                return email.isEmpty ? member.name : "\(member.name) <\(email)>"
            }
            parts.append("Участники из команды:\n" + lines.joined(separator: ", "))
        }

        if !external.isEmpty {
            parts.append("Другие участники:\n\(external)")
        }

        return parts.joined(separator: "\n\n")
    }

    func deleteMeeting(_ id: UUID) {
        data.meetings.removeAll { $0.id == id }
        for index in data.actions.indices where data.actions[index].meetingID == id {
            data.actions[index].meetingID = nil
        }
    }

    // MARK: - Actions

    func saveAction(_ action: ActionItem) {
        if let index = data.actions.firstIndex(where: { $0.id == action.id }) {
            data.actions[index] = action
        } else {
            data.actions.append(action)
        }
    }

    func toggleAction(_ id: UUID) {
        guard let index = data.actions.firstIndex(where: { $0.id == id }) else { return }
        var action = data.actions[index]
        action.isDone.toggle()
        action.completedAt = action.isDone ? Date() : nil
        data.actions[index] = action
    }

    func deleteAction(_ id: UUID) {
        data.actions.removeAll { $0.id == id }
    }

    // MARK: - Metrics

    func saveMetricDefinition(_ definition: MetricDefinition) {
        if let index = data.metricDefinitions.firstIndex(where: { $0.id == definition.id }) {
            data.metricDefinitions[index] = definition
        } else {
            data.metricDefinitions.append(definition)
        }
    }

    func deleteMetricDefinition(_ id: String) {
        data.metricDefinitions.removeAll { $0.id == id }
        data.metricEntries.removeAll { $0.metricID == id }
    }

    func addMetricEntry(_ entry: MetricEntry) {
        if let index = data.metricEntries.firstIndex(where: { $0.id == entry.id }) {
            data.metricEntries[index] = entry
        } else {
            data.metricEntries.append(entry)
        }
    }

    func deleteMetricEntry(_ id: UUID) {
        data.metricEntries.removeAll { $0.id == id }
    }

    // MARK: - Notes

    func saveNote(_ note: Note) {
        var note = note
        note.updatedAt = Date()
        if let index = data.notes.firstIndex(where: { $0.id == note.id }) {
            data.notes[index] = note
        } else {
            data.notes.append(note)
        }
    }

    func deleteNote(_ id: UUID) {
        data.notes.removeAll { $0.id == id }
    }

    func toggleNotePinned(_ id: UUID) {
        guard let index = data.notes.firstIndex(where: { $0.id == id }) else { return }
        data.notes[index].isPinned.toggle()
    }

    // MARK: - Helpers

    func member(for id: UUID) -> TeamMember? {
        data.members.first { $0.id == id }
    }

    var activeMembers: [TeamMember] {
        data.members.filter(\.isActive).sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    var displayTeamName: String {
        let trimmed = data.teamName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Моя команда" : trimmed
    }

    var openActions: [ActionItem] {
        data.actions.filter { !$0.isDone }
    }

    var overdueActionCount: Int {
        let today = Calendar.current.startOfDay(for: Date())
        return data.actions.filter { action in
            guard !action.isDone, let dueDate = action.dueDate else { return false }
            return Calendar.current.startOfDay(for: dueDate) < today
        }.count
    }

    func latestOneOnOne(for memberID: UUID) -> OneOnOne? {
        data.oneOnOnes
            .filter { $0.memberID == memberID }
            .sorted { $0.date > $1.date }
            .first
    }

    func latestMetricEntry(for metricID: String) -> MetricEntry? {
        data.metricEntries
            .filter { $0.metricID == metricID }
            .sorted { $0.date > $1.date }
            .first
    }

    func upcomingEvents(limit: Int = 4) -> [UpcomingEvent] {
        let now = Date()
        var events: [UpcomingEvent] = []

        for meeting in data.meetings where meeting.status == .planned && meeting.date >= now {
            events.append(
                UpcomingEvent(
                    id: meeting.id,
                    date: meeting.date,
                    title: meeting.title,
                    subtitle: MeetingTemplate.template(id: meeting.templateID)?.title ?? "Встреча",
                    icon: MeetingTemplate.template(id: meeting.templateID)?.icon ?? "calendar",
                    kind: .meeting,
                    color: .orange,
                    meetingID: meeting.id
                )
            )
        }

        for member in data.members {
            guard let latest = latestOneOnOne(for: member.id),
                  let next = latest.followUpDate,
                  next >= now else { continue }
            events.append(
                UpcomingEvent(
                    id: member.id,
                    date: next,
                    title: "1-on-1 с \(member.name)",
                    subtitle: "Следующая встреча",
                    icon: "bubble.left.and.bubble.right",
                    kind: .oneOnOne,
                    color: .blue,
                    meetingID: nil
                )
            )
        }

        return Array(events.sorted { $0.date < $1.date }.prefix(limit))
    }
}

struct UpcomingEvent: Identifiable {
    enum Kind {
        case meeting
        case oneOnOne
    }

    let id: UUID
    let date: Date
    let title: String
    let subtitle: String
    let icon: String
    let kind: Kind
    let color: Accent
    let meetingID: UUID?

    enum Accent {
        case orange
        case blue
        case teal
        case gray
    }
}


struct CalendarAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let openAutomationSettings: Bool
}

struct ExportAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let revealURL: URL?
}
