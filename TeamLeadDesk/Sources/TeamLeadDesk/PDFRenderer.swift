import Foundation
import AppKit
import PDFKit

enum PDFRendererError: LocalizedError {
    case emptyDocument
    case printFailed

    var errorDescription: String? {
        switch self {
        case .emptyDocument:
            return "Не удалось подготовить PDF: документ получился пустым."
        case .printFailed:
            return "Не удалось подготовить PDF: печать не завершилась."
        }
    }
}

@MainActor
final class PDFRenderer {
    private let pageWidth: CGFloat = 595.28
    private let pageHeight: CGFloat = 841.89
    private let marginTop: CGFloat = 36
    private let marginBottom: CGFloat = 36
    private let marginLeft: CGFloat = 40
    private let marginRight: CGFloat = 40

    private var contentWidth: CGFloat {
        pageWidth - marginLeft - marginRight
    }

    func render(_ document: ExportDocument) throws -> Data {
        let content = makeAttributedString(document)
        guard !content.string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw PDFRendererError.emptyDocument
        }

        let textView = NSTextView(usingTextLayoutManager: false)
        textView.frame = NSRect(x: 0, y: 0, width: contentWidth, height: 762)
        textView.textStorage?.setAttributedString(content)
        textView.isEditable = false
        textView.isSelectable = false
        textView.drawsBackground = false
        textView.textContainerInset = .zero
        textView.textContainer?.lineFragmentPadding = 0
        textView.textContainer?.widthTracksTextView = true

        let printInfo = NSPrintInfo()
        printInfo.paperSize = NSSize(width: pageWidth, height: pageHeight)
        printInfo.topMargin = marginTop
        printInfo.bottomMargin = marginBottom
        printInfo.leftMargin = marginLeft
        printInfo.rightMargin = marginRight
        printInfo.horizontalPagination = .fit
        printInfo.verticalPagination = .automatic
        printInfo.isHorizontallyCentered = false
        printInfo.isVerticallyCentered = false
        printInfo.jobDisposition = .save

        let outputURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("teamleaddesk-export-\(UUID().uuidString).pdf")
        defer { try? FileManager.default.removeItem(at: outputURL) }
        printInfo.dictionary()[NSPrintInfo.AttributeKey.jobSavingURL] = outputURL as NSURL

        let operation = NSPrintOperation(view: textView, printInfo: printInfo)
        operation.showsPrintPanel = false
        operation.showsProgressPanel = false
        guard operation.run() else {
            throw PDFRendererError.printFailed
        }

        let data: Data
        do {
            data = try Data(contentsOf: outputURL)
        } catch {
            throw PDFRendererError.printFailed
        }
        guard !data.isEmpty else {
            throw PDFRendererError.emptyDocument
        }
        return removingBlankPages(from: data)
    }

    private func removingBlankPages(from data: Data) -> Data {
        guard let document = PDFDocument(data: data) else { return data }
        var removed = false
        for index in stride(from: document.pageCount - 1, through: 0, by: -1) {
            guard let page = document.page(at: index) else { continue }
            if (page.string ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                document.removePage(at: index)
                removed = true
            }
        }
        guard document.pageCount > 0 else { return data }
        return removed ? (document.dataRepresentation() ?? data) : data
    }

    // MARK: - Attributed document

    private func makeAttributedString(_ document: ExportDocument) -> NSAttributedString {
        let output = NSMutableAttributedString()
        appendDocumentHeader(document, to: output)
        for block in document.blocks {
            append(block, to: output)
        }
        return output
    }

    private func appendDocumentHeader(_ document: ExportDocument, to output: NSMutableAttributedString) {
        let brandStyle = NSMutableParagraphStyle()
        brandStyle.paragraphSpacing = 5
        output.append(NSAttributedString(
            string: "ТИМЛИД\n",
            attributes: [
                .font: Fonts.heavy(8),
                .foregroundColor: Palette.accentStrong,
                .kern: 1.35,
                .paragraphStyle: brandStyle,
            ]
        ))

        let titleStyle = NSMutableParagraphStyle()
        titleStyle.paragraphSpacing = 4
        titleStyle.lineSpacing = 1
        output.append(NSAttributedString(
            string: "\(document.title)\n",
            attributes: [
                .font: Fonts.bold(24),
                .foregroundColor: Palette.ink,
                .paragraphStyle: titleStyle,
            ]
        ))

        let subtitle = document.subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !subtitle.isEmpty {
            let subtitleStyle = NSMutableParagraphStyle()
            subtitleStyle.paragraphSpacing = 3
            output.append(NSAttributedString(
                string: "\(subtitle)\n",
                attributes: [
                    .font: Fonts.regular(11.5),
                    .foregroundColor: Palette.muted,
                    .paragraphStyle: subtitleStyle,
                ]
            ))
        }

        let generatedStyle = NSMutableParagraphStyle()
        generatedStyle.paragraphSpacing = 16
        output.append(NSAttributedString(
            string: "Сформировано: \(ExportService.reportDateTime(document.generatedAt))\n",
            attributes: [
                .font: Fonts.regular(8.5),
                .foregroundColor: Palette.lightText,
                .paragraphStyle: generatedStyle,
            ]
        ))
    }

    private func append(_ block: ExportBlock, to output: NSMutableAttributedString) {
        switch block {
        case .heading(let level, let text):
            appendHeading(level: level, text: text, to: output)
        case .paragraph(let text):
            appendParagraphs(text, to: output)
        case .bullets(let items):
            appendBullets(items, to: output)
        case .table(let headers, let rows):
            appendTable(headers: headers, rows: rows, to: output)
        case .callout(let text):
            appendCallout(text, to: output)
        }
    }

    private func appendHeading(level: Int, text: String, to output: NSMutableAttributedString) {
        let style = NSMutableParagraphStyle()
        let font: NSFont
        if level <= 2 {
            style.paragraphSpacingBefore = 19
            style.paragraphSpacing = 6
            font = Fonts.bold(15)
        } else {
            style.paragraphSpacingBefore = 11
            style.paragraphSpacing = 4
            font = Fonts.demiBold(10.5)
        }
        output.append(NSAttributedString(
            string: "\(text)\n",
            attributes: [
                .font: font,
                .foregroundColor: Palette.accentStrong,
                .paragraphStyle: style,
            ]
        ))
    }

    private func appendParagraphs(_ text: String, to output: NSMutableAttributedString) {
        let paragraphs = text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .components(separatedBy: "\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        for paragraph in paragraphs {
            let style = NSMutableParagraphStyle()
            style.paragraphSpacing = 7
            style.lineSpacing = 3
            output.append(NSAttributedString(
                string: "\(paragraph)\n",
                attributes: [
                    .font: Fonts.regular(10),
                    .foregroundColor: Palette.body,
                    .paragraphStyle: style,
                ]
            ))
        }
    }

    private func appendBullets(_ items: [String], to output: NSMutableAttributedString) {
        for item in items {
            let value = item.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !value.isEmpty else { continue }
            let style = NSMutableParagraphStyle()
            style.paragraphSpacing = 3
            style.lineSpacing = 2
            style.headIndent = 12
            output.append(NSAttributedString(
                string: "•\t\(value)\n",
                attributes: [
                    .font: Fonts.regular(10),
                    .foregroundColor: Palette.body,
                    .paragraphStyle: style,
                ]
            ))
        }
        let spacing = NSMutableParagraphStyle()
        spacing.paragraphSpacing = 5
        output.append(NSAttributedString(string: "\n", attributes: [.font: Fonts.regular(3), .paragraphStyle: spacing]))
    }

    private func appendCallout(_ text: String, to output: NSMutableAttributedString) {
        let value = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else { return }

        let table = NSTextTable()
        table.numberOfColumns = 1
        table.layoutAlgorithm = .fixedLayoutAlgorithm
        table.collapsesBorders = true
        table.hidesEmptyCells = false

        let block = NSTextTableBlock(table: table, startingRow: 0, rowSpan: 1, startingColumn: 0, columnSpan: 1)
        block.setWidth(8, type: .absoluteValueType, for: .padding)
        block.setWidth(0, type: .absoluteValueType, for: .border)
        block.backgroundColor = Palette.calloutBackground
        block.setContentWidth(100, type: .percentageValueType)

        let style = NSMutableParagraphStyle()
        style.textBlocks = [block]
        style.paragraphSpacing = 0
        style.lineSpacing = 2
        output.append(NSAttributedString(
            string: "\(value.replacingOccurrences(of: "\n", with: " "))\n",
            attributes: [
                .font: Fonts.regular(9.5),
                .foregroundColor: Palette.calloutText,
                .paragraphStyle: style,
            ]
        ))
        output.append(NSAttributedString(string: "\n", attributes: [.font: Fonts.regular(4)]))
    }

    private func appendTable(headers: [String], rows: [[String]], to output: NSMutableAttributedString) {
        guard !headers.isEmpty else { return }

        let table = NSTextTable()
        table.numberOfColumns = headers.count
        table.layoutAlgorithm = .fixedLayoutAlgorithm
        table.collapsesBorders = true
        table.hidesEmptyCells = false

        let fractions = columnFractions(for: headers)
        let allRows = [headers] + rows

        for (rowIndex, row) in allRows.enumerated() {
            for column in 0..<headers.count {
                let value = column < row.count ? row[column] : ""
                let cell = NSTextTableBlock(
                    table: table,
                    startingRow: rowIndex,
                    rowSpan: 1,
                    startingColumn: column,
                    columnSpan: 1
                )
                cell.setWidth(5, type: .absoluteValueType, for: .padding)
                cell.setWidth(0.5, type: .absoluteValueType, for: .border)
                cell.setBorderColor(Palette.line)
                cell.backgroundColor = rowIndex == 0
                    ? Palette.tableHeader
                    : (rowIndex.isMultiple(of: 2) ? Palette.tableAlternate : .white)
                cell.verticalAlignment = .top
                if rowIndex == 0 {
                    cell.setContentWidth(fractions[column] * 100, type: .percentageValueType)
                }

                let style = NSMutableParagraphStyle()
                style.textBlocks = [cell]
                style.paragraphSpacing = 0
                style.lineSpacing = 1.5

                let font: NSFont
                let color: NSColor
                if rowIndex == 0 {
                    font = Fonts.demiBold(8.2)
                    color = Palette.tableHeaderText
                } else {
                    font = Fonts.regular(8.7)
                    color = Palette.body
                }

                output.append(NSAttributedString(
                    string: "\(value.replacingOccurrences(of: "\n", with: " — "))\n",
                    attributes: [
                        .font: font,
                        .foregroundColor: color,
                        .paragraphStyle: style,
                    ]
                ))
            }
        }

        let spacing = NSMutableParagraphStyle()
        spacing.paragraphSpacing = 5
        output.append(NSAttributedString(string: "\n", attributes: [.font: Fonts.regular(4), .paragraphStyle: spacing]))
    }

    private func columnFractions(for headers: [String]) -> [CGFloat] {
        switch headers {
        case ["Параметр", "Значение"]:
            return [0.30, 0.70]
        case ["Действие", "Владелец", "Срок", "Приоритет", "Статус"]:
            return [0.37, 0.19, 0.16, 0.15, 0.13]
        case ["Метрика", "Категория", "Последнее", "Изменение"]:
            return [0.31, 0.18, 0.26, 0.25]
        case ["Дата", "Значение", "Комментарий"]:
            return [0.19, 0.24, 0.57]
        default:
            let equal = 1 / CGFloat(headers.count)
            return Array(repeating: equal, count: headers.count)
        }
    }

    private enum Fonts {
        static func regular(_ size: CGFloat) -> NSFont {
            NSFont(name: "AvenirNext-Regular", size: size) ?? NSFont.systemFont(ofSize: size, weight: .regular)
        }

        static func demiBold(_ size: CGFloat) -> NSFont {
            NSFont(name: "AvenirNext-DemiBold", size: size) ?? NSFont.systemFont(ofSize: size, weight: .semibold)
        }

        static func bold(_ size: CGFloat) -> NSFont {
            NSFont(name: "AvenirNext-Bold", size: size) ?? NSFont.systemFont(ofSize: size, weight: .bold)
        }

        static func heavy(_ size: CGFloat) -> NSFont {
            NSFont(name: "AvenirNext-Heavy", size: size) ?? NSFont.systemFont(ofSize: size, weight: .heavy)
        }
    }

    private enum Palette {
        static let ink = NSColor(srgbRed: 0.09, green: 0.13, blue: 0.19, alpha: 1)
        static let body = NSColor(srgbRed: 0.196, green: 0.231, blue: 0.271, alpha: 1)
        static let muted = NSColor(srgbRed: 0.42, green: 0.45, blue: 0.49, alpha: 1)
        static let lightText = NSColor(srgbRed: 0.56, green: 0.58, blue: 0.60, alpha: 1)
        static let accent = NSColor(srgbRed: 0.886, green: 0.329, blue: 0.173, alpha: 1)
        static let accentStrong = NSColor(srgbRed: 0.725, green: 0.239, blue: 0.11, alpha: 1)
        static let line = NSColor(srgbRed: 0.88, green: 0.84, blue: 0.79, alpha: 1)
        static let tableHeader = NSColor(srgbRed: 0.965, green: 0.941, blue: 0.91, alpha: 1)
        static let tableAlternate = NSColor(srgbRed: 0.988, green: 0.98, blue: 0.968, alpha: 1)
        static let tableHeaderText = NSColor(srgbRed: 0.31, green: 0.35, blue: 0.40, alpha: 1)
        static let calloutBackground = NSColor(srgbRed: 0.984, green: 0.941, blue: 0.914, alpha: 1)
        static let calloutText = NSColor(srgbRed: 0.31, green: 0.35, blue: 0.40, alpha: 1)
    }
}
