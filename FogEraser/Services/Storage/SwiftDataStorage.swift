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
        
        if let _ = try? modelContext.fetch(descriptor).first {
        } else {
            let newTile = TileEntity(id: id, isSynced: false)
            modelContext.insert(newTile)
        }
        
        if let activeSessionID = currentSessionID {
            let sessionPredicate = #Predicate<ExplorationSession> { $0.id == activeSessionID }
            var sessionDescriptor = FetchDescriptor<ExplorationSession>(predicate: sessionPredicate)
            sessionDescriptor.fetchLimit = 1
            
            if let currentSession = try? modelContext.fetch(sessionDescriptor).first {
                var updatedTiles = currentSession.tileIDs
                updatedTiles.insert(id)
                currentSession.tileIDs = updatedTiles
            }
        }
        
        try? modelContext.save()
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
    
    func fetchAllSessionsRaw() -> [ExplorationSession] {
        let descriptor = FetchDescriptor<ExplorationSession>()
        return (try? modelContext.fetch(descriptor)) ?? []
    }
    
    func importBackup(tileIDs: [String], sessions: [BackupData.BackupSession]) throws {
        try modelContext.delete(model: TileEntity.self)
        try modelContext.delete(model: ExplorationSession.self)
        
        for id in tileIDs {
            let tile = TileEntity(id: id, isSynced: false)
            modelContext.insert(tile)
        }
        
        for backupSession in sessions {
            let session = ExplorationSession(
                id: backupSession.id,
                startDate: backupSession.startDate,
                distanceMeters: backupSession.distanceMeters
            )
            session.endDate = backupSession.endDate
            if let data = backupSession.encodedRoutePoints.data(using: .utf8),
               let components = try? JSONDecoder().decode([[Double]].self, from: data) {
                session.routePoints = components.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) }
            }
            
            modelContext.insert(session)
        }
        
        try modelContext.save()
        print("📥 importBackup tileIDs.count: \(tileIDs.count) sessions.count: \(sessions.count)")
    }
    
    func mergeBackupData(tileIDs: [String], sessions: [BackupData.BackupSession]) throws -> (newTilesCount: Int, newSessionsCount: Int) {
        let existingTileEntities = try modelContext.fetch(FetchDescriptor<TileEntity>())
        let existingTileIDs = Set(existingTileEntities.map { $0.id })
        
        var addedTilesCount = 0
        
        for id in tileIDs {
            if !existingTileIDs.contains(id) {
                let newTile = TileEntity(id: id, isSynced: false)
                modelContext.insert(newTile)
                addedTilesCount += 1
            }
        }
        
        let existingSessions = try modelContext.fetch(FetchDescriptor<ExplorationSession>())
        let existingSessionIDs = Set(existingSessions.map { $0.id })
        
        var addedSessionsCount = 0
        
        for backupSession in sessions {
            if !existingSessionIDs.contains(backupSession.id) {
                let session = ExplorationSession(
                    id: backupSession.id,
                    startDate: backupSession.startDate,
                    distanceMeters: backupSession.distanceMeters
                )
                session.endDate = backupSession.endDate
                
                if let data = backupSession.encodedRoutePoints.data(using: .utf8),
                   let components = try? JSONDecoder().decode([[Double]].self, from: data) {
                    session.routePoints = components.map { CLLocationCoordinate2D(latitude: $0[0], longitude: $0[1]) }
                }
                
                modelContext.insert(session)
                addedSessionsCount += 1
            }
        }
        
        if addedTilesCount > 0 || addedSessionsCount > 0 {
            try modelContext.save()
        }
        
        print("🔄 mergeBackupData addedTilesCount: \(addedTilesCount), addedSessionsCount: \(addedSessionsCount)")
        return (addedTilesCount, addedSessionsCount)
    }
    
    func deleteSession(id: UUID, deleteAssociatedTiles: Bool) {
        let predicate = #Predicate<ExplorationSession> { $0.id == id }
        var descriptor = FetchDescriptor<ExplorationSession>(predicate: predicate)
        descriptor.fetchLimit = 1
        
        do {
            if let sessionToDelete = try modelContext.fetch(descriptor).first {
                
                if deleteAssociatedTiles {
                    let tilesToRemove = sessionToDelete.tileIDs
                    print("🧹 deleteSession: Start tilesToRemove.count: \(tilesToRemove.count)")
                    
                    let allOtherSessions = try modelContext.fetch(FetchDescriptor<ExplorationSession>()).filter { $0.id != id }
                    let tilesInOtherSessions = Set(allOtherSessions.flatMap { $0.tileIDs })
                    
                    for tileID in tilesToRemove {
                        if !tilesInOtherSessions.contains(tileID) {
                            let tilePredicate = #Predicate<TileEntity> { $0.id == tileID }
                            try modelContext.delete(model: TileEntity.self, where: tilePredicate)
                        }
                    }
                }
                
                modelContext.delete(sessionToDelete)
                try modelContext.save()
                print("🗑 deleteSession")
            }
        } catch {
            print("❌ SwiftDataStorage: error deleteSession: \(error)")
        }
    }
}
