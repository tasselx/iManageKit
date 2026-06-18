import SwiftUI

struct SettingsView: View {
    @AppStorage("autoRefresh") private var autoRefresh = true
    @AppStorage("refreshInterval") private var refreshInterval = 5.0
    @AppStorage("showSystemApps") private var showSystemApps = false
    @AppStorage("maxLogLines") private var maxLogLines = 5000.0
    @AppStorage("autoScrollLogs") private var autoScrollLogs = true
    @AppStorage("maskSerialNumber") private var maskSerialNumber = true
    
    var body: some View {
        Form {
            Section("设备检测") {
                Toggle("自动刷新设备列表", isOn: $autoRefresh)
                
                if autoRefresh {
                    HStack {
                        Text("刷新间隔:")
                        Slider(value: $refreshInterval, in: 1...30, step: 1)
                        Text("\(Int(refreshInterval)) 秒")
                            .monospacedDigit()
                    }
                }
            }
            
            Section("App 管理") {
                Toggle("默认显示系统 App", isOn: $showSystemApps)
            }
            
            Section("实时日志") {
                Toggle("自动滚动到底部", isOn: $autoScrollLogs)
                
                HStack {
                    Text("最大日志行数:")
                    Slider(value: $maxLogLines, in: 1000...20000, step: 1000)
                    Text("\(Int(maxLogLines))")
                        .monospacedDigit()
                }
            }
            
            Section("隐私") {
                Toggle("脱敏显示序列号", isOn: $maskSerialNumber)
            }
            
            Section("关于") {
                HStack {
                    Text("版本")
                    Spacer()
                    Text("1.0.0")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("基于")
                    Spacer()
                    Text("libimobiledevice")
                        .foregroundColor(.secondary)
                }
            }
        }
        .formStyle(.grouped)
        .navigationTitle("设置")
    }
}
