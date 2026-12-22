import SwiftUI

struct OneOnOneEditor: View {
    @EnvironmentObject private var store: AppStore

    private let id: UUID
    private let isExisting: Bool
    @State private var memberID: UUID?
    @State private var date: Date
    @State private var durationMinutes: Int
    @State private var mood: Int
    @State private var checkIn: String
    @State private var progress: String
    @State private var blockers: String
    @State private var feedback: String
    @State private var growth: String
    @State private var agreements: String
    @State private var nextSteps: String
    @State private var hasFollowUp: Bool
    @State private var followUpDate: Date

    init(record: OneOnOne?, defaultMemberID: UUID?) {
        self.id = record?.id ?? UUID()
        self.isExisting = record != nil
        _memberID = State(initialValue: record?.memberID ?? defaultMemberID)
        _date = State(initialValue: record?.date ?? Date())
        _durationMinutes = State(initialValue: record?.durationMinutes ?? 45)
        _mood = State(initialValue: record?.mood ?? 3)
        _checkIn = State(initialValue: record?.checkIn ?? "")
        _progress = State(initialValue: record?.progress ?? "")
        _blockers = State(initialValue: record?.blockers ?? "")
        _feedback = State(initialValue: record?.feedback ?? "")
        _growth = State(initialValue: record?.growth ?? "")
        _agreements = State(initialValue: record?.agreements ?? "")
        _nextSteps = State(initialValue: record?.nextSteps ?? "")
        _hasFollowUp = State(initialValue: record == nil ? true : record?.followUpDate != nil)
        let defaultFollowUp = Calendar.current.date(byAdding: .day, value: 14, to: Date()) ?? Date()
        _followUpDate = State(initialValue: record?.followUpDate ?? defaultFollowUp)
    }

    private var selectedMember: TeamMember? {
        guard let memberID else { return nil }
        return store.member(for: memberID)
    }

    private var canSave: Bool {
        memberID != nil
    }

    var body: some View {
        EditorScaffold(
            title: "1-on-1" + (selectedMember.map { ": \($0.name)" } ?? ""),
            subtitle: "Главное — не отчёт, а разговор. Зафиксируйте договорённости и следующий шаг.",
            width: 860,
            height: 790,
            canSave: canSave,
            deleteTitle: isExisting ? "Удалить запись 1-on-1?" : nil,
            deleteMessage: isExisting ? "Запись исчезнет из истории. Связанные действия останутся, но потеряют ссылку на встречу." : nil,
            onDelete: isExisting ? { store.deleteOneOnOne(id) } : nil,
            onSave: {
                guard let memberID else { return }
                store.saveOneOnOne(
                    OneOnOne(
                        id: id,
                        memberID: memberID,
                        date: date,
                        durationMinutes: durationMinutes,
                        mood: mood,
                        checkIn: checkIn,
                        progress: progress,
                        blockers: blockers,
                        feedback: feedback,
                        growth: growth,
                        agreements: agreements,
                        nextSteps: nextSteps,
                        followUpDate: hasFollowUp ? followUpDate : nil,
                        updatedAt: Date()
                    )
                )
            }
        ) {
            VStack(alignment: .leading, spacing: 18) {
                EditorSection("Встреча") {
                    HStack(alignment: .top, spacing: 14) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Сотрудник")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(.secondary)
                            Picker("Сотрудник", selection: $memberID) {
                                if store.data.members.isEmpty {
                                    Text("Сначала добавьте участника").tag(UUID?.none)
                                } else {
                                    ForEach(store.data.members.sorted { $0.name < $1.name }) { member in
                                        Text(member.name).tag(Optional(member.id))
                                    }
                                }
                            }
                            .labelsHidden()
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Дата")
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
                            Stepper(value: $durationMinutes, in: 15...180, step: 15) {
                                Text("\(durationMinutes) мин")
                                    .font(.system(size: 12))
                                    .monospacedDigit()
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Настроение")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Picker("Настроение", selection: $mood) {
                            ForEach(1...5, id: \.self) { value in
                                Text("\(value) · \(moodTitle(value))").tag(value)
                            }
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                    }
                }

                Divider()

                if store.data.members.isEmpty {
                    EmptyStateView(
                        icon: "person.3",
                        title: "Некого пригласить",
                        message: "Сначала добавьте участника команды, затем создайте 1-on-1."
                    )
                } else {
                    EditorSection("Главное") {
                        LabeledTextEditor(
                            title: "Check-in",
                            text: $checkIn,
                            placeholder: "Как дела, что изменилось с прошлой встречи?",
                            height: 64
                        )
                        LabeledTextEditor(
                            title: "Прогресс",
                            text: $progress,
                            placeholder: "Что получилось, что сдвинулось?",
                            height: 76
                        )
                        LabeledTextEditor(
                            title: "Блокеры",
                            text: $blockers,
                            placeholder: "Что мешает и какая поддержка нужна?",
                            height: 64
                        )
                    }

                    Divider()

                    EditorSection("Обратная связь и рост") {
                        LabeledTextEditor(
                            title: "Обратная связь",
                            text: $feedback,
                            placeholder: "Один-два факта и конкретный эффект.",
                            height: 74
                        )
                        LabeledTextEditor(
                            title: "Рост и развитие",
                            text: $growth,
                            placeholder: "Темы роста, интересы, следующий навык.",
                            height: 64
                        )
                    }

                    Divider()

                    EditorSection("Договорённости") {
                        LabeledTextEditor(
                            title: "Договорённости",
                            text: $agreements,
                            placeholder: "Что решили и кто что делает.",
                            height: 66
                        )
                        LabeledTextEditor(
                            title: "Следующий шаг",
                            text: $nextSteps,
                            placeholder: "Что должно быть сделано к следующей встрече?",
                            height: 64
                        )
                    }

                    Divider()

                    EditorSection("Следующая встреча") {
                        Toggle("Назначить дату следующего 1-on-1", isOn: $hasFollowUp)
                            .toggleStyle(.switch)
                        if hasFollowUp {
                            DatePicker("Следующая встреча", selection: $followUpDate, displayedComponents: [.date, .hourAndMinute])
                                .datePickerStyle(.compact)
                        }
                    }
                }
            }
        }
    }
}
