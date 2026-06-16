//
//  MapFogOverlayRenderer.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import MapKit
import CoreGraphics

final class MapFogOverlayRenderer: MKOverlayRenderer {
    
    private let fogProcessor: FogProcessor
    
    init(overlay: MKOverlay, fogProcessor: FogProcessor) {
        self.fogProcessor = fogProcessor
        super.init(overlay: overlay)
    }
    
    override func draw(_ mapRect: MKMapRect, zoomScale: MKZoomScale, in context: CGContext) {
        let rect = self.rect(for: mapRect)
        context.setFillColor(UIColor.black.withAlphaComponent(0.83).cgColor) // MARK: Main Color
        context.fill(rect)
        
        context.setBlendMode(.clear)
        
        let colors = [UIColor.clear.cgColor, UIColor.black.cgColor] as CFArray
        let locations: [CGFloat] = [0.0, 1.0]
        
        guard let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                        colors: colors,
                                        locations: locations) else { return }
        
        let tileIDs = fogProcessor.getTilesSnapshot()
        
        for tileID in tileIDs {
            guard let centerCoordinate = fogProcessor.tileCenter(for: tileID) else { continue }
            
            let mapPoint = MKMapPoint(centerCoordinate)
            
            let radiusInMeters: Double = 400.0 // MARK: radius Main Color
            
            let metersPerMapPoint = MKMetersPerMapPointAtLatitude(centerCoordinate.latitude)
            let radiusInMapPoints = radiusInMeters / metersPerMapPoint
            
            let tileMapRect = MKMapRect(
                x: mapPoint.x - radiusInMapPoints,
                y: mapPoint.y - radiusInMapPoints,
                width: radiusInMapPoints * 2,
                height: radiusInMapPoints * 2
            )
            
            guard mapRect.intersects(tileMapRect) else { continue }
            
            let cgRect = self.rect(for: tileMapRect)
            let centerPoint = CGPoint(x: cgRect.midX, y: cgRect.midY)
            let radius = cgRect.width / 2
            
            context.saveGState()
            
            context.addEllipse(in: cgRect)
            context.clip()
            
            context.drawRadialGradient(
                gradient,
                startCenter: centerPoint,
                startRadius: 0,
                endCenter: centerPoint,
                endRadius: radius,
                options: .drawsAfterEndLocation
            )
            
            context.restoreGState()
        }
    }
}
