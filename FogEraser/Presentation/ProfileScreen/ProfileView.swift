//
//  ProfileView.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI

struct ProfileView: View {
    let storage: StorageManager
    let totalTilesDiscovered: Int
    
    @State private var sessions: [ExplorationSession] = []
    
    @State private var showDeleteDialog = false
    @State private var sessionPendingDeletion: ExplorationSession? = nil
    
    @State private var isPreservingRow = false
    
    var body: some View {
        NavigationStack {
            List {
                statisticsHeaderView
                sectionTitleView
                
                if sessions.isEmpty && !isPreservingRow {
                    emptyStateView
                } else {
                    sessionsListView
                }
            }
            .listStyle(.plain)
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Profile")
            .navigationDestination(for: ExplorationSession.self) { selectedSession in
                ExplorationSessionDetailView(session: selectedSession, storage: storage) {
                    refreshSessions()
                }
            }
            .confirmationDialog("Delete activity", isPresented: $showDeleteDialog, titleVisibility: .visible) {
                Button("Delete activity only") {
                    executeFinalDeletion(deleteTiles: false)
                }
                Button("Delete activity + zones", role: .destructive) {
                    executeFinalDeletion(deleteTiles: true)
                }
                Button("Cancel", role: .cancel) {
                    cancelDeletion()
                }
            } message: {
                Text("Select the deletion mode. The \"Zones\" option will delete zones unlocked only during this walk. Zones unlocked during other activities will not be affected.")
            }
            .onAppear {
                refreshSessions()
            }
        }
    }
    
    private func refreshSessions() {
        self.sessions = storage.fetchAllSessions()
    }
    
    private var statisticsHeaderView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading) {
                Text("\(totalTilesDiscovered)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.blue)
                Text("Open Zones")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
            
            VStack(alignment: .leading) {
                Text("\(sessions.count)")
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundColor(.green)
                Text("Sessions")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)
        }
        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    private var sectionTitleView: some View {
        Text("History")
            .font(.title2)
            .bold()
            .listRowInsets(EdgeInsets(top: 16, leading: 16, bottom: 8, trailing: 16))
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 12) {
            Image(systemName: "map.badge.ellipsis")
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            Text("no activities")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, 40)
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
    }
    
    private var sessionsListView: some View {
        ForEach(sessions) { session in
            SessionCardView(session: session)
                .overlay(
                    NavigationLink(value: session) { EmptyView() }.opacity(0)
                )
                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        }
        .onDelete(perform: prepareForDeletion)
    }
    
    private func prepareForDeletion(indexSet: IndexSet) {
        guard let index = indexSet.first else { return }
        
        isPreservingRow = true
        self.sessionPendingDeletion = sessions[index]
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            showDeleteDialog = true
        }
    }
    
    private func executeFinalDeletion(deleteTiles: Bool) {
        guard let session = sessionPendingDeletion else { return }
        
        isPreservingRow = false
        
        storage.deleteSession(id: session.id, deleteAssociatedTiles: deleteTiles)
// MARK:        fogProcessor.setStorage(storage)
        
        withAnimation(.easeInOut(duration: 0.25)) {
            if let index = sessions.firstIndex(where: { $0.id == session.id }) {
                sessions.remove(at: index)
            }
        }
        
        sessionPendingDeletion = nil
    }
    
    private func cancelDeletion() {
        isPreservingRow = false
        sessionPendingDeletion = nil
        
        withAnimation(.spring()) {
            refreshSessions()
        }
    }
}
