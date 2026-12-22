import SwiftUI
import AppKit

struct TemplatesView: View {
    @EnvironmentObject private var store: AppStore
    @State private var searchText = ""
    @State private var selectedTemplateID: String? = MeetingTemplate.all.first?.id

    private var templates: [MeetingTemplate] {
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return MeetingTemplate.all
        }
        return MeetingTemplate.all.filter { template in
            ([template.title, template.category, template.purpose, template.cadence, template.agenda.joined(separator: " ")]
                .joined(separator: " "))
                .localizedCaseInsensitiveContains(searchText)
        }
    }

    private var selectedTemplate: MeetingTemplate? {
        if let selectedTemplateID, let template = MeetingTemplate.template(id: selectedTemplateID) {
            return template
        }
        return templates.first ?? MeetingTemplate.all.first
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                PageHeader(
                    title: "Шаблоны встреч",
                    subtitle: "Четырнадцать готовых форматов: от 1-on-1 и daily до постмортема, архитектурного ревью и калибровки."
                )

                HStack(alignment: .top, spacing: 20) {
                    templateSidebar
                        .frame(width: 270)
                    Divider()
                    templateDetail
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                }
            }
            .padding(26)
        }
    }

    private var templateSidebar: some View {
        VStack(alignment: .leading, spacing: 12) {
            SearchField(text: $searchText, placeholder: "Название или цель")
            VStack(alignment: .leading, spacing: 14) {
                ForEach(MeetingTemplate.categories, id: \.self) { category in
                    let categoryTemplates = templates.filter { $0.category == category }
                    if !categoryTemplates.isEmpty {
                        VStack(alignment: .leading, spacing: 5) {
                            Text(category)
                                .font(.system(size: 10.5, weight: .bold))
                                .foregroundStyle(.secondary)
                                .textCase(.uppercase)
                            ForEach(categoryTemplates) { template in
                                templateRow(template)
                            }
                        }
                    }
                }
                if templates.isEmpty {
                    Text("Ничего не найдено")
                        .font(.system(size: 12))
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
            }
            .padding(.bottom, 8)
        }
    }

    private func templateRow(_ template: MeetingTemplate) -> some View {
        let selected = selectedTemplate?.id == template.id
        return Button {
            selectedTemplateID = template.id
        } label: {
            HStack(spacing: 9) {
                Image(systemName: template.icon)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(selected ? AppTheme.accent : .secondary)
                    .frame(width: 18)
                VStack(alignment: .leading, spacing: 1) {
                    Text(template.title)
                        .font(.system(size: 12, weight: selected ? .semibold : .regular))
                        .foregroundStyle(selected ? .primary : .secondary)
                        .lineLimit(1)
                    Text("\(template.durationMinutes) мин · \(template.cadence)")
                        .font(.system(size: 9.5))
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
            }
            .padding(.vertical, 7)
            .padding(.horizontal, 8)
            .background(selected ? AppTheme.accent.opacity(0.10) : Color.clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private var templateDetail: some View {
        if let template = selectedTemplate {
            VStack(alignment: .leading, spacing: 18) {
                    HStack(alignment: .top, spacing: 13) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 13, style: .continuous)
                                .fill(AppTheme.accent.opacity(0.12))
                            Image(systemName: template.icon)
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(AppTheme.accent)
                        }
                        .frame(width: 52, height: 52)
                        VStack(alignment: .leading, spacing: 5) {
                            Text(template.title)
                                .font(.system(size: 26, weight: .bold, design: .rounded))
                            HStack(spacing: 6) {
                                TagChip(text: template.category, tint: AppTheme.slate)
                                TagChip(text: "\(template.durationMinutes) мин", tint: AppTheme.blue)
                                TagChip(text: template.cadence, tint: .secondary)
                            }
                        }
                        Spacer(minLength: 0)
                    }

                    Text(template.purpose)
                        .font(.system(size: 14))
                        .foregroundStyle(.secondary)

                    HStack(spacing: 10) {
                        Button {
                            if template.id == "oneOnOne" {
                                store.newOneOnOne()
                            } else {
                                store.newMeeting(templateID: template.id)
                            }
                        } label: {
                            Label(template.id == "oneOnOne" ? "Создать 1-on-1" : "Создать встречу", systemImage: "plus")
                        }
                        .buttonStyle(PrimaryButtonStyle())
                        .tint(AppTheme.accent)

                        Button {
                            copyToPasteboard(template.referenceText)
                        } label: {
                            Label("Скопировать шаблон", systemImage: "doc.on.doc")
                        }
                        .buttonStyle(.bordered)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Повестка")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        ForEach(Array(template.agenda.enumerated()), id: \.offset) { index, item in
                            HStack(alignment: .top, spacing: 10) {
                                Text("\(index + 1)")
                                    .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                    .foregroundStyle(AppTheme.accent)
                                    .frame(width: 20, height: 20)
                                    .background(AppTheme.accent.opacity(0.11), in: Circle())
                                Text(item)
                                    .font(.system(size: 13))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appCard(padding: 18)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Результат встречи")
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                        Text(template.result)
                            .font(.system(size: 13))
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appCard(padding: 18)

                    VStack(alignment: .leading, spacing: 6) {
                        Label("Когда использовать", systemImage: "calendar.badge.clock")
                            .font(.system(size: 12, weight: .semibold))
                        Text(template.cadence)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                        Text("Если встреча не нужна — не проводите её. Шаблон помогает подготовиться, а не увеличивает количество созвонов.")
                            .font(.system(size: 11))
                            .foregroundStyle(.tertiary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appCard(padding: 18)
                }
                .padding(.trailing, 6)
                .padding(.bottom, 12)
        } else {
            EmptyStateView(icon: "square.grid.2x2", title: "Выберите шаблон", message: "Слева — библиотека шаблонов.")
        }
    }

    private func copyToPasteboard(_ text: String) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(text, forType: .string)
    }
}
