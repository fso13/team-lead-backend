import SwiftUI

struct MetricDefinitionEditor: View {
    @EnvironmentObject private var store: AppStore

    private let id: String
    private let isBuiltIn: Bool
    @State private var name: String
    @State private var unit: String
    @State private var category: MetricCategory
    @State private var summary: String
    @State private var howToMeasure: String
    @State private var target: String

    init(definition: MetricDefinition?) {
        self.id = definition?.id ?? UUID().uuidString
        self.isBuiltIn = definition?.isBuiltIn ?? false
        _name = State(initialValue: definition?.name ?? "")
        _unit = State(initialValue: definition?.unit ?? "")
        _category = State(initialValue: definition?.category ?? .delivery)
        _summary = State(initialValue: definition?.summary ?? "")
        _howToMeasure = State(initialValue: definition?.howToMeasure ?? "")
        _target = State(initialValue: definition?.target ?? "")
    }

    private var isExisting: Bool {
        store.data.metricDefinitions.contains { $0.id == id }
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var deleteTitle: String? {
        isExisting && !isBuiltIn ? "Удалить метрику?" : nil
    }

    var body: some View {
        EditorScaffold(
            title: isExisting ? "Метрика" : "Новая метрика",
            subtitle: "Определение должно отвечать на вопрос: что считаем, где берём данные и как читаем.",
            width: 760,
            height: 760,
            canSave: canSave,
            deleteTitle: deleteTitle,
            deleteMessage: deleteTitle == nil ? nil : "Все значения этой метрики также будут удалены.",
            onDelete: deleteTitle == nil ? nil : { store.deleteMetricDefinition(id) },
            onSave: {
                store.saveMetricDefinition(
                    MetricDefinition(
                        id: id,
                        name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                        unit: unit.trimmingCharacters(in: .whitespacesAndNewlines),
                        category: category,
                        summary: summary,
                        howToMeasure: howToMeasure,
                        target: target.trimmingCharacters(in: .whitespacesAndNewlines),
                        isBuiltIn: isBuiltIn
                    )
                )
            }
        ) {
            VStack(alignment: .leading, spacing: 18) {
                EditorSection("Основное") {
                    HStack(alignment: .top, spacing: 14) {
                        LabeledTextField(title: "Название", text: $name, prompt: "Например, Deployment frequency")
                        LabeledTextField(title: "Единица", text: $unit, prompt: "релизов/нед, %")
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Категория")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Picker("Категория", selection: $category) {
                            ForEach(MetricCategory.allCases) { value in
                                Label(value.title, systemImage: value.icon).tag(value)
                            }
                        }
                        .labelsHidden()
                    }
                    LabeledTextField(title: "Ориентир", text: $target, prompt: "Тренд, цель или диапазон")
                }

                Divider()

                EditorSection("Определение") {
                    LabeledTextEditor(
                        title: "Что показывает",
                        text: $summary,
                        placeholder: "Коротко: на какой вопрос отвечает метрика?",
                        height: 74
                    )
                    LabeledTextEditor(
                        title: "Как считать",
                        text: $howToMeasure,
                        placeholder: "Источник данных, формула, что входит и что не входит.",
                        height: 150
                    )
                    if isBuiltIn {
                        Label("Базовый шаблон: его можно адаптировать, но нельзя удалить.", systemImage: "info.circle")
                            .font(.system(size: 11))
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
    }
}
