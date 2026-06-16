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
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    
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
                    .padding(.horizontal)
                    
                    HStack {
                        Text("History")
                            .font(.title2)
                            .bold()
                        Spacer()
                    }
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    if sessions.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "map.badge.ellipsis")
                                .font(.system(size: 48))
                                .foregroundColor(Color(UIColor.quaternaryLabel.cgColor))
                            Text("no activities")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 40)
                    } else {
                        LazyVStack(spacing: 16) {
                            ForEach(sessions) { session in
                                NavigationLink(value: session) {
                                    SessionCardView(session: session)
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                        .padding(.horizontal)
                        .navigationDestination(for: ExplorationSession.self) { selectedSession in
                            ExplorationSessionDetailView(session: selectedSession)
                        }
                    }
                }
                .padding(.vertical)
            }
            .background(Color(.systemGroupedBackground))
            .onAppear {
                self.sessions = storage.fetchAllSessions()
            }
        }
    }
}
