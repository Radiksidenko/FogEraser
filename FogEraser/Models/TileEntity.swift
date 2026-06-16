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
    
    init(id: String, discoveredAt: Date = Date()) {
        self.id = id
        self.discoveredAt = discoveredAt
    }
}
