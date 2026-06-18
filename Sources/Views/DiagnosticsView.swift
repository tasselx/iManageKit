import SwiftUI

struct DiagnosticsView: View {
    @StateObject private var deviceListVM = DeviceListViewModel()
    @State private var diagnosticsInfo: [String: String] = [:]
    @State private var isLoading = false
    @State private var error: AppError?
    @State private var showRestartAlert = false
    @State private var showShutdownAlert = false
    
    var body: some View {
        VStack(spacing: 0) {
            if deviceListVM.devices.isEmpty {
                EmptyStateView(
                    icon: "iphone.slash",
                    title: "未检测到设备",
                    message: "请先连接设备后再进行诊断"
                ) {
                    Task {
                        await deviceListVM.loadDevices()
                    }
                }
            } else if isLoading {
                ProgressView("正在获取诊断信息...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 0) {
                    if deviceListVM.devices.count > 1 {
                        devicePicker
                    }
                    diagnosticsContent
                }
            }
        }
        .navigationTitle("诊断工具")
        .task {
            await deviceListVM.loadDevices()
            if let udid = deviceListVM.selectedDevice?.udid {
                await loadDiagnostics(udid: udid)
            }
        }
        .onChange(of: deviceListVM.selectedDevice) { newDevice in
            if let udid = newDevice?.udid {
                Task {
                    await loadDiagnostics(udid: udid)
                }
            }
        }
        .alert("确认重启", isPresented: $showRestartAlert) {
            Button("取消", role: .cancel) {}
            Button("重启", role: .destructive) {
                if let udid = deviceListVM.selectedDevice?.udid {
                    Task {
                        await restartDevice(udid: udid)
                    }
                }
            }
        } message: {
            Text("确定要重启设备吗？请确保设备已保存所有工作。")
        }
        .alert("确认关机", isPresented: $showShutdownAlert) {
            Button("取消", role: .cancel) {}
            Button("关机", role: .destructive) {
                if let udid = deviceListVM.selectedDevice?.udid {
                    Task {
                        await shutdownDevice(udid: udid)
                    }
                }
            }
        } message: {
            Text("确定要关闭设备吗？")
        }
    }
    
    private var devicePicker: some View {
        HStack {
            Text("选择设备:")
                .font(.headline)
            
            Picker("设备", selection: $deviceListVM.selectedDevice) {
                ForEach(deviceListVM.devices) { device in
                    Text(device.displayName)
                        .tag(device as IOSDevice?)
                }
            }
            .pickerStyle(.menu)
            
            Spacer()
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
    }
    
    @ViewBuilder
    private var diagnosticsContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let error = error {
                    HStack {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(.red)
                        Text(error.localizedDescription)
                            .font(.callout)
                    }
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                }
                
                GroupBox("设备信息") {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        ForEach(Array(diagnosticsInfo.sorted(by: { $0.key < $1.key })), id: \.key) { key, value in
                            VStack(alignment: .leading, spacing: 4) {
                                Text(key)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text(value)
                                    .font(.system(.body, design: .monospaced))
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(8)
                            .background(Color(NSColor.controlBackgroundColor))
                            .cornerRadius(6)
                        }
                    }
                }
                
                GroupBox("快捷操作") {
                    VStack(spacing: 12) {
                        Button(action: { showRestartAlert = true }) {
                            Label("重启设备", systemImage: "arrow.clockwise")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        
                        Button(action: { showShutdownAlert = true }) {
                            Label("关闭设备", systemImage: "power")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .tint(.red)
                    }
                }
            }
            .padding()
        }
    }
    
    private func loadDiagnostics(udid: String) async {
        isLoading = true
        error = nil
        
        do {
            let toolPath = try await ToolPath.resolve("idevicediagnostics")
            let result = try await ShellService.shared.run(
                executable: toolPath,
                arguments: ["-u", udid, "diagnostics", "All"],
                timeout: 15
            )
            
            if result.isSuccess {
                diagnosticsInfo = parseDiagnosticsPlist(result.stdout)
            } else {
                error = .commandFailed(result.stderr.isEmpty ? "诊断命令执行超时或设备不支持" : result.stderr)
            }
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    private func parseDiagnosticsPlist(_ xml: String) -> [String: String] {
        var result: [String: String] = [:]
        
        guard let data = xml.data(using: .utf8),
              let plist = try? PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
            return result
        }
        
        for (key, value) in plist {
            if let dict = value as? [String: Any] {
                let status = dict["Status"] as? String ?? "Unknown"
                result[key] = status
                
                if key == "GasGauge" {
                    if let cycleCount = dict["CycleCount"] as? Int {
                        result["电池循环次数"] = "\(cycleCount)"
                    }
                    if let designCapacity = dict["DesignCapacity"] as? Int {
                        result["设计容量"] = "\(designCapacity) mAh"
                    }
                    if let fullChargeCapacity = dict["FullChargeCapacity"] as? Int {
                        result["满充容量"] = "\(fullChargeCapacity)%"
                    }
                }
            }
        }
        
        return result
    }
    
    private func restartDevice(udid: String) async {
        do {
            let toolPath = try await ToolPath.resolve("idevicediagnostics")
            let result = try await ShellService.shared.run(
                executable: toolPath,
                arguments: ["-u", udid, "restart"]
            )
            
            if !result.isSuccess {
                error = .commandFailed(result.stderr)
            }
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
    }
    
    private func shutdownDevice(udid: String) async {
        do {
            let toolPath = try await ToolPath.resolve("idevicediagnostics")
            let result = try await ShellService.shared.run(
                executable: toolPath,
                arguments: ["-u", udid, "shutdown"]
            )
            
            if !result.isSuccess {
                error = .commandFailed(result.stderr)
            }
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
    }
}
