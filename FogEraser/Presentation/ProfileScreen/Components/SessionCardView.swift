//
//  SessionCardView.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI

struct SessionCardView: View {
    let session: ExplorationSession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(formatDate(session.startDate))
                        .font(.headline)
                }
                Spacer()
                Image(systemName: "figure.walk")
                    .foregroundColor(.blue)
                    .padding(8)
                    .background(Color.blue.opacity(0.1))
                    .clipShape(Circle())
            }
            
            RouteMiniMapView(coordinates: session.routePoints)
                .frame(height: 150)
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color(.separator), lineWidth: 0.5)
                )
            
            HStack(alignment: .center, spacing: 12) {
                MiniMetricView(title: "Вistance", value: formatDistance(session.distanceMeters))
                MiniMetricView(title: "Duration", value: formatDuration(from: session.startDate, to: session.endDate))
            }
            .padding(.top, 4)
        }
        .padding()
        .background(Color(.secondarySystemGroupedBackground))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    private func formatDistance(_ meters: Double) -> String {
        if meters < 1000 {
            return String(format: "%.0f м", meters)
        } else {
            return String(format: "%.2f км", meters / 1000.0)
        }
    }
    
    private func formatDuration(from start: Date, to end: Date?) -> String {
        guard let end = end else { return "00:00" }
        let interval = Int(end.timeIntervalSince(start))
        let minutes = (interval % 3600) / 60
        let seconds = interval % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct MiniMetricView: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
            Text(value)
                .font(.subheadline)
                .fontWeight(.bold)
        }
    }
}
