//
//  09_AlgorithmsDemoView.swift
//  VerilyPrep3
//
//  Runs every drill with the reported sample input so you can eyeball the
//  answers instead of trusting the comments. Not part of the interview drill —
//  it exists so the practice set has something runnable.
//

import SwiftUI

struct VP3AlgorithmsDemoView: View {
    private struct DemoRow: Identifiable {
        let id = UUID()
        let title: String
        let input: String
        let output: String
    }

    private struct DemoSection: Identifiable {
        let id = UUID()
        let title: String
        let rows: [DemoRow]
    }

    private let sections = VP3AlgorithmsDemoView.makeSections()

    var body: some View {
        List {
            ForEach(sections) { section in
                Section(section.title) {
                    ForEach(section.rows) { row in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(row.title)
                                .font(.subheadline.weight(.semibold))
                            Text(row.input)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Text(row.output)
                                .font(.caption.monospaced())
                                .foregroundStyle(.tint)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .navigationTitle("Algorithm drills")
    }

    private static func makeSections() -> [DemoSection] {
        let lists = [[2, 4, 4, 7], [1, 3, 4, 7], [0, 2, 3, 4]]
        let kSmallest = VP3KSortedLists.kSmallest(lists, k: 4)
        let kthValue = VP3KSortedLists.kthSmallestValue(lists, k: 4)

        let log = [
            "boot",
            "disk mounted",
            "network up",
            "auth failed",
            "retry scheduled",
            "auth failed",
            "giving up",
            "shutdown"
        ]
        let grep = VP3StreamingGrep.grep(log, pattern: "auth", before: 1, after: 1)

        let doubled = VP3FunWithDoubles.doubleAndConcatenate([1, 2, 4])

        let elements = [
            VP3RelatedIDs.Element(id: "id1", properties: ["p1", "p2", "p3"]),
            VP3RelatedIDs.Element(id: "id2", properties: ["p1", "p6", "p5"]),
            VP3RelatedIDs.Element(id: "id3", properties: ["p3", "p7", "p8"])
        ]

        let intervals = [
            VP3Warmups.Interval(1, 3),
            VP3Warmups.Interval(2, 6),
            VP3Warmups.Interval(8, 10),
            VP3Warmups.Interval(15, 18)
        ]

        return [
            DemoSection(
                title: "K smallest in M sorted lists",
                rows: [
                    DemoRow(
                        title: "kSmallest(lists, k: 4)",
                        input: "\(lists)",
                        output: "\(kSmallest)"
                    ),
                    DemoRow(
                        title: "kthSmallestValue(lists, k: 4)",
                        input: "binary search over value range",
                        output: kthValue.map(String.init) ?? "nil"
                    )
                ]
            ),
            DemoSection(
                title: "Streaming grep with context",
                rows: [
                    DemoRow(
                        title: "grep(-B1 -A1 \"auth\")",
                        input: "8 log lines",
                        output: grep.joined(separator: " | ")
                    )
                ]
            ),
            DemoSection(
                title: "Simplify expression",
                rows: [
                    DemoRow(
                        title: "simplify(\"a-(b+c)\")",
                        input: "a-(b+c)",
                        output: VP3Expression.simplify("a-(b+c)")
                    ),
                    DemoRow(
                        title: "simplify(\"a+(a+b)\")",
                        input: "a+(a+b)",
                        output: VP3Expression.simplify("a+(a+b)")
                    ),
                    DemoRow(
                        title: "simplifyAndCombine(\"a+(a+b)-b\")",
                        input: "a+(a+b)-b",
                        output: VP3Expression.simplifyAndCombine("a+(a+b)-b")
                    )
                ]
            ),
            DemoSection(
                title: "Related ids",
                rows: [
                    DemoRow(
                        title: "relatedPairs",
                        input: "id1(p1,p2,p3) id2(p1,p6,p5) id3(p3,p7,p8)",
                        output: "\(VP3RelatedIDs.relatedPairs(elements))"
                    ),
                    DemoRow(
                        title: "relatedGroups (follow-up)",
                        input: "same input, connected components",
                        output: "\(VP3RelatedIDs.relatedGroups(elements))"
                    )
                ]
            ),
            DemoSection(
                title: "Fun with doubles",
                rows: [
                    DemoRow(
                        title: "doubleAndConcatenate([1, 2, 4])",
                        input: "[1, 2, 4]",
                        output: "\(doubled)"
                    ),
                    DemoRow(
                        title: "inverse([1, 2, 4, 2, 4, 8])",
                        input: "[1, 2, 4, 2, 4, 8]",
                        output: VP3FunWithDoubles.inverse([1, 2, 4, 2, 4, 8]).map(String.init(describing:)) ?? "NO INVERSE"
                    ),
                    DemoRow(
                        title: "inverse([1, 4])",
                        input: "[1, 4]",
                        output: VP3FunWithDoubles.inverse([1, 4]).map(String.init(describing:)) ?? "NO INVERSE"
                    ),
                    DemoRow(
                        title: "diagnose([4, 2, 8, 16])",
                        input: "the reported example that does not fit",
                        output: VP3FunWithDoubles.diagnose([4, 2, 8, 16])
                    )
                ]
            ),
            DemoSection(
                title: "Heap",
                rows: [
                    DemoRow(
                        title: "topK([5, 1, 9, 3, 7], k: 3)",
                        input: "min-heap of size k",
                        output: "\(VP3MinHeap<Int>.topK([5, 1, 9, 3, 7], k: 3))"
                    )
                ]
            ),
            DemoSection(
                title: "Warm-ups",
                rows: [
                    DemoRow(
                        title: "flatten",
                        input: "[1, [2, [3, 4]], 5]",
                        output: "\(VP3Warmups.flatten([1, [2, [3, 4]], 5]))"
                    ),
                    DemoRow(
                        title: "firstUniqueCharacter",
                        input: "\"swiss\"",
                        output: VP3Warmups.firstUniqueCharacter(in: "swiss").map(String.init) ?? "nil"
                    ),
                    DemoRow(
                        title: "mergeIntervals",
                        input: "[(1,3), (2,6), (8,10), (15,18)]",
                        output: "\(VP3Warmups.mergeIntervals(intervals).map { "\($0.start)-\($0.end)" })"
                    ),
                    DemoRow(
                        title: "maxWater",
                        input: "[1, 8, 6, 2, 5, 4, 8, 3, 7]",
                        output: "\(VP3Warmups.maxWater([1, 8, 6, 2, 5, 4, 8, 3, 7]))"
                    ),
                    DemoRow(
                        title: "isHappy(19)",
                        input: "19",
                        output: "\(VP3Warmups.isHappy(19))"
                    ),
                    DemoRow(
                        title: "canJump([2, 3, 1, 1, 4])",
                        input: "[2, 3, 1, 1, 4]",
                        output: "\(VP3Warmups.canJump([2, 3, 1, 1, 4]))"
                    ),
                    DemoRow(
                        title: "findOriginalArray([1, 3, 4, 2, 6, 8])",
                        input: "[1, 3, 4, 2, 6, 8]",
                        output: VP3Warmups.findOriginalArray([1, 3, 4, 2, 6, 8]).map(String.init(describing:)) ?? "nil"
                    )
                ]
            )
        ]
    }
}

#Preview("Algorithm drills") {
    NavigationStack {
        VP3AlgorithmsDemoView()
    }
}
