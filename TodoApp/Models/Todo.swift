import Foundation

/// 待办事项模型
/// 表示一个完整的待办任务，包含标题、描述、优先级、截止日期、分类等信息
///
/// ## 使用示例
/// ```swift
/// let todo = Todo(
///     title: "完成项目报告",
///     content: "需要包含数据分析",
///     priority: .high,
///     dueDate: Date().addingTimeInterval(86400 * 3),
///     categoryId: workCategory.id
/// )
/// ```
public struct Todo: Identifiable, Codable, Equatable {
    
    // MARK: - 属性
    
    /// 唯一标识符
    public let id: UUID
    
    /// 待办事项标题（必填）
    public var title: String
    
    /// 待办事项描述（可选）
    public var content: String?
    
    /// 是否已完成
    public var isCompleted: Bool
    
    /// 优先级
    public var priority: Priority
    
    /// 截止日期（可选）
    public var dueDate: Date?
    
    /// 分类ID（可选，关联到Category）
    public var categoryId: UUID?
    
    /// 创建时间
    public var createdAt: Date
    
    /// 最后更新时间
    public var updatedAt: Date
    
    // MARK: - 初始化方法
    
    /// 创建一个新的待办事项
    /// - Parameters:
    ///   - id: 唯一标识符，默认自动生成
    ///   - title: 标题（必填）
    ///   - content: 描述（可选）
    ///   - isCompleted: 是否完成，默认 false
    ///   - priority: 优先级，默认 .medium
    ///   - dueDate: 截止日期（可选）
    ///   - categoryId: 分类ID（可选）
    ///   - createdAt: 创建时间，默认当前时间
    ///   - updatedAt: 更新时间，默认当前时间
    public init(
        id: UUID = UUID(),
        title: String,
        content: String? = nil,
        isCompleted: Bool = false,
        priority: Priority = .medium,
        dueDate: Date? = nil,
        categoryId: UUID? = nil,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.content = content
        self.isCompleted = isCompleted
        self.priority = priority
        self.dueDate = dueDate
        self.categoryId = categoryId
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
    
    // MARK: - 计算属性
    
    /// 是否已过期
    /// - 判断条件：截止日期早于当前时间，且未完成
    /// - Returns: 布尔值
    public var isOverdue: Bool {
        guard let dueDate = dueDate else {
            return false
        }
        return dueDate < Date() && !isCompleted
    }
}
