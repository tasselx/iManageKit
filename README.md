# iManageKit

iManageKit 是一个 macOS SwiftUI 工具，用于通过 USB 管理 iPhone / iPad。它基于 `libimobiledevice` 相关命令行工具读取设备信息、管理已安装 App、捕获实时日志、执行基础诊断，并提供依赖检测入口。

## 功能

- 设备概览：检测已连接设备，展示设备名称、型号、系统版本、序列号、网络、SIM 卡、电池和硬件信息。
- App 管理：列出设备上的 App，支持搜索、显示系统 App、安装 IPA、卸载 App。
- 实时日志：通过 `idevicesyslog` 捕获设备日志，支持过滤、自动滚动、清空和导出到桌面。
- 诊断工具：读取 `idevicediagnostics` 输出，展示诊断状态，并提供重启、关机操作。
- 文件访问：通过 `ifuse` 将设备 AFC 文件系统挂载到本地目录。
- 依赖检测：检查 Homebrew、`libimobiledevice`、`ideviceinstaller`、`ifuse` 等工具是否可用，并显示安装命令。
- 设置：配置设备刷新、App 列表、日志行数、自动滚动和隐私显示选项。

## 环境要求

- macOS 13.0 或更高版本
- Xcode 15 或更高版本
- Swift 5.9
- Homebrew
- 通过 USB 连接并在设备上点按“信任”的 iPhone 或 iPad

## 安装依赖

先安装 Homebrew，然后安装项目依赖的命令行工具：

```bash
brew install libimobiledevice
brew install ideviceinstaller
brew install --cask macfuse
brew install gromgit/fuse/ifuse-mac
```

项目会查找这些工具：

- `idevice_id`
- `ideviceinfo`
- `idevicepair`
- `ideviceinstaller`
- `idevicesyslog`
- `idevicediagnostics`
- `ifuse`

如果工具已经安装但应用检测不到，请确认它们位于 `/opt/homebrew/bin` 或 `/usr/local/bin`，或在“依赖检测”页面查看缺失项。

## 构建和运行

### 使用 Xcode

仓库已经包含 `iManageKit.xcodeproj`：

```bash
open iManageKit.xcodeproj
```

在 Xcode 中选择 `iManageKit` scheme，然后运行即可。

### 使用 Swift Package Manager

```bash
swift build
swift run iManageKit
```

### 使用 XcodeGen 重新生成工程

项目根目录包含 `project.yml`。如果修改了工程结构，可以使用 XcodeGen 重新生成 `.xcodeproj`：

```bash
brew install xcodegen
xcodegen generate
```

## 测试

```bash
swift test
```

当前测试覆盖命令输出解析、设备模型展示、错误文案和 App 显示名等基础逻辑。

## 使用说明

1. 连接 iPhone 或 iPad 到 Mac。
2. 在设备上解锁并点按“信任此电脑”。
3. 打开 iManageKit。
4. 先进入“依赖检测”确认必需工具已安装。
5. 在“设备概览”刷新设备列表。
6. 根据需要进入 App 管理、实时日志、诊断工具或文件访问页面。

## 目录结构

```text
.
├── Package.swift
├── project.yml
├── Resources/
│   └── Assets.xcassets/
├── Sources/
│   ├── Models/
│   ├── Services/
│   ├── Utilities/
│   ├── ViewModels/
│   ├── Views/
│   └── iManageKitApp.swift
└── Tests/
    └── iManageKitTests.swift
```

## 注意事项

- App 管理、日志捕获和诊断能力依赖设备信任状态以及 `libimobiledevice` 工具链。
- 安装和卸载 IPA 会直接修改连接设备上的 App，请确认目标设备和 Bundle ID。
- 文件访问使用 AFC / `ifuse`，iOS 可访问目录受系统限制。
- 部分诊断数据是否可读取取决于设备型号、系统版本和当前连接状态。
