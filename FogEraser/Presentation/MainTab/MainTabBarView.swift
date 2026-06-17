//
//  MainTabBarView.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI
import SwiftData

struct MainTabBarView: View {
    @State private var locationManager = LocationManager()
    @State private var fogProcessor: FogProcessor
    @Environment(\.modelContext) private var modelContext
    
    @State private var mapViewModel: MapViewModel?
    
    init() {
        let manager = LocationManager()
        self._locationManager = State(initialValue: manager)
        self._fogProcessor = State(initialValue: FogProcessor(locationManager: manager))
    }
    
    var body: some View {
        TabView {
            Group {
                if let viewModel = mapViewModel {
                    ExplorationMapView(viewModel: viewModel)
                } else {
                    ProgressView("Loading...")
                }
            }
            .tabItem {
                Label("Map", systemImage: "map.fill")
            }
            
            Group {
                if let storageImplementation = mapViewModel?.storage {
                    ProfileView(
                        storage: storageImplementation,
                        totalTilesDiscovered: fogProcessor.discoveredTileIDs.count
                    )
                } else {
                    ProgressView()
                }
            }
            .tabItem {
                Label("Profile", systemImage: "person.fill")
            }
            
            Group {
                if let storageImplementation = mapViewModel?.storage {
                    SettingsView(storage: storageImplementation, fogProcessor: fogProcessor)
                } else {
                    ProgressView()
                }
            }
            .tabItem {
                Label("Settings", systemImage: "gearshape.fill")
            }
        }
        .onAppear {
            let storageImplementation = SwiftDataStorage(modelContext: modelContext)
            fogProcessor.setStorage(storageImplementation)
            if mapViewModel == nil {
                mapViewModel = MapViewModel(
                    locationManager: locationManager,
                    fogProcessor: fogProcessor,
                    storage: storageImplementation
                )
            }
        }
    }
}
