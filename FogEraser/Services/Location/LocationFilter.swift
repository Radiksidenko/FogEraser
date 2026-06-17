//
//  LocationFilter.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import CoreLocation

final class LocationFilter {
    private let minAcceptableAccuracy: CLLocationDistance = 30.0
    private let minDistanceThreshold: CLLocationDistance = 2.0
    private let maxTimeInterval: TimeInterval = 10.0
    
    private let smoothingFactor: Double = 0.5
    
    private var lastFilteredLocation: CLLocation?
    
    func reset() {
        lastFilteredLocation = nil
        print("🎯 LocationFilter reset")
    }
    
    func filter(_ rawLocation: CLLocation) -> CLLocation? {
        guard CLLocationCoordinate2DIsValid(rawLocation.coordinate) else { return nil }
        
        guard rawLocation.horizontalAccuracy >= 0 && rawLocation.horizontalAccuracy <= minAcceptableAccuracy else {
            print("⚠️ filter: horizontalAccuracy: (\(rawLocation.horizontalAccuracy)м)")
            return nil
        }
        
        guard let previousLocation = lastFilteredLocation else {
            lastFilteredLocation = rawLocation
            return rawLocation
        }
        
        let distance = rawLocation.distance(from: previousLocation)
        let timeInterval = rawLocation.timestamp.timeIntervalSince(previousLocation.timestamp)
        
        guard timeInterval > 0 else { return nil }
        
        if distance < minDistanceThreshold && timeInterval < maxTimeInterval {
            return nil
        }
        
        let smoothedLatitude = previousLocation.coordinate.latitude + smoothingFactor * (rawLocation.coordinate.latitude - previousLocation.coordinate.latitude)
        let smoothedLongitude = previousLocation.coordinate.longitude + smoothingFactor * (rawLocation.coordinate.longitude - previousLocation.coordinate.longitude)
        
        let smoothedCoordinate = CLLocationCoordinate2D(
            latitude: smoothedLatitude,
            longitude: smoothedLongitude
        )
        
        let filteredLocation = CLLocation(
            coordinate: smoothedCoordinate,
            altitude: rawLocation.altitude,
            horizontalAccuracy: rawLocation.horizontalAccuracy,
            verticalAccuracy: rawLocation.verticalAccuracy,
            timestamp: rawLocation.timestamp
        )
        
        lastFilteredLocation = filteredLocation
        return filteredLocation
    }
}
