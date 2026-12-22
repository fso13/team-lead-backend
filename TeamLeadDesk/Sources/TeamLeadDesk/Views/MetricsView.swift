import SwiftUI
import Charts

struct MetricsView: View {
    @EnvironmentObject private var store: AppStore
    @State private var selectedMetricID: String?
    @State private var searchText = ""

    private var definitions: [MetricDefinition] {
        let filtered = store.data.metricDefinitions.filter { definition in
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return true }
            return [definition.name, definition.summary, definition.howToMeasure, definition.category.title]
                .joined(separator: " ")
                .localizedCaseInsensitiveContains(searchText)
        }
        return filtered.sorted { lhs, rhs in
            if lhs.category != rhs.category { return categoryIndex(lhs.category) < categoryIndex(rhs.category) }
            return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
        }
    }

    private var selectedDefinition: MetricDefinition? {
        if let selectedMetricID, let definition = store.data.metricDefinitions.first(where: { $0.id == selectedMetricID }) {
            return definition
        }
        return definitions.first ?? store.data.metricDefinitions.first
    }

    private var selectedEntries: [MetricEntry] {
        guard let selectedDefinition else { return [] }
        return store.data.metricEntries
            .filter { $0.metricID == selectedDefinition.id }
            .sorted { $0.date < $1.date }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(
                    title: "Метрики",
                    subtitle: "DORA, поток, SLO и здоровье команды. Смотрите тренд и контекст, а не отдельное число."
                ) {
                    HStack(spacing: 8) {
                        ExportMenuButton(
                            document: {
                                ExportService.metricsDocument(store.data.metricDefinitions, store: store)
                            },
                            isEnabled: !store.data.metricDefinitions.isEmpty
                        )

                        Button {
                            store.newMetricDefinition()
                        } label: {
                            Label("Добавить метрику", systemImage: "plus")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .tint(AppTheme.accent)
                    }
                }

                if store.data.metricDefinitions.isEmpty {
                    EmptyStateView(
                        icon: "chart.xyaxis.line",
                        title: "Метрик пока нет",
                        message: "Добавьте метрику или загрузите демо-данные в настройках.",
                        actionTitle: "Добавить метрику",
                        action: { store.newMetricDefinition() }
                    )
                    .appCard(padding: 20)
                } else {
                    HStack(alignment: .top, spacing: 20) {
                        metricSidebar
                            .frame(width: 245)
                        Divider()
                        metricDetail
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                    }
                }
            }
            .padding(26)
        }
    }

    private var metricSidebar: some View {
        VStack(alignment: .leading, spacing: 12) {
            SearchField(text: $searchText, placeholder: "Найти метрику")

            if definitions.isEmpty {
                Text("Ничего не найдено")
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
            } else {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(MetricCategory.allCases) { category in
                        let categoryDefinitions = definitions.filter { $0.category == category }
                        if !categoryDefinitions.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                Label(category.title, systemImage: category.icon)
                                    .font(.system(size: 10.5, weight: .bold))
                                    .foregroundStyle(.secondary)
                                    .textCase(.uppercase)
                                ForEach(categoryDefinitions) { definition in
                                    metricSidebarRow(definition)
                                }
                            }
                        }
                    }
                }
                .padding(.bottom, 8)
            }
        }
    }

    private func metricSidebarRow(_ definition: MetricDefinition) -> some View {
        let selected = selectedDefinition?.id == definition.id
        let latest = store.latestMetricEntry(for: definition.id)
        return Button {
            selectedMetricID = definition.id
        } label: {
            HStack(alignment: .center, spacing: 8) {
                Circle()
                    .fill(definition.category.tint.opacity(selected ? 1 : 0.6))
                    .frame(width: 7, height: 7)
                VStack(alignment: .leading, spacing: 1) {
                    Text(definition.name)
                        .font(.system(size: 12, weight: selected ? .semibold : .regular))
                        .foregroundStyle(selected ? .primary : .secondary)
                        .lineLimit(1)
                    Text(latest.map { "\(formatMetricValue($0.value)) \(definition.unit)" } ?? "нет значений")
                        .font(.system(size: 10))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 6)
            .padding(.horizontal, 8)
            .background(
                selected ? definition.category.tint.opacity(0.11) : Color.clear,
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var metricDetail: some View {
        if let definition = selectedDefinition {
            let entries = selectedEntries
            VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .top, spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(definition.category.tint.opacity(0.12))
                            Image(systemName: definition.category.icon)
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundStyle(definition.category.tint)
                        }
                        .frame(width: 46, height: 46)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(definition.name)
                                .font(.system(size: 22, weight: .bold, design: .rounded))
                            HStack(spacing: 6) {
                                TagChip(text: definition.category.title, tint: definition.category.tint)
                                if definition.isBuiltIn {
                                    TagChip(text: "Базовый шаблон", tint: .secondary)
                                }
                            }
                        }
                        Spacer(minLength: 4)
                        HStack(spacing: 8) {
                            ExportMenuButton(
                                document: {
                                    ExportService.metricDocument(definition, store: store)
                                }
                            )
                            Button {
                                store.editMetricDefinition(definition)
                            } label: {
                                Label("Редактировать", systemImage: "pencil")
                            }
                            .buttonStyle(.bordered)
                        }
                    }

                    latestMetricCard(definition: definition, entries: entries)

                    if entries.isEmpty {
                        EmptyStateView(
                            icon: "chart.xyaxis.line",
                            title: "Значений пока нет",
                            message: "Добавьте первое значение — график покажет динамику.",
                            actionTitle: "Добавить значение",
                            action: { store.newMetricEntry(for: definition) }
                        )
                        .appCard(padding: 18)
                    } else {
                        chartCard(definition: definition, entries: entries)
                        entriesCard(definition: definition, entries: entries)
                    }

                    definitionCard(definition)
                }
                .padding(.trailing, 6)
                .padding(.bottom, 12)
        } else {
            EmptyStateView(
                icon: "chart.xyaxis.line",
                title: "Выберите метрику",
                message: "Слева — доступные метрики."
            )
        }
    }

    private func latestMetricCard(definition: MetricDefinition, entries: [MetricEntry]) -> some View {
        let latest = entries.last
        let previous = entries.dropLast().last
        let delta: Double? = {
            guard let latest, let previous else { return nil }
            return latest.value - previous.value
        }()

        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Последнее значение")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.secondary)
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text(latest.map { formatMetricValue($0.value) } ?? "—")
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .monospacedDigit()
                        Text(definition.unit)
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                    if let latest {
                        Text("от \(RUDate.day(latest.date))")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if let delta {
                    VStack(alignment: .trailing, spacing: 3) {
                        Image(systemName: delta >= 0 ? "arrow.up.right" : "arrow.down.right")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(delta >= 0 ? AppTheme.accent : AppTheme.teal)
                        Text("к прошлому: \(delta >= 0 ? "+" : "")\(formatMetricValue(delta))")
                            .font(.system(size: 10.5))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            if !definition.target.isEmpty {
                Label("Ориентир: \(definition.target)", systemImage: "target")
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 18)
    }

    private func chartCard(definition: MetricDefinition, entries: [MetricEntry]) -> some View {
        let tint = definition.category.tint
        return Chart(entries) { entry in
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
            .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
            PointMark(
                x: .value("Дата", entry.date),
                y: .value("Значение", entry.value)
            )
            .foregroundStyle(tint)
            .symbolSize(26)
        }
        .chartXAxis {
            AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                AxisGridLine()
                AxisTick()
                AxisValueLabel(format: .dateTime.day().month(.abbreviated))
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading) { _ in
                AxisGridLine()
                AxisTick()
                AxisValueLabel()
            }
        }
        .chartLegend(.hidden)
        .frame(height: 230)
        .padding(18)
        .appCard(padding: 0)
    }

    private func entriesCard(definition: MetricDefinition, entries: [MetricEntry]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Журнал значений")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                Spacer()
                Button {
                    store.newMetricEntry(for: definition)
                } label: {
                    Label("Добавить значение", systemImage: "plus")
                }
                .buttonStyle(.bordered)
            }
            ForEach(entries.reversed()) { entry in
                HStack(alignment: .top, spacing: 8) {
                    Text(formatMetricValue(entry.value))
                        .font(.system(size: 12, weight: .semibold))
                        .monospacedDigit()
                        .frame(width: 62, alignment: .leading)
                    Text(definition.unit)
                        .font(.system(size: 10))
                        .foregroundStyle(.secondary)
                        .frame(width: 68, alignment: .leading)
                    Text(RUDate.day(entry.date))
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .frame(width: 90, alignment: .leading)
                    Text(entry.note.isEmpty ? "—" : entry.note)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    Button {
                        store.deleteMetricEntry(entry.id)
                    } label: {
                        Image(systemName: "trash")
                    }
                    .buttonStyle(.plain)
                    .foregroundStyle(.secondary)
                    .help("Удалить значение")
                    .accessibilityLabel("Удалить значение")
                }
                Divider()
            }
        }
        .appCard(padding: 16)
    }

    private func definitionCard(_ definition: MetricDefinition) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Определение")
                .font(.system(size: 14, weight: .semibold, design: .rounded))
            Text(definition.summary)
                .font(.system(size: 12.5))
                .foregroundStyle(.secondary)
            Divider()
            Text("Как считать")
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            Text(definition.howToMeasure)
                .font(.system(size: 12))
                .foregroundStyle(.secondary)
            if !definition.target.isEmpty {
                Divider()
                Label("Ориентир: \(definition.target)", systemImage: "target")
                    .font(.system(size: 11.5))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCard(padding: 16)
    }

    private func categoryIndex(_ category: MetricCategory) -> Int {
        MetricCategory.allCases.firstIndex(of: category) ?? 0
    }
}
