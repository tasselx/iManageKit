import Foundation
import SwiftUI

@MainActor
class LogStreamViewModel: ObservableObject {
    @Published var logLines: [String] = []
    @Published var isCapturing = false
    @Published var filterText = ""
    @Published var autoScroll = true
    @Published var error: AppError?
    
    private let logService = LogService.shared
    private let maxLines = 5000
    
    var filteredLines: [String] {
        if filterText.isEmpty {
            return logLines
        }
        return logLines.filter { $0.localizedCaseInsensitiveContains(filterText) }
    }
    
    func startCapture(udid: String) {
        error = nil
        
        Task {
            do {
                try await logService.startLogCapture(udid: udid) { [weak self] line in
                    Task { @MainActor in
                        self?.appendLog(line)
                    }
                } onError: { [weak self] line in
                    Task { @MainActor in
                        self?.appendLog("[ERROR] \(line)")
                    }
                }
                isCapturing = true
            } catch let appError as AppError {
                error = appError
            } catch {
                self.error = .unknown(error.localizedDescription)
            }
        }
    }
    
    func stopCapture() {
        logService.stopLogCapture()
        isCapturing = false
    }
    
    func clearLogs() {
        logLines = []
    }
    
    func exportLogs() -> String {
        logLines.joined(separator: "\n")
    }
    
    private func appendLog(_ line: String) {
        let lines = line.components(separatedBy: .newlines).filter { !$0.isEmpty }
        logLines.append(contentsOf: lines)
        
        if logLines.count > maxLines {
            logLines = Array(logLines.suffix(maxLines))
        }
    }
    
    deinit {
        logService.stopLogCapture()
    }
}
