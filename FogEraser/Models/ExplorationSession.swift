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
    
    init(id: UUID = UUID(), startDate: Date = Date(), distanceMeters: Double = 0.0) {
        self.id = id
        self.startDate = startDate
        self.distanceMeters = distanceMeters
        self.encodedRoutePoints = "[]"
    }
    
    @Transient
    var routePoints: [CLLocationCoordinate2D] {
        get {
            guard let data = encodedRoutePoints.data(using: .utf8),
                  let ArrayOfComponents = try? JSONDecoder().decode([[Double]].unavailableArrayOfComponents, from: data) else {
                return []
            }
            return ArrayOfComponents.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) }
        }
        set {
            let ArrayOfComponents = newValue.map { [$0.latitude, $0.longitude] }
            if let data = try? JSONEncoder().encode(ArrayOfComponents),
               let jsonString = String(data: data, encoding: .utf8) {
                self.encodedRoutePoints = jsonString
            }
        }
    }
}

private extension Decodable {
    static var unavailableArrayOfComponents: [[Double]].Type { [[Double]].self }
}
