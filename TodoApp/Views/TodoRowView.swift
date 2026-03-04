import SwiftUI

/// 待办事项行视图
/// 显示单个待办事项的信息，包括标题、分类、优先级、截止日期等
///
/// ## 主要功能
/// - 显示完成状态按钮（点击切换完成状态）
/// - 显示标题（已完成时显示删除线）
/// - 显示分类标签
/// - 显示优先级标签
/// - 显示截止日期（过期时显示红色）
/// - 点击行打开编辑视图
struct TodoRowView: View {
    
    // MARK: - 属性
    
    /// 要显示的待办事项
    let todo: Todo
    
    /// 视图模型
    /// 使用 @ObservedObject 从父视图接收
    @ObservedObject var viewModel: TodoViewModel
    
    /// 是否显示编辑视图
    @State private var showEditor = false
    
    // MARK: - 视图主体
    
    var body: some View {
        HStack(spacing: 12) {
            // 完成状态按钮
            Button {
                viewModel.toggleCompletion(todo)
            } label: {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(todo.isCompleted ? .green : .secondary)
            }
            .buttonStyle(.plain)
            
            // 标题和标签区域
            VStack(alignment: .leading, spacing: 4) {
                Text(todo.title)
                    .font(.body)
                    .strikethrough(todo.isCompleted)  // 已完成时显示删除线
                    .foregroundStyle(todo.isCompleted ? .secondary : .primary)
                
                // 标签行：分类、优先级、截止日期
                HStack(spacing: 8) {
                    // 分类标签（如果有）
                    if let category = viewModel.category(for: todo.categoryId) {
                        categoryBadge(category)
                    }
                    
                    // 优先级标签
                    priorityBadge
                    
                    // 截止日期标签（如果有）
                    if let dueDate = todo.dueDate {
                        dueDateBadge(dueDate)
                    }
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())  // 使整个行区域可点击
        .onTapGesture {
            showEditor = true
        }
        .contextMenu {
            Button {
                viewModel.toggleCompletion(todo)
            } label: {
                Label(
                    todo.isCompleted ? "标记为未完成" : "标记为已完成",
                    systemImage: todo.isCompleted ? "circle" : "checkmark.circle"
                )
            }
            
            Button(role: .destructive) {
                viewModel.deleteTodo(todo)
            } label: {
                Label("删除", systemImage: "trash")
            }
        }
        .sheet(isPresented: $showEditor) {
            TodoEditorView(viewModel: viewModel, todo: todo)
        }
    }
    
    // MARK: - 分类标签
    
    /// 创建分类标签视图
    /// - Parameter category: 分类对象
    private func categoryBadge(_ category: Category) -> some View {
        HStack(spacing: 4) {
            Circle()
                .fill(Color(hex: category.color) ?? .blue)
                .frame(width: 8, height: 8)
            Text(category.name)
                .font(.caption)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(.secondarySystemBackground))
        .clipShape(Capsule())
    }
    
    // MARK: - 优先级标签
    
    /// 创建优先级标签视图
    private var priorityBadge: some View {
        Text(todo.priority.rawValue)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color(hex: todo.priority.color)?.opacity(0.2))
            .foregroundStyle(Color(hex: todo.priority.color) ?? .primary)
            .clipShape(Capsule())
    }
    
    // MARK: - 截止日期标签
    
    /// 创建截止日期标签视图
    /// - Parameter date: 截止日期
    private func dueDateBadge(_ date: Date) -> some View {
        HStack(spacing: 4) {
            Image(systemName: "calendar")
            Text(date, style: .date)
        }
        .font(.caption)
        .foregroundStyle(todo.isOverdue ? .red : .secondary)  // 过期显示红色
    }
}

// MARK: - 预览

#Preview {
    let viewModel = TodoViewModel()
    return TodoRowView(
        todo: Todo(
            title: "示例任务",
            priority: .high,
            dueDate: Date(),
            categoryId: viewModel.categories.first?.id
        ),
        viewModel: viewModel
    )
    .padding()
}
