//
//  FogProcessor.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import CoreLocation
import Combine

@Observable
final class FogProcessor {
    
    private let gridSize: Double = 0.0002
    
    private let lock = NSRecursiveLock()
    private var _discoveredTileIDs = Set<String>()
    
    var discoveredTileIDs: Set<String> {
        lock.withLock { _discoveredTileIDs }
    }
    
    let tilesUpdatedPublisher = PassthroughSubject<Void, Never>()
    private var cancellables = Set<AnyCancellable>()
    private var storage: StorageManager?
    
    init(locationManager: LocationManager) {
        locationManager.locationPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] location in
                Task { @MainActor [weak self] in
                    self?.processNewLocation(location)
                }
            }
            .store(in: &cancellables)
    }
    
    @MainActor
    func setStorage(_ storage: StorageManager) {
        self.storage = storage
        let cachedIDs = storage.fetchAllTileIDs()
        
        lock.withLock {
            self._discoveredTileIDs = Set(cachedIDs)
        }
        self.tilesUpdatedPublisher.send()
    }
    
    @MainActor
    private func processNewLocation(_ location: CLLocation) {
        let coordinate = location.coordinate
        
        let latIndex = Int(floor(coordinate.latitude / gridSize))
        let lonIndex = Int(floor(coordinate.longitude / gridSize))
        let tileID = "\(latIndex)_\(lonIndex)"
        
        let contains = lock.withLock { _discoveredTileIDs.contains(tileID) }
        
        if !contains {
            lock.withLock {
                _discoveredTileIDs.insert(tileID)
            }
            print("🗺 new zone ID: \(tileID)")
            
            storage?.saveTile(id: tileID)
            self.tilesUpdatedPublisher.send()
        }
    }
    
    func getTilesSnapshot() -> Set<String> {
        lock.withLock { _discoveredTileIDs }
    }
    
    func tileCenter(for tileID: String) -> CLLocationCoordinate2D? {
        let components = tileID.components(separatedBy: "_")
        guard components.count == 2,
              let latIndex = Double(components[0]),
              let lonIndex = Double(components[1]) else { return nil }
        
        let lat = (latIndex + 0.5) * gridSize
        let lon = (lonIndex + 0.5) * gridSize
        return CLLocationCoordinate2D(latitude: lat, longitude: lon)
    }
}
