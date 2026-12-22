import Foundation

enum ExportFormat {
    case markdown
    case pdf

    var fileExtension: String {
        switch self {
        case .markdown: return "md"
        case .pdf: return "pdf"
        }
    }

    var title: String {
        switch self {
        case .markdown: return "Markdown"
        case .pdf: return "PDF"
        }
    }
}

struct ExportDocument {
    let title: String
    let subtitle: String
    let filenameBase: String
    let generatedAt: Date
    let blocks: [ExportBlock]
}

enum ExportBlock {
    case heading(Int, String)
    case paragraph(String)
    case bullets([String])
    case table(headers: [String], rows: [[String]])
    case callout(String)
}

@MainActor
enum ExportService {
    private static let locale = Locale(identifier: "ru_RU")

    private static let reportDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "d MMMM yyyy"
        return formatter
    }()

    private static let reportDateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.dateFormat = "d MMMM yyyy, HH:mm"
        return formatter
    }()

    private static let filenameDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()

    // MARK: - Document builders

    static func meetingsDocument(_ meetings: [Meeting], store: AppStore) -> ExportDocument {
        let sorted = meetings.sorted { $0.date > $1.date }
        var blocks: [ExportBlock] = []
        if sorted.isEmpty {
            blocks.append(.callout("Встреч нет."))
        } else {
            for meeting in sorted {
                blocks.append(.heading(2, meetingTitle(meeting)))
                blocks.append(contentsOf: meetingBody(meeting, store: store, headingLevel: 3))
            }
        }
        return ExportDocument(
            title: "Результаты встреч",
            subtitle: "Команда «\(store.displayTeamName)» · встреч: \(sorted.count)",
            filenameBase: "Встречи - \(store.displayTeamName)",
            generatedAt: Date(),
            blocks: blocks
        )
    }

    static func meetingDocument(_ meeting: Meeting, store: AppStore) -> ExportDocument {
        ExportDocument(
            title: meetingTitle(meeting),
            subtitle: "Результаты встречи · «\(store.displayTeamName)»",
            filenameBase: "Встреча - \(meeting.title.isEmpty ? "без названия" : meeting.title)",
            generatedAt: Date(),
            blocks: meetingBody(meeting, store: store, headingLevel: 2)
        )
    }

    static func oneOnOnesDocument(_ records: [OneOnOne], store: AppStore) -> ExportDocument {
        let sorted = records.sorted { $0.date > $1.date }
        var blocks: [ExportBlock] = []
        if sorted.isEmpty {
            blocks.append(.callout("Записей 1-on-1 нет."))
        } else {
            for record in sorted {
                let memberName = store.member(for: record.memberID)?.name ?? "Сотрудник"
                blocks.append(.heading(2, "\(memberName) — \(reportDate(record.date))"))
                blocks.append(contentsOf: oneOnOneBody(record, store: store, headingLevel: 3))
            }
        }
        return ExportDocument(
            title: "Результаты 1-on-1",
            subtitle: "Команда «\(store.displayTeamName)» · записей: \(sorted.count)",
            filenameBase: "1-on-1 - \(store.displayTeamName)",
            generatedAt: Date(),
            blocks: blocks
        )
    }

    static func oneOnOneDocument(_ record: OneOnOne, store: AppStore) -> ExportDocument {
        let memberName = store.member(for: record.memberID)?.name ?? "Сотрудник"
        return ExportDocument(
            title: "1-on-1: \(memberName)",
            subtitle: "Результаты встречи · «\(store.displayTeamName)»",
            filenameBase: "1-on-1 - \(memberName)",
            generatedAt: Date(),
            blocks: oneOnOneBody(record, store: store, headingLevel: 2)
        )
    }

    static func metricsDocument(_ definitions: [MetricDefinition], store: AppStore) -> ExportDocument {
        let sorted = sortedMetrics(definitions)
        var blocks: [ExportBlock] = []
        if sorted.isEmpty {
            blocks.append(.callout("Метрик нет."))
        } else {
            let summaryRows = sorted.map { definition -> [String] in
                let entries = entries(for: definition, store: store)
                return [
                    definition.name,
                    definition.category.title,
                    latestValueText(definition, entries: entries),
                    deltaText(definition, entries: entries),
                ]
            }
            blocks.append(.heading(2, "Сводка"))
            blocks.append(.table(
                headers: ["Метрика", "Категория", "Последнее", "Изменение"],
                rows: summaryRows
            ))
            for definition in sorted {
                let entries = entries(for: definition, store: store)
                blocks.append(.heading(2, definition.name))
                blocks.append(.table(headers: ["Параметр", "Значение"], rows: metricMetaRows(definition, entries: entries)))
                blocks.append(contentsOf: metricBody(definition, entries: entries, headingLevel: 3))
            }
        }
        return ExportDocument(
            title: "Метрики",
            subtitle: "Команда «\(store.displayTeamName)» · метрик: \(sorted.count)",
            filenameBase: "Метрики - \(store.displayTeamName)",
            generatedAt: Date(),
            blocks: blocks
        )
    }

    static func metricDocument(_ definition: MetricDefinition, store: AppStore) -> ExportDocument {
        let entries = entries(for: definition, store: store)
        return ExportDocument(
            title: definition.name,
            subtitle: "Метрика · \(definition.category.title) · «\(store.displayTeamName)»",
            filenameBase: "Метрика - \(definition.name)",
            generatedAt: Date(),
            blocks: [
                .table(headers: ["Параметр", "Значение"], rows: metricMetaRows(definition, entries: entries))
            ] + metricBody(definition, entries: entries, headingLevel: 2)
        )
    }

    // MARK: - Meeting and 1-on-1 blocks

    private static func meetingBody(_ meeting: Meeting, store: AppStore, headingLevel: Int) -> [ExportBlock] {
        var blocks: [ExportBlock] = []
        blocks.append(.table(headers: ["Параметр", "Значение"], rows: meetingMetaRows(meeting, store: store)))

        let notes = meeting.notes.trimmingCharacters(in: .whitespacesAndNewlines)
        let decisions = meeting.decisions.trimmingCharacters(in: .whitespacesAndNewlines)
        if !notes.isEmpty {
            blocks.append(.heading(headingLevel, "Заметки и итоги"))
            blocks.append(.paragraph(notes))
        }
        if !decisions.isEmpty {
            blocks.append(.heading(headingLevel, "Решения"))
            blocks.append(.paragraph(decisions))
        }

        let actions = sortedActions(store.data.actions.filter { $0.meetingID == meeting.id })
        if !actions.isEmpty {
            blocks.append(.heading(headingLevel, "Действия"))
            blocks.append(.table(
                headers: ["Действие", "Владелец", "Срок", "Приоритет", "Статус"],
                rows: actionRows(actions)
            ))
        }
        if notes.isEmpty && decisions.isEmpty && actions.isEmpty {
            blocks.append(.callout("Результаты встречи пока не заполнены."))
        }
        return blocks
    }

    private static func oneOnOneBody(_ record: OneOnOne, store: AppStore, headingLevel: Int) -> [ExportBlock] {
        var blocks: [ExportBlock] = []
        let member = store.member(for: record.memberID)
        var rows: [[String]] = []
        rows.append(["Сотрудник", member?.name ?? "Неизвестный участник"])
        if let role = member?.role.trimmingCharacters(in: .whitespacesAndNewlines), !role.isEmpty {
            rows.append(["Роль", role])
        }
        rows.append(["Дата", reportDateTime(record.date)])
        rows.append(["Длительность", "\(record.durationMinutes) мин"])
        rows.append(["Настроение", "\(record.mood)/5 — \(moodTitle(record.mood))"])
        if let followUp = record.followUpDate {
            rows.append(["Следующая встреча", reportDate(followUp)])
        }
        blocks.append(.table(headers: ["Параметр", "Значение"], rows: rows))

        let fields: [(String, String)] = [
            ("Check-in", record.checkIn),
            ("Прогресс", record.progress),
            ("Блокеры", record.blockers),
            ("Обратная связь", record.feedback),
            ("Рост", record.growth),
            ("Договорённости", record.agreements),
            ("Следующие шаги", record.nextSteps),
        ]
        for (title, value) in fields {
            let text = value.trimmingCharacters(in: .whitespacesAndNewlines)
            if !text.isEmpty {
                blocks.append(.heading(headingLevel, title))
                blocks.append(.paragraph(text))
            }
        }

        let actions = sortedActions(store.data.actions.filter { $0.oneOnOneID == record.id })
        if !actions.isEmpty {
            blocks.append(.heading(headingLevel, "Действия"))
            blocks.append(.table(
                headers: ["Действие", "Владелец", "Срок", "Приоритет", "Статус"],
                rows: actionRows(actions)
            ))
        }
        return blocks
    }

    private static func meetingTitle(_ meeting: Meeting) -> String {
        let title = meeting.title.trimmingCharacters(in: .whitespacesAndNewlines)
        return title.isEmpty ? "Встреча без названия" : title
    }

    private static func meetingMetaRows(_ meeting: Meeting, store: AppStore) -> [[String]] {
        var rows: [[String]] = []
        rows.append(["Дата", reportDateTime(meeting.date)])
        rows.append(["Длительность", "\(meeting.durationMinutes) мин"])
        rows.append(["Статус", meeting.status.title])
        rows.append(["Шаблон", MeetingTemplate.template(id: meeting.templateID)?.title ?? meeting.templateID])
        let names = meeting.attendeeIDs.compactMap { store.member(for: $0)?.name }
        if !names.isEmpty {
            rows.append(["Участники", names.joined(separator: ", ")])
        }
        let external = meeting.externalAttendees.trimmingCharacters(in: .whitespacesAndNewlines)
        if !external.isEmpty {
            rows.append(["Другие участники", external])
        }
        if names.isEmpty && external.isEmpty {
            rows.append(["Участники", "не указаны"])
        }
        return rows
    }

    private static func actionRows(_ actions: [ActionItem]) -> [[String]] {
        actions.map { action in
            var title = action.title.trimmingCharacters(in: .whitespacesAndNewlines)
            let detail = action.detail.trimmingCharacters(in: .whitespacesAndNewlines)
            if !detail.isEmpty {
                title = title.isEmpty ? detail : "\(title)\n\(detail)"
            }
            if title.isEmpty {
                title = "Без названия"
            }
            let owner = action.owner.trimmingCharacters(in: .whitespacesAndNewlines)
            let status: String
            if action.isDone {
                status = "Готово"
            } else if let dueDate = action.dueDate, dueDate.isOverdue() {
                status = "Просрочено"
            } else {
                status = "Открыто"
            }
            return [
                title,
                owner.isEmpty ? "—" : owner,
                action.dueDate.map(reportDate) ?? "—",
                action.priority.title,
                status,
            ]
        }
    }

    private static func sortedActions(_ actions: [ActionItem]) -> [ActionItem] {
        actions.sorted { lhs, rhs in
            if lhs.isDone != rhs.isDone { return !lhs.isDone }
            switch (lhs.dueDate, rhs.dueDate) {
            case let (left?, right?) where left != right:
                return left < right
            case (_?, nil):
                return true
            case (nil, _?):
                return false
            default:
                return lhs.title.localizedCaseInsensitiveCompare(rhs.title) == .orderedAscending
            }
        }
    }

    // MARK: - Metric blocks

    private static func sortedMetrics(_ definitions: [MetricDefinition]) -> [MetricDefinition] {
        definitions.sorted { lhs, rhs in
            let leftIndex = MetricCategory.allCases.firstIndex(of: lhs.category) ?? 0
            let rightIndex = MetricCategory.allCases.firstIndex(of: rhs.category) ?? 0
            if leftIndex != rightIndex { return leftIndex < rightIndex }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    private static func entries(for definition: MetricDefinition, store: AppStore) -> [MetricEntry] {
        store.data.metricEntries
            .filter { $0.metricID == definition.id }
            .sorted { $0.date < $1.date }
    }

    private static func metricBody(_ definition: MetricDefinition, entries: [MetricEntry], headingLevel: Int) -> [ExportBlock] {
        var blocks: [ExportBlock] = []
        let summary = definition.summary.trimmingCharacters(in: .whitespacesAndNewlines)
        if !summary.isEmpty {
            blocks.append(.paragraph(summary))
        }
        let howToMeasure = definition.howToMeasure.trimmingCharacters(in: .whitespacesAndNewlines)
        if !howToMeasure.isEmpty {
            blocks.append(.heading(headingLevel, "Как считать"))
            blocks.append(.paragraph(howToMeasure))
        }
        blocks.append(.heading(headingLevel, "История значений"))
        if entries.isEmpty {
            blocks.append(.callout("Значений пока нет."))
        } else {
            let unit = definition.unit.trimmingCharacters(in: .whitespacesAndNewlines)
            let rows = entries.map { entry -> [String] in
                let note = entry.note.trimmingCharacters(in: .whitespacesAndNewlines)
                return [
                    reportDate(entry.date),
                    metricValueText(entry.value, unit: unit),
                    note.isEmpty ? "—" : note,
                ]
            }
            blocks.append(.table(headers: ["Дата", "Значение", "Комментарий"], rows: rows))
        }
        return blocks
    }

    private static func metricMetaRows(_ definition: MetricDefinition, entries: [MetricEntry]) -> [[String]] {
        var rows: [[String]] = []
        rows.append(["Категория", definition.category.title])
        let unit = definition.unit.trimmingCharacters(in: .whitespacesAndNewlines)
        rows.append(["Единица", unit.isEmpty ? "—" : unit])
        let target = definition.target.trimmingCharacters(in: .whitespacesAndNewlines)
        rows.append(["Ориентир", target.isEmpty ? "не задан" : target])
        rows.append(["Последнее значение", latestValueText(definition, entries: entries)])
        rows.append(["Изменение", deltaText(definition, entries: entries)])
        return rows
    }

    private static func metricValueText(_ value: Double, unit: String) -> String {
        let formatted = formatMetricValue(value)
        return unit.isEmpty ? formatted : "\(formatted) \(unit)"
    }

    private static func latestValueText(_ definition: MetricDefinition, entries: [MetricEntry]) -> String {
        guard let latest = entries.last else { return "нет значений" }
        return metricValueText(latest.value, unit: definition.unit.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    private static func deltaText(_ definition: MetricDefinition, entries: [MetricEntry]) -> String {
        guard let latest = entries.last, let previous = entries.dropLast().last else { return "—" }
        let delta = latest.value - previous.value
        let sign = delta > 0 ? "+" : ""
        let unit = definition.unit.trimmingCharacters(in: .whitespacesAndNewlines)
        return "\(sign)\(metricValueText(delta, unit: unit))"
    }

    // MARK: - Dates and filenames

    static func reportDate(_ date: Date) -> String {
        reportDateFormatter.string(from: date)
    }

    static func reportDateTime(_ date: Date) -> String {
        reportDateTimeFormatter.string(from: date)
    }

    static func suggestedFilename(for document: ExportDocument, format: ExportFormat) -> String {
        let base = safeFilename(document.filenameBase)
        let date = filenameDateFormatter.string(from: document.generatedAt)
        return "\(base) - \(date).\(format.fileExtension)"
    }

    static func safeFilename(_ value: String) -> String {
        let invalid = CharacterSet(charactersIn: "/\\?%*|\"<>:")
        var cleaned = value.components(separatedBy: invalid).joined(separator: " ")
        cleaned = cleaned.replacingOccurrences(of: "\n", with: " ")
        cleaned = cleaned.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
        cleaned = cleaned.trimmingCharacters(in: CharacterSet(charactersIn: " ."))
        if cleaned.isEmpty { return "Экспорт" }
        return String(cleaned.prefix(80))
    }

    // MARK: - Markdown

    static func markdown(_ document: ExportDocument) -> String {
        var lines: [String] = []
        lines.append("# \(singleLine(document.title))")
        let subtitle = document.subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !subtitle.isEmpty {
            lines.append("")
            lines.append("_\(singleLine(subtitle))_")
        }
        lines.append("")
        lines.append("_Сформировано: \(reportDateTime(document.generatedAt))_")
        lines.append("")

        for block in document.blocks {
            switch block {
            case .heading(let level, let text):
                let prefix = String(repeating: "#", count: min(max(level, 2), 6))
                lines.append("")
                lines.append("\(prefix) \(singleLine(text))")
                lines.append("")
            case .paragraph(let text):
                let paragraph = text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !paragraph.isEmpty {
                    lines.append(paragraph)
                    lines.append("")
                }
            case .bullets(let items):
                let values = items.map { singleLine($0) }.filter { !$0.isEmpty }
                if !values.isEmpty {
                    lines.append(contentsOf: values.map { "- \($0)" })
                    lines.append("")
                }
            case .table(let headers, let rows):
                let table = markdownTable(headers: headers, rows: rows)
                if !table.isEmpty {
                    lines.append(contentsOf: table)
                    lines.append("")
                }
            case .callout(let text):
                let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
                if !value.isEmpty {
                    let quoted = value.split(separator: "\n", omittingEmptySubsequences: false)
                        .map { "> \($0)" }
                        .joined(separator: "\n")
                    lines.append(quoted)
                    lines.append("")
                }
            }
        }

        var result = lines.joined(separator: "\n")
        while result.contains("\n\n\n") {
            result = result.replacingOccurrences(of: "\n\n\n", with: "\n\n")
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines) + "\n"
    }

    private static func markdownTable(headers: [String], rows: [[String]]) -> [String] {
        guard !headers.isEmpty else { return [] }
        var lines: [String] = []
        lines.append("| " + headers.map { markdownCell($0) }.joined(separator: " | ") + " |")
        lines.append("| " + headers.map { _ in "---" }.joined(separator: " | ") + " |")
        for row in rows {
            let cells = (0..<headers.count).map { index in
                index < row.count ? markdownCell(row[index]) : ""
            }
            lines.append("| " + cells.joined(separator: " | ") + " |")
        }
        return lines
    }

    private static func markdownCell(_ value: String) -> String {
        value
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "|", with: "\\|")
            .replacingOccurrences(of: "\n", with: "<br>")
    }

    private static func singleLine(_ value: String) -> String {
        value.split(whereSeparator: { $0.isWhitespace }).joined(separator: " ")
    }
}
