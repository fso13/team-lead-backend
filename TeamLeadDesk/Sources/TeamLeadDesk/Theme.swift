import SwiftUI
import AppKit
import Charts

enum AppTheme {
    static let accent = Color(red: 0.88, green: 0.33, blue: 0.17)
    static let accentSoft = Color(red: 0.98, green: 0.91, blue: 0.86)
    static let ink = Color(nsColor: .labelColor)
    static let slate = Color(nsColor: .secondaryLabelColor)
    static let teal = Color(nsColor: .systemTeal)
    static let blue = Color(nsColor: .systemBlue)
    static let red = Color(nsColor: .systemRed)
    static let green = Color(nsColor: .systemGreen)
    static let sidebarWidth: CGFloat = 232
}

extension Color {
    static let appAccent = AppTheme.accent
    static let cardBackground = Color(nsColor: .controlBackgroundColor)
    static let windowBackground = Color(nsColor: .windowBackgroundColor)
    static let separator = Color(nsColor: .separatorColor)
    static let secondaryText = Color(nsColor: .secondaryLabelColor)
}

enum RUDate {
    private static let locale = Locale(identifier: "ru_RU")

    private static let dayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate("d MMM yyyy")
        return formatter
    }()

    private static let dayTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate("d MMM, HH:mm")
        return formatter
    }()

    private static let longDayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate("EEEE, d MMMM")
        return formatter
    }()

    static func day(_ date: Date) -> String {
        dayFormatter.string(from: date)
    }

    static func dayTime(_ date: Date) -> String {
        dayTimeFormatter.string(from: date)
    }

    static func longDay(_ date: Date) -> String {
        longDayFormatter.string(from: date)
    }

    static func dayDifference(from base: Date, to date: Date) -> Int {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: base)
        let end = calendar.startOfDay(for: date)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }

    static func dueLabel(for date: Date, relativeTo now: Date = Date()) -> String {
        let days = dayDifference(from: now, to: date)
        switch days {
        case 0: return "сегодня"
        case 1: return "завтра"
        case -1: return "вчера"
        case let value where value > 1: return "через \(value) дн."
        case let value where value < -1: return "\(abs(value)) дн. назад"
        default: return day(date)
        }
    }
}

extension Date {
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    var isToday: Bool {
        Calendar.current.isDateInToday(self)
    }

    func isOverdue(relativeTo now: Date = Date()) -> Bool {
        startOfDay < Calendar.current.startOfDay(for: now)
    }
}

extension UpcomingEvent.Accent {
    var color: Color {
        switch self {
        case .orange: return AppTheme.accent
        case .blue: return AppTheme.blue
        case .teal: return AppTheme.teal
        case .gray: return .secondary
        }
    }
}

struct CardModifier: ViewModifier {
    var padding: CGFloat = 18

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.07), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 3)
    }
}

extension View {
    func appCard(padding: CGFloat = 18) -> some View {
        modifier(CardModifier(padding: padding))
    }

    func pageBackground() -> some View {
        background(Color.windowBackground)
    }
}

struct PageHeader<Trailing: View>: View {
    let title: String
    let subtitle: String?
    @ViewBuilder var trailing: () -> Trailing

    init(title: String, subtitle: String? = nil, @ViewBuilder trailing: @escaping () -> Trailing) {
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing
    }

    var body: some View {
        HStack(alignment: .top, spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(title)
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                if let subtitle, !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: 12)
            trailing()
        }
    }
}

extension PageHeader where Trailing == EmptyView {
    init(title: String, subtitle: String? = nil) {
        self.init(title: title, subtitle: subtitle) { EmptyView() }
    }
}

struct SearchField: View {
    @Binding var text: String
    var placeholder: String = "Поиск"

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
                .font(.system(size: 13))
            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
                .help("Очистить поиск")
                .accessibilityLabel("Очистить поиск")
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 11)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Color.primary.opacity(0.08)))
    }
}

struct TagChip: View {
    let text: String
    var tint: Color = .secondary

    var body: some View {
        Text(text)
            .font(.system(size: 10.5, weight: .semibold))
            .foregroundStyle(tint)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(tint.opacity(0.11), in: Capsule())
    }
}

struct StatusPill: View {
    let text: String
    let tint: Color
    var systemImage: String? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let systemImage {
                Image(systemName: systemImage)
                    .font(.system(size: 10, weight: .semibold))
            }
            Text(text)
                .font(.system(size: 10.5, weight: .semibold))
        }
        .foregroundStyle(tint)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(tint.opacity(0.12), in: Capsule())
    }
}

struct InitialsAvatar: View {
    let initials: String
    var imageData: Data? = nil
    var color: Color = AppTheme.blue
    var size: CGFloat = 42

    var body: some View {
        ZStack {
            if let imageData, let image = NSImage(data: imageData) {
                Image(nsImage: image)
                    .resizable()
                    .scaledToFill()
            } else {
                Text(initials)
                    .font(.system(size: size * 0.34, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: size, height: size)
        .background(
            LinearGradient(
                colors: [color.opacity(0.95), color.opacity(0.65)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
        .clipShape(Circle())
        .overlay(Circle().strokeBorder(Color.primary.opacity(0.08), lineWidth: 1))
    }
}

struct TagEditor: View {
    let label: String
    @Binding var tags: [String]
    @State private var draft = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            HStack(spacing: 6) {
                TextField("Добавить тег и нажать Return", text: $draft)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { addTag() }
                Button("Добавить") { addTag() }
                    .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            if !tags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(tags, id: \.self) { tag in
                            HStack(spacing: 4) {
                                Text(tag)
                                Button {
                                    tags.removeAll { $0 == tag }
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.system(size: 8, weight: .bold))
                                }
                                .buttonStyle(.plain)
                            }
                            .font(.system(size: 10.5, weight: .semibold))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.secondary.opacity(0.12), in: Capsule())
                            .fixedSize()
                        }
                    }
                }
            }
        }
    }

    private func addTag() {
        let value = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }
        if !tags.contains(value) {
            tags.append(value)
        }
        draft = ""
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(.secondary)
            Text(title)
                .font(.system(size: 18, weight: .semibold, design: .rounded))
            Text(message)
                .font(.system(size: 13))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 420)
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .buttonStyle(PrimaryButtonStyle())
                    .tint(AppTheme.accent)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(36)
    }
}

struct MetricSparkline: View {
    let entries: [MetricEntry]
    var tint: Color = AppTheme.accent
    var height: CGFloat = 44

    var body: some View {
        if entries.isEmpty {
            RoundedRectangle(cornerRadius: 6)
                .fill(Color.secondary.opacity(0.06))
                .frame(height: height)
                .overlay(
                    Text("нет данных")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                )
        } else {
            Chart(entries.sorted { $0.date < $1.date }) { entry in
                AreaMark(
                    x: .value("Дата", entry.date),
                    y: .value("Значение", entry.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(
                    LinearGradient(
                        colors: [tint.opacity(0.28), tint.opacity(0.02)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                LineMark(
                    x: .value("Дата", entry.date),
                    y: .value("Значение", entry.value)
                )
                .interpolationMethod(.catmullRom)
                .foregroundStyle(tint)
                .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
            }
            .chartXAxis(.hidden)
            .chartYAxis(.hidden)
            .frame(height: height)
        }
    }
}

struct MetricTile: View {
    let definition: MetricDefinition
    let entries: [MetricEntry]
    var tint: Color = AppTheme.accent

    var body: some View {
        let latest = entries.sorted { $0.date > $1.date }.first
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(definition.name)
                    .font(.system(size: 11.5, weight: .semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer(minLength: 4)
                Image(systemName: definition.category.icon)
                    .font(.system(size: 11))
                    .foregroundStyle(tint)
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(latest.map { formatMetricValue($0.value) } ?? "—")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .monospacedDigit()
                if let latest {
                    Text(definition.unit)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 2)
                    Text(RUDate.day(latest.date))
                        .font(.system(size: 9.5))
                        .foregroundStyle(.tertiary)
                }
            }
            MetricSparkline(entries: entries, tint: tint, height: 34)
        }
        .padding(12)
        .background(Color.windowBackground.opacity(0.55), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.06))
        )
    }
}

func formatMetricValue(_ value: Double) -> String {
    if value.rounded() == value {
        return String(format: "%.0f", value)
    }
    let formatter = NumberFormatter()
    formatter.locale = Locale(identifier: "ru_RU")
    formatter.maximumFractionDigits = 2
    formatter.minimumFractionDigits = 0
    return formatter.string(from: NSNumber(value: value)) ?? String(value)
}

func moodTitle(_ mood: Int) -> String {
    switch mood {
    case 1: return "Тяжело"
    case 2: return "Напряжённо"
    case 3: return "Нормально"
    case 4: return "Хорошо"
    default: return "Отлично"
    }
}

func moodTint(_ mood: Int) -> Color {
    switch mood {
    case 1, 2: return AppTheme.red
    case 3: return AppTheme.accent
    default: return AppTheme.green
    }
}

extension MeetingStatus {
    var tint: Color {
        switch self {
        case .planned: return AppTheme.blue
        case .done: return AppTheme.green
        case .cancelled: return .secondary
        }
    }

    var icon: String {
        switch self {
        case .planned: return "clock"
        case .done: return "checkmark"
        case .cancelled: return "xmark"
        }
    }
}

extension MetricCategory {
    var tint: Color {
        switch self {
        case .delivery: return AppTheme.blue
        case .flow: return AppTheme.teal
        case .quality: return AppTheme.accent
        case .team: return AppTheme.green
        }
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        PrimaryButtonStyleBody(configuration: configuration)
    }
}

private struct PrimaryButtonStyleBody: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(.white)
            .padding(.vertical, 7)
            .padding(.horizontal, 11)
            .background(
                AppTheme.accent.opacity(isEnabled ? (configuration.isPressed ? 0.72 : 1) : 0.32),
                in: RoundedRectangle(cornerRadius: 9, style: .continuous)
            )
            .opacity(isEnabled ? 1 : 0.65)
    }
}
