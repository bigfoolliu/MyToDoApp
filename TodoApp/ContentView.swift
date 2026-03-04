import SwiftUI

/// 应用主视图
/// 应用的入口视图，负责初始化并展示主页面
///
/// ## 职责
/// - 初始化 TodoViewModel（整个应用的数据核心）
/// - 配置 NavigationStack 提供导航支持
/// - 加载 TodoListView 作为主页面
struct ContentView: View {

    // MARK: - 属性

    /// 视图模型 - 管理整个应用的数据
    /// 使用 @StateObject 确保 ViewModel 在视图生命周期内持久存在
    @StateObject private var viewModel = TodoViewModel()

    // MARK: - 视图主体

    var body: some View {
        // 导航栈 - 提供视图导航功能
        NavigationStack {
            // 待办事项列表视图 - 应用的主页面
            TodoListView(viewModel: viewModel)
        }
        .preferredColorScheme(viewModel.isDarkMode ? .dark : .light)
    }
}

// MARK: - 预览

#Preview {
    ContentView()
}
