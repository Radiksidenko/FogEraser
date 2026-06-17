//
//  SettingsView.swift
//  FogEraser
//
//  Created by Radomyr Sidenko on 16.06.2026.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    let storage: StorageManager
    let fogProcessor: FogProcessor
    
    let appVersion = Bundle.main.releaseVersionNumber ?? "1.0"
    let buildVersion = Bundle.main.buildVersionNumber ?? "1"
    
    private enum BackupWorkflow {
        case pureImport
        case overwrite
        case merge
    }
    
    @State private var exportURL: URL? = nil
    @State private var showShareSheet = false
    @State private var showFileImporter = false
    
    @State private var currentWorkflow: BackupWorkflow = .pureImport
    
    @State private var showPreBackupAlert = false
    @State private var showResultAlert = false
    @State private var alertTitle = ""
    @State private var alertMessage = ""
    
    var body: some View {
        NavigationStack {
            List {
                if !storage.fetchAllTileIDs().isEmpty {
                    Section(header: Text("Data export")) {
                        Button(action: { runExport() }) {
                            Label("Create a backup copy of your current data", systemImage: "square.and.arrow.up")
                        }
                    }
                    
                }
                Section(header: Text("Import and Synchronization"), footer: Text("Warning: Full overwrite will permanently delete the current progress on this device before downloading the new file.")) {
                    
                    Button(action: handleSyncButtonTap) {
                        Label("Download/Sync Data", systemImage: "arrow.triangle.2.circlepath")
                            .foregroundColor(.blue)
                    }
                }
                
                Section(header: Text("About the app")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("\(appVersion) (\(buildVersion))").foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showShareSheet) {
                if let url = exportURL {
                    ActivityViewController(activityItems: [url])
                }
            }
            .fileImporter(
                isPresented: $showFileImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first {
                        processSelectedFile(url: url)
                    }
                case .failure(let error):
                    showNotify(title: "error", message: error.localizedDescription)
                }
            }
            .alert("Warning: There is data on the device.", isPresented: $showPreBackupAlert) {
                
                Button("Make a backup first", role: .none) {
                    runExport()
                }
                
                Button("Merge data", role: .none) {
                    currentWorkflow = .merge
                    showFileImporter = true
                }
                
                Button("Full overwrite (Import)", role: .destructive) {
                    currentWorkflow = .overwrite
                    showFileImporter = true
                }
                
                Button("Cancel", role: .cancel) {}
                
            } message: {
                Text("We've detected local progress. It's highly recommended to create a backup restoration to avoid losing your current map. \n\nDo you want to MERGE external data with your current data or COMPLETELY ERASE your current data and replace it with a file?")
            }
            .alert(alertTitle, isPresented: $showResultAlert) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
    }
    
    private func handleSyncButtonTap() {
        let hasTiles = !storage.fetchAllTileIDs().isEmpty
        let hasSessions = !storage.fetchAllSessionsRaw().isEmpty
        
        if hasTiles || hasSessions {
            showPreBackupAlert = true
        } else {
            currentWorkflow = .pureImport
            showFileImporter = true
        }
    }
    
    private func processSelectedFile(url: URL) {
        guard url.startAccessingSecurityScopedResource() else {
            showNotify(title: "Access error", message: "Access error")
            return
        }
        defer { url.stopAccessingSecurityScopedResource() }
        
        do {
            let data = try Data(contentsOf: url)
            let backup = try JSONDecoder().decode(BackupData.self, from: data)
            
            switch currentWorkflow {
                
            case .pureImport, .overwrite:
                try storage.importBackup(tileIDs: backup.tileIDs, sessions: backup.sessions)
                fogProcessor.setStorage(storage)
                showNotify(
                    title: "Import completed",
                    message: "The database has been successfully overwritten..\nZones loaded: \(backup.tileIDs.count)\nLoaded activities: \(backup.sessions.count)"
                )
                
            case .merge:
                let result = try storage.mergeBackupData(tileIDs: backup.tileIDs, sessions: backup.sessions)
                fogProcessor.setStorage(storage)
                showNotify(
                    title: "Merge completed",
                    message: "Data merged! \nДобавлено новых секторов: \(result.newTilesCount)\nNew zones added: \(result.newSessionsCount)"
                )
            }
            
        } catch {
            showNotify(title: "Processing error", message: "incorrect format: \(error.localizedDescription)")
        }
    }
    
    private func runExport() {
        let tileIDs = storage.fetchAllTileIDs()
        let sessions = storage.fetchAllSessionsRaw()
        
        let backupSessions = sessions.map { session in
            let components = session.routePoints.map { [$0.latitude, $0.longitude] }
            let jsonStr = (try? String(data: JSONEncoder().encode(components), encoding: .utf8)) ?? "[]"
            
            return BackupData.BackupSession(
                id: session.id,
                startDate: session.startDate,
                endDate: session.endDate,
                distanceMeters: session.distanceMeters,
                encodedRoutePoints: jsonStr
            )
        }
        
        let backup = BackupData(version: 1, exportedAt: Date(), tileIDs: tileIDs, sessions: backupSessions)
        
        guard let data = try? JSONEncoder().encode(backup) else { return }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let dateString = formatter.string(from: Date())
        
        let fileName = "FogEraser_Backup_\(dateString).json"
        
        let tempDirectory = FileManager.default.temporaryDirectory
        let fileURL = tempDirectory.appendingPathComponent(fileName)
        
        do {
            try data.write(to: fileURL)
            self.exportURL = fileURL
            self.showShareSheet = true
        } catch {
            showNotify(title: "Processing error", message: error.localizedDescription)
        }
    }
    
    private func showNotify(title: String, message: String) {
        alertTitle = title
        alertMessage = message
        showResultAlert = true
    }
}
