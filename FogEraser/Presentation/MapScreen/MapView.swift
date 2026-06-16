//
//  MapView.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI
import MapKit
import Combine

struct MapView: UIViewRepresentable {
    
    let locationManager: LocationManager
    let fogProcessor: FogProcessor
    
    @Binding var shouldCenter: Bool
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        
        mapView.showsUserLocation = true
        mapView.userTrackingMode = .follow
        
        let fog = FogOverlay()
        mapView.addOverlay(fog, level: .aboveLabels)
        
        context.coordinator.mapView = mapView
        return mapView
    }
    
    func updateUIView(_ uiView: MKMapView, context: Context) {
        if shouldCenter {
            uiView.setUserTrackingMode(.follow, animated: true)
            
            DispatchQueue.main.async {
                self.shouldCenter = false
            }
        }
    }
    
    final class Coordinator: NSObject, MKMapViewDelegate {
        var parent: MapView
        var mapView: MKMapView?
        private var cancellables = Set<AnyCancellable>()
        
        init(_ parent: MapView) {
            self.parent = parent
            super.init()
            
            parent.fogProcessor.tilesUpdatedPublisher
                .receive(on: DispatchQueue.main)
                .sink { [weak self] in
                    self?.triggerFogRedraw()
                }
                .store(in: &cancellables)
        }
        
        private func triggerFogRedraw() {
            guard let mapView = mapView else { return }
            let overlays = mapView.overlays
            mapView.removeOverlays(overlays)
            mapView.addOverlay(FogOverlay(), level: .aboveLabels)
        }
        
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if overlay is FogOverlay {
                return MapFogOverlayRenderer(overlay: overlay, fogProcessor: parent.fogProcessor)
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}
