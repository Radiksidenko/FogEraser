//
//  FogEraserApp.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI
import SwiftData

@main
struct FogEraserApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabBarView()
                .modelContainer(for: [TileEntity.self, ExplorationSession.self])
        }
    }
}

extension Bundle {
    var releaseVersionNumber: String? {
        return infoDictionary?["CFBundleShortVersionString"] as? String
    }
    var buildVersionNumber: String? {
        return infoDictionary?["CFBundleVersion"] as? String
    }
}
