import SwiftUI

/// 待办事项列表视图
/// 应用的主页面，显示待办事项列表、过滤条，空状态等
///
/// ## 主要功能
/// - 显示过滤选项卡（全部/进行中/已完成）
/// - 显示排序菜单（创建日期/截止日期/优先级）
/// - 显示待办事项列表
/// - 显示空状态提示
/// - 提供添加待办和分类管理的入口
/// - 提供语音输入创建待办事项
struct TodoListView: View {
    
    // MARK: - 属性
    
    @StateObject var viewModel: TodoViewModel
    
    @State private var showAddTodo = false
    @State private var showCategories = false
    @State private var showPermissionAlert = false
    @State private var showErrorToast = false
    @State private var errorMessage = ""
    @State private var editingTodo: Todo?
    @State private var showSettings = false
    @State private var searchText: String = ""
    
    // MARK: - 视图主体
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                filterBar
                statisticsView
                
                if let categoryId = viewModel.selectedCategoryId {
                    categoryHeader(categoryId: categoryId)
                }
                
                if viewModel.filteredTodos.isEmpty {
                    emptyStateView
                } else {
                    todoList
                }
            }
            .navigationTitle("待办")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
            }
            .sheet(isPresented: $showAddTodo) {
                TodoEditorView(viewModel: viewModel, todo: nil)
            }
            .sheet(isPresented: .init(
                get: { editingTodo != nil },
                set: { if !$0 { editingTodo = nil } }
            )) {
                if let todo = editingTodo {
                    TodoEditorView(viewModel: viewModel, todo: todo)
                }
            }
            .sheet(isPresented: $showCategories) {
                CategoryListView(viewModel: viewModel)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(viewModel: viewModel)
            }
            .alert("提示", isPresented: $showPermissionAlert) {
                Button("去设置") {
                    if let url = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(url)
                    }
                }
                Button("取消", role: .cancel) {}
            } message: {
                Text("需要麦克风和语音识别权限才能使用语音输入")
            }
            .overlay {
                if showErrorToast {
                    VStack {
                        Spacer()
                        Text(errorMessage)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .padding()
                            .background(Color.black.opacity(0.8))
                            .cornerRadius(8)
                            .padding(.bottom, 100)
                    }
                    .transition(.opacity)
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            withAnimation {
                                showErrorToast = false
                            }
                        }
                    }
                }
            }
            
            HStack {
                Spacer()
                AddButton {
                    showAddTodo = true
                }
                .padding(.bottom, 20)
                .padding(.trailing, 20)
            }
        }
    }
    
    // MARK: - 过滤和排序栏
    
    private var filterBar: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(.secondary)
                TextField("搜索待办事项", text: $searchText)
                    .textFieldStyle(.plain)
                    .autocorrectionDisabled()
                    .onChange(of: searchText) { _, newValue in
                        viewModel.searchText = newValue
                    }
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                        viewModel.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(8)
            .background(Color(.secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                ForEach(TodoViewModel.TodoFilter.allCases, id: \.self) { filter in
                    FilterChip(
                        title: filter.rawValue,
                        isSelected: viewModel.selectedFilter == filter
                    ) {
                        viewModel.selectedFilter = filter
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
            }
        }
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - 统计视图
    
    private var statisticsView: some View {
        HStack(spacing: 16) {
            StatisticItem(
                title: "今日",
                value: "\(viewModel.todayCount)",
                icon: "calendar",
                color: .blue
            )
            
            StatisticItem(
                title: "已完成",
                value: "\(viewModel.completedCount)",
                icon: "checkmark.circle",
                color: .green
            )
            
            StatisticItem(
                title: "完成率",
                value: String(format: "%.0f%%", viewModel.completionRate),
                icon: "chart.pie",
                color: .orange
            )
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
    }
    
    // MARK: - 分类过滤头
    
    private func categoryHeader(categoryId: UUID) -> some View {
        HStack {
            if let category = viewModel.category(for: categoryId) {
                Circle()
                    .fill(Color(hex: category.color) ?? .blue)
                    .frame(width: 12, height: 12)
                Text(category.name)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button("清除") {
                viewModel.selectedCategoryId = nil
            }
            .font(.subheadline)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(.systemGroupedBackground))
    }
    
    // MARK: - 空状态视图
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.circle")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("暂无待办事项")
                .font(.title2)
                .foregroundStyle(.secondary)
            Text("点击 + 添加新任务")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
            Spacer()
        }
    }
    
    // MARK: - 待办事项列表
    
    private var todoList: some View {
        List {
            if viewModel.showDateSeparator {
                ForEach(viewModel.groupedTodos) { section in
                    Section {
                        ForEach(section.todos) { todo in
                            TodoRowView(todo: todo, viewModel: viewModel)
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { index in
                                let todo = section.todos[index]
                                viewModel.deleteTodo(todo)
                            }
                        }
                    } header: {
                        Text(section.displayTitle)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                ForEach(viewModel.filteredTodos) { todo in
                    TodoRowView(todo: todo, viewModel: viewModel)
                }
                .onDelete { indexSet in
                    indexSet.forEach { index in
                        let todo = viewModel.filteredTodos[index]
                        viewModel.deleteTodo(todo)
                    }
                }
            }
        }
        .listStyle(.plain)
    }
}

// MARK: - FilterChip 组件

struct FilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? Color.blue : Color(.secondarySystemBackground))
                .foregroundStyle(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
    }
}

// MARK: - StatisticItem 组件

struct StatisticItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(color)
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - AddButton 组件

struct AddButton: View {
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                Circle()
                    .fill(Color.accentColor)
                    .frame(width: 56, height: 56)
                    .shadow(color: .black.opacity(0.3), radius: 4, x: 0, y: 2)
                
                Image(systemName: "plus")
                    .foregroundColor(.white)
                    .font(.title2)
            }
        }
    }
}

// MARK: - Color 扩展

extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
}

// MARK: - 预览

#Preview {
    NavigationStack {
        TodoListView(viewModel: TodoViewModel())
    }
}
