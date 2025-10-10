import UIKit

class ScheduleViewController: UIViewController {
    // 行程类型选择器
    private let scheduleTypeSegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["全部", "工作", "学习", "生活", "其他"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 日程视图模式选择器
    private let viewModeSegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["日视图", "周视图", "月视图"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemGray
        return control
    }()
    
    // 添加行程按钮
    private let addScheduleButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("添加行程", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 8
        return button
    }()
    
    // 行程列表
    private let scheduleTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    // 行程类型
    enum ScheduleType: Int {
        case all = 0
        case work
        case study
        case life
        case other
    }
    
    // 日程视图模式
    enum ViewMode: Int {
        case day = 0
        case week
        case month
    }
    
    // 当前选择的行程类型
    private var currentScheduleType: ScheduleType = .all
    
    // 当前选择的视图模式
    private var currentViewMode: ViewMode = .day
    
    // 当前日期
    private var currentDate: Date = Date()
    
    // 行程数据
    private var schedules: [Schedule] = [
        // 模拟数据
        Schedule(id: "1", userId: "user1", title: "项目会议", description: "讨论项目进展和下一步计划", category: "工作", startTime: Date(), endTime: Date().addingTimeInterval(3600), isAllDay: false, repeatType: .none, location: "会议室A", status: .pending, priority: .medium)
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = "行程安排"
        
        // 添加子视图
        setupUI()
        
        // 设置表格视图代理和数据源
        scheduleTableView.delegate = self
        scheduleTableView.dataSource = self
        scheduleTableView.register(ScheduleCell.self, forCellReuseIdentifier: "ScheduleCell")
        
        // 添加行程类型选择器事件
        scheduleTypeSegmentControl.addTarget(self, action: #selector(scheduleTypeSegmentControlValueChanged), for: .valueChanged)
        
        // 添加视图模式选择器事件
        viewModeSegmentControl.addTarget(self, action: #selector(viewModeSegmentControlValueChanged), for: .valueChanged)
        
        // 添加添加行程按钮事件
        addScheduleButton.addTarget(self, action: #selector(addScheduleButtonTapped), for: .touchUpInside)
        
        // 加载行程数据
        loadSchedules()
    }
    
    // 设置UI
    private func setupUI() {
        // 添加行程类型选择器
        view.addSubview(scheduleTypeSegmentControl)
        scheduleTypeSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加视图模式选择器
        view.addSubview(viewModeSegmentControl)
        viewModeSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加添加行程按钮
        view.addSubview(addScheduleButton)
        addScheduleButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程列表
        view.addSubview(scheduleTableView)
        scheduleTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 行程类型选择器约束
            scheduleTypeSegmentControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            scheduleTypeSegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            scheduleTypeSegmentControl.widthAnchor.constraint(equalToConstant: 200),
            
            // 视图模式选择器约束
            viewModeSegmentControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            viewModeSegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            viewModeSegmentControl.widthAnchor.constraint(equalToConstant: 200),
            
            // 添加行程按钮约束
            addScheduleButton.topAnchor.constraint(equalTo: scheduleTypeSegmentControl.bottomAnchor, constant: 16),
            addScheduleButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            addScheduleButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            addScheduleButton.heightAnchor.constraint(equalToConstant: 48),
            
            // 行程列表约束
            scheduleTableView.topAnchor.constraint(equalTo: addScheduleButton.bottomAnchor, constant: 16),
            scheduleTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scheduleTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scheduleTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // 行程类型选择器值改变事件
    @objc private func scheduleTypeSegmentControlValueChanged(_ sender: UISegmentedControl) {
        // 更新当前选择的行程类型
        guard let scheduleType = ScheduleType(rawValue: sender.selectedSegmentIndex) else {
            return
        }
        
        currentScheduleType = scheduleType
        
        // 加载行程数据
        loadSchedules()
    }
    
    // 视图模式选择器值改变事件
    @objc private func viewModeSegmentControlValueChanged(_ sender: UISegmentedControl) {
        // 更新当前选择的视图模式
        guard let viewMode = ViewMode(rawValue: sender.selectedSegmentIndex) else {
            return
        }
        
        currentViewMode = viewMode
        
        // 加载行程数据
        loadSchedules()
    }
    
    // 添加行程按钮点击事件
    @objc private func addScheduleButtonTapped() {
        // 跳转到添加行程页面
        let addScheduleViewController = AddScheduleViewController()
        addScheduleViewController.delegate = self
        navigationController?.pushViewController(addScheduleViewController, animated: true)
    }
    
    // 加载行程数据
    private func loadSchedules() {
        // 从数据库加载行程数据
        let allSchedules = DatabaseManager.shared.getSchedules()
        
        // 如果数据库为空，使用模拟数据
        let schedulesToLoad = allSchedules.isEmpty ? loadMockSchedules() : allSchedules
        
        // 根据当前选择的行程类型筛选行程
        if currentScheduleType == .all {
            schedules = schedulesToLoad
        } else {
            let category = getCategoryFromScheduleType(scheduleType: currentScheduleType)
            schedules = schedulesToLoad.filter { $0.category == category }
        }
        
        // 根据当前选择的视图模式筛选行程
        switch currentViewMode {
        case .day:
            // 筛选当天的行程
            schedules = schedules.filter { Calendar.current.isDate($0.startTime, inSameDayAs: currentDate) }
        case .week:
            // 筛选本周的行程
            let weekStart = Calendar.current.date(from: Calendar.current.dateComponents([.yearForWeekOfYear, .weekOfYear], from: currentDate))!
            let weekEnd = Calendar.current.date(byAdding: .weekOfYear, value: 1, to: weekStart)!
            schedules = schedules.filter { $0.startTime >= weekStart && $0.startTime < weekEnd }
        case .month:
            // 筛选本月的行程
            let monthStart = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: currentDate))!
            let monthEnd = Calendar.current.date(byAdding: .month, value: 1, to: monthStart)!
            schedules = schedules.filter { $0.startTime >= monthStart && $0.startTime < monthEnd }
        }
        
        // 按开始时间排序
        schedules.sort { $0.startTime < $1.startTime }
        
        // 刷新表格视图
        scheduleTableView.reloadData()
    }
    
    // 加载模拟行程数据
    private func loadMockSchedules() -> [Schedule] {
        return [
            Schedule(id: "1", userId: "user1", title: "项目会议", description: "讨论项目进展和下一步计划", category: "工作", startTime: Date(), endTime: Date().addingTimeInterval(3600), isAllDay: false, repeatType: .none, location: "会议室A", status: .pending, priority: .medium),
            Schedule(id: "2", userId: "user1", title: "技术学习", description: "学习SwiftUI新特性", category: "学习", startTime: Date().addingTimeInterval(86400), endTime: Date().addingTimeInterval(86400 + 1800), isAllDay: false, repeatType: .none, location: "办公室", status: .pending, priority: .high),
            Schedule(id: "3", userId: "user1", title: "健身", description: "每周三次健身计划", category: "生活", startTime: Date().addingTimeInterval(86400 * 2), endTime: Date().addingTimeInterval(86400 * 2 + 3600), isAllDay: false, repeatType: .weekly, location: "健身房", status: .pending, priority: .medium),
            Schedule(id: "4", userId: "user1", title: "朋友聚会", description: "与朋友共进晚餐", category: "生活", startTime: Date().addingTimeInterval(86400 * 3), endTime: Date().addingTimeInterval(86400 * 3 + 1800), isAllDay: false, repeatType: .none, location: "餐厅", status: .pending, priority: .low),
            Schedule(id: "5", userId: "user1", title: "项目评审", description: "季度项目评审会议", category: "工作", startTime: Date().addingTimeInterval(86400 * 4), endTime: Date().addingTimeInterval(86400 * 4 + 7200), isAllDay: false, repeatType: .none, location: "会议室B", status: .pending, priority: .high),
            Schedule(id: "6", userId: "user1", title: "生日", description: "自己的生日", category: "其他", startTime: Date().addingTimeInterval(86400 * 30), endTime: Date().addingTimeInterval(86400 * 31), isAllDay: true, repeatType: .yearly, location: "家里", status: .pending, priority: .medium),
            Schedule(id: "7", userId: "user1", title: "每周汇报", description: "每周工作汇报会议", category: "工作", startTime: Date().addingTimeInterval(86400 * 7), endTime: Date().addingTimeInterval(86400 * 7 + 1800), isAllDay: false, repeatType: .weekly, location: "会议室A", status: .pending, priority: .medium)
        ]
    }
    
    // 根据行程类型获取分类名称
    private func getCategoryFromScheduleType(scheduleType: ScheduleType) -> String {
        switch scheduleType {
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
    
    // 显示行程详情
    private func showScheduleDetail(schedule: Schedule) {
        let alert = UIAlertController(title: schedule.title, message: "行程详情", preferredStyle: .alert)
        
        // 添加行程信息
        var message = "\(schedule.description)\n\n" +
                     "分类: \(schedule.category)\n"
        
        if schedule.isAllDay {
            message += "全天\n"
        } else {
            message += "时间: \(formatTime(date: schedule.startTime)) - \(formatTime(date: schedule.endTime))\n"
        }
        
        message += "地点: \(schedule.location ?? "无")\n"
        message += "状态: \(schedule.status.description)\n"
        message += "优先级: \(schedule.priority.description)\n"
        message += "重复类型: \(schedule.repeatType.description)"
        
        alert.message = message
        
        // 添加编辑按钮
        alert.addAction(UIAlertAction(title: "编辑", style: .default) { [weak self] _ in
            guard let self = self else { return }
            
            // 跳转到编辑行程页面
            let editScheduleViewController = AddScheduleViewController()
            editScheduleViewController.delegate = self
            editScheduleViewController.scheduleToEdit = schedule
            self.navigationController?.pushViewController(editScheduleViewController, animated: true)
        })
        
        // 添加删除按钮
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showDeleteConfirmation(schedule: schedule)
        })
        
        // 添加取消按钮
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    // 显示删除确认弹窗
    private func showDeleteConfirmation(schedule: Schedule) {
        let alert = UIAlertController(title: "确认删除", message: "确定要删除行程 \(schedule.title) 吗？", preferredStyle: .alert)
        
        // 添加删除按钮
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            // 从数组中删除行程
            if let index = self.schedules.firstIndex(where: { $0.id == schedule.id }) {
                self.schedules.remove(at: index)
            }
            
            // 从数据库删除行程
            DatabaseManager.shared.deleteSchedule(id: schedule.id)
            
            // 从CoreData删除行程
            CoreDataManager.shared.deleteSchedule(id: schedule.id)
            
            // 刷新表格视图
            self.scheduleTableView.reloadData()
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

// 行程单元格
class ScheduleCell: UITableViewCell {
    // 行程标题
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .systemGray
        label.numberOfLines = 0
        return label
    }()
    
    // 行程描述
    private let descriptionLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .systemGray3
        label.numberOfLines = 2
        return label
    }()
    
    // 行程时间
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemBlue
        return label
    }()
    
    // 行程分类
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
    
    // 行程状态
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGreen
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        label.textAlignment = .center
        return label
    }()
    
    // 重复类型图标
    private let repeatIcon: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemGray
        return imageView
    }()
    
    // 全天行程标签
    private let allDayLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .white
        label.backgroundColor = .systemPurple
        label.layer.cornerRadius = 4
        label.layer.masksToBounds = true
        label.textAlignment = .center
        label.text = "全天"
        label.isHidden = true
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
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
        
        // 添加行程标题
        contentView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程描述
        contentView.addSubview(descriptionLabel)
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程时间
        contentView.addSubview(timeLabel)
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程分类
        contentView.addSubview(categoryLabel)
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程状态
        contentView.addSubview(statusLabel)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加重复类型图标
        contentView.addSubview(repeatIcon)
        repeatIcon.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加全天行程标签
        contentView.addSubview(allDayLabel)
        allDayLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 行程分类约束
            categoryLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            categoryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
            categoryLabel.heightAnchor.constraint(equalToConstant: 20),
            
            // 行程状态约束
            statusLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            statusLabel.leadingAnchor.constraint(equalTo: categoryLabel.trailingAnchor, constant: 8),
            statusLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 60),
            statusLabel.heightAnchor.constraint(equalToConstant: 20),
            
            // 全天行程标签约束
            allDayLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            allDayLabel.leadingAnchor.constraint(equalTo: statusLabel.trailingAnchor, constant: 8),
            allDayLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 40),
            allDayLabel.heightAnchor.constraint(equalToConstant: 20),
            
            // 重复类型图标约束
            repeatIcon.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            repeatIcon.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            repeatIcon.widthAnchor.constraint(equalToConstant: 20),
            repeatIcon.heightAnchor.constraint(equalToConstant: 20),
            
            // 行程标题约束
            titleLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 行程描述约束
            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            descriptionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 行程时间约束
            timeLabel.topAnchor.constraint(equalTo: descriptionLabel.bottomAnchor, constant: 8),
            timeLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            timeLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    // 配置单元格
    func configure(with schedule: Schedule) {
        titleLabel.text = schedule.title
        descriptionLabel.text = schedule.description
        categoryLabel.text = schedule.category
        statusLabel.text = schedule.status.description
        
        // 根据行程分类设置分类标签颜色
        switch schedule.category {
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
        
        // 根据行程状态设置状态标签颜色
        switch schedule.status {
        case .pending:
            statusLabel.textColor = .white
            statusLabel.backgroundColor = .systemBlue
        case .completed:
            statusLabel.textColor = .white
            statusLabel.backgroundColor = .systemGreen
        case .cancelled:
            statusLabel.textColor = .white
            statusLabel.backgroundColor = .systemGray
        case .late:
            statusLabel.textColor = .white
            statusLabel.backgroundColor = .systemRed
        }
        
        // 设置行程时间
        if schedule.isAllDay {
            timeLabel.text = formatDate(date: schedule.startTime)
            allDayLabel.isHidden = false
        } else {
            timeLabel.text = formatTimeRange(start: schedule.startTime, end: schedule.endTime)
            allDayLabel.isHidden = true
        }
        
        // 设置重复类型图标
        switch schedule.repeatType {
        case .none:
            repeatIcon.isHidden = true
        case .daily:
            repeatIcon.isHidden = false
            repeatIcon.image = UIImage(systemName: "calendar.day.timeline.left")
        case .weekly:
            repeatIcon.isHidden = false
            repeatIcon.image = UIImage(systemName: "calendar.week.timeline.left")
        case .monthly:
            repeatIcon.isHidden = false
            repeatIcon.image = UIImage(systemName: "calendar.month.timeline.left")
        case .yearly:
            repeatIcon.isHidden = false
            repeatIcon.image = UIImage(systemName: "calendar.year.timeline.left")
        }
    }
    
    // 格式化日期
    private func formatDate(date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: date)
    }
    
    // 格式化时间范围
    private func formatTimeRange(start: Date, end: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "HH:mm"
        let startTime = dateFormatter.string(from: start)
        let endTime = dateFormatter.string(from: end)
        return "\(startTime) - \(endTime)"
    }
}

// 添加/编辑行程页面
class AddScheduleViewController: UIViewController {
    // 行程标题输入框
    private let titleTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "行程标题"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = .systemGray
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        return textField
    }()
    
    // 行程标题输入框背景
    private let titleInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 行程描述文本域
    private let descriptionTextView: UITextView = {
        let textView = UITextView()
        textView.font = UIFont.systemFont(ofSize: 16)
        textView.textColor = .systemGray
        textView.backgroundColor = .clear
        textView.textContainerInset = UIEdgeInsets(top: 8, left: 12, bottom: 8, right: 12)
        return textView
    }()
    
    // 行程描述文本域背景
    private let descriptionInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 行程分类选择器
    private let categorySegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["工作", "学习", "生活", "其他"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 开始时间选择器
    private let startTimePicker: UIDatePicker = {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .dateAndTime
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.locale = Locale(identifier: "zh_CN")
        return datePicker
    }()
    
    // 结束时间选择器
    private let endTimePicker: UIDatePicker = {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .dateAndTime
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.locale = Locale(identifier: "zh_CN")
        datePicker.date = Date().addingTimeInterval(3600) // 默认1小时后
        return datePicker
    }()
    
    // 全天行程开关
    private let allDaySwitch: UISwitch = {
        let `switch` = UISwitch()
        `switch`.tintColor = .systemGray
        `switch`.onTintColor = .systemBlue
        return `switch`
    }()
    
    // 全天行程标签
    private let allDayLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .systemGray
        label.text = "全天行程"
        return label
    }()
    
    // 重复类型选择器
    private let repeatTypeSegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["不重复", "每天", "每周", "每月", "每年"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 地点输入框
    private let locationTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "地点（可选）"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = .systemGray
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        return textField
    }()
    
    // 地点输入框背景
    private let locationInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 优先级选择器
    private let prioritySegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["高", "中", "低"])
        control.selectedSegmentIndex = 1
        control.tintColor = .systemBlue
        return control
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
    
    // 要编辑的行程
    var scheduleToEdit: Schedule?
    
    // 代理
    weak var delegate: ScheduleViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = scheduleToEdit == nil ? "添加行程" : "编辑行程"
        
        // 添加子视图
        setupUI()
        
        // 添加保存按钮事件
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        
        // 添加全天行程开关事件
        allDaySwitch.addTarget(self, action: #selector(allDaySwitchValueChanged), for: .valueChanged)
        
        // 如果是编辑模式，加载行程数据
        if let schedule = scheduleToEdit {
            loadScheduleData(schedule: schedule)
        }
    }
    
    // 设置UI
    private func setupUI() {
        // 添加行程标题输入框背景
        view.addSubview(titleInputBackgroundView)
        titleInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程标题输入框
        titleInputBackgroundView.addSubview(titleTextField)
        titleTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程描述文本域背景
        view.addSubview(descriptionInputBackgroundView)
        descriptionInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程描述文本域
        descriptionInputBackgroundView.addSubview(descriptionTextView)
        descriptionTextView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加行程分类选择器
        view.addSubview(categorySegmentControl)
        categorySegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加开始时间选择器
        view.addSubview(startTimePicker)
        startTimePicker.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加结束时间选择器
        view.addSubview(endTimePicker)
        endTimePicker.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加全天行程标签
        view.addSubview(allDayLabel)
        allDayLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加全天行程开关
        view.addSubview(allDaySwitch)
        allDaySwitch.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加重复类型选择器
        view.addSubview(repeatTypeSegmentControl)
        repeatTypeSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加地点输入框背景
        view.addSubview(locationInputBackgroundView)
        locationInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加地点输入框
        locationInputBackgroundView.addSubview(locationTextField)
        locationTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加优先级选择器
        view.addSubview(prioritySegmentControl)
        prioritySegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加保存按钮
        view.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 行程标题输入框背景约束
            titleInputBackgroundView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            titleInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            titleInputBackgroundView.heightAnchor.constraint(equalToConstant: 48),
            
            // 行程标题输入框约束
            titleTextField.centerXAnchor.constraint(equalTo: titleInputBackgroundView.centerXAnchor),
            titleTextField.centerYAnchor.constraint(equalTo: titleInputBackgroundView.centerYAnchor),
            titleTextField.leadingAnchor.constraint(equalTo: titleInputBackgroundView.leadingAnchor, constant: 12),
            titleTextField.trailingAnchor.constraint(equalTo: titleInputBackgroundView.trailingAnchor, constant: -12),
            
            // 行程描述文本域背景约束
            descriptionInputBackgroundView.topAnchor.constraint(equalTo: titleInputBackgroundView.bottomAnchor, constant: 16),
            descriptionInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            descriptionInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            descriptionInputBackgroundView.heightAnchor.constraint(equalToConstant: 100),
            
            // 行程描述文本域约束
            descriptionTextView.centerXAnchor.constraint(equalTo: descriptionInputBackgroundView.centerXAnchor),
            descriptionTextView.centerYAnchor.constraint(equalTo: descriptionInputBackgroundView.centerYAnchor),
            descriptionTextView.leadingAnchor.constraint(equalTo: descriptionInputBackgroundView.leadingAnchor),
            descriptionTextView.trailingAnchor.constraint(equalTo: descriptionInputBackgroundView.trailingAnchor),
            descriptionTextView.topAnchor.constraint(equalTo: descriptionInputBackgroundView.topAnchor),
            descriptionTextView.bottomAnchor.constraint(equalTo: descriptionInputBackgroundView.bottomAnchor),
            
            // 行程分类选择器约束
            categorySegmentControl.topAnchor.constraint(equalTo: descriptionInputBackgroundView.bottomAnchor, constant: 16),
            categorySegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 开始时间选择器约束
            startTimePicker.topAnchor.constraint(equalTo: categorySegmentControl.bottomAnchor, constant: 16),
            startTimePicker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            startTimePicker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            startTimePicker.heightAnchor.constraint(equalToConstant: 100),
            
            // 结束时间选择器约束
            endTimePicker.topAnchor.constraint(equalTo: startTimePicker.bottomAnchor, constant: 16),
            endTimePicker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            endTimePicker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            endTimePicker.heightAnchor.constraint(equalToConstant: 100),
            
            // 全天行程标签约束
            allDayLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            allDayLabel.centerYAnchor.constraint(equalTo: allDaySwitch.centerYAnchor),
            
            // 全天行程开关约束
            allDaySwitch.leadingAnchor.constraint(equalTo: allDayLabel.trailingAnchor, constant: 8),
            allDaySwitch.topAnchor.constraint(equalTo: endTimePicker.bottomAnchor, constant: 16),
            
            // 重复类型选择器约束
            repeatTypeSegmentControl.topAnchor.constraint(equalTo: allDaySwitch.bottomAnchor, constant: 16),
            repeatTypeSegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            repeatTypeSegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 地点输入框背景约束
            locationInputBackgroundView.topAnchor.constraint(equalTo: repeatTypeSegmentControl.bottomAnchor, constant: 16),
            locationInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            locationInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            locationInputBackgroundView.heightAnchor.constraint(equalToConstant: 48),
            
            // 地点输入框约束
            locationTextField.centerXAnchor.constraint(equalTo: locationInputBackgroundView.centerXAnchor),
            locationTextField.centerYAnchor.constraint(equalTo: locationInputBackgroundView.centerYAnchor),
            locationTextField.leadingAnchor.constraint(equalTo: locationInputBackgroundView.leadingAnchor, constant: 12),
            locationTextField.trailingAnchor.constraint(equalTo: locationInputBackgroundView.trailingAnchor, constant: -12),
            
            // 优先级选择器约束
            prioritySegmentControl.topAnchor.constraint(equalTo: locationInputBackgroundView.bottomAnchor, constant: 16),
            prioritySegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            prioritySegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 保存按钮约束
            saveButton.topAnchor.constraint(equalTo: prioritySegmentControl.bottomAnchor, constant: 24),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
    
    // 全天行程开关值改变事件
    @objc private func allDaySwitchValueChanged(_ sender: UISwitch) {
        // 如果是全天行程，隐藏时间选择器的小时和分钟部分
        if #available(iOS 13.4, *) {
            let datePickerStyle = sender.isOn ? UIDatePickerStyle.wheels : UIDatePickerStyle.wheels
            startTimePicker.preferredDatePickerStyle = datePickerStyle
            endTimePicker.preferredDatePickerStyle = datePickerStyle
        }
        
        // 如果是全天行程，修改日期选择器模式为仅日期
        if sender.isOn {
            startTimePicker.datePickerMode = .date
            endTimePicker.datePickerMode = .date
            
            // 设置结束日期为开始日期（因为是全天行程）
            endTimePicker.date = startTimePicker.date
        } else {
            startTimePicker.datePickerMode = .dateAndTime
            endTimePicker.datePickerMode = .dateAndTime
            
            // 如果结束时间早于开始时间，设置结束时间为开始时间后1小时
            if endTimePicker.date <= startTimePicker.date {
                endTimePicker.date = startTimePicker.date.addingTimeInterval(3600)
            }
        }
    }
    
    // 加载行程数据
    private func loadScheduleData(schedule: Schedule) {
        titleTextField.text = schedule.title
        descriptionTextView.text = schedule.description
        
        // 设置行程分类
        switch schedule.category {
        case "工作":
            categorySegmentControl.selectedSegmentIndex = 0
        case "学习":
            categorySegmentControl.selectedSegmentIndex = 1
        case "生活":
            categorySegmentControl.selectedSegmentIndex = 2
        default:
            categorySegmentControl.selectedSegmentIndex = 3
        }
        
        startTimePicker.date = schedule.startTime
        endTimePicker.date = schedule.endTime
        allDaySwitch.isOn = schedule.isAllDay
        
        // 根据全天行程设置日期选择器模式
        if schedule.isAllDay {
            startTimePicker.datePickerMode = .date
            endTimePicker.datePickerMode = .date
        } else {
            startTimePicker.datePickerMode = .dateAndTime
            endTimePicker.datePickerMode = .dateAndTime
        }
        
        // 设置重复类型
        switch schedule.repeatType {
        case .none:
            repeatTypeSegmentControl.selectedSegmentIndex = 0
        case .daily:
            repeatTypeSegmentControl.selectedSegmentIndex = 1
        case .weekly:
            repeatTypeSegmentControl.selectedSegmentIndex = 2
        case .monthly:
            repeatTypeSegmentControl.selectedSegmentIndex = 3
        case .yearly:
            repeatTypeSegmentControl.selectedSegmentIndex = 4
        }
        
        locationTextField.text = schedule.location
        
        // 设置优先级
        switch schedule.priority {
        case .high:
            prioritySegmentControl.selectedSegmentIndex = 0
        case .medium:
            prioritySegmentControl.selectedSegmentIndex = 1
        case .low:
            prioritySegmentControl.selectedSegmentIndex = 2
        }
    }
    
    // 保存按钮点击事件
    @objc private func saveButtonTapped() {
        // 验证输入
        guard let title = titleTextField.text, !title.isEmpty else {
            showAlert(title: "错误", message: "请输入行程标题")
            return
        }
        
        let description = descriptionTextView.text ?? ""
        
        // 获取行程分类
        let categories = ["工作", "学习", "生活", "其他"]
        let category = categories[categorySegmentControl.selectedSegmentIndex]
        
        // 获取开始时间和结束时间
        let startTime = startTimePicker.date
        let endTime = endTimePicker.date
        
        // 验证时间
        if endTime < startTime {
            showAlert(title: "错误", message: "结束时间不能早于开始时间")
            return
        }
        
        // 获取全天行程标志
        let isAllDay = allDaySwitch.isOn
        
        // 获取重复类型
        let repeatType: RepeatType
        switch repeatTypeSegmentControl.selectedSegmentIndex {
        case 0:
            repeatType = .none
        case 1:
            repeatType = .daily
        case 2:
            repeatType = .weekly
        case 3:
            repeatType = .monthly
        case 4:
            repeatType = .yearly
        default:
            repeatType = .none
        }
        
        // 获取地点
        let location = locationTextField.text
        
        // 获取优先级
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
        
        if let schedule = scheduleToEdit {
            // 编辑模式
            let updatedSchedule = Schedule(
                id: schedule.id,
                userId: schedule.userId,
                title: title,
                description: description,
                category: category,
                startTime: startTime,
                endTime: endTime,
                isAllDay: isAllDay,
                repeatType: repeatType,
                location: location,
                status: schedule.status,
                priority: priority
            )
            
            // 更新数据库
            DatabaseManager.shared.updateSchedule(schedule: updatedSchedule)
            
            // 更新CoreData
            CoreDataManager.shared.updateSchedule(schedule: updatedSchedule)
        } else {
            // 添加模式
            let newSchedule = Schedule(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                title: title,
                description: description,
                category: category,
                startTime: startTime,
                endTime: endTime,
                isAllDay: isAllDay,
                repeatType: repeatType,
                location: location,
                status: .pending,
                priority: priority
            )
            
            // 保存到数据库
            DatabaseManager.shared.insertSchedule(schedule: newSchedule)
            
            // 保存到CoreData
            CoreDataManager.shared.saveSchedule(schedule: newSchedule)
        }
        
        // 显示成功提示
        showAlert(title: "成功", message: scheduleToEdit == nil ? "行程添加成功" : "行程更新成功") {
            // 返回上一页
            self.navigationController?.popViewController(animated: true)
            
            // 刷新行程列表
            self.delegate?.loadSchedules()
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
extension ScheduleViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return schedules.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ScheduleCell", for: indexPath) as! ScheduleCell
        cell.configure(with: schedules[indexPath.row])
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
        
        // 显示行程详情
        showScheduleDetail(schedule: schedules[indexPath.row])
    }
    
    // 支持左滑删除
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] (action, view, completionHandler) in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showDeleteConfirmation(schedule: self.schedules[indexPath.row])
            
            completionHandler(true)
        }
        
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        return configuration
    }
}