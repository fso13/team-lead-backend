import SwiftUI

struct ExportMenuButton: View {
    @EnvironmentObject private var store: AppStore

    let document: () -> ExportDocument
    var title: String = "Экспорт"
    var isEnabled: Bool = true

    var body: some View {
        Menu {
            Button {
                store.exportMarkdown(document())
            } label: {
                Label("Markdown (.md)", systemImage: "doc.plaintext")
            }

            Button {
                store.exportPDF(document())
            } label: {
                Label("PDF (.pdf)", systemImage: "doc.richtext")
            }
        } label: {
            Label(title, systemImage: "square.and.arrow.up")
                .font(.system(size: 12, weight: .semibold))
                .padding(.vertical, 7)
                .padding(.horizontal, 10)
                .background(
                    Color.cardBackground,
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .strokeBorder(Color.primary.opacity(0.08))
                )
                .opacity(isEnabled ? 1 : 0.45)
        }
        .menuStyle(.borderlessButton)
        .menuIndicator(.visible)
        .fixedSize()
        .disabled(!isEnabled)
        .help("Экспортировать в PDF или Markdown")
    }
}
