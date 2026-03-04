import Foundation
import SwiftUI
import Combine

/// 待办事项视图模型
/// 负责管理待办事项和分类的数据业务逻辑
///
/// ## 功能说明
/// - 使用 ObservableObject 协议实现响应式数据绑定
/// - 提供待办事项的 CRUD 操作
/// - 提供分类的 CRUD 操作
/// - 提供过滤和排序功能
///
/// ## 使用方式
/// ```swift
/// @StateObject private var viewModel = TodoViewModel()
/// // 在视图中使用
/// ForEach(viewModel.filteredTodos) { todo in
///     ...
/// }
/// ```
class TodoViewModel: ObservableObject {
    
    // MARK: - 数据属性
    
    /// 所有待办事项列表
    /// 使用 @Published 让视图可以响应数据变化
    @Published var todos: [Todo] = []
    
    /// 所有分类列表
    @Published var categories: [Category] = []
    
    // MARK: - 筛选和排序属性
    
    /// 当前选中的过滤条件
    /// 使用 @Published 让视图响应过滤条件变化
    @Published var selectedFilter: TodoFilter = .all
    
    /// 当前选中的分类ID（用于分类过滤）
    /// 使用 @Published 让视图响应分类选择变化
    @Published var selectedCategoryId: UUID?
    
    /// 搜索文本
    @Published var searchText: String = ""
    
    // MARK: - 统计属性
    
    /// 今日待办数量
    var todayCount: Int {
        let calendar = Calendar.current
        return todos.filter { todo in
            guard let dueDate = todo.dueDate else { return false }
            return calendar.isDateInToday(dueDate)
        }.count
    }
    
    /// 已完成数量
    var completedCount: Int {
        todos.filter { $0.isCompleted }.count
    }
    
    /// 完成率
    var completionRate: Double {
        guard !todos.isEmpty else { return 0 }
        return Double(completedCount) / Double(todos.count) * 100
    }
    
    /// 是否显示日期分隔线
    @Published var showDateSeparator: Bool {
        didSet {
            UserDefaults.standard.set(showDateSeparator, forKey: "showDateSeparator")
        }
    }
    
    /// 是否使用深色模式
    @Published var isDarkMode: Bool {
        didSet {
            UserDefaults.standard.set(isDarkMode, forKey: "isDarkMode")
        }
    }
    
    // MARK: - 嵌套类型
    
    /// 过滤条件枚举
    /// - all: 显示所有
    /// - active: 显示未完成
    /// - completed: 显示已完成
    enum TodoFilter: String, CaseIterable {
        case all = "All"
        case active = "Active"
        case completed = "Completed"
    }
    
    // MARK: - 私有属性
    
    /// 存储服务实例
    private let storage = StorageService.shared
    
    // MARK: - 初始化方法
    
    /// 初始化时自动加载数据
    init() {
        // 加载日期分隔线设置
        let savedDateSeparator = UserDefaults.standard.bool(forKey: "showDateSeparator")
        let hasDateSeparatorSet = UserDefaults.standard.bool(forKey: "showDateSeparatorSet")
        
        if hasDateSeparatorSet {
            showDateSeparator = savedDateSeparator
        } else {
            showDateSeparator = true
            UserDefaults.standard.set(true, forKey: "showDateSeparator")
            UserDefaults.standard.set(true, forKey: "showDateSeparatorSet")
        }
        
        // 加载深色模式设置（默认日间主题）
        isDarkMode = UserDefaults.standard.bool(forKey: "isDarkMode")
        
        loadData()
    }
    
    // MARK: - 数据加载和保存
    
    /// 从存储服务加载所有数据
    func loadData() {
        todos = storage.loadTodos()
        categories = storage.loadCategories()
    }
    
    /// 保存所有数据到存储服务
    func saveData() {
        storage.saveTodos(todos)
        storage.saveCategories(categories)
    }
    
    // MARK: - 待办事项 CRUD 操作
    
    /// 添加新的待办事项
    /// - Parameter todo: 要添加的待办事项
    func addTodo(_ todo: Todo) {
        todos.append(todo)
        saveData()
    }
    
    /// 从语音识别结果创建待办事项
    /// - Parameter title: 语音识别出的标题
    /// - Returns: 创建的待办事项
    @discardableResult
    func addTodoFromSpeech(title: String) -> Todo {
        let todo = Todo(title: title)
        addTodo(todo)
        return todo
    }
    
    /// 更新现有的待办事项
    /// - Parameter todo: 更新后的待办事项
    func updateTodo(_ todo: Todo) {
        // 查找匹配的待办事项
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            var updated = todo
            updated.updatedAt = Date()  // 更新修改时间
            todos[index] = updated
            saveData()
        }
    }
    
    /// 删除待办事项
    /// - Parameter todo: 要删除的待办事项
    func deleteTodo(_ todo: Todo) {
        todos.removeAll { $0.id == todo.id }
        saveData()
    }
    
    /// 切换待办事项的完成状态
    /// - Parameter todo: 要切换的待办事项
    func toggleCompletion(_ todo: Todo) {
        if let index = todos.firstIndex(where: { $0.id == todo.id }) {
            todos[index].isCompleted.toggle()
            todos[index].updatedAt = Date()  // 更新修改时间
            saveData()
        }
    }
    
    // MARK: - 分类 CRUD 操作
    
    /// 添加新的分类
    /// - Parameter category: 要添加的分类
    func addCategory(_ category: Category) {
        categories.append(category)
        saveData()
    }
    
    /// 更新现有的分类
    /// - Parameter category: 更新后的分类
    func updateCategory(_ category: Category) {
        if let index = categories.firstIndex(where: { $0.id == category.id }) {
            categories[index] = category
            saveData()
        }
    }
    
    /// 删除分类
    /// - Parameter category: 要删除的分类
    /// - Note: 删除分类后，关联的待办事项的分类ID会被置为nil
    func deleteCategory(_ category: Category) {
        // 从分类列表中移除
        categories.removeAll { $0.id == category.id }
        
        // 更新所有关联的待办事项，清除分类ID
        todos = todos.map { todo in
            var updated = todo
            if todo.categoryId == category.id {
                updated.categoryId = nil
            }
            return updated
        }
        saveData()
    }
    
    // MARK: - 过滤和排序
    
    /// 获取过滤和排序后的待办事项列表
    /// - Returns: 经过滤和排序的待办事项数组
    var filteredTodos: [Todo] {
        var result = todos
        
        // 1. 搜索过滤
        if !searchText.isEmpty {
            let searchLower = searchText.lowercased()
            result = result.filter { todo in
                todo.title.lowercased().contains(searchLower) ||
                (todo.content?.lowercased().contains(searchLower) ?? false)
            }
        }
        
        // 2. 按状态过滤
        switch selectedFilter {
        case .all:
            break  // 不过滤，显示全部
        case .active:
            result = result.filter { !$0.isCompleted }
        case .completed:
            result = result.filter { $0.isCompleted }
        }
        
        // 2. 按分类过滤
        if let categoryId = selectedCategoryId {
            result = result.filter { $0.categoryId == categoryId }
        }
        
        return result
    }
    
    /// 根据分类ID获取分类对象
    /// - Parameter categoryId: 分类ID
    /// - Returns: 分类对象，如果不存在则返回nil
    func category(for categoryId: UUID?) -> Category? {
        guard let id = categoryId else { return nil }
        return categories.first { $0.id == id }
    }
    
    // MARK: - 日期分组
    
    /// 日期分组结构
    struct DateSection: Identifiable {
        let id = UUID()
        let date: Date
        let displayTitle: String
        let todos: [Todo]
    }
    
    /// 按创建日期分组的待办事项
    var groupedTodos: [DateSection] {
        let sortedTodos = filteredTodos
        
        let calendar = Calendar.current
        var groups: [Date: [Todo]] = [:]
        
        for todo in sortedTodos {
            let dateOnly = calendar.startOfDay(for: todo.createdAt)
            if groups[dateOnly] != nil {
                groups[dateOnly]?.append(todo)
            } else {
                groups[dateOnly] = [todo]
            }
        }
        
        return groups.map { date, todos in
            DateSection(
                date: date,
                displayTitle: formatSectionDate(date),
                todos: todos.sorted { $0.createdAt > $1.createdAt }
            )
        }
        .sorted { $0.date > $1.date }
    }
    
    /// 格式化日期分组标题
    private func formatSectionDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.dateFormat = "M月d日"
        
        if calendar.isDateInToday(date) {
            return "今天 - \(formatter.string(from: date))"
        } else if calendar.isDateInYesterday(date) {
            return "昨天 - \(formatter.string(from: date))"
        } else if calendar.isDateInTomorrow(date) {
            return "明天 - \(formatter.string(from: date))"
        } else {
            return formatter.string(from: date)
        }
    }
}
