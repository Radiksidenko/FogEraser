//
//  MapViewModel.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import SwiftUI
import CoreLocation
import Combine

@Observable
final class MapViewModel {
    let locationManager: LocationManager
    let fogProcessor: FogProcessor
    
    let storage: StorageManager
    
    var shouldCenterCamera = false
    
    private(set) var currentRoutePoints: [CLLocationCoordinate2D] = []
    private var cancellables = Set<AnyCancellable>()
    
    init(locationManager: LocationManager, fogProcessor: FogProcessor, storage: StorageManager) {
        self.locationManager = locationManager
        self.fogProcessor = fogProcessor
        self.storage = storage
        
        locationManager.locationPublisher
            .sink { [weak self] location in
                Task { @MainActor [weak self] in
                    self?.handleNewLocation(location)
                }
            }
            .store(in: &cancellables)
    }
    
    var isTracking: Bool { locationManager.isTracking }
    var currentSpeed: Double { locationManager.currentSpeedKMH }
    var totalDistance: Double { locationManager.totalDistanceMeters }
    
    @MainActor
    func startExploration() {
        currentRoutePoints.removeAll()
        
        _ = storage.startNewSession()
        
        locationManager.requestAuthorization()
        locationManager.startTracking()
    }
    
    @MainActor
    func stopExploration() {
        locationManager.stopTracking()
        storage.finishCurrentSession()
    }
    
    func centerCamera() {
        shouldCenterCamera = true
    }
    
    @MainActor
    private func handleNewLocation(_ location: CLLocation) {
        guard isTracking else { return }
        
        currentRoutePoints.append(location.coordinate)
        
        storage.updateCurrentSession(
            points: currentRoutePoints,
            distance: locationManager.totalDistanceMeters
        )
    }
}
