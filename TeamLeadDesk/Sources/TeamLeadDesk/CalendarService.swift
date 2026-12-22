import Foundation
import AppKit

enum CalendarPreferences {
    static let enabledKey = "calendarIntegrationEnabled"
    static let inviteKey = "calendarInviteAttendees"
    static let calendarIDKey = "calendarIdentifier"
    static let calendarNameKey = "calendarName"

    static var isEnabled: Bool {
        UserDefaults.standard.object(forKey: enabledKey) as? Bool ?? true
    }

    static var inviteAttendees: Bool {
        UserDefaults.standard.object(forKey: inviteKey) as? Bool ?? true
    }

    static var calendarID: String {
        UserDefaults.standard.string(forKey: calendarIDKey) ?? ""
    }

    static var calendarName: String {
        UserDefaults.standard.string(forKey: calendarNameKey) ?? ""
    }

    static func save(calendar: CalendarDescriptor) {
        UserDefaults.standard.set(calendar.id, forKey: calendarIDKey)
        UserDefaults.standard.set(calendar.name, forKey: calendarNameKey)
    }
}

struct CalendarDescriptor: Identifiable, Hashable {
    let id: String
    let name: String
    let writable: Bool
}

struct CalendarCreationResult {
    let eventUID: String
    let calendarID: String
    let invitedCount: Int
    let inviteError: String?
}

enum CalendarServiceError: LocalizedError {
    case automationDenied
    case noWritableCalendars
    case eventNotFound
    case ambiguousEvent
    case invalidResponse(String)
    case appleScriptFailed(String)

    var errorDescription: String? {
        switch self {
        case .automationDenied:
            return "Нет разрешения на управление Apple Calendar. Откройте «Системные настройки → Конфиденциальность и безопасность → Автоматизация» и разрешите приложению доступ к Calendar."
        case .noWritableCalendars:
            return "В Apple Calendar не найдено ни одного доступного для записи календаря. Создайте календарь или проверьте доступ."
        case .eventNotFound:
            return "Событие было создано, но Calendar не смог найти его для добавления участников."
        case .ambiguousEvent:
            return "Calendar нашёл несколько подходящих событий и не стал выбирать одно наугад."
        case .invalidResponse(let response):
            return "Calendar вернул неожиданный ответ: \(response)"
        case .appleScriptFailed(let message):
            return "Calendar вернул ошибку: \(message)"
        }
    }
}

struct CalendarService {
    static let shared = CalendarService()

    func fetchCalendars() throws -> [CalendarDescriptor] {
        Self.parseCalendars(try run(Self.calendarsScript()))
    }

    static func parseCalendars(_ output: String) -> [CalendarDescriptor] {
        var calendars: [CalendarDescriptor] = []
        output.enumerateLines { line, _ in
            let parts = line.components(separatedBy: "|")
            guard parts.count >= 3, !parts[0].isEmpty else { return }
            let id = parts[0]
            let writable = parts.last?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == "true"
            let name = parts.dropFirst().dropLast().joined(separator: "|")
            calendars.append(CalendarDescriptor(id: id, name: name, writable: writable))
        }
        return calendars.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }

    func createEvent(
        for meeting: Meeting,
        calendarID: String,
        notes: String,
        attendeeEmails: [String]
    ) throws -> CalendarCreationResult {
        let marker = Self.markerURL(for: meeting.id)
        let script = Self.createEventScript(
            meeting: meeting,
            calendarID: calendarID,
            notes: notes,
            marker: marker
        )
        let eventUID = try run(script).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !eventUID.isEmpty else {
            throw CalendarServiceError.invalidResponse("пустой идентификатор события")
        }

        var invitedCount = 0
        var inviteError: String?

        if !attendeeEmails.isEmpty {
            do {
                let attendeeScript = Self.attendeesScript(
                    calendarID: calendarID,
                    eventUID: eventUID,
                    marker: marker,
                    attendeeEmails: attendeeEmails
                )
                let result = try run(attendeeScript).trimmingCharacters(in: .whitespacesAndNewlines)
                if result == "NOTFOUND" {
                    throw CalendarServiceError.eventNotFound
                }
                if result == "AMBIGUOUS" {
                    throw CalendarServiceError.ambiguousEvent
                }
                guard result == "OK" else {
                    throw CalendarServiceError.invalidResponse(result)
                }
                invitedCount = attendeeEmails.count
            } catch {
                inviteError = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            }
        }

        return CalendarCreationResult(
            eventUID: eventUID,
            calendarID: calendarID,
            invitedCount: invitedCount,
            inviteError: inviteError
        )
    }

    // MARK: - Script builders (also used by self-tests)

    static func calendarsScript() -> String {
        """
        tell application id "com.apple.iCal"
            set output to ""
            repeat with c in calendars
                try
                    set cid to calendarIdentifier of c
                    set cname to name of c
                    set cw to writable of c
                    set output to output & cid & "|" & cname & "|" & (cw as text) & linefeed
                end try
            end repeat
            return output
        end tell
        """
    }

    static func createEventScript(
        meeting: Meeting,
        calendarID: String,
        notes: String,
        marker: String
    ) -> String {
        let offset = Int(meeting.date.timeIntervalSinceNow.rounded())
        let startLine: String
        if offset >= 0 {
            startLine = "set theStartDate to (current date) + \(offset)"
        } else {
            startLine = "set theStartDate to (current date) - \(abs(offset))"
        }
        let duration = max(60, meeting.durationMinutes * 60)

        return """
        \(startLine)
        set theEndDate to theStartDate + \(duration)
        tell application id "com.apple.iCal"
            tell calendar id "\(escape(calendarID))"
                set newEvent to make new event with properties {summary:"\(escape(meeting.title))", start date:theStartDate, end date:theEndDate, description:"\(escape(notes))"}
                set url of newEvent to "\(escape(marker))"
                return uid of newEvent
            end tell
        end tell
        """
    }

    static func attendeesScript(
        calendarID: String,
        eventUID: String,
        marker: String,
        attendeeEmails: [String]
    ) -> String {
        let attendeeLines = attendeeEmails
            .map { "            make new attendee at end of attendees with properties {email:\"\(escape($0))\"}" }
            .joined(separator: "\n")

        return """
        tell application id "com.apple.iCal"
            tell calendar id "\(escape(calendarID))"
                set matches to {}
                repeat 5 times
                    set matches to (every event whose uid is "\(escape(eventUID))")
                    if (count of matches) is greater than 0 then
                        exit repeat
                    end if
                    set matches to (every event whose url is "\(escape(marker))")
                    if (count of matches) is greater than 0 then
                        exit repeat
                    end if
                    delay 0.2
                end repeat
                if (count of matches) is 0 then
                    return "NOTFOUND"
                end if
                if (count of matches) is greater than 1 then
                    return "AMBIGUOUS"
                end if
                set theEvent to item 1 of matches
                tell theEvent
        \(attendeeLines)
                end tell
            end tell
            reload calendars
        end tell
        return "OK"
        """
    }

    static func markerURL(for meetingID: UUID) -> String {
        "teamleaddesk://meeting/\(meetingID.uuidString)"
    }

    static func isValidEmail(_ email: String) -> Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return false }
        let pattern = #"^[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}$"#
        return trimmed.range(of: pattern, options: [.regularExpression, .caseInsensitive]) != nil
    }

    static func extractEmails(from text: String) -> [String] {
        guard !text.isEmpty else { return [] }
        let pattern = #"[A-Z0-9._%+-]+@[A-Z0-9.-]+\.[A-Z]{2,}"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return []
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        return regex.matches(in: text, range: range).compactMap { match in
            guard let matchRange = Range(match.range, in: text) else { return nil }
            return String(text[matchRange])
        }
    }

    // MARK: - AppleScript execution

    private func run(_ source: String) throws -> String {
        guard let script = NSAppleScript(source: source) else {
            throw CalendarServiceError.appleScriptFailed("не удалось скомпилировать сценарий")
        }
        var error: NSDictionary?
        let descriptor = script.executeAndReturnError(&error)
        if let error {
            let number = (error[NSAppleScript.errorNumber] as? NSNumber)?.intValue
                ?? (error[NSAppleScript.errorNumber] as? Int)
                ?? 0
            let message = (error[NSAppleScript.errorBriefMessage] as? String)
                ?? (error[NSAppleScript.errorMessage] as? String)
                ?? "неизвестная ошибка AppleScript"
            if number == -1743 {
                throw CalendarServiceError.automationDenied
            }
            throw CalendarServiceError.appleScriptFailed(message)
        }
        return descriptor.stringValue ?? ""
    }

    private static func escape(_ value: String) -> String {
        var result = value
        result = result.replacingOccurrences(of: "\\", with: "\\\\")
        result = result.replacingOccurrences(of: "\"", with: "\\\"")
        result = result.replacingOccurrences(of: "\r\n", with: "\\n")
        result = result.replacingOccurrences(of: "\n", with: "\\n")
        result = result.replacingOccurrences(of: "\r", with: "\\n")
        result = result.replacingOccurrences(of: "\t", with: "\\t")
        return result
    }
}
