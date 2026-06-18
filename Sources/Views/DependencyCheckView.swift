import SwiftUI

struct DependencyCheckView: View {
    @StateObject private var viewModel = DependencyViewModel()
    
    var body: some View {
        VStack(spacing: 0) {
            if viewModel.isLoading {
                ProgressView("正在检测依赖...")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                dependencyContent
            }
        }
        .navigationTitle("依赖检测")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button(action: {
                    Task {
                        await viewModel.checkDependencies()
                    }
                }) {
                    Image(systemName: "arrow.clockwise")
                }
            }
        }
        .task {
            await viewModel.checkDependencies()
        }
    }
    
    @ViewBuilder
    private var dependencyContent: some View {
        VStack(spacing: 16) {
            if viewModel.allInstalled {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("所有依赖已安装")
                        .font(.headline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.green.opacity(0.1))
                .cornerRadius(8)
            } else {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("缺少 \(viewModel.missingCount) 个依赖")
                        .font(.headline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(Color.orange.opacity(0.1))
                .cornerRadius(8)
            }
            
            if !viewModel.brewInstalled {
                HStack {
                    Image(systemName: "exclamationmark.circle")
                        .foregroundColor(.red)
                    VStack(alignment: .leading) {
                        Text("未安装 Homebrew")
                            .font(.headline)
                        Text("请先安装 Homebrew: /bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\"")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Button("复制命令") {
                        viewModel.copyInstallCommand("/bin/bash -c \"$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\"")
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .cornerRadius(8)
            }
            
            List(viewModel.dependencies) { dependency in
                DependencyRow(dependency: dependency) {
                    if let command = dependency.installCommand {
                        viewModel.copyInstallCommand(command)
                    }
                }
            }
            .listStyle(.inset)
        }
        .padding()
    }
}

struct DependencyRow: View {
    let dependency: ToolDependency
    var onCopy: () -> Void
    
    var body: some View {
        HStack {
            Image(systemName: dependency.isInstalled ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(dependency.isInstalled ? .green : .red)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(dependency.name)
                    .font(.headline)
                
                if dependency.isInstalled {
                    Text(dependency.displayPath)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.secondary)
                } else {
                    Text("未安装")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
            
            Spacer()
            
            if !dependency.isInstalled, let command = dependency.installCommand {
                VStack(alignment: .trailing, spacing: 4) {
                    Text(command)
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                    
                    Button("复制安装命令") {
                        onCopy()
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
        }
        .padding(.vertical, 4)
    }
}
