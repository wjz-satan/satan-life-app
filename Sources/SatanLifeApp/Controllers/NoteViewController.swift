import UIKit

class NoteViewController: UIViewController {
    // 备忘录分类选择器
    private let categorySegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["全部", "工作", "学习", "生活", "其他"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 添加备忘录按钮
    private let addNoteButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("添加备忘录", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 8
        return button
    }()
    
    // 备忘录列表
    private let noteTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    // 备忘录分类
    enum NoteCategory: Int {
        case all = 0
        case work
        case study
        case life
        case other
    }
    
    // 当前选择的备忘录分类
    private var currentNoteCategory: NoteCategory = .all
    
    // 备忘录数据
    private var notes: [Note] = [
        // 模拟数据
        Note(id: "1", userId: "user1", title: "会议记录", content: "每周项目进度会议，讨论当前开发进度和遇到的问题。", category: "工作", isCompleted: false, priority: .medium, dueDate: Date())
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = "备忘录"
        
        // 添加子视图
        setupUI()
        
        // 设置表格视图代理和数据源
        noteTableView.delegate = self
        noteTableView.dataSource = self
        noteTableView.register(NoteCell.self, forCellReuseIdentifier: "NoteCell")
        
        // 添加备忘录分类选择器事件
        categorySegmentControl.addTarget(self, action: #selector(categorySegmentControlValueChanged), for: .valueChanged)
        
        // 添加添加备忘录按钮事件
        addNoteButton.addTarget(self, action: #selector(addNoteButtonTapped), for: .touchUpInside)
        
        // 加载备忘录数据
        loadNotes()
    }
    
    // 设置UI
    private func setupUI() {
        // 添加备忘录分类选择器
        view.addSubview(categorySegmentControl)
        categorySegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加添加备忘录按钮
        view.addSubview(addNoteButton)
        addNoteButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录列表
        view.addSubview(noteTableView)
        noteTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 备忘录分类选择器约束
            categorySegmentControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            categorySegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 添加备忘录按钮约束
            addNoteButton.topAnchor.constraint(equalTo: categorySegmentControl.bottomAnchor, constant: 16),
            addNoteButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            addNoteButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            addNoteButton.heightAnchor.constraint(equalToConstant: 48),
            
            // 备忘录列表约束
            noteTableView.topAnchor.constraint(equalTo: addNoteButton.bottomAnchor, constant: 16),
            noteTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            noteTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            noteTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // 备忘录分类选择器值改变事件
    @objc private func categorySegmentControlValueChanged(_ sender: UISegmentedControl) {
        // 更新当前选择的备忘录分类
        guard let noteCategory = NoteCategory(rawValue: sender.selectedSegmentIndex) else {
            return
        }
        
        currentNoteCategory = noteCategory
        
        // 加载备忘录数据
        loadNotes()
    }
    
    // 添加备忘录按钮点击事件
    @objc private func addNoteButtonTapped() {
        // 跳转到添加备忘录页面
        let addNoteViewController = AddNoteViewController()
        addNoteViewController.delegate = self
        navigationController?.pushViewController(addNoteViewController, animated: true)
    }
    
    // 加载备忘录数据
    private func loadNotes() {
        // 从数据库加载备忘录数据
        let allNotes = DatabaseManager.shared.getNotes()
        
        // 如果数据库为空，使用模拟数据
        let notesToLoad = allNotes.isEmpty ? loadMockNotes() : allNotes
        
        // 根据当前选择的备忘录分类筛选备忘录
        if currentNoteCategory == .all {
            notes = notesToLoad
        } else {
            let category = getCategoryFromNoteCategory(noteCategory: currentNoteCategory)
            notes = notesToLoad.filter { $0.category == category }
        }
        
        // 按创建时间排序（最新的在前）
        notes.sort { $0.createTime > $1.createTime }
        
        // 刷新表格视图
        noteTableView.reloadData()
    }
    
    // 加载模拟备忘录数据
    private func loadMockNotes() -> [Note] {
        return [
            Note(id: "1", userId: "user1", title: "会议记录", content: "每周项目进度会议，讨论当前开发进度和遇到的问题。", category: "工作", isCompleted: false, priority: .medium, dueDate: Date()),
            Note(id: "2", userId: "user1", title: "学习计划", content: "学习SwiftUI和Combine框架，提升iOS开发能力。", category: "学习", isCompleted: false, priority: .high, dueDate: Date().addingTimeInterval(86400 * 7)),
            Note(id: "3", userId: "user1", title: "购物清单", content: "牛奶、鸡蛋、面包、水果", category: "生活", isCompleted: false, priority: .low, dueDate: Date()),
            Note(id: "4", userId: "user1", title: "健身计划", content: "每周三次，每次45分钟有氧运动", category: "生活", isCompleted: true, priority: .medium, dueDate: Date().addingTimeInterval(-86400 * 3)),
            Note(id: "5", userId: "user1", title: "项目规划", content: "制定下阶段项目开发计划和任务分配", category: "工作", isCompleted: false, priority: .high, dueDate: Date().addingTimeInterval(86400 * 2)),
            Note(id: "6", userId: "user1", title: "读书笔记", content: "阅读《Swift编程指南》第1-5章", category: "学习", isCompleted: false, priority: .medium, dueDate: Date().addingTimeInterval(86400 * 5)),
            Note(id: "7", userId: "user1", title: "其他事项", content: "联系朋友聚会", category: "其他", isCompleted: false, priority: .low, dueDate: Date().addingTimeInterval(86400 * 10))
        ]
    }
    
    // 根据备忘录分类获取分类名称
    private func getCategoryFromNoteCategory(noteCategory: NoteCategory) -> String {
        switch noteCategory {
        case .all:
            return ""
        case .work:
            return "工作"
        case .study:
            return "学习"
        case .life:
            return "生活"
        case .other:
            return "其他"
        }
    }
    
    // 显示备忘录详情
    private func showNoteDetail(note: Note) {
        let alert = UIAlertController(title: note.title, message: "备忘录详情", preferredStyle: .alert)
        
        // 添加备忘录信息
        let message = "内容: \(note.content)\n分类: \(note.category)\n优先级: \(note.priority.description)\n截止日期: \(formatDate(date: note.dueDate))\n完成状态: \(note.isCompleted ? "已完成" : "未完成")"
        
        alert.message = message
        
        // 添加编辑按钮
        alert.addAction(UIAlertAction(title: "编辑", style: .default) { [weak self] _ in
            guard let self = self else { return }
            
            // 跳转到编辑备忘录页面
            let editNoteViewController = AddNoteViewController()
            editNoteViewController.delegate = self
            editNoteViewController.noteToEdit = note
            self.navigationController?.pushViewController(editNoteViewController, animated: true)
        })
        
        // 添加删除按钮
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showDeleteConfirmation(note: note)
        })
        
        // 添加取消按钮
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    // 显示删除确认弹窗
    private func showDeleteConfirmation(note: Note) {
        let alert = UIAlertController(title: "确认删除", message: "确定要删除备忘录 \(note.title) 吗？", preferredStyle: .alert)
        
        // 添加删除按钮
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            // 从数组中删除备忘录
            if let index = self.notes.firstIndex(where: { $0.id == note.id }) {
                self.notes.remove(at: index)
            }
            
            // 从数据库删除备忘录
            DatabaseManager.shared.deleteNote(id: note.id)
            
            // 从CoreData删除备忘录
            CoreDataManager.shared.deleteNote(id: note.id)
            
            // 刷新表格视图
            self.noteTableView.reloadData()
        })
        
        // 添加取消按钮
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    // 格式化日期
    private func formatDate(date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: date)
    }
}

// 备忘录单元格
class NoteCell: UITableViewCell {
    // 备忘录标题
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .systemGray
        label.numberOfLines = 0
        return label
    }()
    
    // 备忘录内容
    private let contentLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .systemGray3
        label.numberOfLines = 2
        return label
    }()
    
    // 备忘录分类
    private let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemBlue
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        label.textAlignment = .center
        return label
    }()
    
    // 备忘录优先级
    private let priorityLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGreen
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        label.textAlignment = .center
        return label
    }()
    
    // 备忘录截止日期
    private let dueDateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGray4
        return label
    }()
    
    // 完成状态开关
    private let completedSwitch: UISwitch = {
        let `switch` = UISwitch()
        `switch`.tintColor = .systemGray
        `switch`.onTintColor = .systemBlue
        return `switch`
    }()
    
    // 备忘录ID
    private var noteId: String?
    
    // 代理
    weak var delegate: NoteViewController?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        
        // 添加完成状态开关事件
        completedSwitch.addTarget(self, action: #selector(completedSwitchValueChanged), for: .valueChanged)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        // 设置单元格背景色
        backgroundColor = .white
        
        // 设置单元格圆角
        layer.cornerRadius = 12
        layer.masksToBounds = true
        
        // 添加备忘录标题
        contentView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录内容
        contentView.addSubview(contentLabel)
        contentLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录分类
        contentView.addSubview(categoryLabel)
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录优先级
        contentView.addSubview(priorityLabel)
        priorityLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录截止日期
        contentView.addSubview(dueDateLabel)
        dueDateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加完成状态开关
        contentView.addSubview(completedSwitch)
        completedSwitch.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 备忘录分类约束
            categoryLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            categoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
            categoryLabel.heightAnchor.constraint(equalToConstant: 20),
            
            // 备忘录优先级约束
            priorityLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            priorityLabel.leadingAnchor.constraint(equalTo: categoryLabel.trailingAnchor, constant: 8),
            priorityLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
            priorityLabel.heightAnchor.constraint(equalToConstant: 20),
            
            // 完成状态开关约束
            completedSwitch.centerYAnchor.constraint(equalTo: categoryLabel.centerYAnchor),
            completedSwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 备忘录标题约束
            titleLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 备忘录内容约束
            contentLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            contentLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            contentLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 备忘录截止日期约束
            dueDateLabel.topAnchor.constraint(equalTo: contentLabel.bottomAnchor, constant: 8),
            dueDateLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            dueDateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    // 配置单元格
    func configure(with note: Note, delegate: NoteViewController?) {
        noteId = note.id
        self.delegate = delegate
        
        titleLabel.text = note.title
        contentLabel.text = note.content
        categoryLabel.text = note.category
        priorityLabel.text = note.priority.description
        dueDateLabel.text = "截止日期: \(formatDate(date: note.dueDate))"
        completedSwitch.isOn = note.isCompleted
        
        // 根据备忘录分类设置分类标签颜色和背景色
        switch note.category {
        case "工作":
            categoryLabel.textColor = .white
            categoryLabel.backgroundColor = .systemBlue
        case "学习":
            categoryLabel.textColor = .white
            categoryLabel.backgroundColor = .systemGreen
        case "生活":
            categoryLabel.textColor = .white
            categoryLabel.backgroundColor = .systemYellow
            categoryLabel.textColor = .black
        case "其他":
            categoryLabel.textColor = .white
            categoryLabel.backgroundColor = .systemPurple
        default:
            categoryLabel.textColor = .systemGray
            categoryLabel.backgroundColor = .systemGray5
        }
        
        // 根据备忘录优先级设置优先级标签颜色和背景色
        switch note.priority {
        case .high:
            priorityLabel.textColor = .white
            priorityLabel.backgroundColor = .systemRed
        case .medium:
            priorityLabel.textColor = .white
            priorityLabel.backgroundColor = .systemOrange
        case .low:
            priorityLabel.textColor = .white
            priorityLabel.backgroundColor = .systemGray
        }
        
        // 如果备忘录已完成，添加删除线
        if note.isCompleted {
            let attributedText = NSMutableAttributedString(string: note.title)
            attributedText.addAttribute(.strikethroughStyle, value: 1, range: NSRange(location: 0, length: attributedText.length))
            titleLabel.attributedText = attributedText
            titleLabel.textColor = .systemGray4
            
            let contentAttributedText = NSMutableAttributedString(string: note.content)
            contentAttributedText.addAttribute(.strikethroughStyle, value: 1, range: NSRange(location: 0, length: contentAttributedText.length))
            contentLabel.attributedText = contentAttributedText
            contentLabel.textColor = .systemGray4
        } else {
            titleLabel.attributedText = nil
            titleLabel.textColor = .systemGray
            contentLabel.attributedText = nil
            contentLabel.textColor = .systemGray3
        }
    }
    
    // 格式化日期
    private func formatDate(date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: date)
    }
    
    // 完成状态开关值改变事件
    @objc private func completedSwitchValueChanged(_ sender: UISwitch) {
        guard let noteId = noteId else { return }
        
        // 更新备忘录完成状态
        if let index = delegate?.notes.firstIndex(where: { $0.id == noteId }) {
            var note = delegate?.notes[index]
            note?.isCompleted = sender.isOn
            
            // 更新数据库
            if let note = note {
                DatabaseManager.shared.updateNote(note: note)
                
                // 更新CoreData
                CoreDataManager.shared.updateNote(note: note)
            }
        }
    }
}

// 添加/编辑备忘录页面
class AddNoteViewController: UIViewController {
    // 备忘录标题输入框
    private let titleTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "备忘录标题"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = .systemGray
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        return textField
    }()
    
    // 备忘录标题输入框背景
    private let titleInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 备忘录内容文本域
    private let contentTextView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.textColor = .systemGray
        textView.backgroundColor = .clear
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        return textView
    }()
    
    // 备忘录内容文本域背景
    private let contentInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 备忘录分类选择器
    private let categorySegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["工作", "学习", "生活", "其他"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 备忘录优先级选择器
    private let prioritySegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["高", "中", "低"])
        control.selectedSegmentIndex = 1
        control.tintColor = .systemBlue
        return control
    }()
    
    // 截止日期选择器
    private let dueDatePicker: UIDatePicker = {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.locale = Locale(identifier: "zh_CN")
        return datePicker
    }()
    
    // 保存按钮
    private let saveButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("保存", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 8
        return button
    }()
    
    // 要编辑的备忘录
    var noteToEdit: Note?
    
    // 代理
    weak var delegate: NoteViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = noteToEdit == nil ? "添加备忘录" : "编辑备忘录"
        
        // 添加子视图
        setupUI()
        
        // 添加保存按钮事件
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        
        // 如果是编辑模式，加载备忘录数据
        if let note = noteToEdit {
            loadNoteData(note: note)
        }
    }
    
    // 设置UI
    private func setupUI() {
        // 添加备忘录标题输入框背景
        view.addSubview(titleInputBackgroundView)
        titleInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录标题输入框
        titleInputBackgroundView.addSubview(titleTextField)
        titleTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录内容文本域背景
        view.addSubview(contentInputBackgroundView)
        contentInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录内容文本域
        contentInputBackgroundView.addSubview(contentTextView)
        contentTextView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录分类选择器
        view.addSubview(categorySegmentControl)
        categorySegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备忘录优先级选择器
        view.addSubview(prioritySegmentControl)
        prioritySegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加截止日期选择器
        view.addSubview(dueDatePicker)
        dueDatePicker.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加保存按钮
        view.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 备忘录标题输入框背景约束
            titleInputBackgroundView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            titleInputBackgroundView.heightAnchor.constraint(equalToConstant: 48),
            
            // 备忘录标题输入框约束
            titleTextField.centerXAnchor.constraint(equalTo: titleInputBackgroundView.centerXAnchor),
            titleTextField.centerYAnchor.constraint(equalTo: titleInputBackgroundView.centerYAnchor),
            titleTextField.leadingAnchor.constraint(equalTo: titleInputBackgroundView.leadingAnchor, constant: 12),
            titleTextField.trailingAnchor.constraint(equalTo: titleInputBackgroundView.trailingAnchor, constant: -12),
            
            // 备忘录内容文本域背景约束
            contentInputBackgroundView.topAnchor.constraint(equalTo: titleInputBackgroundView.bottomAnchor, constant: 16),
            contentInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            contentInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            contentInputBackgroundView.heightAnchor.constraint(equalToConstant: 150),
            
            // 备忘录内容文本域约束
            contentTextView.centerXAnchor.constraint(equalTo: contentInputBackgroundView.centerXAnchor),
            contentTextView.centerYAnchor.constraint(equalTo: contentInputBackgroundView.centerYAnchor),
            contentTextView.leadingAnchor.constraint(equalTo: contentInputBackgroundView.leadingAnchor),
            contentTextView.trailingAnchor.constraint(equalTo: contentInputBackgroundView.trailingAnchor),
            contentTextView.topAnchor.constraint(equalTo: contentInputBackgroundView.topAnchor),
            contentTextView.bottomAnchor.constraint(equalTo: contentInputBackgroundView.bottomAnchor),
            
            // 备忘录分类选择器约束
            categorySegmentControl.topAnchor.constraint(equalTo: contentInputBackgroundView.bottomAnchor, constant: 16),
            categorySegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 备忘录优先级选择器约束
            prioritySegmentControl.topAnchor.constraint(equalTo: categorySegmentControl.bottomAnchor, constant: 16),
            prioritySegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            prioritySegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 截止日期选择器约束
            dueDatePicker.topAnchor.constraint(equalTo: prioritySegmentControl.bottomAnchor, constant: 16),
            dueDatePicker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            dueDatePicker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            dueDatePicker.heightAnchor.constraint(equalToConstant: 150),
            
            // 保存按钮约束
            saveButton.topAnchor.constraint(equalTo: dueDatePicker.bottomAnchor, constant: 24),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
    
    // 加载备忘录数据
    private func loadNoteData(note: Note) {
        titleTextField.text = note.title
        contentTextView.text = note.content
        
        // 设置备忘录分类
        switch note.category {
        case "工作":
            categorySegmentControl.selectedSegmentIndex = 0
        case "学习":
            categorySegmentControl.selectedSegmentIndex = 1
        case "生活":
            categorySegmentControl.selectedSegmentIndex = 2
        default:
            categorySegmentControl.selectedSegmentIndex = 3
        }
        
        // 设置备忘录优先级
        switch note.priority {
        case .high:
            prioritySegmentControl.selectedSegmentIndex = 0
        case .medium:
            prioritySegmentControl.selectedSegmentIndex = 1
        case .low:
            prioritySegmentControl.selectedSegmentIndex = 2
        }
        
        dueDatePicker.date = note.dueDate
    }
    
    // 保存按钮点击事件
    @objc private func saveButtonTapped() {
        // 验证输入
        guard let title = titleTextField.text, !title.isEmpty else {
            showAlert(title: "错误", message: "请输入备忘录标题")
            return
        }
        
        let content = contentTextView.text ?? ""
        
        // 获取备忘录分类
        let categories = ["工作", "学习", "生活", "其他"]
        let category = categories[categorySegmentControl.selectedSegmentIndex]
        
        // 获取备忘录优先级
        let priority: PriorityLevel
        switch prioritySegmentControl.selectedSegmentIndex {
        case 0:
            priority = .high
        case 1:
            priority = .medium
        case 2:
            priority = .low
        default:
            priority = .medium
        }
        
        // 获取截止日期
        let dueDate = dueDatePicker.date
        
        if let note = noteToEdit {
            // 编辑模式
            let updatedNote = Note(
                id: note.id,
                userId: note.userId,
                title: title,
                content: content,
                category: category,
                isCompleted: note.isCompleted,
                priority: priority,
                dueDate: dueDate
            )
            
            // 更新数据库
            DatabaseManager.shared.updateNote(note: updatedNote)
            
            // 更新CoreData
            CoreDataManager.shared.updateNote(note: updatedNote)
        } else {
            // 添加模式
            let newNote = Note(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                title: title,
                content: content,
                category: category,
                isCompleted: false,
                priority: priority,
                dueDate: dueDate
            )
            
            // 保存到数据库
            DatabaseManager.shared.insertNote(note: newNote)
            
            // 保存到CoreData
            CoreDataManager.shared.saveNote(note: newNote)
        }
        
        // 显示成功提示
        showAlert(title: "成功", message: noteToEdit == nil ? "备忘录添加成功" : "备忘录更新成功") {
            // 返回上一页
            self.navigationController?.popViewController(animated: true)
            
            // 刷新备忘录列表
            self.delegate?.loadNotes()
        }
    }
    
    // 显示提示框
    private func showAlert(title: String, message: String, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default) { _ in
            completion?()
        })
        present(alert, animated: true, completion: nil)
    }
}

// UITableViewDelegate, UITableViewDataSource实现
extension NoteViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return notes.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NoteCell", for: indexPath) as! NoteCell
        cell.configure(with: notes[indexPath.row], delegate: self)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // 取消选中状态
        tableView.deselectRow(at: indexPath, animated: true)
        
        // 显示备忘录详情
        showNoteDetail(note: notes[indexPath.row])
    }
    
    // 支持左滑删除
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] (action, view, completionHandler) in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showDeleteConfirmation(note: self.notes[indexPath.row])
            
            completionHandler(true)
        }
        
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        return configuration
    }
}