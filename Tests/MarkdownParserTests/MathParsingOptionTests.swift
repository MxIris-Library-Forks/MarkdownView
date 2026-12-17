@testable import MarkdownParser
import Testing

struct MathParsingOptionTests {
    static let textWithDollarSigns = [
        "=SUM($A$1:$A$10)",
        "=SUM($A1:$B10)",
        "=VLOOKUP(A2,$D$2:$E$20,2,FALSE)",
        "| 公式 | 说明 |\n| --- | --- |\n| =SUM($A1:$B10) | 合计 |",
        "成本 $$ 与收入 $$ 两列",
        "转义 \\(A1\\) 与 \\[B2\\]",
    ]

    @Test(arguments: textWithDollarSigns)
    func `With math parsing off, dollar signs and math delimiters stay plain text`(markdown: String) {
        let result = MarkdownParser(parsesMath: false).parse(markdown)
        #expect(result.mathContext.isEmpty)
        #expect(!Self.containsMath(result.document))
    }

    @Test(arguments: textWithDollarSigns)
    func `With math parsing off, a streamed parse keeps dollar signs as plain text`(markdown: String) {
        let result = MarkdownParser(parsesMath: false).parse(markdown, isStreaming: true)
        #expect(result.mathContext.isEmpty)
        #expect(!Self.containsMath(result.document))
    }

    @Test
    func `Math parsing stays on by default, as upstream`() {
        let parser = MarkdownParser()
        #expect(parser.parsesMath)
        #expect(!parser.parse("=SUM($A$1:$A$10)").mathContext.isEmpty)
    }

    @Test(arguments: [
        ("=SUM($A1:**汇总", "=SUM($A1:**汇总**"),
        ("价格 $A 和 **合计", "价格 $A 和 **合计**"),
        ("转义 \\(A1 和 **合计", "转义 \\(A1 和 **合计**"),
    ])
    func `With math parsing off, an open dollar sign or math delimiter does not hold back the streamed tail`(markdown: String, expected: String) {
        #expect(MarkdownParser.StreamingTail(closing: markdown, parsesMath: false).applied(to: markdown) == expected)
        #expect(MarkdownParser.StreamingTail(closing: markdown).applied(to: markdown) == markdown)
    }

    private static func containsMath(_ blocks: [MarkdownBlockNode]) -> Bool {
        blocks.contains { block in
            switch block {
            case let .paragraph(content), let .heading(_, content):
                containsMath(content)
            case let .table(_, rows):
                rows.contains { row in row.cells.contains { containsMath($0.content) } }
            default:
                containsMath(block.children)
            }
        }
    }

    private static func containsMath(_ inlines: [MarkdownInlineNode]) -> Bool {
        inlines.contains { inline in
            if case .math = inline { return true }
            return containsMath(inline.children)
        }
    }
}
