import Foundation

struct CommandResult {
    let exitCode: Int32
    let stdout: String
    let stderr: String
    
    var isSuccess: Bool {
        exitCode == 0
    }
    
    var output: String {
        stdout.isEmpty ? stderr : stdout
    }
}
