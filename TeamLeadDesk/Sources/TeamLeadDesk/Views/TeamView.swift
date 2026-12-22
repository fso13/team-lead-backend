import SwiftUI

struct TeamView: View {
    @EnvironmentObject private var store: AppStore
    @State private var searchText = ""

    private var members: [TeamMember] {
        let sorted = store.data.members.sorted { lhs, rhs in
            if lhs.isActive != rhs.isActive { return lhs.isActive && !rhs.isActive }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return sorted }
        return sorted.filter { member in
            [member.name, member.role, member.level, member.email, member.notes]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(
                    title: "Команда",
                    subtitle: "Люди, с которыми вы работаете. Здесь же — последние 1-on-1 и открытые действия."
                ) {
                    Button {
                        store.newTeamMember()
                    } label: {
                        Label("Добавить участника", systemImage: "person.badge.plus")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .tint(AppTheme.accent)
                }

                HStack(spacing: 12) {
                    SearchField(text: $searchText, placeholder: "Имя, роль, заметки")
                    Spacer()
                    Text("\(members.count) из \(store.data.members.count)")
                        .font(.system(size: 11.5))
                        .foregroundStyle(.secondary)
                }

                if members.isEmpty {
                    EmptyStateView(
                        icon: "person.3",
                        title: searchText.isEmpty ? "Пока никого нет" : "Ничего не найдено",
                        message: searchText.isEmpty
                            ? "Добавьте первых участников команды, чтобы вести 1-on-1, действия и заметки."
                            : "Попробуйте изменить запрос.",
                        actionTitle: searchText.isEmpty ? "Добавить участника" : nil,
                        action: searchText.isEmpty ? { store.newTeamMember() } : nil
                    )
                    .appCard(padding: 20)
                } else {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 275), spacing: 16)], spacing: 16) {
                        ForEach(members) { member in
                            memberCard(member)
                        }
                    }
                }
            }
            .padding(26)
        }
    }

    private func memberCard(_ member: TeamMember) -> some View {
        let last = store.latestOneOnOne(for: member.id)
        let openActions = store.data.actions.filter { !$0.isDone && $0.owner == member.name }
        let followUp = last?.followUpDate

        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 11) {
                InitialsAvatar(initials: member.initials, imageData: member.avatarData, color: member.isActive ? AppTheme.blue : .gray)
                VStack(alignment: .leading, spacing: 3) {
                    Text(member.name)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                    Text(member.role)
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                    HStack(spacing: 6) {
                        TagChip(text: member.level, tint: AppTheme.slate)
                        if !member.isActive {
                            TagChip(text: "Неактивен", tint: .secondary)
                        }
                    }
                }
                Spacer(minLength: 0)
            }

            if !member.notes.isEmpty {
                Text(member.notes)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
            }

            Divider()

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("1-on-1")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(.tertiary)
                    if let last {
                        Text(RUDate.day(last.date))
                            .font(.system(size: 12, weight: .medium))
                        if let followUp {
                            Text(followUp.isOverdue() ? "следующая просрочена" : "следующая \(RUDate.dueLabel(for: followUp))")
                                .font(.system(size: 10.5))
                                .foregroundStyle(followUp.isOverdue() ? AppTheme.red : .secondary)
                        } else {
                            Text("следующая не назначена")
                                .font(.system(size: 10.5))
                                .foregroundStyle(.tertiary)
                        }
                    } else {
                        Text("ещё не было")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 4)
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Открытых действий")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(.tertiary)
                    Text("\(openActions.count)")
                        .font(.system(size: 19, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(openActions.isEmpty ? Color.secondaryText : Color.primary)
                }
            }

            HStack(spacing: 8) {
                Button {
                    store.newOneOnOne(memberID: member.id)
                } label: {
                    Label("1-on-1", systemImage: "bubble.left.and.bubble.right")
                }
                .buttonStyle(.bordered)
                .tint(AppTheme.accent)

                Button {
                    store.editTeamMember(member)
                } label: {
                    Label("Профиль", systemImage: "pencil")
                }
                .buttonStyle(.bordered)
                .tint(.secondary)
                Spacer(minLength: 0)
            }
        }
        .appCard(padding: 16)
        .opacity(member.isActive ? 1 : 0.72)
    }
}
