import SwiftUI

struct SLProduct: Identifiable, Hashable, Sendable {
    let id: Int
    var name: String
    let category, symbol: String
    let price: Int
    var favorite = false
    var date: Date { Date(timeIntervalSince1970: 1_700_000_000 + Double(id) * 86400) }
    var cost: String { price.formatted(.currency(code: "USD")) }

    static let sample = make(12)
    static func make(_ count: Int) -> [Self] {
        let templates = [
            ("Notebook", "Office", "book.closed", 12), ("Lamp", "Home", "lamp.desk", 36),
            ("Backpack", "Travel", "backpack", 49), ("Pencil", "Office", "pencil", 4),
            ("Mug", "Home", "cup.and.saucer", 12), ("Camera", "Travel", "camera", 99),
        ]
        return (0..<count).map { index in
            let (name, category, symbol, price) = templates[index % templates.count]
            let batch = index / templates.count
            return Self(
                id: index + 1, name: batch == 0 ? name : "\(name) \(batch+1)", category: category,
                symbol: symbol, price: price + batch)
        }
    }
}

struct SLDetail: View {
    let product: SLProduct
    var body: some View {
        List {
            Label(product.name, systemImage: product.symbol).font(.title2)
            LabeledContent("Category", value: product.category)
            LabeledContent("Price", value: product.cost)
            LabeledContent(
                "Added", value: product.date.formatted(date: .abbreviated, time: .omitted))
        }.navigationTitle(product.name)
    }
}
