//
//  SplitView.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 3/20/25.
//

import SwiftUI

struct SplitView: View {
    @State private var selectedCategory: String?
    @State private var selectedItem: String?
    
    let categories = ["Fruits", "Vegetables"]
    let items = [
        "Fruits": ["Apple", "Banana", "Cherry"],
        "Vegetables": ["Carrot", "Lettuce", "Broccoli"]
    ]
    
    var body: some View {
        NavigationSplitView {
            // Sidebar
            List(categories, id: \.self, selection: $selectedCategory) { category in
                Text(category)
            }
            .navigationTitle("Categories")
        } content: {
            // Content list based on selected category
            if let category = selectedCategory, let categoryItems = items[category] {
                List(categoryItems, id: \.self, selection: $selectedItem) { item in
                    Text(item)
                }
                .navigationTitle(category)
            } else {
                Text("Select a category")
            }
        } detail: {
            // Detail view based on selected item
            if let item = selectedItem {
                Text("Details for \(item)")
                    .navigationTitle(item)
            } else {
                Text("Select an item")
            }
        }
    }
}

#Preview {
    SplitView()
}
