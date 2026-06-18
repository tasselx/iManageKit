import SwiftUI

struct DeviceOverviewView: View {
    @StateObject private var viewModel = DeviceListViewModel()
    @StateObject private var deviceInfoVM = DeviceInfoViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView("正在检测设备...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error = viewModel.error {
                ErrorView(error: error) {
                    Task {
                        await viewModel.loadDevices()
                    }
                }
            } else if viewModel.devices.isEmpty {
                EmptyStateView(
                    icon: "iphone.slash",
                    title: "未检测到设备",
                    message: "请将 iPhone 或 iPad 通过 USB 连接到 Mac，并在设备上点击「信任」"
                ) {
                    Task {
                        await viewModel.loadDevices()
                    }
                }
            } else {
                deviceContent
            }
        }
        .navigationTitle("设备概览")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    Task {
                        await viewModel.loadDevices()
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(viewModel.isLoading)
            }
        }
        .task {
            await viewModel.loadDevices()
            if let device = viewModel.selectedDevice {
                await deviceInfoVM.loadDeviceInfo(udid: device.udid)
            }
        }
    }
    
    @ViewBuilder
    private var deviceContent: some View {
        VStack(spacing: 16) {
            if viewModel.devices.count > 1 {
                devicePicker
            }
            
            if let device = viewModel.selectedDevice {
                deviceHeader(device: device)
                
                if deviceInfoVM.isLoading {
                    ProgressView("正在加载设备信息...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            deviceInfoSection
                            hardwareSection
                            networkSection
                            batterySection
                            systemSection
                        }
                        .padding()
                    }
                }
            }
        }
        .onChange(of: viewModel.selectedDevice) { newDevice in
            if let device = newDevice {
                Task {
                    await deviceInfoVM.loadDeviceInfo(udid: device.udid)
                }
            }
        }
    }
    
    private var devicePicker: some View {
        HStack {
            Text("选择设备:")
                .font(.headline)
            
            Picker("设备", selection: $viewModel.selectedDevice) {
                ForEach(viewModel.devices) { device in
                    Text(device.displayName)
                        .tag(device as IOSDevice?)
                }
            }
            .pickerStyle(.menu)
            
            Spacer()
            
            Text("共 \(viewModel.devices.count) 台设备")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(10)
    }
    
    private func deviceHeader(device: IOSDevice) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(deviceInfoVM.deviceName)
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(deviceInfoVM.deviceModelName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack(spacing: 8) {
                    Label(device.isPaired ? "已配对" : "未配对",
                          systemImage: device.isPaired ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundColor(device.isPaired ? .green : .red)
                    .font(.caption)
                    
                    Label(device.isTrusted ? "已信任" : "未信任",
                          systemImage: device.isTrusted ? "lock.open.fill" : "lock.fill")
                    .foregroundColor(device.isTrusted ? .green : .orange)
                    .font(.caption)
                }
            }
            
            Spacer()
            
            if !device.isPaired {
                Button("配对设备") {
                    Task {
                        await viewModel.pairDevice(device)
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(10)
    }
    
    private var deviceInfoSection: some View {
        GroupBox("设备信息") {
            VStack(spacing: 12) {
                InfoRow(label: "设备名称", value: deviceInfoVM.deviceName)
                InfoRow(label: "设备型号", value: deviceInfoVM.deviceModelName)
                InfoRow(label: "产品类型", value: deviceInfoVM.productType)
                InfoRow(label: "设备类别", value: deviceInfoVM.deviceClass ?? "未知")
                InfoRow(label: "型号号码", value: deviceInfoVM.modelNumber)
                InfoRow(label: "区域", value: deviceInfoVM.regionInfo)
                InfoRow(label: "序列号", value: deviceInfoVM.serialNumber)
            }
        }
    }
    
    private var hardwareSection: some View {
        GroupBox("硬件信息") {
            VStack(spacing: 12) {
                InfoRow(label: "CPU 架构", value: deviceInfoVM.cpuArchitecture)
                InfoRow(label: "硬件型号", value: deviceInfoVM.hardwareModel)
                InfoRow(label: "产品名称", value: deviceInfoVM.productName ?? "未知")
            }
        }
    }
    
    private var networkSection: some View {
        GroupBox("网络与 SIM 卡") {
            VStack(spacing: 12) {
                InfoRow(label: "Wi-Fi 地址", value: deviceInfoVM.wifiAddress ?? "未知")
                InfoRow(label: "蓝牙地址", value: deviceInfoVM.bluetoothAddress ?? "未知")
                InfoRow(label: "以太网地址", value: deviceInfoVM.ethernetAddress ?? "未知")
                
                Divider()
                
                GroupBox("SIM 卡 1") {
                    VStack(spacing: 8) {
                        InfoRow(label: "电话号码", value: deviceInfoVM.phoneNumber ?? "未获取到")
                        InfoRow(label: "IMSI", value: deviceInfoVM.imsi1 ?? "未知")
                    }
                }
                
                if deviceInfoVM.imsi2 != nil {
                    GroupBox("SIM 卡 2") {
                        VStack(spacing: 8) {
                            InfoRow(label: "电话号码", value: deviceInfoVM.phoneNumber2 ?? "系统未提供")
                            InfoRow(label: "IMSI", value: deviceInfoVM.imsi2 ?? "未知")
                        }
                    }
                }
            }
        }
    }
    
    private var batterySection: some View {
        GroupBox("电池信息") {
            VStack(spacing: 12) {
                InfoRow(label: "电池电量", value: deviceInfoVM.batteryLevel.map { "\($0)%" } ?? "未知")
                if let charging = deviceInfoVM.batteryIsCharging {
                    InfoRow(label: "充电状态", value: charging ? "正在充电" : "未充电")
                }
                if let fullyCharged = deviceInfoVM.batteryIsFullyCharged {
                    InfoRow(label: "充满状态", value: fullyCharged ? "已充满" : "未充满")
                }
            }
        }
    }
    
    private var systemSection: some View {
        GroupBox("系统信息") {
            VStack(spacing: 12) {
                InfoRow(label: "iOS 版本", value: deviceInfoVM.humanReadableVersion)
                InfoRow(label: "Build 版本", value: deviceInfoVM.buildVersion)
                InfoRow(label: "固件版本", value: deviceInfoVM.firmwareVersion ?? "未知")
                InfoRow(label: "基带版本", value: deviceInfoVM.basebandVersion ?? "未知")
                InfoRow(label: "时区", value: deviceInfoVM.timeZone ?? "未知")
                InfoRow(label: "激活状态", value: deviceInfoVM.activationState ?? "未知")
                InfoRow(label: "SIM 状态", value: deviceInfoVM.simStatus ?? "未知")
                InfoRow(label: "UDID", value: deviceInfoVM.uniqueDeviceID ?? "未知")
            }
        }
    }
}

struct InfoRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(width: 80, alignment: .trailing)
            
            Text(value)
                .font(.system(.body, design: .monospaced))
                .textSelection(.enabled)
            
            Spacer()
        }
    }
}

struct DeviceInfoCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.accentColor)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(value)
                .font(.system(.body, design: .monospaced))
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var action: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 48))
                .foregroundColor(.secondary)
            
            Text(title)
                .font(.title2)
                .fontWeight(.medium)
            
            Text(message)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 300)
            
            if let action = action {
                Button("重试") {
                    action()
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorView: View {
    let error: AppError
    var retryAction: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.red)
            
            Text("出错了")
                .font(.title2)
                .fontWeight(.medium)
            
            Text(error.localizedDescription)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 400)
            
            if let suggestion = error.recoverySuggestion {
                Text(suggestion)
                    .font(.callout)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 400)
            }
            
            if let retryAction = retryAction {
                Button("重试") {
                    retryAction()
                }
                .buttonStyle(.bordered)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
