import SwiftUI

// Use a strict comparison. Equal values must never compare before themselves.
struct SLSortingSolution: View {
    enum Key: String, CaseIterable { case price, name, date }
    @State private var key = Key.price
    @State private var ascending = true
    var body: some View {
        List {
            // 1. Each option compares the underlying value.
            Picker("Sort by", selection: $key) {
                ForEach(Key.allCases, id: \.self) { Text($0.rawValue.capitalized).tag($0) }
            }
            Toggle("Ascending", isOn: $ascending)
            // 2. sorted returns a copy.
            ForEach(SLProduct.sample.sorted(by: before)) { item in
                LabeledContent(
                    item.name,
                    value: key == .date
                        ? item.date.formatted(date: .abbreviated, time: .omitted) : item.cost)
            }
        }
    }
    private func before(_ a: SLProduct, _ b: SLProduct) -> Bool {
        func compare<T: Comparable>(_ x: T, _ y: T) -> Bool {
            // 3. Ties stay in ID order even when direction changes.
            if x == y { return a.id < b.id }
            return ascending ? x < y : y < x
        }
        switch key {
        case .price: return compare(a.price, b.price)
        case .name: return compare(a.name, b.name)
        case .date: return compare(a.date, b.date)
        }
    }
}

#Preview { NavigationStack { SLSortingSolution() } }
