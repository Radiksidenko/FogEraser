//
//  MapViewModel.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import SwiftUI
import Combine

@Observable
final class MapViewModel {
    let locationManager: LocationManager
    let fogProcessor: FogProcessor
    
    var shouldCenterCamera = false
    
    init(locationManager: LocationManager, fogProcessor: FogProcessor) {
        self.locationManager = locationManager
        self.fogProcessor = fogProcessor
    }
    
    var isTracking: Bool { locationManager.isTracking }
    var currentSpeed: Double { locationManager.currentSpeedKMH }
    var totalDistance: Double { locationManager.totalDistanceMeters }
    
    func startExploration() {
        locationManager.requestAuthorization()
        locationManager.startTracking()
    }
    
    func stopExploration() {
        locationManager.stopTracking()
    }
    
    func centerCamera() {
        shouldCenterCamera = true
    }
}
