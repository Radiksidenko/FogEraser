//
//  BackupData.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation

struct BackupData: Codable {
    let version: Int
    let exportedAt: Date
    let tileIDs: [String]
    let sessions: [BackupSession]
    
    struct BackupSession: Codable {
        let id: UUID
        let startDate: Date
        let endDate: Date?
        let distanceMeters: Double
        let encodedRoutePoints: String
    }
}
