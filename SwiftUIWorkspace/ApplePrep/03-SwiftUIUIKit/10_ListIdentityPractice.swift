//
//  10_ListIdentityPractice.swift
//  ApplePrep / 03-SwiftUIUIKit
//
//  WHY THIS DRILL
//  SwiftUI identifies rows by `id`. Generate a fresh UUID per render and every
//  row is a new row: state is lost, animations collapse, and the whole list
//  redraws. Same failure in UIKit when the reuse identifier or the data source
//  snapshot is rebuilt incorrectly.
//
//  PROMPT
//  `rows(from:)` is called on every update. Fix the identity so a row keeps
//  its state across updates. Then say what breaks if two rows share an id.
//

import SwiftUI

struct AP10Row: Identifiable, Equatable {
    let id: String
    let name: String
}

enum AP10ListIdentityPractice {
    /* starter code with error

    static func rows(from names: [String]) -> [AP10Row] {
        names.map { AP10Row(id: UUID().uuidString, name: $0) }
    }

    */

    static func rows(from names: [String]) -> [AP10Row] {
        // TODO: derive a stable id from the data.
        []
    }
}

struct AP10ListPracticeView: View {
    let names = ["Wallet", "Health", "Games", "Music"]

    var body: some View {
        List(AP10ListIdentityPractice.rows(from: names)) { row in
            Text(row.name)
        }
    }
}

#Preview("10 List identity — practice") {
    AP10ListPracticeView()
}
