//
//  LocationScreen.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 2/21/25.
//

import SwiftUI

struct LocationScreen: View {
    @StateObject private var locationManager = LocationManager()
    @StateObject private var storeFinder = StoreFinder()
    
    var body: some View {
        VStack {
            if let userLocation = locationManager.userLocation {
                Button("Find Nearest Stores") {
                    storeFinder.findNearestStores(userLocation: userLocation)
                }
                
                List(storeFinder.nearestStores, id: \.name) { store in
                    VStack(alignment: .leading) {
                        Text(store.name)
                            .font(.headline)
                        Text(store.address)
                            .font(.subheadline)
                    }
                }
            } else {
                Text("Fetching Location...")
            }
        }
        .padding()
    }
}

#Preview {
    LocationScreen()
}
