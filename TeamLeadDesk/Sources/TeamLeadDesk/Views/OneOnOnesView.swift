import SwiftUI

struct OneOnOnesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var searchText = ""
    @State private var selectedMemberID: UUID? = nil

    private var records: [OneOnOne] {
        let filtered = store.data.oneOnOnes.filter { record in
            if let selectedMemberID, record.memberID != selectedMemberID { return false }
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
            let memberName = store.member(for: record.memberID)?.name ?? ""
            return [
                memberName,
                record.checkIn,
                record.progress,
                record.blockers,
                record.feedback,
                record.growth,
                record.agreements,
                record.nextSteps
            ]
            .joined(separator: " ")
            .localizedCaseInsensitiveContains(searchText)
        }
        return filtered.sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(
                    title: "1-on-1",
                    subtitle: "Регулярные разговоры о человеке и работе. Фиксируйте главное, договорённости и следующий шаг."
                ) {
                    HStack(spacing: 8) {
                        ExportMenuButton(
                            document: {
                                ExportService.oneOnOnesDocument(records, store: store)
                            },
                            isEnabled: !records.isEmpty
                        )

                        Button {
                            store.newOneOnOne(memberID: selectedMemberID)
                        } label: {
                            Label("Новый 1-on-1", systemImage: "plus")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .tint(AppTheme.accent)
                        .disabled(store.activeMembers.isEmpty)
                    }
                }

                HStack(spacing: 12) {
                    SearchField(text: $searchText, placeholder: "Имя, прогресс, блокеры, договорённости")
                    Menu {
                        Button("Все сотрудники") { selectedMemberID = nil }
                        Divider()
                        ForEach(store.data.members.sorted { $0.name < $1.name }) { member in
                            Button(member.name) { selectedMemberID = member.id }
                        }
                    } label: {
                        Label(selectedMemberName, systemImage: "person")
                            .frame(minWidth: 130, alignment: .leading)
                    }
                    .menuStyle(.borderlessButton)
                    .fixedSize()
                    .padding(.vertical, 7)
                    .padding(.horizontal, 10)
                    .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color.primary.opacity(0.08)))
                    Spacer()
                    Text("\(records.count) из \(store.data.oneOnOnes.count)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                }

                if records.isEmpty {
                    EmptyStateView(
                        icon: "bubble.left.and.bubble.right",
                        title: searchText.isEmpty && selectedMemberID == nil ? "1-on-1 пока не было" : "Ничего не найдено",
                        message: searchText.isEmpty && selectedMemberID == nil
                            ? "Начните с короткого разговора: как дела, что мешает, что поддерживает."
                            : "Попробуйте изменить запрос или выбрать другого сотрудника.",
                        actionTitle: searchText.isEmpty && selectedMemberID == nil && !store.activeMembers.isEmpty ? "Новый 1-on-1" : nil,
                        action: searchText.isEmpty && selectedMemberID == nil && !store.activeMembers.isEmpty ? { store.newOneOnOne(memberID: selectedMemberID) } : nil
                    )
                    .appCard(padding: 20)
                } else {
                    LazyVStack(spacing: 14) {
                        ForEach(records) { record in
                            recordCard(record)
                        }
                    }
                }
            }
            .padding(26)
        }
    }

    private var selectedMemberName: String {
        guard let selectedMemberID, let member = store.member(for: selectedMemberID) else {
            return "Все сотрудники"
        }
        return member.name
    }

    private func recordCard(_ record: OneOnOne) -> some View {
        let member = store.member(for: record.memberID)
        let linkedActions = store.data.actions.filter { $0.oneOnOneID == record.id }

        return Button {
            store.editOneOnOne(record)
        } label: {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 11) {
                    InitialsAvatar(initials: member?.initials ?? "?", imageData: member?.avatarData, color: AppTheme.blue, size: 38)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(member?.name ?? "Неизвестный участник")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                        Text("\(RUDate.day(record.date)) · \(record.durationMinutes) мин")
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 6)
                    StatusPill(text: "\(record.mood)/5 · \(moodTitle(record.mood))", tint: moodTint(record.mood), systemImage: "face.smiling")
                    if let followUp = record.followUpDate {
                        StatusPill(
                            text: followUp.isOverdue() ? "следующая просрочена" : "следующая \(RUDate.dueLabel(for: followUp))",
                            tint: followUp.isOverdue() ? AppTheme.red : AppTheme.teal,
                            systemImage: "calendar"
                        )
                    }
                }

                if !record.checkIn.isEmpty || !record.progress.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        if !record.checkIn.isEmpty {
                            Text(record.checkIn)
                                .font(.system(size: 12.5, weight: .medium))
                                .lineLimit(2)
                        }
                        if !record.progress.isEmpty {
                            Text(record.progress)
                                .font(.system(size: 12))
                                .foregroundStyle(.secondary)
                                .lineLimit(3)
                        }
                    }
                }

                if !record.nextSteps.isEmpty {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "arrow.right")
                            .font(.system(size: 10, weight: .bold))
                            .foregroundStyle(AppTheme.accent)
                            .padding(.top, 2)
                        Text("Следующий шаг: \(record.nextSteps)")
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                            .lineLimit(2)
                    }
                }

                HStack(spacing: 10) {
                    if !record.agreements.isEmpty {
                        Label("Договорённости есть", systemImage: "checkmark.circle")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    if !linkedActions.isEmpty {
                        Label("действий: \(linkedActions.count)", systemImage: "checklist")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("Открыть")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(AppTheme.accent)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .appCard(padding: 16)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Открыть") { store.editOneOnOne(record) }
            Divider()
            Menu("Экспортировать") {
                Button("Markdown (.md)") {
                    store.exportMarkdown(ExportService.oneOnOneDocument(record, store: store))
                }
                Button("PDF (.pdf)") {
                    store.exportPDF(ExportService.oneOnOneDocument(record, store: store))
                }
            }
        }
    }
}
