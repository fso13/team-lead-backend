import SwiftUI

struct EditorScaffold<Content: View>: View {
    let title: String
    let subtitle: String?
    let width: CGFloat
    let height: CGFloat
    let canSave: Bool
    let onSave: () -> Void
    let deleteTitle: String?
    let deleteMessage: String?
    let onDelete: (() -> Void)?
    let content: Content

    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirmation = false

    init(
        title: String,
        subtitle: String? = nil,
        width: CGFloat = 760,
        height: CGFloat = 700,
        canSave: Bool = true,
        deleteTitle: String? = nil,
        deleteMessage: String? = nil,
        onDelete: (() -> Void)? = nil,
        onSave: @escaping () -> Void,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.width = width
        self.height = height
        self.canSave = canSave
        self.onSave = onSave
        self.deleteTitle = deleteTitle
        self.deleteMessage = deleteMessage
        self.onDelete = onDelete
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 21, weight: .bold, design: .rounded))
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 11, weight: .bold))
                        .frame(width: 26, height: 26)
                        .background(Color.primary.opacity(0.07), in: Circle())
                }
                .buttonStyle(.plain)
                .help("Закрыть")
                .accessibilityLabel("Закрыть")
            }
            .padding(.horizontal, 22)
            .padding(.top, 18)
            .padding(.bottom, 14)

            Divider()

            ScrollView {
                content
                    .padding(.horizontal, 22)
                    .padding(.vertical, 18)
            }

            Divider()

            HStack(spacing: 10) {
                if onDelete != nil, let deleteTitle {
                    Button(role: .destructive) {
                        showDeleteConfirmation = true
                    } label: {
                        Label("Удалить", systemImage: "trash")
                    }
                    .buttonStyle(.bordered)
                    .tint(AppTheme.red)
                    .help(deleteTitle)
                }
                Spacer()
                Button("Отмена") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                Button("Сохранить") {
                    onSave()
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(PrimaryButtonStyle())
                .tint(AppTheme.accent)
                .disabled(!canSave)
            }
            .padding(.horizontal, 22)
            .padding(.vertical, 14)
        }
        .frame(width: width, height: height)
        .background(Color.windowBackground)
        .confirmationDialog(
            deleteTitle ?? "Удалить запись?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Удалить", role: .destructive) {
                onDelete?()
                dismiss()
            }
            Button("Отмена", role: .cancel) {}
        } message: {
            if let deleteMessage {
                Text(deleteMessage)
            }
        }
    }
}

struct EditorSection<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.system(size: 10.5, weight: .bold))
                .tracking(0.8)
                .foregroundStyle(.secondary)
            content
        }
    }
}

struct LabeledTextField: View {
    let title: String
    @Binding var text: String
    var prompt: String = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            TextField(prompt, text: $text)
                .textFieldStyle(.roundedBorder)
                .font(.system(size: 13))
        }
    }
}

struct LabeledTextEditor: View {
    let title: String
    @Binding var text: String
    var placeholder: String = ""
    var height: CGFloat = 86

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(.secondary)
            ZStack(alignment: .topLeading) {
                if text.isEmpty && !placeholder.isEmpty {
                    Text(placeholder)
                        .font(.system(size: 12.5))
                        .foregroundStyle(.tertiary)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 8)
                        .allowsHitTesting(false)
                }
                TextEditor(text: $text)
                    .font(.system(size: 13))
                    .scrollContentBackground(.hidden)
                    .padding(4)
            }
            .frame(height: height)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 8, style: .continuous).strokeBorder(Color.primary.opacity(0.10)))
        }
    }
}

struct CheckboxChip: View {
    let title: String
    let selected: Bool
    var tint: Color = AppTheme.accent
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 13, weight: .semibold))
                Text(title)
                    .font(.system(size: 12, weight: selected ? .semibold : .regular))
            }
            .foregroundStyle(selected ? tint : .primary)
            .padding(.vertical, 6)
            .padding(.horizontal, 9)
            .background(selected ? tint.opacity(0.10) : Color.clear, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(selected ? tint.opacity(0.30) : Color.primary.opacity(0.10))
            )
        }
        .buttonStyle(.plain)
    }
}
