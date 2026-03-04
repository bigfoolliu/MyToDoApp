import Foundation

/// 分类模型
/// 用于对待办事项进行分类管理
///
/// ## 使用示例
/// ```swift
/// let workCategory = Category(name: "工作", color: "007AFF")
/// ```
public struct Category: Identifiable, Codable, Equatable {

    // MARK: - 属性

    /// 唯一标识符
    public let id: UUID

    /// 分类名称
    public var name: String

    /// 分类颜色 (十六进制格式，如 "007AFF")
    public var color: String

    // MARK: - 初始化方法

    /// 创建一个新的分类
    /// - Parameters:
    ///   - id: 唯一标识符，默认自动生成
    ///   - name: 分类名称
    ///   - color: 十六进制颜色值
    public init(id: UUID = UUID(), name: String, color: String) {
        self.id = id
        self.name = name
        self.color = color
    }
}
