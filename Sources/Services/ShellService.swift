import Foundation

protocol ShellServiceProtocol {
    func run(executable: String, arguments: [String], timeout: TimeInterval?) async throws -> CommandResult
    func stream(executable: String, arguments: [String], onOutput: @escaping (String) -> Void, onError: @escaping (String) -> Void) throws -> RunningProcess
}

extension ShellServiceProtocol {
    func run(executable: String, arguments: [String]) async throws -> CommandResult {
        try await run(executable: executable, arguments: arguments, timeout: 30)
    }
}

class RunningProcess {
    let process: Process
    private var isTerminated = false
    
    init(process: Process) {
        self.process = process
    }
    
    func terminate() {
        guard !isTerminated else { return }
        isTerminated = true
        process.terminate()
    }
    
    var isRunning: Bool {
        process.isRunning
    }
}

class ShellService: ShellServiceProtocol {
    static let shared = ShellService()
    
    private init() {}
    
    func run(executable: String, arguments: [String], timeout: TimeInterval?) async throws -> CommandResult {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .userInitiated).async {
                let process = Process()
                let stdoutPipe = Pipe()
                let stderrPipe = Pipe()
                
                process.executableURL = URL(fileURLWithPath: executable)
                process.arguments = arguments
                process.standardOutput = stdoutPipe
                process.standardError = stderrPipe
                
                var env = ProcessInfo.processInfo.environment
                let homebrewPaths = "/opt/homebrew/bin:/usr/local/bin"
                if let existingPath = env["PATH"] {
                    env["PATH"] = "\(homebrewPaths):\(existingPath)"
                } else {
                    env["PATH"] = homebrewPaths
                }
                process.environment = env
                
                var timeoutWorkItem: DispatchWorkItem?
                
                if let timeout = timeout {
                    let workItem = DispatchWorkItem {
                        if process.isRunning {
                            process.terminate()
                        }
                    }
                    timeoutWorkItem = workItem
                    DispatchQueue.global().asyncAfter(deadline: .now() + timeout, execute: workItem)
                }
                
                do {
                    try process.run()
                    process.waitUntilExit()
                    timeoutWorkItem?.cancel()
                    
                    let stdoutData = stdoutPipe.fileHandleForReading.readDataToEndOfFile()
                    let stderrData = stderrPipe.fileHandleForReading.readDataToEndOfFile()
                    
                    let stdout = String(data: stdoutData, encoding: .utf8) ?? ""
                    let stderr = String(data: stderrData, encoding: .utf8) ?? ""
                    
                    let result = CommandResult(
                        exitCode: process.terminationStatus,
                        stdout: stdout.trimmingCharacters(in: .whitespacesAndNewlines),
                        stderr: stderr.trimmingCharacters(in: .whitespacesAndNewlines)
                    )
                    
                    continuation.resume(returning: result)
                } catch {
                    timeoutWorkItem?.cancel()
                    continuation.resume(throwing: AppError.commandFailed(error.localizedDescription))
                }
            }
        }
    }
    
    func stream(executable: String, arguments: [String], onOutput: @escaping (String) -> Void, onError: @escaping (String) -> Void) throws -> RunningProcess {
        let process = Process()
        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        
        process.executableURL = URL(fileURLWithPath: executable)
        process.arguments = arguments
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe
        
        var env = ProcessInfo.processInfo.environment
        let homebrewPaths = "/opt/homebrew/bin:/usr/local/bin"
        if let existingPath = env["PATH"] {
            env["PATH"] = "\(homebrewPaths):\(existingPath)"
        } else {
            env["PATH"] = homebrewPaths
        }
        process.environment = env
        
        stdoutPipe.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            if !data.isEmpty, let line = String(data: data, encoding: .utf8) {
                onOutput(line)
            }
        }
        
        stderrPipe.fileHandleForReading.readabilityHandler = { handle in
            let data = handle.availableData
            if !data.isEmpty, let line = String(data: data, encoding: .utf8) {
                onError(line)
            }
        }
        
        process.terminationHandler = { _ in
            stdoutPipe.fileHandleForReading.readabilityHandler = nil
            stderrPipe.fileHandleForReading.readabilityHandler = nil
        }
        
        try process.run()
        
        return RunningProcess(process: process)
    }
}
