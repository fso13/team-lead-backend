import SwiftUI

struct MeetingEditor: View {
    @EnvironmentObject private var store: AppStore

    private let id: UUID
    private let isExisting: Bool
    private let createdAt: Date
    private let existingCalendarEventUID: String?
    private let existingCalendarEventCalendarID: String?

    @AppStorage(CalendarPreferences.enabledKey) private var calendarIntegrationEnabled = true
    @AppStorage(CalendarPreferences.inviteKey) private var calendarInviteAttendees = true
    @AppStorage(CalendarPreferences.calendarNameKey) private var calendarName = ""
    @State private var title: String
    @State private var templateID: String
    @State private var previousTemplateID: String
    @State private var date: Date
    @State private var durationMinutes: Int
    @State private var attendeeIDs: [UUID]
    @State private var externalAttendees: String
    @State private var notes: String
    @State private var decisions: String
    @State private var status: MeetingStatus

    init(meeting: Meeting?, templateID: String?) {
        let selectedTemplate = meeting.flatMap { MeetingTemplate.template(id: $0.templateID) }
            ?? MeetingTemplate.template(id: templateID ?? "")
            ?? MeetingTemplate.defaultTemplate
        self.id = meeting?.id ?? UUID()
        self.isExisting = meeting != nil
        self.createdAt = meeting?.createdAt ?? Date()
        self.existingCalendarEventUID = meeting?.calendarEventUID
        self.existingCalendarEventCalendarID = meeting?.calendarEventCalendarID
        _title = State(initialValue: meeting?.title ?? selectedTemplate.title)
        _templateID = State(initialValue: meeting?.templateID ?? selectedTemplate.id)
        _previousTemplateID = State(initialValue: meeting?.templateID ?? selectedTemplate.id)
        _date = State(initialValue: meeting?.date ?? Date())
        _durationMinutes = State(initialValue: meeting?.durationMinutes ?? selectedTemplate.durationMinutes)
        let initialAttendees = meeting?.attendeeIDs ?? []
        _attendeeIDs = State(initialValue: initialAttendees)
        _externalAttendees = State(initialValue: meeting?.externalAttendees ?? "")
        _notes = State(initialValue: meeting?.notes ?? selectedTemplate.initialNotes)
        _decisions = State(initialValue: meeting?.decisions ?? "")
        _status = State(initialValue: meeting?.status ?? .planned)
    }

    private var selectedTemplate: MeetingTemplate? {
        MeetingTemplate.template(id: templateID)
    }

    private var availableMembers: [TeamMember] {
        store.data.members
            .filter { $0.isActive || attendeeIDs.contains($0.id) }
            .sorted { $0.name < $1.name }
    }

    private var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var body: some View {
        EditorScaffold(
            title: isExisting ? "Встреча" : "Новая встреча",
            subtitle: "Шаблон задаёт рамку. Подстройте повестку и зафиксируйте решения.",
            width: 900,
            height: 800,
            canSave: canSave,
            deleteTitle: isExisting ? "Удалить встречу?" : nil,
            deleteMessage: isExisting ? "Заметки и решения будут удалены. Связанные действия останутся, но потеряют ссылку." : nil,
            onDelete: isExisting ? { store.deleteMeeting(id) } : nil,
            onSave: {
                store.saveMeeting(
                    Meeting(
                        id: id,
                        title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                        templateID: templateID,
                        date: date,
                        durationMinutes: durationMinutes,
                        attendeeIDs: attendeeIDs,
                        externalAttendees: externalAttendees.trimmingCharacters(in: .whitespacesAndNewlines),
                        notes: notes,
                        decisions: decisions,
                        status: status,
                        calendarEventUID: existingCalendarEventUID,
                        calendarEventCalendarID: existingCalendarEventCalendarID,
                        createdAt: createdAt,
                        updatedAt: Date()
                    )
                )
            }
        ) {
            VStack(alignment: .leading, spacing: 18) {
                LabeledTextField(title: "Название", text: $title, prompt: "Например, Planning спринта 24")

                VStack(alignment: .leading, spacing: 6) {
                    Text("Шаблон")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Picker("Шаблон", selection: $templateID) {
                        ForEach(MeetingTemplate.teamTemplates) { template in
                            Text("\(template.title) · \(template.durationMinutes) мин").tag(template.id)
                        }
                    }
                    .labelsHidden()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    if let selectedTemplate {
                        HStack(spacing: 8) {
                            TagChip(text: selectedTemplate.category, tint: AppTheme.slate)
                            Text(selectedTemplate.purpose)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                        }
                    }
                }

                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Дата и время")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        DatePicker("", selection: $date, displayedComponents: [.date, .hourAndMinute])
                            .labelsHidden()
                            .datePickerStyle(.compact)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Длительность")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Stepper(value: $durationMinutes, in: 15...240, step: 15) {
                            Text("\(durationMinutes) мин")
                                .font(.system(size: 12))
                                .monospacedDigit()
                        }
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Статус")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Picker("Статус", selection: $status) {
                            ForEach(MeetingStatus.allCases) { value in
                                Text(value.title).tag(value)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.segmented)
                        .frame(width: 300)
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Text("Участники из команды")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Spacer()
                        if !availableMembers.isEmpty {
                            Button("Все") {
                                attendeeIDs = availableMembers.map(\.id)
                            }
                            .buttonStyle(.link)
                            .font(.system(size: 11, weight: .semibold))
                            Button("Очистить") {
                                attendeeIDs.removeAll()
                            }
                            .buttonStyle(.link)
                            .font(.system(size: 11, weight: .semibold))
                        }
                    }
                    if availableMembers.isEmpty {
                        Text("Сначала добавьте участников в разделе «Команда».")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    } else {
                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 160), alignment: .leading)], spacing: 7) {
                            ForEach(availableMembers) { member in
                                CheckboxChip(
                                    title: member.name,
                                    selected: attendeeIDs.contains(member.id),
                                    tint: member.isActive ? AppTheme.blue : .secondary
                                ) {
                                    toggleAttendee(member.id)
                                }
                            }
                        }
                    }
                    LabeledTextField(
                        title: "Другие участники",
                        text: $externalAttendees,
                        prompt: "Имена и email; email получат приглашение"
                    )
                }

                if calendarIntegrationEnabled && status == .planned {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: existingCalendarEventUID == nil ? "calendar.badge.plus" : "calendar.badge.checkmark")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(AppTheme.accent)
                            .padding(.top, 1)
                        VStack(alignment: .leading, spacing: 2) {
                            if existingCalendarEventUID == nil {
                                Text(
                                    calendarName.isEmpty
                                        ? "После сохранения событие будет создано в первом доступном календаре."
                                        : "После сохранения событие будет создано в календаре «\(calendarName)»."
                                )
                                if calendarInviteAttendees {
                                    Text("Участники с указанным email получат приглашение.")
                                }
                            } else {
                                Text("Событие уже создано в календаре.")
                            }
                        }
                    }
                    .font(.system(size: 10.5))
                    .foregroundStyle(.secondary)
                }

                Divider()

                EditorSection("Повестка и заметки") {
                    LabeledTextEditor(
                        title: "Заметки",
                        text: $notes,
                        placeholder: "Что обсудили, что важно сохранить...",
                        height: 170
                    )
                    LabeledTextEditor(
                        title: "Решения",
                        text: $decisions,
                        placeholder: "Что решили и почему?",
                        height: 76
                    )
                }
            }
        }
        .onChange(of: templateID) { _, newValue in
            applyTemplateChange(to: newValue)
        }
    }

    private func toggleAttendee(_ memberID: UUID) {
        if let index = attendeeIDs.firstIndex(of: memberID) {
            attendeeIDs.remove(at: index)
        } else {
            attendeeIDs.append(memberID)
        }
    }

    private func applyTemplateChange(to newID: String) {
        guard let oldTemplate = MeetingTemplate.template(id: previousTemplateID),
              let newTemplate = MeetingTemplate.template(id: newID) else {
            previousTemplateID = newID
            return
        }
        if title == oldTemplate.title || title.isEmpty {
            title = newTemplate.title
        }
        if notes == oldTemplate.initialNotes || notes.isEmpty {
            notes = newTemplate.initialNotes
        }
        durationMinutes = newTemplate.durationMinutes
        previousTemplateID = newID
    }
}
