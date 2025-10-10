import UIKit

class ReminderViewController: UIViewController {
    // 提醒分类选择器
    private let reminderTypeSegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["全部", "工作", "学习", "生活", "其他"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 提醒状态选择器
    private let reminderStatusSegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["全部", "未提醒", "已提醒", "已完成"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemGray
        return control
    }()
    
    // 添加提醒按钮
    private let addReminderButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("添加提醒", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 8
        return button
    }()
    
    // 提醒列表
    private let reminderTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    // 提醒类型
    enum ReminderType: Int {
        case all = 0
        case work
        case study
        case life
        case other
    }
    
    // 提醒状态
    enum ReminderStatus: Int {
        case all = 0
        case pending
        case reminded
        case completed
    }
    
    // 当前选择的提醒类型
    private var currentReminderType: ReminderType = .all
    
    // 当前选择的提醒状态
    private var currentReminderStatus: ReminderStatus = .all
    
    // 提醒数据
    private var reminders: [Reminder] = [
        // 模拟数据
        Reminder(id: "1", userId: "user1", title: "会议提醒", description: "下午2点项目会议", category: "工作", reminderTime: Date().addingTimeInterval(3600), isEnabled: true, status: .pending)
    ]
    
    // 提醒管理器
    private let reminderManager = LocalNotificationManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = "提醒"
        
        // 添加子视图
        setupUI()
        
        // 设置表格视图代理和数据源
        reminderTableView.delegate = self
        reminderTableView.dataSource = self
        reminderTableView.register(ReminderCell.self, forCellReuseIdentifier: "ReminderCell")
        
        // 添加提醒类型选择器事件
        reminderTypeSegmentControl.addTarget(self, action: #selector(reminderTypeSegmentControlValueChanged), for: .valueChanged)
        
        // 添加提醒状态选择器事件
        reminderStatusSegmentControl.addTarget(self, action: #selector(reminderStatusSegmentControlValueChanged), for: .valueChanged)
        
        // 添加添加提醒按钮事件
        addReminderButton.addTarget(self, action: #selector(addReminderButtonTapped), for: .touchUpInside)
        
        // 加载提醒数据
        loadReminders()
        
        // 请求本地通知权限
        reminderManager.requestPermission()
    }
    
    // 设置UI
    private func setupUI() {
        // 添加提醒类型选择器
        view.addSubview(reminderTypeSegmentControl)
        reminderTypeSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒状态选择器
        view.addSubview(reminderStatusSegmentControl)
        reminderStatusSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加添加提醒按钮
        view.addSubview(addReminderButton)
        addReminderButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒列表
        view.addSubview(reminderTableView)
        reminderTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 提醒类型选择器约束
            reminderTypeSegmentControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            reminderTypeSegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            reminderTypeSegmentControl.widthAnchor.constraint(equalToConstant: 200),
            
            // 提醒状态选择器约束
            reminderStatusSegmentControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            reminderStatusSegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            reminderStatusSegmentControl.widthAnchor.constraint(equalToConstant: 200),
            
            // 添加提醒按钮约束
            addReminderButton.topAnchor.constraint(equalTo: reminderTypeSegmentControl.bottomAnchor, constant: 16),
            addReminderButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            addReminderButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            addReminderButton.heightAnchor.constraint(equalToConstant: 48),
            
            // 提醒列表约束
            reminderTableView.topAnchor.constraint(equalTo: addReminderButton.bottomAnchor, constant: 16),
            reminderTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            reminderTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            reminderTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // 提醒类型选择器值改变事件
    @objc private func reminderTypeSegmentControlValueChanged(_ sender: UISegmentedControl) {
        // 更新当前选择的提醒类型
        guard let reminderType = ReminderType(rawValue: sender.selectedSegmentIndex) else {
            return
        }
        
        currentReminderType = reminderType
        
        // 加载提醒数据
        loadReminders()
    }
    
    // 提醒状态选择器值改变事件
    @objc private func reminderStatusSegmentControlValueChanged(_ sender: UISegmentedControl) {
        // 更新当前选择的提醒状态
        guard let reminderStatus = ReminderStatus(rawValue: sender.selectedSegmentIndex) else {
            return
        }
        
        currentReminderStatus = reminderStatus
        
        // 加载提醒数据
        loadReminders()
    }
    
    // 添加提醒按钮点击事件
    @objc private func addReminderButtonTapped() {
        // 跳转到添加提醒页面
        let addReminderViewController = AddReminderViewController()
        addReminderViewController.delegate = self
        navigationController?.pushViewController(addReminderViewController, animated: true)
    }
    
    // 加载提醒数据
    private func loadReminders() {
        // 从数据库加载提醒数据
        let allReminders = DatabaseManager.shared.getReminders()
        
        // 如果数据库为空，使用模拟数据
        let remindersToLoad = allReminders.isEmpty ? loadMockReminders() : allReminders
        
        // 根据当前选择的提醒类型筛选提醒
        var filteredReminders = remindersToLoad
        if currentReminderType != .all {
            let category = getCategoryFromReminderType(reminderType: currentReminderType)
            filteredReminders = filteredReminders.filter { $0.category == category }
        }
        
        // 根据当前选择的提醒状态筛选提醒
        if currentReminderStatus != .all {
            let status: ReminderStatusType
            switch currentReminderStatus {
            case .all:
                status = .pending
            case .pending:
                status = .pending
            case .reminded:
                status = .reminded
            case .completed:
                status = .completed
            }
            filteredReminders = filteredReminders.filter { $0.status == status }
        }
        
        // 按提醒时间排序
        filteredReminders.sort { $0.reminderTime < $1.reminderTime }
        
        reminders = filteredReminders
        
        // 刷新表格视图
        reminderTableView.reloadData()
    }
    
    // 加载模拟提醒数据
    private func loadMockReminders() -> [Reminder] {
        return [
            Reminder(id: "1", userId: "user1", title: "会议提醒", description: "下午2点项目会议", category: "工作", reminderTime: Date().addingTimeInterval(3600), isEnabled: true, status: .pending),
            Reminder(id: "2", userId: "user1", title: "学习提醒", description: "学习SwiftUI新特性", category: "学习", reminderTime: Date().addingTimeInterval(86400), isEnabled: true, status: .pending),
            Reminder(id: "3", userId: "user1", title: "健身提醒", description: "每周三次健身计划", category: "生活", reminderTime: Date().addingTimeInterval(86400 * 2), isEnabled: true, status: .pending),
            Reminder(id: "4", userId: "user1", title: "生日提醒", description: "朋友生日", category: "生活", reminderTime: Date().addingTimeInterval(86400 * 30), isEnabled: true, status: .pending),
            Reminder(id: "5", userId: "user1", title: "项目评审提醒", description: "季度项目评审会议", category: "工作", reminderTime: Date().addingTimeInterval(86400 * 4), isEnabled: true, status: .pending),
            Reminder(id: "6", userId: "user1", title: "药品提醒", description: "每天按时吃药", category: "其他", reminderTime: Date().addingTimeInterval(10800), isEnabled: true, status: .pending)
        ]
    }
    
    // 根据提醒类型获取分类名称
    private func getCategoryFromReminderType(reminderType: ReminderType) -> String {
        switch reminderType {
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
    
    // 显示提醒详情
    private func showReminderDetail(reminder: Reminder) {
        let alert = UIAlertController(title: reminder.title, message: "提醒详情", preferredStyle: .alert)
        
        // 添加提醒信息
        var message = "\(reminder.description)\n\n" +
                     "分类: \(reminder.category)\n"
        
        message += "提醒时间: \(formatTime(date: reminder.reminderTime))\n"
        message += "状态: \(reminder.status.description)\n"
        message += "是否启用: \(reminder.isEnabled ? "是" : "否")"
        
        alert.message = message
        
        // 添加编辑按钮
        alert.addAction(UIAlertAction(title: "编辑", style: .default) { [weak self] _ in
            guard let self = self else { return }
            
            // 跳转到编辑提醒页面
            let editReminderViewController = AddReminderViewController()
            editReminderViewController.delegate = self
            editReminderViewController.reminderToEdit = reminder
            self.navigationController?.pushViewController(editReminderViewController, animated: true)
        })
        
        // 添加删除按钮
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showDeleteConfirmation(reminder: reminder)
        })
        
        // 添加取消按钮
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    // 显示删除确认弹窗
    private func showDeleteConfirmation(reminder: Reminder) {
        let alert = UIAlertController(title: "确认删除", message: "确定要删除提醒 \(reminder.title) 吗？", preferredStyle: .alert)
        
        // 添加删除按钮
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            // 从数组中删除提醒
            if let index = self.reminders.firstIndex(where: { $0.id == reminder.id }) {
                self.reminders.remove(at: index)
            }
            
            // 从数据库删除提醒
            DatabaseManager.shared.deleteReminder(id: reminder.id)
            
            // 从CoreData删除提醒
            CoreDataManager.shared.deleteReminder(id: reminder.id)
            
            // 取消本地通知
            self.reminderManager.cancelNotification(identifier: reminder.id)
            
            // 刷新表格视图
            self.reminderTableView.reloadData()
        })
        
        // 添加取消按钮
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    // 格式化时间
    private func formatTime(date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        return dateFormatter.string(from: date)
    }
}

// 提醒单元格
class ReminderCell: UITableViewCell {
    // 提醒标题
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .systemGray
        label.numberOfLines = 0
        return label
    }()
    
    // 提醒描述
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .systemGray3
        label.numberOfLines = 2
        return label
    }()
    
    // 提醒时间
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemBlue
        return label
    }()
    
    // 提醒分类
    private let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .white
        label.backgroundColor = .systemGray
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        label.textAlignment = .center
        return label
    }()
    
    // 提醒状态
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGreen
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        label.textAlignment = .center
        return label
    }()
    
    // 启用状态开关
    private let enableSwitch: UISwitch = {
        let `switch` = UISwitch()
        `switch`.tintColor = .systemGray
        `switch`.onTintColor = .systemBlue
        return `switch`
    }()
    
    // 提醒数据
    private var reminder: Reminder?
    
    // 提醒管理器
    private let reminderManager = LocalNotificationManager()
    
    // 代理
    weak var delegate: ReminderViewController?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        
        // 添加启用状态开关事件
        enableSwitch.addTarget(self, action: #selector(enableSwitchValueChanged), for: .valueChanged)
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
        
        // 添加提醒标题
        contentView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒描述
        contentView.addSubview(descriptionLabel)
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒时间
        contentView.addSubview(timeLabel)
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒分类
        contentView.addSubview(categoryLabel)
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒状态
        contentView.addSubview(statusLabel)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加启用状态开关
        contentView.addSubview(enableSwitch)
        enableSwitch.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 提醒分类约束
            categoryLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            categoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
            categoryLabel.heightAnchor.constraint(equalToConstant: 20),
            
            // 提醒状态约束
            statusLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: categoryLabel.trailingAnchor, constant: 8),
            statusLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
            statusLabel.heightAnchor.constraint(equalToConstant: 20),
            
            // 启用状态开关约束
            enableSwitch.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            enableSwitch.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 提醒标题约束
            titleLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 提醒描述约束
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 提醒时间约束
            timeLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            timeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            timeLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    // 配置单元格
    func configure(with reminder: Reminder, delegate: ReminderViewController?) {
        self.reminder = reminder
        self.delegate = delegate
        
        titleLabel.text = reminder.title
        descriptionLabel.text = reminder.description
        categoryLabel.text = reminder.category
        statusLabel.text = reminder.status.description
        enableSwitch.isOn = reminder.isEnabled
        
        // 根据提醒分类设置分类标签颜色
        switch reminder.category {
        case "工作":
            categoryLabel.backgroundColor = .systemBlue
        case "学习":
            categoryLabel.backgroundColor = .systemGreen
        case "生活":
            categoryLabel.backgroundColor = .systemYellow
            categoryLabel.textColor = .black
        case "其他":
            categoryLabel.backgroundColor = .systemPurple
        default:
            categoryLabel.backgroundColor = .systemGray
        }
        
        // 根据提醒状态设置状态标签颜色
        switch reminder.status {
        case .pending:
            statusLabel.textColor = .white
            statusLabel.backgroundColor = .systemBlue
        case .reminded:
            statusLabel.textColor = .white
            statusLabel.backgroundColor = .systemYellow
            statusLabel.textColor = .black
        case .completed:
            statusLabel.textColor = .white
            statusLabel.backgroundColor = .systemGreen
        }
        
        // 设置提醒时间
        timeLabel.text = formatTime(date: reminder.reminderTime)
    }
    
    // 启用状态开关值改变事件
    @objc private func enableSwitchValueChanged(_ sender: UISwitch) {
        guard let reminder = reminder else {
            return
        }
        
        // 更新提醒启用状态
        let updatedReminder = Reminder(
            id: reminder.id,
            userId: reminder.userId,
            title: reminder.title,
            description: reminder.description,
            category: reminder.category,
            reminderTime: reminder.reminderTime,
            isEnabled: sender.isOn,
            status: reminder.status
        )
        
        // 更新数据库
        DatabaseManager.shared.updateReminder(reminder: updatedReminder)
        
        // 更新CoreData
        CoreDataManager.shared.updateReminder(reminder: updatedReminder)
        
        // 如果启用提醒，注册本地通知；如果禁用提醒，取消本地通知
        if sender.isOn {
            reminderManager.scheduleNotification(reminder: updatedReminder)
        } else {
            reminderManager.cancelNotification(identifier: updatedReminder.id)
        }
    }
    
    // 格式化时间
    private func formatTime(date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        return dateFormatter.string(from: date)
    }
}

// 添加/编辑提醒页面
class AddReminderViewController: UIViewController {
    // 提醒标题输入框
    private let titleTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "提醒标题"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = .systemGray
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        return textField
    }()
    
    // 提醒标题输入框背景
    private let titleInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 提醒描述文本域
    private let descriptionTextView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.textColor = .systemGray
        textView.backgroundColor = .clear
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        return textView
    }()
    
    // 提醒描述文本域背景
    private let descriptionInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 提醒分类选择器
    private let categorySegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["工作", "学习", "生活", "其他"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 提醒时间选择器
    private let reminderTimePicker: UIDatePicker = {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .dateAndTime
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.locale = Locale(identifier: "zh_CN")
        return datePicker
    }()
    
    // 启用提醒开关
    private let enableSwitch: UISwitch = {
        let `switch` = UISwitch()
        `switch`.tintColor = .systemGray
        `switch`.onTintColor = .systemBlue
        `switch`.isOn = true
        return `switch`
    }()
    
    // 启用提醒标签
    private let enableLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .systemGray
        label.text = "启用提醒"
        return label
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
    
    // 要编辑的提醒
    var reminderToEdit: Reminder?
    
    // 代理
    weak var delegate: ReminderViewController?
    
    // 提醒管理器
    private let reminderManager = LocalNotificationManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = reminderToEdit == nil ? "添加提醒" : "编辑提醒"
        
        // 添加子视图
        setupUI()
        
        // 添加保存按钮事件
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        
        // 如果是编辑模式，加载提醒数据
        if let reminder = reminderToEdit {
            loadReminderData(reminder: reminder)
        }
    }
    
    // 设置UI
    private func setupUI() {
        // 添加提醒标题输入框背景
        view.addSubview(titleInputBackgroundView)
        titleInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒标题输入框
        titleInputBackgroundView.addSubview(titleTextField)
        titleTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒描述文本域背景
        view.addSubview(descriptionInputBackgroundView)
        descriptionInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒描述文本域
        descriptionInputBackgroundView.addSubview(descriptionTextView)
        descriptionTextView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒分类选择器
        view.addSubview(categorySegmentControl)
        categorySegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加提醒时间选择器
        view.addSubview(reminderTimePicker)
        reminderTimePicker.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加启用提醒标签
        view.addSubview(enableLabel)
        enableLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加启用提醒开关
        view.addSubview(enableSwitch)
        enableSwitch.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加保存按钮
        view.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 提醒标题输入框背景约束
            titleInputBackgroundView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            titleInputBackgroundView.heightAnchor.constraint(equalToConstant: 48),
            
            // 提醒标题输入框约束
            titleTextField.centerXAnchor.constraint(equalTo: titleInputBackgroundView.centerXAnchor),
            titleTextField.centerYAnchor.constraint(equalTo: titleInputBackgroundView.centerYAnchor),
            titleTextField.leadingAnchor.constraint(equalTo: titleInputBackgroundView.leadingAnchor, constant: 12),
            titleTextField.trailingAnchor.constraint(equalTo: titleInputBackgroundView.trailingAnchor, constant: -12),
            
            // 提醒描述文本域背景约束
            descriptionInputBackgroundView.topAnchor.constraint(equalTo: titleInputBackgroundView.bottomAnchor, constant: 16),
            descriptionInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            descriptionInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            descriptionInputBackgroundView.heightAnchor.constraint(equalToConstant: 100),
            
            // 提醒描述文本域约束
            descriptionTextView.centerXAnchor.constraint(equalTo: descriptionInputBackgroundView.centerXAnchor),
            descriptionTextView.centerYAnchor.constraint(equalTo: descriptionInputBackgroundView.centerYAnchor),
            descriptionTextView.leadingAnchor.constraint(equalTo: descriptionInputBackgroundView.leadingAnchor),
            descriptionTextView.trailingAnchor.constraint(equalTo: descriptionInputBackgroundView.trailingAnchor),
            descriptionTextView.topAnchor.constraint(equalTo: descriptionInputBackgroundView.topAnchor),
            descriptionTextView.bottomAnchor.constraint(equalTo: descriptionInputBackgroundView.bottomAnchor),
            
            // 提醒分类选择器约束
            categorySegmentControl.topAnchor.constraint(equalTo: descriptionInputBackgroundView.bottomAnchor, constant: 16),
            categorySegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 提醒时间选择器约束
            reminderTimePicker.topAnchor.constraint(equalTo: categorySegmentControl.bottomAnchor, constant: 16),
            reminderTimePicker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            reminderTimePicker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            reminderTimePicker.heightAnchor.constraint(equalToConstant: 100),
            
            // 启用提醒标签约束
            enableLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            enableLabel.centerYAnchor.constraint(equalTo: enableSwitch.centerYAnchor),
            
            // 启用提醒开关约束
            enableSwitch.leadingAnchor.constraint(equalTo: enableLabel.trailingAnchor, constant: 8),
            enableSwitch.topAnchor.constraint(equalTo: reminderTimePicker.bottomAnchor, constant: 16),
            
            // 保存按钮约束
            saveButton.topAnchor.constraint(equalTo: enableSwitch.bottomAnchor, constant: 24),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
    
    // 加载提醒数据
    private func loadReminderData(reminder: Reminder) {
        titleTextField.text = reminder.title
        descriptionTextView.text = reminder.description
        enableSwitch.isOn = reminder.isEnabled
        
        // 设置提醒分类
        switch reminder.category {
        case "工作":
            categorySegmentControl.selectedSegmentIndex = 0
        case "学习":
            categorySegmentControl.selectedSegmentIndex = 1
        case "生活":
            categorySegmentControl.selectedSegmentIndex = 2
        default:
            categorySegmentControl.selectedSegmentIndex = 3
        }
        
        reminderTimePicker.date = reminder.reminderTime
    }
    
    // 保存按钮点击事件
    @objc private func saveButtonTapped() {
        // 验证输入
        guard let title = titleTextField.text, !title.isEmpty else {
            showAlert(title: "错误", message: "请输入提醒标题")
            return
        }
        
        let description = descriptionTextView.text ?? ""
        
        // 获取提醒分类
        let categories = ["工作", "学习", "生活", "其他"]
        let category = categories[categorySegmentControl.selectedSegmentIndex]
        
        // 获取提醒时间
        let reminderTime = reminderTimePicker.date
        
        // 验证提醒时间
        if reminderTime < Date() {
            showAlert(title: "错误", message: "提醒时间不能早于当前时间")
            return
        }
        
        // 获取启用提醒标志
        let isEnabled = enableSwitch.isOn
        
        if let reminder = reminderToEdit {
            // 编辑模式
            let updatedReminder = Reminder(
                id: reminder.id,
                userId: reminder.userId,
                title: title,
                description: description,
                category: category,
                reminderTime: reminderTime,
                isEnabled: isEnabled,
                status: reminder.status
            )
            
            // 更新数据库
            DatabaseManager.shared.updateReminder(reminder: updatedReminder)
            
            // 更新CoreData
            CoreDataManager.shared.updateReminder(reminder: updatedReminder)
            
            // 如果启用提醒，注册本地通知；如果禁用提醒，取消本地通知
            if isEnabled {
                reminderManager.scheduleNotification(reminder: updatedReminder)
            } else {
                reminderManager.cancelNotification(identifier: updatedReminder.id)
            }
        } else {
            // 添加模式
            let newReminder = Reminder(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                title: title,
                description: description,
                category: category,
                reminderTime: reminderTime,
                isEnabled: isEnabled,
                status: .pending
            )
            
            // 保存到数据库
            DatabaseManager.shared.insertReminder(reminder: newReminder)
            
            // 保存到CoreData
            CoreDataManager.shared.saveReminder(reminder: newReminder)
            
            // 如果启用提醒，注册本地通知
            if isEnabled {
                reminderManager.scheduleNotification(reminder: newReminder)
            }
        }
        
        // 显示成功提示
        showAlert(title: "成功", message: reminderToEdit == nil ? "提醒添加成功" : "提醒更新成功") {
            // 返回上一页
            self.navigationController?.popViewController(animated: true)
            
            // 刷新提醒列表
            self.delegate?.loadReminders()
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
extension ReminderViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return reminders.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ReminderCell", for: indexPath) as! ReminderCell
        cell.configure(with: reminders[indexPath.row], delegate: self)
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
        
        // 显示提醒详情
        showReminderDetail(reminder: reminders[indexPath.row])
    }
    
    // 支持左滑删除
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] (action, view, completionHandler) in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showDeleteConfirmation(reminder: self.reminders[indexPath.row])
            
            completionHandler(true)
        }
        
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        return configuration
    }
}

// 本地通知管理器
class LocalNotificationManager: NSObject, UNUserNotificationCenterDelegate {
    // 通知中心
    private let notificationCenter = UNUserNotificationCenter.current()
    
    override init() {
        super.init()
        // 设置通知中心代理
        notificationCenter.delegate = self
    }
    
    // 请求通知权限
    func requestPermission() {
        notificationCenter.requestAuthorization(options: [.alert, .sound, .badge]) { (granted, error) in
            if granted {
                print("通知权限已授予")
            } else {
                print("通知权限被拒绝")
            }
        }
    }
    
    // 安排通知
    func scheduleNotification(reminder: Reminder) {
        // 创建通知内容
        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.description
        content.sound = UNNotificationSound.default
        content.badge = 1
        
        // 创建通知触发器
        let dateComponents = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: reminder.reminderTime)
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
        
        // 创建通知请求
        let request = UNNotificationRequest(identifier: reminder.id, content: content, trigger: trigger)
        
        // 添加通知请求
        notificationCenter.add(request) { (error) in
            if let error = error {
                print("添加通知失败: \(error.localizedDescription)")
            } else {
                print("通知添加成功: \(reminder.title)")
            }
        }
    }
    
    // 取消通知
    func cancelNotification(identifier: String) {
        notificationCenter.removePendingNotificationRequests(withIdentifiers: [identifier])
    }
    
    // 处理应用在前台收到通知
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        // 显示通知（声音和徽章）
        completionHandler([.banner, .sound, .badge])
        
        // 更新提醒状态
        let identifier = notification.request.identifier
        
        // 从数据库获取提醒
        if let reminder = DatabaseManager.shared.getReminder(id: identifier) {
            // 更新提醒状态为已提醒
            let updatedReminder = Reminder(
                id: reminder.id,
                userId: reminder.userId,
                title: reminder.title,
                description: reminder.description,
                category: reminder.category,
                reminderTime: reminder.reminderTime,
                isEnabled: reminder.isEnabled,
                status: .reminded
            )
            
            // 更新数据库
            DatabaseManager.shared.updateReminder(reminder: updatedReminder)
            
            // 更新CoreData
            CoreDataManager.shared.updateReminder(reminder: updatedReminder)
        }
    }
    
    // 处理用户点击通知
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // 获取通知标识符
        let identifier = response.notification.request.identifier
        
        // 更新提醒状态
        if let reminder = DatabaseManager.shared.getReminder(id: identifier) {
            // 更新提醒状态为已完成
            let updatedReminder = Reminder(
                id: reminder.id,
                userId: reminder.userId,
                title: reminder.title,
                description: reminder.description,
                category: reminder.category,
                reminderTime: reminder.reminderTime,
                isEnabled: reminder.isEnabled,
                status: .completed
            )
            
            // 更新数据库
            DatabaseManager.shared.updateReminder(reminder: updatedReminder)
            
            // 更新CoreData
            CoreDataManager.shared.updateReminder(reminder: updatedReminder)
        }
        
        // 完成处理
        completionHandler()
    }
}