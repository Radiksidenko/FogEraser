//
//  StorageManager.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import CoreLocation

@MainActor
protocol StorageManager {
    func fetchAllTileIDs() -> [String]
    func saveTile(id: String)
    func fetchUnsyncedTiles() -> [TileEntity]
    func markAsSynced(ids: [String])
    
    func startNewSession() -> ExplorationSession
    func updateCurrentSession(points: [CLLocationCoordinate2D], distance: Double)
    func finishCurrentSession()
    func fetchAllSessions() -> [ExplorationSession]
}
