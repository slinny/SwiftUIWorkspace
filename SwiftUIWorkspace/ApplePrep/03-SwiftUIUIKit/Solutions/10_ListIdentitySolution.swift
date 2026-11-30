//
//  10_ListIdentitySolution.swift
//  ApplePrep / 03-SwiftUIUIKit / Solutions
//
//  Use a stable, data-derived id. The name is stable here; in a real app use
//  the server id. Never `UUID()` inside `body`, and never the array index if
//  the list can reorder.
//
//  Duplicate ids: SwiftUI keeps one row and drops the other, usually with a
//  console warning. That is worse than a redraw, because the data is silently
//  wrong.
//

import SwiftUI

enum AP10ListIdentitySolution {
    static func rows(from names: [String]) -> [AP10Row] {
        names.map { AP10Row(id: $0, name: $0) }
    }
}

struct AP10ListSolutionView: View {
    let names = ["Wallet", "Health", "Games", "Music"]

    var body: some View {
        List(AP10ListIdentitySolution.rows(from: names)) { row in
            Text(row.name)
        }
    }
}

#Preview("10 List identity — solution") {
    AP10ListSolutionView()
}
