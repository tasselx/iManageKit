import Foundation

class LogService {
    static let shared = LogService()
    private let shellService = ShellService.shared
    
    private var runningProcess: RunningProcess?
    private var isStreaming = false
    
    private init() {}
    
    var isCapturing: Bool {
        isStreaming
    }
    
    func startLogCapture(udid: String, onOutput: @escaping (String) -> Void, onError: @escaping (String) -> Void) async throws {
        guard !isStreaming else { return }
        
        let toolPath = try await ToolPath.resolve("idevicesyslog")
        let process = try shellService.stream(
            executable: toolPath,
            arguments: ["-u", udid],
            onOutput: onOutput,
            onError: onError
        )
        
        runningProcess = process
        isStreaming = true
    }
    
    func stopLogCapture() {
        runningProcess?.terminate()
        runningProcess = nil
        isStreaming = false
    }
    
    deinit {
        stopLogCapture()
    }
}
