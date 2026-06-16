//
//  LocationManager.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import CoreLocation
import Combine

@Observable
final class LocationManager: NSObject {
    
    var lastLocation: CLLocation?
    var authorizationStatus: CLAuthorizationStatus = .notDetermined
    var isTracking: Bool = false
    
    private let locationManager = CLLocationManager()
    
    let locationPublisher = PassthroughSubject<CLLocation, Never>()
    
    var currentSpeedKMH: Double = 0.0
    var totalDistanceMeters: Double = 0.0
    
    private var previousLocation: CLLocation?
    
    override init() {
        super.init()
        locationManager.delegate = self
        
        locationManager.desiredAccuracy = kCLLocationAccuracyBestForNavigation
        
        locationManager.distanceFilter = 3
        
        locationManager.pausesLocationUpdatesAutomatically = false
        
        locationManager.allowsBackgroundLocationUpdates = true
        
        locationManager.showsBackgroundLocationIndicator = true
        
        self.authorizationStatus = locationManager.authorizationStatus
    }
    
    func requestAuthorization() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    func startTracking() {
        guard authorizationStatus == .authorizedWhenInUse || authorizationStatus == .authorizedAlways else {
            print("❌ No permission to start tracking")
            return
        }
        
        totalDistanceMeters = 0.0
        currentSpeedKMH = 0.0
        previousLocation = nil
        
        locationManager.startUpdatingLocation()
        isTracking = true
        print("🛰 Tracking has been launched")
    }
    
    func stopTracking() {
        locationManager.stopUpdatingLocation()
        isTracking = false
        previousLocation = nil
        print("🛑 Tracking stopped")
    }
}

// MARK: - CLLocationManagerDelegate
extension LocationManager: CLLocationManagerDelegate {
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            self.authorizationStatus = manager.authorizationStatus
            print("ℹ️ authorization statuschanged: \(manager.authorizationStatus)")
            
            if manager.authorizationStatus == .authorizedWhenInUse {
                manager.requestAlwaysAuthorization()
            }
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let rawLocation = locations.last else { return }
        
        guard rawLocation.horizontalAccuracy >= 0 else { return }
        let locationAge = min(-rawLocation.timestamp.timeIntervalSinceNow, 0)
        guard locationAge < 5.0 else { return }
        guard rawLocation.horizontalAccuracy <= 25.0 else { return }
        
        DispatchQueue.main.async {
            let speed = rawLocation.speed
            self.currentSpeedKMH = speed > 0 ? (speed * 3.6) : 0.0
            
            if self.isTracking {
                if let previous = self.previousLocation {
                    let deltaDistance = rawLocation.distance(from: previous)
                    
                    if deltaDistance > 1.0 {
                        self.totalDistanceMeters += deltaDistance
                    }
                }
                self.previousLocation = rawLocation
            }
            
            self.lastLocation = rawLocation
            self.locationPublisher.send(rawLocation)
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ error CLLocationManager: \(error.localizedDescription)")
    }
}
