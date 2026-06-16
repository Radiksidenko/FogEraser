//
//  SwiftDataStorage.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import SwiftData
import CoreLocation

@MainActor
final class SwiftDataStorage: StorageManager {
    
    private let modelContext: ModelContext
    
    private var currentSessionID: UUID?
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetchAllTileIDs() -> [String] {
        let descriptor = FetchDescriptor<TileEntity>()
        do {
            let entities = try modelContext.fetch(descriptor)
            return entities.map { $0.id }
        } catch {
            print("❌ SwiftDataStorage: fetchAllTileIDs error: \(error)")
            return []
        }
    }
    
    func saveTile(id: String) {
        let predicate = #Predicate<TileEntity> { $0.id == id }
        var descriptor = FetchDescriptor<TileEntity>(predicate: predicate)
        descriptor.fetchLimit = 1
        
        do {
            let existing = try modelContext.fetch(descriptor)
            if existing.isEmpty {
                let newTile = TileEntity(id: id, isSynced: false)
                modelContext.insert(newTile)
                try modelContext.save()
            }
        } catch {
            print("❌ SwiftDataStorage: saveTile error \(id): \(error)")
        }
    }
    
    func fetchUnsyncedTiles() -> [TileEntity] {
        let predicate = #Predicate<TileEntity> { $0.isSynced == false }
        let descriptor = FetchDescriptor<TileEntity>(predicate: predicate)
        
        do {
            return try modelContext.fetch(descriptor)
        } catch {
            print("❌ SwiftDataStorage: fetchUnsyncedTiles error: \(error)")
            return []
        }
    }
    
    func markAsSynced(ids: [String]) {
        do {
            for id in ids {
                let predicate = #Predicate<TileEntity> { $0.id == id }
                var descriptor = FetchDescriptor<TileEntity>(predicate: predicate)
                descriptor.fetchLimit = 1
                
                if let tile = try modelContext.fetch(descriptor).first {
                    tile.isSynced = true
                }
            }
            try modelContext.save()
            print("🔄 markAsSynced ids.count: \(ids.count)")
        } catch {
            print("❌ SwiftDataStorage: markAsSynced error: \(error)")
        }
    }
    
    func startNewSession() -> ExplorationSession {
            if currentSessionID != nil {
                finishCurrentSession()
            }
            
            let newSession = ExplorationSession()
            currentSessionID = newSession.id
            
            modelContext.insert(newSession)
            try? modelContext.save()
            
            print("🏃‍♂️ startNewSession ID: \(newSession.id)")
            return newSession
        }
        
        func updateCurrentSession(points: [CLLocationCoordinate2D], distance: Double) {
            guard let sessionID = currentSessionID else { return }
            
            let predicate = #Predicate<ExplorationSession> { $0.id == sessionID }
            var descriptor = FetchDescriptor<ExplorationSession>(predicate: predicate)
            descriptor.fetchLimit = 1
            
            if let session = try? modelContext.fetch(descriptor).first {
                session.routePoints = points
                session.distanceMeters = distance
                try? modelContext.save()
            }
        }
        
        func finishCurrentSession() {
            guard let sessionID = currentSessionID else { return }
            
            let predicate = #Predicate<ExplorationSession> { $0.id == sessionID }
            var descriptor = FetchDescriptor<ExplorationSession>(predicate: predicate)
            descriptor.fetchLimit = 1
            
            if let session = try? modelContext.fetch(descriptor).first {
                session.endDate = Date()
                try? modelContext.save()
                print("🏁 finishCurrentSession \(sessionID) distanceMeters: \(Int(session.distanceMeters))м")
            }
            
            currentSessionID = nil
        }
        
        func fetchAllSessions() -> [ExplorationSession] {
            var descriptor = FetchDescriptor<ExplorationSession>(
                sortBy: [SortDescriptor(\.startDate, order: .reverse)]
            )
            return (try? modelContext.fetch(descriptor)) ?? []
        }
}
