import SwiftUI
import AppKit

struct ContentView: View {
    @EnvironmentObject private var store: AppStore

    var body: some View {
        NavigationSplitView {
            SidebarView()
                .navigationSplitViewColumnWidth(min: 210, ideal: AppTheme.sidebarWidth, max: 270)
        } detail: {
            SectionView(section: store.section ?? .dashboard)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.windowBackground)
        }
        .navigationSplitViewStyle(.balanced)
        .toolbar {
            ToolbarItemGroup(placement: .primaryAction) {
                Button {
                    store.section = .search
                } label: {
                    Label("Поиск", systemImage: "magnifyingglass")
                }
                .help("Глобальный поиск (⌘K)")

                Menu {
                    Button { store.newMeeting() } label: {
                        Label("Новая встреча", systemImage: "calendar")
                    }
                    Button { store.newOneOnOne() } label: {
                        Label("Новый 1-on-1", systemImage: "bubble.left.and.bubble.right")
                    }
                    Button { store.newAction() } label: {
                        Label("Новое действие", systemImage: "checklist")
                    }
                    Button { store.newNote() } label: {
                        Label("Новая заметка", systemImage: "note.text")
                    }
                    Divider()
                    Button { store.newTeamMember() } label: {
                        Label("Новый участник", systemImage: "person.badge.plus")
                    }
                    Button { store.newMetricDefinition() } label: {
                        Label("Новая метрика", systemImage: "chart.xyaxis.line")
                    }
                } label: {
                    Label("Создать", systemImage: "plus")
                }
                .help("Создать запись")

                SettingsLink {
                    Label("Настройки", systemImage: "gearshape")
                }
                .help("Настройки (⌘,)")
            }
        }
        .sheet(item: $store.editor) { route in
            EditorRoot(route: route)
                .environmentObject(store)
        }
        .alert(item: $store.calendarAlert) { alert in
            if alert.openAutomationSettings {
                return Alert(
                    title: Text(alert.title),
                    message: Text(alert.message),
                    primaryButton: .default(Text("Открыть настройки")) {
                        openAutomationSettings()
                    },
                    secondaryButton: .cancel(Text("OK"))
                )
            }
            return Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(Text("OK"))
            )
        }
        .alert(item: $store.exportAlert) { alert in
            if let url = alert.revealURL {
                return Alert(
                    title: Text(alert.title),
                    message: Text(alert.message),
                    primaryButton: .default(Text("Показать в Finder")) {
                        NSWorkspace.shared.activateFileViewerSelecting([url])
                    },
                    secondaryButton: .cancel(Text("OK"))
                )
            }
            return Alert(
                title: Text(alert.title),
                message: Text(alert.message),
                dismissButton: .default(Text("OK"))
            )
        }
        .frame(minWidth: 1060, minHeight: 700)
        .tint(AppTheme.accent)
    }

    private func openAutomationSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation") {
            NSWorkspace.shared.open(url)
        }
    }
}

struct SidebarView: View {
    @EnvironmentObject private var store: AppStore

    private let groups: [SidebarGroup] = [
        SidebarGroup(title: "Работа", sections: [.dashboard, .team, .oneOnOnes, .meetings, .actions]),
        SidebarGroup(title: "Результат", sections: [.metrics, .notes, .templates]),
        SidebarGroup(title: "Сервис", sections: [.search])
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 11) {
                ZStack {
                    RoundedRectangle(cornerRadius: 11, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.accent, Color(red: 0.99, green: 0.55, blue: 0.29)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    Image(systemName: "person.3.fill")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .frame(width: 38, height: 38)

                VStack(alignment: .leading, spacing: 1) {
                    Text("Тимлид")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                    Text(store.displayTeamName)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 10)

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(groups) { group in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(group.title)
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.secondary)
                                .textCase(.uppercase)
                                .padding(.horizontal, 12)
                                .padding(.bottom, 2)
                            ForEach(group.sections) { section in
                                SidebarItemView(
                                    section: section,
                                    isSelected: (store.section ?? .dashboard) == section,
                                    badge: badge(for: section)
                                ) {
                                    store.section = section
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 8)
                .padding(.top, 2)
                .padding(.bottom, 16)
            }
        }
        .background(.regularMaterial)
    }

    private func badge(for section: AppSection) -> Int {
        switch section {
        case .actions:
            return store.openActions.count
        default:
            return 0
        }
    }
}

private struct SidebarGroup: Identifiable {
    let title: String
    let sections: [AppSection]

    var id: String { title }
}

private struct SidebarItemView: View {
    let section: AppSection
    let isSelected: Bool
    let badge: Int
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: section.icon)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(isSelected ? AppTheme.accent : .secondary)
                    .frame(width: 18)

                Text(section.title)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                    .foregroundStyle(.primary)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if badge > 0 {
                    Text("\(badge)")
                        .font(.system(size: 10.5, weight: .semibold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.primary.opacity(0.07), in: Capsule())
                }
            }
            .padding(.vertical, 7)
            .padding(.horizontal, 10)
            .background(background, in: RoundedRectangle(cornerRadius: 9, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .accessibilityLabel(section.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var background: Color {
        if isSelected {
            return AppTheme.accent.opacity(0.11)
        }
        if isHovered {
            return Color.primary.opacity(0.05)
        }
        return .clear
    }
}

struct SectionView: View {
    let section: AppSection

    var body: some View {
        switch section {
        case .dashboard:
            DashboardView()
        case .team:
            TeamView()
        case .oneOnOnes:
            OneOnOnesView()
        case .meetings:
            MeetingsView()
        case .actions:
            ActionsView()
        case .metrics:
            MetricsView()
        case .notes:
            NotesView()
        case .templates:
            TemplatesView()
        case .search:
            SearchView()
        }
    }
}
