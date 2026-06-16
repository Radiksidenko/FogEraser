//
//  TileEntity.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import Foundation
import SwiftData

@Model
final class TileEntity {
    @Attribute(.unique) var id: String
    var discoveredAt: Date
    
    private var isSyncedOptional: Bool?
    
    var isSynced: Bool {
        get { isSyncedOptional ?? false }
        set { isSyncedOptional = newValue }
    }
    
    init(id: String, discoveredAt: Date = Date(), isSynced: Bool = false) {
        self.id = id
        self.discoveredAt = discoveredAt
        self.isSyncedOptional = isSynced
    }
}
