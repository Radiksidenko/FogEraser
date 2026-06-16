//
//  MapTile.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import CoreLocation

struct MapTile: Identifiable, Hashable, Codable {
    var id: String
    
    let latIndex: Int
    let lonIndex: Int
    
    let centerLatitude: Double
    let centerLongitude: Double
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: MapTile, rhs: MapTile) -> Bool {
        return lhs.id == rhs.id
    }
}
