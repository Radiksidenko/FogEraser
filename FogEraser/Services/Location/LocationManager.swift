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
        
        locationManager.startUpdatingLocation()
        isTracking = true
        print("🛰 Tracking has been launched")
    }
    
    func stopTracking() {
        locationManager.stopUpdatingLocation()
        isTracking = false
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
            self.lastLocation = rawLocation
            self.locationPublisher.send(rawLocation)
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("❌ error CLLocationManager: \(error.localizedDescription)")
    }
}
