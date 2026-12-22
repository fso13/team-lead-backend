import SwiftUI
import AppKit
import UniformTypeIdentifiers

struct SettingsView: View {
    @EnvironmentObject private var store: AppStore

    @AppStorage(CalendarPreferences.enabledKey) private var calendarEnabled = true
    @AppStorage(CalendarPreferences.inviteKey) private var calendarInviteAttendees = true
    @AppStorage(CalendarPreferences.calendarIDKey) private var calendarID = ""
    @AppStorage(CalendarPreferences.calendarNameKey) private var calendarName = ""
    @State private var calendars: [CalendarDescriptor] = []
    @State private var calendarError: String?

    enum ResetKind {
        case demo
        case clear

        var confirmTitle: String {
            switch self {
            case .demo: return "Загрузить"
            case .clear: return "Очистить"
            }
        }

        var message: String {
            switch self {
            case .demo:
                return "Текущие данные будут заменены примером команды «Платежи»."
            case .clear:
                return "Останутся только базовые определения метрик. Команда, встречи, 1-on-1, действия и заметки будут удалены."
            }
        }
    }

    struct Message: Identifiable {
        let id = UUID()
        let title: String
        let text: String
    }

    @State private var pendingImportURL: URL?
    @State private var showImportConfirmation = false
    @State private var resetKind: ResetKind = .demo
    @State private var showResetConfirmation = false
    @State private var message: Message?

    private var version: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Настройки")
                        .font(.system(size: 25, weight: .bold, design: .rounded))
                    Text("Данные хранятся только на этом Mac. Экспортируйте копию, чтобы не потерять историю.")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                }
                .padding(.bottom, 4)

                settingsCard("Команда") {
                    LabeledTextField(title: "Название команды", text: $store.data.teamName, prompt: "Например, Платежи")
                    Text("Название используется на рабочем столе и в заголовке приложения.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                settingsCard("Календарь") {
                    Toggle("Создавать события в Apple Calendar", isOn: $calendarEnabled)
                        .toggleStyle(.switch)
                    Text("При первом сохранении запланированной встречи событие будет создано в выбранном календаре. Для встреч в статусе «Проведена» и «Отменена» событие не создаётся.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    if calendarEnabled {
                        Divider()

                        if calendars.isEmpty {
                            HStack(spacing: 8) {
                                Button {
                                    loadCalendars()
                                } label: {
                                    Label("Загрузить календари", systemImage: "calendar")
                                }
                                .buttonStyle(.bordered)
                                if !calendarName.isEmpty {
                                    Text("Выбран: \(calendarName)")
                                        .font(.system(size: 11))
                                        .foregroundStyle(.secondary)
                                        .lineLimit(1)
                                }
                            }
                            if calendarName.isEmpty {
                                Text("Календарь пока не выбран — при сохранении встречи будет использован первый доступный.")
                                    .font(.system(size: 11))
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        } else {
                            HStack(spacing: 8) {
                                Picker("Календарь", selection: $calendarID) {
                                    ForEach(calendars) { calendar in
                                        Text(calendar.name).tag(calendar.id)
                                    }
                                }
                                .labelsHidden()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .onChange(of: calendarID) { _, newValue in
                                    calendarName = calendars.first(where: { $0.id == newValue })?.name ?? ""
                                }

                                Button("Обновить") {
                                    loadCalendars()
                                }
                                .buttonStyle(.bordered)
                            }
                        }

                        Toggle("Приглашать участников встречи", isOn: $calendarInviteAttendees)
                            .toggleStyle(.switch)
                        Text("Приглашения получат участники из команды с заполненным email. Email из поля «Другие участники» тоже учитывается. Если email нет, приглашение не отправляется.")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text("При первом обращении macOS попросит разрешение на управление Calendar. Приглашения отправляет сам Календарь, если выбранный календарь поддерживает приглашения.")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if let calendarError {
                            Text(calendarError)
                                .font(.system(size: 11))
                                .foregroundStyle(AppTheme.red)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
                .onChange(of: calendarEnabled) { _, isEnabled in
                    if isEnabled && calendars.isEmpty {
                        loadCalendars()
                    }
                }

                settingsCard("Данные") {
                    Text("Файл данных")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Text(store.fileURL.path)
                        .font(.system(size: 11, design: .monospaced))
                        .textSelection(.enabled)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        Button {
                            store.save()
                            NSWorkspace.shared.activateFileViewerSelecting([store.fileURL])
                        } label: {
                            Label("Показать в Finder", systemImage: "folder")
                        }
                        .buttonStyle(.bordered)
                    }

                    Divider()

                    HStack(spacing: 8) {
                        Button {
                            exportData()
                        } label: {
                            Label("Экспортировать JSON", systemImage: "square.and.arrow.up")
                        }
                        .buttonStyle(.bordered)

                        Button {
                            chooseImportFile()
                        } label: {
                            Label("Импортировать JSON", systemImage: "square.and.arrow.down")
                        }
                        .buttonStyle(.bordered)
                    }
                    Text("Импорт заменит текущие данные целиком. Перед импортом лучше сделать экспорт.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                settingsCard("Сброс") {
                    HStack(spacing: 8) {
                        Button {
                            resetKind = .demo
                            showResetConfirmation = true
                        } label: {
                            Label("Демо-данные", systemImage: "sparkles")
                        }
                        .buttonStyle(.bordered)

                        Button(role: .destructive) {
                            resetKind = .clear
                            showResetConfirmation = true
                        } label: {
                            Label("Очистить всё", systemImage: "trash")
                        }
                        .buttonStyle(.bordered)
                        .tint(AppTheme.red)
                    }
                    Text("Демо-данные — пример команды «Платежи». Очистка оставляет только базовые определения метрик.")
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                }

                settingsCard("О приложении") {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Тимлид")
                                .font(.system(size: 15, weight: .semibold, design: .rounded))
                            Text("Локальное рабочее место тимлида: встречи, 1-on-1, действия, метрики и заметки.")
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("Версия \(version)")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(22)
        }
        .frame(width: 640, height: 710)
        .alert(
            "Импортировать данные?",
            isPresented: $showImportConfirmation
        ) {
            Button("Импортировать", role: .destructive) {
                performImport()
            }
            Button("Отмена", role: .cancel) {
                pendingImportURL = nil
            }
        } message: {
            Text("Текущие данные будут заменены содержимым выбранного файла.")
        }
        .alert(item: $message) { message in
            Alert(title: Text(message.title), message: Text(message.text), dismissButton: .default(Text("OK")))
        }
        .confirmationDialog(
            "Сбросить данные?",
            isPresented: $showResetConfirmation,
            titleVisibility: .visible
        ) {
            Button(resetKind.confirmTitle, role: .destructive) {
                performReset()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            Text(resetKind.message)
        }
    }

    private func loadCalendars() {
        do {
            let writable = try CalendarService.shared.fetchCalendars()
                .filter(\.writable)
            calendars = writable
            calendarError = nil

            if let first = writable.first {
                if calendarID.isEmpty || !writable.contains(where: { $0.id == calendarID }) {
                    calendarID = first.id
                    calendarName = first.name
                } else if let selected = writable.first(where: { $0.id == calendarID }) {
                    calendarName = selected.name
                }
            } else {
                calendarError = CalendarServiceError.noWritableCalendars.localizedDescription
            }
        } catch {
            calendars = []
            calendarError = error.localizedDescription
        }
    }

    private func settingsCard<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            Text(title)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 18)
    }

    private func exportData() {
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.json]
        panel.nameFieldStringValue = "timlid-backup.json"
        panel.title = "Экспорт данных"
        panel.message = "Сохраните резервную копию данных приложения."
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try store.exportData(to: url)
            message = Message(title: "Готово", text: "Данные экспортированы в \(url.lastPathComponent).")
        } catch {
            message = Message(title: "Не удалось экспортировать", text: error.localizedDescription)
        }
    }

    private func chooseImportFile() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.json]
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.title = "Импорт данных"
        guard panel.runModal() == .OK, let url = panel.url else { return }
        pendingImportURL = url
        showImportConfirmation = true
    }

    private func performImport() {
        guard let url = pendingImportURL else { return }
        do {
            try store.importData(from: url)
            message = Message(title: "Готово", text: "Данные загружены из \(url.lastPathComponent).")
        } catch {
            message = Message(title: "Не удалось импортировать", text: error.localizedDescription)
        }
        pendingImportURL = nil
    }

    private func performReset() {
        switch resetKind {
        case .demo:
            store.resetToSample()
            message = Message(title: "Готово", text: "Загружены демо-данные.")
        case .clear:
            store.clearAll()
            message = Message(title: "Готово", text: "Данные очищены. Остались базовые метрики.")
        }
    }
}
