//
//  ExplorationSessionDetailView.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI

struct ExplorationSessionDetailView: View {
    let session: ExplorationSession
    let storage: StorageManager
    var onDelete: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        ZStack(alignment: .bottom) {
            InteractiveRouteMapView(coordinates: session.routePoints)
                .ignoresSafeArea(edges: .top)
            
            VStack(alignment: .leading, spacing: 16) {
                Text("Total")
                    .font(.headline)
                    .foregroundColor(.secondary)
                
                HStack {
                    VStack(alignment: .leading) {
                        Text(formatDistance(session.distanceMeters))
                            .font(.title2).bold()
                        Text("Distance").font(.caption).foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading) {
                        Text(formatDuration(from: session.startDate, to: session.endDate))
                            .font(.title2).bold()
                        Text("Duration").font(.caption).foregroundColor(.secondary)
                    }
                    
                    VStack(alignment: .leading) {
                        Text(formatDate(session.startDate))
                            .font(.title3).bold()
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        Text("Date").font(.caption).foregroundColor(.secondary)
                    }
                }
            }
            .padding()
            .background(Color(.systemBackground).opacity(0.9))
            .cornerRadius(20)
            .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: -2)
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(role: .destructive) {
                    showDeleteConfirmation = true
                } label: {
                    Image(systemName: "trash")
                        .foregroundColor(.red)
                }
            }
        }
        .confirmationDialog("Delete activity?", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete activity only") {
                executeDelete(deleteTiles: false)
            }
            Button("Delete activity + zones", role: .destructive) {
                executeDelete(deleteTiles: true)
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Select the deletion mode. The \"Zones\" option will delete zones unlocked only during this walk. Zones unlocked during other activities will not be affected.")
        }
    }
    
    private func executeDelete(deleteTiles: Bool) {
        storage.deleteSession(id: session.id, deleteAssociatedTiles: deleteTiles)
        onDelete()
        dismiss()
    }
    
    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: date)
    }
    
    private func formatDistance(_ meters: Double) -> String {
        if meters < 1000 {
            return String(format: "%.0f M", meters)
        } else {
            return String(format: "%.2f KM", meters / 1000.0)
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
