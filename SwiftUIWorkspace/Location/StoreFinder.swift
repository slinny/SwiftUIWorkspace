//
//  StoreFinder.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 2/21/25.
//

import Foundation
import CoreLocation

class StoreFinder: ObservableObject {
    @Published var nearestStores: [Store] = []
    
    private let stores: [Store] = [
        Store(name: "Store A", address: "1 Main St, New York, NY"),
        Store(name: "Store B", address: "50 Broadway, New York, NY"),
        Store(name: "Store C", address: "100 Wall St, New York, NY"),
        Store(name: "Store D", address: "5th Ave, New York, NY"),
        Store(name: "Store E", address: "Madison Ave, New York, NY")
    ]
    
    func findNearestStores(userLocation: CLLocation) {
        let geocoder = CLGeocoder()
        var storeDistances: [(store: Store, distance: CLLocationDistance)] = []
        
        let group = DispatchGroup()
        
        for var store in stores {
            group.enter()
            geocoder.geocodeAddressString(store.address) { placemarks, error in
                if let location = placemarks?.first?.location {
                    store.location = location
                    let distance = userLocation.distance(from: location)
                    storeDistances.append((store, distance))
                }
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            self.nearestStores = storeDistances.sorted { $0.distance < $1.distance }
                .prefix(5)
                .map { $0.store }
        }
    }
}
