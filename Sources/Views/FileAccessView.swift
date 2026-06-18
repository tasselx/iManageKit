import SwiftUI

struct FileAccessView: View {
    @StateObject private var deviceListVM = DeviceListViewModel()
    @State private var mountPath = ""
    @State private var isMounted = false
    @State private var showFilePicker = false
    @State private var error: AppError?
    
    var body: some View {
        VStack(spacing: 0) {
            if deviceListVM.devices.isEmpty {
                EmptyStateView(
                    icon: "iphone.slash",
                    title: "未检测到设备",
                    message: "请先连接设备后再访问文件"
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
                    fileAccessContent
                }
            }
        }
        .navigationTitle("文件访问")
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
    private var fileAccessContent: some View {
        VStack(spacing: 16) {
            GroupBox("说明") {
                VStack(alignment: .leading, spacing: 8) {
                    Label("AFC 文件访问说明", systemImage: "info.circle")
                        .font(.headline)
                    
                    Text("• iOS 设备的文件访问受到严格限制")
                    Text("• 只能访问应用沙盒外的有限目录")
                    Text("• 需要安装 ifuse 工具才能挂载设备")
                    Text("• 挂载后可以访问部分共享文件")
                }
                .font(.callout)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            GroupBox("挂载设备") {
                VStack(spacing: 12) {
                    HStack {
                        Text("挂载路径:")
                            .font(.headline)
                        
                        TextField("选择挂载目录", text: $mountPath)
                            .textFieldStyle(.roundedBorder)
                        
                        Button("选择...") {
                            showFilePicker = true
                        }
                    }
                    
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
                    
                    HStack {
                        Button(action: { mountDevice() }) {
                            Label("挂载", systemImage: "externaldrive.badge.plus")
                        }
                        .buttonStyle(.bordered)
                        .disabled(mountPath.isEmpty || isMounted)
                        
                        Button(action: { unmountDevice() }) {
                            Label("卸载", systemImage: "externaldrive.badge.minus")
                        }
                        .buttonStyle(.bordered)
                        .disabled(!isMounted)
                        
                        Spacer()
                        
                        if isMounted {
                            Label("已挂载", systemImage: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.folder]
        ) { result in
            if case .success(let url) = result {
                mountPath = url.path
            }
        }
    }
    
    private func mountDevice() {
        guard let udid = deviceListVM.selectedDevice?.udid else { return }
        
        Task {
            do {
                let result = try await ShellService.shared.run(
                    executable: "/usr/local/bin/ifuse",
                    arguments: [mountPath, "-u", udid]
                )
                
                if result.isSuccess {
                    isMounted = true
                    error = nil
                } else {
                    error = .commandFailed(result.stderr)
                }
            } catch let appError as AppError {
                error = appError
            } catch {
                self.error = .unknown(error.localizedDescription)
            }
        }
    }
    
    private func unmountDevice() {
        Task {
            do {
                let result = try await ShellService.shared.run(
                    executable: "/usr/sbin/diskutil",
                    arguments: ["unmount", mountPath]
                )
                
                if result.isSuccess {
                    isMounted = false
                    error = nil
                } else {
                    error = .commandFailed(result.stderr)
                }
            } catch let appError as AppError {
                error = appError
            } catch {
                self.error = .unknown(error.localizedDescription)
            }
        }
    }
}
