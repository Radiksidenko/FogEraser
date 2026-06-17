//
//  InteractiveRouteMapView.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI
import MapKit

struct InteractiveRouteMapView: UIViewRepresentable {
    let coordinates: [CLLocationCoordinate2D]
    
    func makeCoordinator() -> Coordinator {
        Coordinator()
    }
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.isScrollEnabled = true
        mapView.isZoomEnabled = true
        mapView.showsUserLocation = false
        
        mapView.pointOfInterestFilter = MKPointOfInterestFilter.excludingAll
        return mapView
    }
    
    func updateUIView(_ uiView: MKMapView, context: Context) {
        uiView.removeOverlays(uiView.overlays)
        
        guard !coordinates.isEmpty else { return }
        
        let polyline = MKPolyline(coordinates: coordinates, count: coordinates.count)
        uiView.addOverlay(polyline)
        
        let extraSpace = 1.4
        var zoomRect = polyline.boundingMapRect
        
        let widthPadding = zoomRect.size.width * (extraSpace - 1.0) / 2.0
        let heightPadding = zoomRect.size.height * (extraSpace - 1.0) / 2.0
        
        zoomRect.origin.x -= widthPadding
        zoomRect.origin.y -= heightPadding
        zoomRect.size.width *= extraSpace
        zoomRect.size.height *= extraSpace
        
        uiView.setVisibleMapRect(zoomRect, animated: true)
    }
    
    final class Coordinator: NSObject, MKMapViewDelegate {
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = .systemBlue
                renderer.lineWidth = 5.0
                renderer.lineCap = .round
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
    }
}
