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
    
    @State private var shouldCenterCamera = false
    
    init() {
        let manager = LocationManager()
        self._locationManager = State(initialValue: manager)
        self._fogProcessor = State(initialValue: FogProcessor(locationManager: manager))
    }
    
    var body: some View {
//        TabView {
            ExplorationMapView(viewModel: MapViewModel(locationManager: locationManager, fogProcessor: fogProcessor))
                .tabItem {
                    Label("Map", systemImage: "map.fill")
                }
            
//            VStack(spacing: 12) {
//                Text("Your Progress")
//                    .font(.title).bold()
//                Text("Open map sectors: \(fogProcessor.discoveredTileIDs.count)")
//                    .font(.headline)
//                    .foregroundColor(.secondary)
//            }
//            .tabItem {
//                Label("Profile", systemImage: "person.fill")
//            }
//            
//            Text("Settings Screen")
//                .tabItem {
//                    Label("Settings", systemImage: "gearshape.fill")
//                }
//        }
        .onAppear {
            fogProcessor.configureStorage(with: modelContext)
        }
    }
}

//#Preview {
//    MainTabBarView()
//        .modelContainer(for: TileEntity.self, inMemory: true)
//}
