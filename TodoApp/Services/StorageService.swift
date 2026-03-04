import Foundation

/// 存储服务
/// 负责将待办事项和分类数据持久化到 UserDefaults
///
/// ## 功能说明
/// - 使用 UserDefaults 作为本地存储方案
/// - 数据以 JSON 格式编码/解码
/// - 提供单例模式，通过 `StorageService.shared` 访问
///
/// ## 存储键值
/// - `todos`: 待办事项数组
/// - `categories`: 分类数组
class StorageService {
    
    // MARK: - 单例
    
    /// 静态单例实例
    static let shared = StorageService()
    
    // MARK: - 私有属性
    
    /// 待办事项在 UserDefaults 中的键名
    private let todosKey = "todos"
    
    /// 分类在 UserDefaults 中的键名
    private let categoriesKey = "categories"
    
    /// UserDefaults 标准实例
    private let defaults = UserDefaults.standard
    
    /// JSON 编码器
    private let encoder = JSONEncoder()
    
    /// JSON 解码器
    private let decoder = JSONDecoder()
    
    // MARK: - 初始化
    
    /// 私有初始化方法，确保单例模式
    private init() {}
    
    // MARK: - 待办事项操作
    
    /// 从存储中加载所有待办事项
    /// - Returns: 待办事项数组，如果不存在则返回空数组
    func loadTodos() -> [Todo] {
        // 尝试从 UserDefaults 获取数据
        guard let data = defaults.data(forKey: todosKey),
              // 尝试将数据解码为 Todo 数组
              let todos = try? decoder.decode([Todo].self, from: data) else {
            // 解码失败或数据不存在，返回空数组
            return []
        }
        return todos
    }
    
    /// 保存待办事项数组到存储
    /// - Parameter todos: 要保存的待办事项数组
    func saveTodos(_ todos: [Todo]) {
        // 尝试将 Todo 数组编码为 JSON 数据
        if let data = try? encoder.encode(todos) {
            // 保存到 UserDefaults
            defaults.set(data, forKey: todosKey)
        }
    }
    
    // MARK: - 分类操作
    
    /// 从存储中加载所有分类
    /// - Returns: 分类数组，如果不存在则返回默认分类
    func loadCategories() -> [Category] {
        // 尝试从 UserDefaults 获取数据
        guard let data = defaults.data(forKey: categoriesKey),
              // 尝试将数据解码为 Category 数组
              let categories = try? decoder.decode([Category].self, from: data) else {
            // 解码失败或数据不存在，返回默认分类
            return defaultCategories()
        }
        return categories
    }
    
    /// 保存分类数组到存储
    /// - Parameter categories: 要保存的分类数组
    func saveCategories(_ categories: [Category]) {
        // 尝试将 Category 数组编码为 JSON 数据
        if let data = try? encoder.encode(categories) {
            // 保存到 UserDefaults
            defaults.set(data, forKey: categoriesKey)
        }
    }
    
    // MARK: - 默认数据
    
    /// 获取默认分类列表
    /// - Returns: 包含3个默认分类的数组
    private func defaultCategories() -> [Category] {
        [
            // 工作分类 - 蓝色
            Category(name: "Work", color: "007AFF"),
            // 个人分类 - 绿色
            Category(name: "Personal", color: "34C759"),
            // 购物分类 - 橙色
            Category(name: "Shopping", color: "FF9500")
        ]
    }
}
