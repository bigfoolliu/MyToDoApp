import SwiftUI

/// 分类列表视图
/// 用于管理和显示所有分类
///
/// ## 主要功能
/// - 显示所有分类列表
/// - 点击分类进入编辑
/// - 左滑删除分类
/// - 添加新分类
struct CategoryListView: View {
    
    // MARK: - 属性
    
    /// 视图模型
    /// 使用 @ObservedObject 从父视图接收
    @ObservedObject var viewModel: TodoViewModel
    
    /// 用于关闭sheet的环境变量
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - 状态
    
    /// 是否显示添加分类的sheet
    @State private var showAddCategory = false
    
    /// 当前正在编辑的分类
    @State private var editingCategory: Category?
    
    // MARK: - 视图主体
    
    var body: some View {
        NavigationStack {
            List {
                // 遍历所有分类
                ForEach(viewModel.categories) { category in
                    HStack(spacing: 12) {
                        // 分类颜色圆点
                        Circle()
                            .fill(Color(hex: category.color) ?? .blue)
                            .frame(width: 24, height: 24)
                        // 分类名称
                        Text(category.name)
                            .font(.body)
                        Spacer()
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        editingCategory = category
                    }
                }
                // 删除操作
                .onDelete { indexSet in
                    indexSet.forEach { index in
                        let category = viewModel.categories[index]
                        viewModel.deleteCategory(category)
                    }
                }
            }
            .navigationTitle("分类管理")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // 完成按钮
                ToolbarItem(placement: .topBarLeading) {
                    Button("完成") {
                        dismiss()
                    }
                }
                // 添加按钮
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddCategory = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            // 添加分类的sheet
            .sheet(isPresented: $showAddCategory) {
                CategoryEditorView(viewModel: viewModel, category: nil)
            }
            // 编辑分类的sheet
            .sheet(item: $editingCategory) { category in
                CategoryEditorView(viewModel: viewModel, category: category)
            }
        }
    }
}

// MARK: - 分类编辑器视图

/// 分类编辑器视图
/// 用于创建新分类或编辑现有分类
///
/// ## 主要功能
/// - 编辑分类名称
/// - 选择分类颜色
/// - 保存或取消操作
struct CategoryEditorView: View {
    
    // MARK: - 属性
    
    /// 视图模型
    /// 使用 @ObservedObject 从父视图接收
    @ObservedObject var viewModel: TodoViewModel
    
    /// 要编辑的分类（nil表示创建新分类）
    let category: Category?
    
    /// 用于关闭sheet的环境变量
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - 表单状态
    
    /// 分类名称
    @State private var name: String = ""
    
    /// 选中的颜色
    @State private var selectedColor: String = "007AFF"
    
    // MARK: - 可用颜色
    
    /// 可供选择的颜色列表
    private let availableColors = [
        "007AFF",  // 蓝色
        "34C759",  // 绿色
        "FF9500",  // 橙色
        "FF3B30",  // 红色
        "AF52DE",  // 紫色
        "5856D6",  // 靛蓝色
        "00C7BE",  // 青色
        "FF2D55"   // 粉红色
    ]
    
    // MARK: - 计算属性
    
    /// 是否处于编辑模式
    private var isEditing: Bool { category != nil }
    
    // MARK: - 视图主体
    
    var body: some View {
        NavigationStack {
            Form {
                // 名称输入区域
                Section("名称") {
                    TextField("分类名称", text: $name)
                }
                
                // 颜色选择区域
                Section("颜色") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                        ForEach(availableColors, id: \.self) { color in
                            Circle()
                                .fill(Color(hex: color) ?? .blue)
                                .frame(width: 44, height: 44)
                                .overlay {
                                    if selectedColor == color {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.white)
                                            .fontWeight(.bold)
                                    }
                                }
                                .onTapGesture {
                                    selectedColor = color
                                }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle(isEditing ? "编辑分类" : "新建分类")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                // 取消按钮
                ToolbarItem(placement: .cancellationAction) {
                    Button("取消") {
                        dismiss()
                    }
                }
                // 保存按钮
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        saveCategory()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            // 视图出现时加载现有数据
            .onAppear {
                if let category = category {
                    name = category.name
                    selectedColor = category.color
                }
            }
        }
    }
    
    // MARK: - 保存方法
    
    /// 保存分类
    private func saveCategory() {
        let newCategory = Category(
            id: category?.id ?? UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            color: selectedColor
        )
        
        if isEditing {
            viewModel.updateCategory(newCategory)
        } else {
            viewModel.addCategory(newCategory)
        }
        
        dismiss()
    }
}

// MARK: - 预览

#Preview {
    CategoryListView(viewModel: TodoViewModel())
}
