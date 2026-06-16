//
//  FogProcessor.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import CoreLocation
import Combine
import SwiftData

@Observable
final class FogProcessor {
    
    private let gridSize: Double = 0.0002
    private(set) var discoveredTileIDs = Set<String>()
    let tilesUpdatedPublisher = PassthroughSubject<Void, Never>()
    
    private var cancellables = Set<AnyCancellable>()
    
    private var modelContext: ModelContext?
    
    init(locationManager: LocationManager) {
        locationManager.locationPublisher
            .sink { [weak self] location in
                self?.processNewLocation(location)
            }
            .store(in: &cancellables)
    }
    
    func configureStorage(with context: ModelContext) {
        self.modelContext = context
        loadTilesFromStorage()
    }
    
    private func processNewLocation(_ location: CLLocation) {
        let coordinate = location.coordinate
        
        let latIndex = Int(floor(coordinate.latitude / gridSize))
        let lonIndex = Int(floor(coordinate.longitude / gridSize))
        let tileID = "\(latIndex)_\(lonIndex)"
        
        if !discoveredTileIDs.contains(tileID) {
            discoveredTileIDs.insert(tileID)
            
            print("🗺 new zone ID: \(tileID)")
            
            saveTileToStorage(id: tileID)
            DispatchQueue.main.async {
                self.tilesUpdatedPublisher.send()
            }
        }
    }
    
    private func saveTileToStorage(id: String) {
        guard let context = modelContext else { return }
        
        let newTile = TileEntity(id: id)
        context.insert(newTile)
        
        do {
            try context.save()
        } catch {
            print("❌ error SwiftData: \(error)")
        }
    }
    
    private func loadTilesFromStorage() {
        guard let context = modelContext else { return }
        
        let descriptor = FetchDescriptor<TileEntity>()
        
        do {
            let fetchedEntities = try context.fetch(descriptor)
            let ids = fetchedEntities.map { $0.id }
            self.discoveredTileIDs = Set(ids)
            
            print("📥 Tiles successfully loaded from the database: \(discoveredTileIDs.count)")
            
            self.tilesUpdatedPublisher.send()
        } catch {
            print("❌ error SwiftData: \(error)")
        }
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
