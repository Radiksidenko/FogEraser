//
//  FogOverlay.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import MapKit

final class FogOverlay: NSObject, MKOverlay {
    var coordinate: CLLocationCoordinate2D {
        return CLLocationCoordinate2D(latitude: 0, longitude: 0)
    }
    
    var boundingMapRect: MKMapRect {
        return .world
    }
}
