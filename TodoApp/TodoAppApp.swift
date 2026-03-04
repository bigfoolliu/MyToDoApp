//
//  TodoAppApp.swift
//  TodoApp
//
//  应用入口文件
//  负责创建和配置 SwiftUI 应用生命周期
//

import SwiftUI

/// 应用入口
/// 使用 @main 标记作为 SwiftUI 应用的启动点
///
/// ## 主要职责
/// - 创建应用的主窗口 (WindowGroup)
/// - 加载并显示 ContentView 作为应用根视图
@main
struct TodoAppApp: App {

    // MARK: - 应用主体

    /// 应用主体配置
    /// WindowGroup 创建应用的主窗口，并托管 ContentView
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
