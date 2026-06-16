//
//  ControlPanel.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI

struct ControlPanel: View {
    let isTracking: Bool
    let speed: Double
    let distance: Double
    
    @State private var timeElapsed: Int = 0
    @State private var timer: Timer? = nil
    
    let onStart: () -> Void
    let onStop: () -> Void
    
    var body: some View {
        VStack(spacing: 16) {
            if isTracking {
                HStack {
                    MetricView(title: "Time", value: formatTime(timeElapsed))
                    Spacer()
                    MetricView(title: "Speed", value: String(format: "%.1f км/ч", speed))
                    Spacer()
                    MetricView(title: "Distance", value: formatDistance(distance))
                }
                .padding()
                .background(Color(.secondarySystemBackground).opacity(0.9))
                .cornerRadius(16)
                .transition(.move(edge: .top).combined(with: .opacity))
            }
            
            Button(action: {
                if isTracking {
                    stopTimer()
                    onStop()
                } else {
                    startTimer()
                    onStart()
                }
            }) {
                Text(isTracking ? "Stop" : "Start")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(isTracking ? Color.red : Color.green)
                    .cornerRadius(14)
                    .shadow(color: (isTracking ? Color.red : Color.green).opacity(0.4), radius: 8, x: 0, y: 4)
            }
        }
        .padding()
        .background(Color(.systemBackground).opacity(0.85))
        .cornerRadius(24)
        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: -2)
        .onChange(of: isTracking) { _, newValue in
            if !newValue { stopTimer() }
        }
    }
    
    private func startTimer() {
        timeElapsed = 0
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            timeElapsed += 1
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func formatTime(_ seconds: Int) -> String {
        let m = (seconds % 3600) / 60
        let s = seconds % 60
        return String(format: "%02d:%02d", m, s)
    }
    
    private func formatDistance(_ meters: Double) -> String {
        if meters < 1000 {
            return String(format: "%.0f м", meters)
        } else {
            return String(format: "%.2f км", meters / 1000.0)
        }
    }
}

struct MetricView: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
            Text(value)
                .font(.headline)
                .fontWeight(.bold)
        }
        .frame(maxWidth: .infinity)
    }
}
