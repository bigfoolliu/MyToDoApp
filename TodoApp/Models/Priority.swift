import Foundation

/// 优先级枚举
/// 用于表示待办事项的重要程度
///
/// ## 使用示例
/// ```swift
/// let todo = Todo(title: "完成任务", priority: .high)
/// ```
public enum Priority: String, Codable, CaseIterable {
    /// 低优先级 - 绿色 (#34C759)
    case low = "Low"
    
    /// 中优先级 - 橙色 (#FF9500)
    case medium = "Medium"
    
    /// 高优先级 - 红色 (#FF3B30)
    case high = "High"
    
    /// 获取优先级对应的十六进制颜色值
    /// - 返回: 颜色字符串 (如 "34C759")
    public var color: String {
        switch self {
        case .low:
            return "34C759"
        case .medium:
            return "FF9500"
        case .high:
            return "FF3B30"
        }
    }
    
    /// 排序优先级数值（越高越重要，用于排序）
    /// - Returns: 整数值，High=3, Medium=2, Low=1
    public var sortOrder: Int {
        switch self {
        case .high:
            return 3
        case .medium:
            return 2
        case .low:
            return 1
        }
    }
}
