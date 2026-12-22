import SwiftUI

@main
struct TeamLeadDeskApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup("Тимлид") {
            ContentView()
                .environmentObject(store)
                .environment(\.locale, Locale(identifier: "ru_RU"))
                .tint(AppTheme.accent)
        }
        .defaultSize(width: 1280, height: 840)
        .commands {
            CommandMenu("Создать") {
                Button("Новая встреча") { store.newMeeting() }
                Button("Новый 1-on-1") { store.newOneOnOne() }
                Button("Новое действие") { store.newAction() }
                Button("Новая заметка") { store.newNote() }
                Divider()
                Button("Новый участник") { store.newTeamMember() }
                Button("Новая метрика") { store.newMetricDefinition() }
            }
            CommandMenu("Перейти") {
                Button("Поиск") { store.section = .search }
                    .keyboardShortcut("k", modifiers: .command)
            }
        }

        Settings {
            SettingsView()
                .environmentObject(store)
                .environment(\.locale, Locale(identifier: "ru_RU"))
        }
    }
}
