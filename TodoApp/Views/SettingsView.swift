import SwiftUI

/// 设置视图
/// 应用的设置页面，用于配置应用显示选项
///
/// ## 主要功能
/// - 显示/隐藏日期分组开关
/// - 显示应用版本信息
struct SettingsView: View {
    
    // MARK: - 属性
    
    /// 视图模型
    /// 使用 @ObservedObject 从父视图接收
    @ObservedObject var viewModel: TodoViewModel
    
    /// 用于关闭sheet的环境变量
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - 视图主体
    
    var body: some View {
        NavigationStack {
            Form {
                // 显示设置区域
                Section("显示设置") {
                    // 日期分组开关
                    Toggle("按日期分组显示", isOn: $viewModel.showDateSeparator)
                }
                
                // 外观设置区域
                Section("外观设置") {
                    // 深色模式开关
                    Toggle("深色模式", isOn: $viewModel.isDarkMode)
                }
                
                // 管理区域
                Section("管理") {
                    // 标签管理入口
                    NavigationLink {
                        CategoryListView(viewModel: viewModel)
                    } label: {
                        Text("标签管理")
                    }
                }
                
                // 关于区域
                Section("关于") {
                    // 版本信息
                    HStack {
                        Text("版本")
                        Spacer()
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("设置")
            .navigationBarTitleDisplayMode(.inline)
            // 工具栏
            .toolbar {
                // 完成按钮
                ToolbarItem(placement: .confirmationAction) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
        }
    }
}
