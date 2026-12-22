import SwiftUI

struct MetricEntryEditor: View {
    @EnvironmentObject private var store: AppStore

    let definition: MetricDefinition
    @State private var date: Date = Date()
    @State private var value: Double = 0
    @State private var note: String = ""

    var body: some View {
        EditorScaffold(
            title: "Добавить значение",
            subtitle: "\(definition.name) · \(definition.unit)",
            width: 520,
            height: 460,
            onSave: {
                store.addMetricEntry(
                    MetricEntry(
                        metricID: definition.id,
                        date: date,
                        value: value,
                        note: note.trimmingCharacters(in: .whitespacesAndNewlines)
                    )
                )
            }
        ) {
            VStack(alignment: .leading, spacing: 18) {
                LabeledTextEditor(
                    title: "Что это за значение",
                    text: $note,
                    placeholder: "Например, релиз 24 или замер после ретро",
                    height: 80
                )

                HStack(alignment: .top, spacing: 14) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Дата")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        DatePicker("", selection: $date, displayedComponents: .date)
                            .labelsHidden()
                            .datePickerStyle(.compact)
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Значение")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        HStack(spacing: 6) {
                            TextField("0", value: $value, format: .number)
                                .textFieldStyle(.roundedBorder)
                                .font(.system(size: 14, weight: .semibold))
                                .frame(width: 130)
                            Text(definition.unit)
                                .font(.system(size: 11))
                                .foregroundStyle(.secondary)
                        }
                    }
                }

                Divider()

                if !definition.howToMeasure.isEmpty {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("Как считать")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(.secondary)
                        Text(definition.howToMeasure)
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
            }
        }
    }
}
