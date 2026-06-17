//
//  ExplorationSession.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import SwiftData
import CoreLocation

@Model
final class ExplorationSession {
    @Attribute(.unique) var id: UUID
    var startDate: Date
    var endDate: Date?
    var distanceMeters: Double
    
    private var encodedRoutePoints: String
    private var encodedTileIDs: String = "[]"
    
    init(id: UUID = UUID(), startDate: Date = Date(), distanceMeters: Double = 0.0) {
        self.id = id
        self.startDate = startDate
        self.distanceMeters = distanceMeters
        self.encodedRoutePoints = "[]"
        self.encodedTileIDs = "[]"
    }
    
    @Transient
    var routePoints: [CLLocationCoordinate2D] {
        get {
            guard let data = encodedRoutePoints.data(using: .utf8),
                  let components = try? JSONDecoder().decode([[Double]].self, from: data) else { return [] }
            return components.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) }
        }
        set {
            let components = newValue.map { [$0.latitude, $0.longitude] }
            if let data = try? JSONEncoder().encode(components), let str = String(data: data, encoding: .utf8) {
                self.encodedRoutePoints = str
            }
        }
    }
    
    @Transient
    var tileIDs: Set<String> {
        get {
            guard let data = encodedTileIDs.data(using: .utf8),
                  let array = try? JSONDecoder().decode([String].self, from: data) else { return [] }
            return Set(array)
        }
        set {
            if let data = try? JSONEncoder().encode(Array(newValue)), let str = String(data: data, encoding: .utf8) {
                self.encodedTileIDs = str
            }
        }
    }
}
