import SwiftUI

struct AppManagementView: View {
    @StateObject private var viewModel = InstalledAppsViewModel()
    @StateObject private var deviceListVM = DeviceListViewModel()
    @State private var showInstallSheet = false
    @State private var showUninstallAlert = false
    @State private var appToUninstall: InstalledApp?
    
    var body: some View {
        VStack(spacing: 0) {
            if deviceListVM.devices.isEmpty {
                EmptyStateView(
                    icon: "iphone.slash",
                    title: "未检测到设备",
                    message: "请先连接设备后再管理 App"
                ) {
                    Task {
                        await deviceListVM.loadDevices()
                    }
                }
            } else if viewModel.isLoading {
                ProgressView("正在加载 App 列表...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                VStack(spacing: 0) {
                    if deviceListVM.devices.count > 1 {
                        devicePicker
                    }
                    appContent
                }
            }
        }
        .navigationTitle("App 管理")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: { showInstallSheet = true }) {
                    Label("安装 IPA", systemImage: "plus.circle")
                }
                .disabled(deviceListVM.selectedDevice == nil)
            }
            
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    Task {
                        if let udid = deviceListVM.selectedDevice?.udid {
                            await viewModel.loadApps(udid: udid)
                        }
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                }
                .disabled(deviceListVM.selectedDevice == nil)
            }
        }
        .sheet(isPresented: $showInstallSheet) {
            InstallAppSheet { ipaPath in
                if let udid = deviceListVM.selectedDevice?.udid {
                    Task {
                        await viewModel.installApp(udid: udid, ipaPath: ipaPath)
                    }
                }
            }
        }
        .alert("确认卸载", isPresented: $showUninstallAlert) {
            Button("取消", role: .cancel) {}
            Button("卸载", role: .destructive) {
                if let app = appToUninstall, let udid = deviceListVM.selectedDevice?.udid {
                    Task {
                        await viewModel.uninstallApp(udid: udid, bundleId: app.bundleId)
                    }
                }
            }
        } message: {
            if let app = appToUninstall {
                Text("确定要卸载 \(app.appDisplayName) 吗？此操作不可撤销。")
            }
        }
        .task {
            await deviceListVM.loadDevices()
            if let udid = deviceListVM.selectedDevice?.udid {
                await viewModel.loadApps(udid: udid)
            }
        }
        .onChange(of: deviceListVM.selectedDevice) { newDevice in
            if let udid = newDevice?.udid {
                Task {
                    await viewModel.loadApps(udid: udid)
                }
            }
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
            
            Text("共 \(deviceListVM.devices.count) 台设备")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
    }
    
    @ViewBuilder
    private var appContent: some View {
        VStack(spacing: 0) {
            HStack {
                SearchField(text: $viewModel.searchText, placeholder: "搜索 Bundle ID 或 App 名称")
                
                Toggle("显示系统 App", isOn: $viewModel.showSystemApps)
                    .toggleStyle(.checkbox)
            }
            .padding()
            
            if let error = viewModel.error {
                HStack {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundColor(.red)
                    Text(error.localizedDescription)
                        .font(.callout)
                    Spacer()
                    Button("关闭") {
                        viewModel.error = nil
                    }
                }
                .padding()
                .background(Color.red.opacity(0.1))
            }
            
            if viewModel.filteredApps.isEmpty {
                EmptyStateView(
                    icon: "app.slash",
                    title: "暂无 App",
                    message: viewModel.searchText.isEmpty ? "设备上没有找到 App" : "没有匹配的 App"
                )
            } else {
                List(viewModel.filteredApps) { app in
                    AppRow(app: app) {
                        appToUninstall = app
                        showUninstallAlert = true
                    }
                }
                .listStyle(.inset)
            }
        }
        .onChange(of: viewModel.searchText) { _ in
            viewModel.filterApps()
        }
        .onChange(of: viewModel.showSystemApps) { _ in
            viewModel.filterApps()
        }
    }
}

struct AppRow: View {
    let app: InstalledApp
    var onUninstall: () -> Void
    
    private var iconColor: Color {
        let colors: [Color] = [.blue, .green, .orange, .purple, .pink, .red, .teal, .cyan]
        let hash = app.bundleId.hashValue
        return colors[abs(hash) % colors.count]
    }
    
    var body: some View {
        HStack(spacing: 12) {
            AppIconView(iconData: app.iconData, initial: app.iconInitial, color: iconColor, isSystemApp: app.isSystemApp)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(app.appDisplayName)
                    .font(.headline)
                
                Text(app.bundleId)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary)
                
                if let version = app.version {
                    Text("版本: \(version)")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if app.isSystemApp {
                Text("系统")
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.blue.opacity(0.2))
                    .cornerRadius(4)
            }
            
            Button(action: onUninstall) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
            .buttonStyle(.borderless)
            .help("卸载此 App")
        }
        .padding(.vertical, 4)
    }
}

struct AppIconView: View {
    let iconData: Data?
    let initial: String
    let color: Color
    var isSystemApp: Bool = false
    
    var body: some View {
        Group {
            if let iconData = iconData, let nsImage = NSImage(data: iconData) {
                Image(nsImage: nsImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
            } else if isSystemApp {
                systemAppIcon
            } else {
                defaultAppIcon
            }
        }
        .frame(width: 44, height: 44)
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
    
    private var defaultAppIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(LinearGradient(
                    colors: [color.opacity(0.8), color],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
            
            Image(systemName: "app.fill")
                .font(.system(size: 22))
                .foregroundColor(.white.opacity(0.9))
        }
    }
    
    private var systemAppIcon: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(LinearGradient(
                    colors: [.gray.opacity(0.6), .gray.opacity(0.8)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ))
            
            Image(systemName: "gear.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(.white.opacity(0.9))
        }
    }
}

struct InstallAppSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var ipaPath = ""
    @State private var showFilePicker = false
    
    var onInstall: (String) -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Text("安装 IPA")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("IPA 文件路径:")
                    .font(.headline)
                
                HStack {
                    TextField("输入 IPA 文件路径", text: $ipaPath)
                        .textFieldStyle(.roundedBorder)
                    
                    Button("选择...") {
                        showFilePicker = true
                    }
                }
            }
            
            HStack {
                Button("取消") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Button("安装") {
                    onInstall(ipaPath)
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
                .disabled(ipaPath.isEmpty)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 400)
        .fileImporter(
            isPresented: $showFilePicker,
            allowedContentTypes: [.init(filenameExtension: "ipa")].compactMap { $0 }
        ) { result in
            if case .success(let url) = result {
                ipaPath = url.path
            }
        }
    }
}

struct SearchField: View {
    @Binding var text: String
    var placeholder: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField(placeholder, text: $text)
                .textFieldStyle(.plain)
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.borderless)
            }
        }
        .padding(8)
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
}
