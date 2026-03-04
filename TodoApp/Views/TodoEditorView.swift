import SwiftUI

/// 待办事项编辑器视图
/// 用于创建新待办事项或编辑现有待办事项
///
/// ## 主要功能
/// - 编辑待办事项标题（必填）
/// - 编辑待办事项描述（可选）
/// - 选择优先级
/// - 设置截止日期
/// - 选择分类
/// - 保存或取消操作
/// - 语音输入支持
struct TodoEditorView: View {
    
    // MARK: - 属性
    
    /// 视图模型
    /// 使用 @ObservedObject 从父视图接收
    @ObservedObject var viewModel: TodoViewModel
    
    /// 要编辑的待办事项（nil表示创建新事项）
    let todo: Optional<Todo>
    
    /// 语音识别初始标题（用于语音创建场景）
    var initialTitle: String? = nil
    
    /// 用于关闭sheet的环境变量
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - 表单状态
    
    /// 标题
    @State private var title: String = ""
    
    /// 描述内容
    @State private var content: String = ""
    
    /// 优先级
    @State private var priority: Priority = .medium
    
    /// 截止日期
    @State private var dueDate: Date = Date()
    
    /// 是否启用截止日期
    @State private var hasDueDate: Bool = false
    
    /// 选中的分类ID
    @State private var selectedCategoryId: UUID? = nil
    
    // MARK: - 语音识别状态
    
    /// 语音识别管理器
    @StateObject private var speechManager = SpeechRecognitionManager.shared
    
    /// 当前是否正在录音
    @State private var isRecording = false
    
    /// 当前聚焦的输入框：0=标题，1=描述
    @FocusState private var focusedField: Int?
    
    // MARK: - 计算属性
    
    /// 是否处于编辑模式
    private var isEditing: Bool { todo != nil || initialTitle != nil }
    
    // MARK: - 视图主体
    
    var body: some View {
        NavigationStack {
            Form {
                // 任务详情区域
                Section("任务详情") {
                    HStack {
                        TextField("标题", text: $title)
                            .focused($focusedField, equals: 0)
                        Button {
                            startVoiceInput(forField: 0)
                        } label: {
                            Image(systemName: isRecording && focusedField == 0 ? "waveform" : "mic.fill")
                                .foregroundStyle(isRecording && focusedField == 0 ? .red : .accentColor)
                        }
                        .buttonStyle(.plain)
                    }
                    
                    HStack(alignment: .top) {
                        TextField("描述（可选）", text: $content, axis: .vertical)
                            .lineLimit(3...6)
                            .focused($focusedField, equals: 1)
                        Button {
                            startVoiceInput(forField: 1)
                        } label: {
                            Image(systemName: isRecording && focusedField == 1 ? "waveform" : "mic.fill")
                                .foregroundStyle(isRecording && focusedField == 1 ? .red : .accentColor)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                // 优先级选择区域
                Section("优先级") {
                    HStack(spacing: 0) {
                        ForEach(Priority.allCases, id: \.self) { p in
                            Button {
                                priority = p
                            } label: {
                                HStack(spacing: 4) {
                                    Circle()
                                        .fill(Color(hex: p.color) ?? .primary)
                                        .frame(width: 10, height: 10)
                                    Text(p.rawValue)
                                        .font(.subheadline)
                                        .fontWeight(priority == p ? .semibold : .regular)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                                .background(priority == p ? Color(hex: p.color) : Color.clear)
                                .foregroundStyle(priority == p ? .white : Color(hex: p.color) ?? .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
                
                // 截止日期区域
                Section("截止日期") {
                    Toggle("启用截止日期", isOn: $hasDueDate)
                    if hasDueDate {
                        DatePicker("截止日期", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                    }
                }
                
                // 分类选择区域
                Section("分类") {
                    if viewModel.categories.isEmpty {
                        Text("暂无分类")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(viewModel.categories) { category in
                            Button {
                                selectedCategoryId = category.id
                            } label: {
                                HStack {
                                    Circle()
                                        .fill(Color(hex: category.color) ?? .blue)
                                        .frame(width: 12, height: 12)
                                    Text(category.name)
                                    Spacer()
                                    if selectedCategoryId == category.id {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(.blue)
                                    }
                                }
                            }
                        }
                    }
                    
                    if selectedCategoryId != nil {
                        Button("清除分类") {
                            selectedCategoryId = nil
                        }
                        .foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle(isEditing ? "编辑任务" : "新建任务")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if let initialTitle = initialTitle {
                    title = initialTitle
                }
            }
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
                        saveTodo()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear {
                if let todo = todo {
                    title = todo.title
                    content = todo.content ?? ""
                    priority = todo.priority
                    if let date = todo.dueDate {
                        dueDate = date
                        hasDueDate = true
                    }
                    selectedCategoryId = todo.categoryId
                }
            }
        }
    }
    
    // MARK: - 保存方法
    
    /// 保存待办事项
    /// - 如果是编辑模式，更新现有事项
    /// - 如果是创建模式，添加新事项
    private func saveTodo() {
        let newTodo = Todo(
            id: todo?.id ?? UUID(),
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            content: content.isEmpty ? nil : content,
            isCompleted: todo?.isCompleted ?? false,
            priority: priority,
            dueDate: hasDueDate ? dueDate : nil,
            categoryId: selectedCategoryId,
            createdAt: todo?.createdAt ?? Date(),
            updatedAt: Date()
        )
        
        if isEditing {
            viewModel.updateTodo(newTodo)
        } else {
            viewModel.addTodo(newTodo)
        }
        
        dismiss()
    }
    
    // MARK: - 语音输入方法
    
    /// 开始语音输入
    /// - Parameter field: 0=标题，1=描述
    private func startVoiceInput(forField field: Int) {
        focusedField = field
        
        Task {
            let speechAuthorized = await speechManager.requestAuthorization()
            let micAuthorized = await speechManager.requestMicrophonePermission()
            
            guard speechAuthorized && micAuthorized else {
                return
            }
            
            do {
                isRecording = true
                try speechManager.startRecording()
                
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                
                let recognizedText = speechManager.recognizedText
                if !recognizedText.isEmpty {
                    if field == 0 {
                        title = recognizedText
                    } else {
                        if content.isEmpty {
                            content = recognizedText
                        } else {
                            content += " " + recognizedText
                        }
                    }
                }
                
                speechManager.stopRecording()
                isRecording = false
            } catch {
                isRecording = false
            }
        }
    }
}
