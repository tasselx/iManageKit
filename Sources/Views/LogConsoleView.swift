import SwiftUI

struct LogConsoleView: View {
    @StateObject private var logViewModel = LogStreamViewModel()
    @StateObject private var deviceListVM = DeviceListViewModel()
    @State private var showExportSheet = false
    @State private var exportedLog = ""
    
    var body: some View {
        VStack(spacing: 0) {
            if deviceListVM.devices.isEmpty {
                EmptyStateView(
                    icon: "iphone.slash",
                    title: "未检测到设备",
                    message: "请先连接设备后再查看日志"
                ) {
                    Task {
                        await deviceListVM.loadDevices()
                    }
                }
            } else {
                VStack(spacing: 0) {
                    if deviceListVM.devices.count > 1 {
                        devicePicker
                    }
                    logContent
                }
            }
        }
        .navigationTitle("实时日志")
        .task {
            await deviceListVM.loadDevices()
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
    private var logContent: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                SearchField(text: $logViewModel.filterText, placeholder: "过滤日志...")
                
                Toggle("自动滚动", isOn: $logViewModel.autoScroll)
                    .toggleStyle(.checkbox)
                    .frame(width: 100)
                
                if logViewModel.isCapturing {
                    Button(action: { logViewModel.stopCapture() }) {
                        Label("停止", systemImage: "stop.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                } else {
                    Button(action: {
                        if let udid = deviceListVM.selectedDevice?.udid {
                            logViewModel.startCapture(udid: udid)
                        }
                    }) {
                        Label("开始", systemImage: "play.fill")
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(deviceListVM.selectedDevice == nil)
                }
            }
            .padding()
            
            Divider()
            
            if logViewModel.filteredLines.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "terminal")
                        .font(.system(size: 36))
                        .foregroundColor(.secondary)
                    
                    Text(logViewModel.isCapturing ? "正在捕获日志..." : "点击「开始」按钮捕获设备日志")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(alignment: .leading, spacing: 2) {
                            ForEach(Array(logViewModel.filteredLines.enumerated()), id: \.offset) { index, line in
                                Text(line)
                                    .font(.system(.caption, design: .monospaced))
                                    .textSelection(.enabled)
                                    .id(index)
                            }
                        }
                        .padding(8)
                    }
                    .onChange(of: logViewModel.filteredLines.count) { _ in
                        if logViewModel.autoScroll, let lastIndex = logViewModel.filteredLines.indices.last {
                            withAnimation {
                                proxy.scrollTo(lastIndex, anchor: .bottom)
                            }
                        }
                    }
                }
            }
            
            Divider()
            
            HStack {
                Text("共 \(logViewModel.filteredLines.count) 行")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button("清空") {
                    logViewModel.clearLogs()
                }
                
                Button("导出") {
                    exportedLog = logViewModel.exportLogs()
                    showExportSheet = true
                }
                .disabled(logViewModel.logLines.isEmpty)
            }
            .padding()
        }
        .sheet(isPresented: $showExportSheet) {
            ExportLogSheet(logContent: exportedLog)
        }
    }
}

struct ExportLogSheet: View {
    @Environment(\.dismiss) private var dismiss
    let logContent: String
    @State private var fileName = "device_log.txt"
    
    var body: some View {
        VStack(spacing: 20) {
            Text("导出日志")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("文件名:")
                    .font(.headline)
                
                TextField("文件名", text: $fileName)
                    .textFieldStyle(.roundedBorder)
            }
            
            Text("日志将保存到桌面")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack {
                Button("取消") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Button("保存") {
                    saveLog()
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 350)
    }
    
    private func saveLog() {
        let desktopPath = NSSearchPathForDirectoriesInDomains(.desktopDirectory, .userDomainMask, true).first ?? ""
        let filePath = (desktopPath as NSString).appendingPathComponent(fileName)
        
        try? logContent.write(toFile: filePath, atomically: true, encoding: .utf8)
    }
}
