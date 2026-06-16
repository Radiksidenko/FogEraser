//
//  ExplorationMapView.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI

struct ExplorationMapView: View {
    @State var viewModel: MapViewModel
    
    var body: some View {
        ZStack {
            MapView(
                locationManager: viewModel.locationManager,
                fogProcessor: viewModel.fogProcessor,
                shouldCenter: $viewModel.shouldCenterCamera
            )
            .ignoresSafeArea()
            
            VStack {
                Spacer()
                
                HStack {
                    Spacer()
                    Button(action: {
                        viewModel.centerCamera()
                    }) {
                        Image(systemName: "location.fill")
                            .font(.title2)
                            .foregroundColor(.blue)
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(Circle())
                            .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
                    }
                    .padding(.trailing, 20)
                    .opacity(viewModel.isTracking ? 1.0 : 0.0)
                }
                
                ControlPanel(
                    isTracking: viewModel.isTracking,
                    speed: viewModel.currentSpeed,
                    distance: viewModel.totalDistance,
                    onStart: {
                        viewModel.startExploration()
                    },
                    onStop: {
                        viewModel.stopExploration()
                    }
                )
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
            .animation(.spring(response: 0.4, dampingFraction: 0.8), value: viewModel.isTracking)
        }
    }
}
