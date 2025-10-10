import UIKit
import SwiftUI

class HomeViewController: UIViewController {
    // 用户信息视图
    private let userInfoView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemBlue
        view.layer.cornerRadius = 16
        view.layer.masksToBounds = true
        return view
    }()
    
    // 用户头像
    private let userAvatarImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "person.circle.fill")
        imageView.tintColor = .white
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 30
        imageView.layer.masksToBounds = true
        imageView.layer.borderWidth = 2
        imageView.layer.borderColor = UIColor.white.cgColor
        return imageView
    }()
    
    // 用户名标签
    private let usernameLabel: UILabel = {
        let label = UILabel()
        label.text = "欢迎，用户"
        label.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        label.textColor = .white
        return label
    }()
    
    // 用户状态标签
    private let userStatusLabel: UILabel = {
        let label = UILabel()
        label.text = "今日状态：良好"
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .white
        return label
    }()
    
    // 快捷功能网格视图
    private let quickAccessCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .horizontal
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsHorizontalScrollIndicator = false
        return collectionView
    }()
    
    // 今日概览卡片
    private let todayOverviewCard: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        return view
    }()
    
    // 今日概览标题
    private let todayOverviewTitle: UILabel = {
        let label = UILabel()
        label.text = "今日概览"
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .systemBlue
        return label
    }()
    
    // 财务概览视图
    private let financeOverviewView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 财务概览标题
    private let financeOverviewTitle: UILabel = {
        let label = UILabel()
        label.text = "财务概览"
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .systemGray
        return label
    }()
    
    // 支出金额
    private let expenseAmountLabel: UILabel = {
        let label = UILabel()
        label.text = "¥0.00"
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .systemRed
        return label
    }()
    
    // 收入金额
    private let incomeAmountLabel: UILabel = {
        let label = UILabel()
        label.text = "¥0.00"
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .systemGreen
        return label
    }()
    
    // 健康概览视图
    private let healthOverviewView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray5
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 健康概览标题
    private let healthOverviewTitle: UILabel = {
        let label = UILabel()
        label.text = "健康概览"
        label.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        label.textColor = .systemGray
        return label
    }()
    
    // 步数显示
    private let stepsLabel: UILabel = {
        let label = UILabel()
        label.text = "0步"
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .systemBlue
        return label
    }()
    
    // 睡眠时间显示
    private let sleepLabel: UILabel = {
        let label = UILabel()
        label.text = "0小时"
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .systemPurple
        return label
    }()
    
    // 待办事项卡片
    private let toDoCard: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        return view
    }()
    
    // 待办事项标题
    private let toDoTitle: UILabel = {
        let label = UILabel()
        label.text = "今日待办"
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .systemBlue
        return label
    }()
    
    // 待办事项列表
    private let toDoTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    // 快捷功能数据
    private let quickAccessItems: [(title: String, icon: String, color: UIColor)] = [
        ("财务管理", "creditcard.fill", .systemGreen),
        ("健康记录", "heart.fill", .systemRed),
        ("资产管理", "briefcase.fill", .systemBlue),
        ("备忘录", "note.text.fill", .systemOrange),
        ("行程安排", "calendar.fill", .systemPurple),
        ("提醒", "bell.fill", .systemYellow),
        ("设置", "gearshape.fill", .systemGray)
    ]
    
    // 待办事项数据
    private var toDoItems: [(title: String, time: String, isCompleted: Bool)] = [
        ("参加会议", "10:00 AM", false),
        ("提交报告", "2:30 PM", false),
        ("健身", "6:00 PM", true),
        ("购买日用品", "7:30 PM", false)
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = "首页"
        
        // 添加子视图
        setupUI()
        
        // 设置集合视图代理和数据源
        quickAccessCollectionView.delegate = self
        quickAccessCollectionView.dataSource = self
        quickAccessCollectionView.register(QuickAccessCell.self, forCellWithReuseIdentifier: "QuickAccessCell")
        
        // 设置表格视图代理和数据源
        toDoTableView.delegate = self
        toDoTableView.dataSource = self
        toDoTableView.register(ToDoCell.self, forCellReuseIdentifier: "ToDoCell")
        
        // 加载用户信息
        loadUserInfo()
        
        // 加载今日数据
        loadTodayData()
        
        // 添加下拉刷新
        addRefreshControl()
    }
    
    // 设置UI
    private func setupUI() {
        // 添加用户信息视图
        view.addSubview(userInfoView)
        userInfoView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加用户头像
        userInfoView.addSubview(userAvatarImageView)
        userAvatarImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加用户名标签
        userInfoView.addSubview(usernameLabel)
        usernameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加用户状态标签
        userInfoView.addSubview(userStatusLabel)
        userStatusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加快捷功能网格视图
        view.addSubview(quickAccessCollectionView)
        quickAccessCollectionView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加今日概览卡片
        view.addSubview(todayOverviewCard)
        todayOverviewCard.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加今日概览标题
        todayOverviewCard.addSubview(todayOverviewTitle)
        todayOverviewTitle.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加财务概览视图
        todayOverviewCard.addSubview(financeOverviewView)
        financeOverviewView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加财务概览标题
        financeOverviewView.addSubview(financeOverviewTitle)
        financeOverviewTitle.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加支出金额
        financeOverviewView.addSubview(expenseAmountLabel)
        expenseAmountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加收入金额
        financeOverviewView.addSubview(incomeAmountLabel)
        incomeAmountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加健康概览视图
        todayOverviewCard.addSubview(healthOverviewView)
        healthOverviewView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加健康概览标题
        healthOverviewView.addSubview(healthOverviewTitle)
        healthOverviewTitle.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加步数显示
        healthOverviewView.addSubview(stepsLabel)
        stepsLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加睡眠时间显示
        healthOverviewView.addSubview(sleepLabel)
        sleepLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加待办事项卡片
        view.addSubview(toDoCard)
        toDoCard.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加待办事项标题
        toDoCard.addSubview(toDoTitle)
        toDoTitle.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加待办事项列表
        toDoCard.addSubview(toDoTableView)
        toDoTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 用户信息视图约束
            userInfoView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            userInfoView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            userInfoView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            userInfoView.heightAnchor.constraint(equalToConstant: 120),
            
            // 用户头像约束
            userAvatarImageView.leadingAnchor.constraint(equalTo: userInfoView.leadingAnchor, constant: 20),
            userAvatarImageView.centerYAnchor.constraint(equalTo: userInfoView.centerYAnchor),
            userAvatarImageView.widthAnchor.constraint(equalToConstant: 60),
            userAvatarImageView.heightAnchor.constraint(equalToConstant: 60),
            
            // 用户名标签约束
            usernameLabel.leadingAnchor.constraint(equalTo: userAvatarImageView.trailingAnchor, constant: 16),
            usernameLabel.topAnchor.constraint(equalTo: userAvatarImageView.topAnchor, constant: 4),
            
            // 用户状态标签约束
            userStatusLabel.leadingAnchor.constraint(equalTo: userAvatarImageView.trailingAnchor, constant: 16),
            userStatusLabel.topAnchor.constraint(equalTo: usernameLabel.bottomAnchor, constant: 4),
            
            // 快捷功能网格视图约束
            quickAccessCollectionView.topAnchor.constraint(equalTo: userInfoView.bottomAnchor, constant: 20),
            quickAccessCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            quickAccessCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            quickAccessCollectionView.heightAnchor.constraint(equalToConstant: 120),
            
            // 今日概览卡片约束
            todayOverviewCard.topAnchor.constraint(equalTo: quickAccessCollectionView.bottomAnchor, constant: 20),
            todayOverviewCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            todayOverviewCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 今日概览标题约束
            todayOverviewTitle.topAnchor.constraint(equalTo: todayOverviewCard.topAnchor, constant: 16),
            todayOverviewTitle.leadingAnchor.constraint(equalTo: todayOverviewCard.leadingAnchor, constant: 16),
            todayOverviewTitle.trailingAnchor.constraint(equalTo: todayOverviewCard.trailingAnchor, constant: -16),
            
            // 财务概览视图约束
            financeOverviewView.topAnchor.constraint(equalTo: todayOverviewTitle.bottomAnchor, constant: 16),
            financeOverviewView.leadingAnchor.constraint(equalTo: todayOverviewCard.leadingAnchor, constant: 16),
            financeOverviewView.trailingAnchor.constraint(equalTo: todayOverviewCard.trailingAnchor, constant: -16),
            financeOverviewView.heightAnchor.constraint(equalToConstant: 80),
            
            // 财务概览标题约束
            financeOverviewTitle.topAnchor.constraint(equalTo: financeOverviewView.topAnchor, constant: 8),
            financeOverviewTitle.leadingAnchor.constraint(equalTo: financeOverviewView.leadingAnchor, constant: 8),
            
            // 支出金额约束
            expenseAmountLabel.topAnchor.constraint(equalTo: financeOverviewTitle.bottomAnchor, constant: 8),
            expenseAmountLabel.leadingAnchor.constraint(equalTo: financeOverviewView.leadingAnchor, constant: 8),
            
            // 收入金额约束
            incomeAmountLabel.topAnchor.constraint(equalTo: financeOverviewTitle.bottomAnchor, constant: 8),
            incomeAmountLabel.trailingAnchor.constraint(equalTo: financeOverviewView.trailingAnchor, constant: -8),
            
            // 健康概览视图约束
            healthOverviewView.topAnchor.constraint(equalTo: financeOverviewView.bottomAnchor, constant: 16),
            healthOverviewView.leadingAnchor.constraint(equalTo: todayOverviewCard.leadingAnchor, constant: 16),
            healthOverviewView.trailingAnchor.constraint(equalTo: todayOverviewCard.trailingAnchor, constant: -16),
            healthOverviewView.heightAnchor.constraint(equalToConstant: 80),
            healthOverviewView.bottomAnchor.constraint(equalTo: todayOverviewCard.bottomAnchor, constant: -16),
            
            // 健康概览标题约束
            healthOverviewTitle.topAnchor.constraint(equalTo: healthOverviewView.topAnchor, constant: 8),
            healthOverviewTitle.leadingAnchor.constraint(equalTo: healthOverviewView.leadingAnchor, constant: 8),
            
            // 步数显示约束
            stepsLabel.topAnchor.constraint(equalTo: healthOverviewTitle.bottomAnchor, constant: 8),
            stepsLabel.leadingAnchor.constraint(equalTo: healthOverviewView.leadingAnchor, constant: 8),
            
            // 睡眠时间显示约束
            sleepLabel.topAnchor.constraint(equalTo: healthOverviewTitle.bottomAnchor, constant: 8),
            sleepLabel.trailingAnchor.constraint(equalTo: healthOverviewView.trailingAnchor, constant: -8),
            
            // 待办事项卡片约束
            toDoCard.topAnchor.constraint(equalTo: todayOverviewCard.bottomAnchor, constant: 20),
            toDoCard.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            toDoCard.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            toDoCard.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -16),
            
            // 待办事项标题约束
            toDoTitle.topAnchor.constraint(equalTo: toDoCard.topAnchor, constant: 16),
            toDoTitle.leadingAnchor.constraint(equalTo: toDoCard.leadingAnchor, constant: 16),
            toDoTitle.trailingAnchor.constraint(equalTo: toDoCard.trailingAnchor, constant: -16),
            
            // 待办事项列表约束
            toDoTableView.topAnchor.constraint(equalTo: toDoTitle.bottomAnchor, constant: 16),
            toDoTableView.leadingAnchor.constraint(equalTo: toDoCard.leadingAnchor),
            toDoTableView.trailingAnchor.constraint(equalTo: toDoCard.trailingAnchor),
            toDoTableView.bottomAnchor.constraint(equalTo: toDoCard.bottomAnchor),
        ])
    }
    
    // 加载用户信息
    private func loadUserInfo() {
        // 从UserManager获取用户信息
        if let user = UserManager.shared.currentUser {
            usernameLabel.text = "欢迎，\(user.nickname ?? user.username)"
            
            // 如果用户有头像URL，可以加载头像
            if let avatarURL = user.avatarUrl {
                // 这里可以使用网络请求加载头像
                // 暂时使用占位符
            }
        }
    }
    
    // 加载今日数据
    private func loadTodayData() {
        // 这里应该从数据库或API获取今日的财务和健康数据
        // 暂时使用模拟数据
        
        // 模拟财务数据
        expenseAmountLabel.text = "¥258.50"
        incomeAmountLabel.text = "¥0.00"
        
        // 模拟健康数据
        stepsLabel.text = "3,258步"
        sleepLabel.text = "7小时30分"
    }
    
    // 添加下拉刷新
    private func addRefreshControl() {
        let refreshControl = UIRefreshControl()
        refreshControl.tintColor = .systemBlue
        refreshControl.addTarget(self, action: #selector(refreshData), for: .valueChanged)
        toDoTableView.refreshControl = refreshControl
    }
    
    // 刷新数据
    @objc private func refreshData() {
        // 模拟网络请求延迟
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
            // 重新加载数据
            self.loadUserInfo()
            self.loadTodayData()
            self.toDoTableView.reloadData()
            
            // 结束刷新动画
            self.toDoTableView.refreshControl?.endRefreshing()
        }
    }
    
    // 处理快捷功能点击
    private func handleQuickAccessTap(at index: Int) {
        // 根据索引跳转到对应的模块
        switch index {
        case 0: // 财务管理
            let financeViewController = FinanceViewController()
            navigationController?.pushViewController(financeViewController, animated: true)
        case 1: // 健康记录
            let healthViewController = HealthViewController()
            navigationController?.pushViewController(healthViewController, animated: true)
        case 2: // 资产管理
            let assetViewController = AssetViewController()
            navigationController?.pushViewController(assetViewController, animated: true)
        case 3: // 备忘录
            let noteViewController = NoteViewController()
            navigationController?.pushViewController(noteViewController, animated: true)
        case 4: // 行程安排
            let scheduleViewController = ScheduleViewController()
            navigationController?.pushViewController(scheduleViewController, animated: true)
        case 5: // 提醒
            let reminderViewController = ReminderViewController()
            navigationController?.pushViewController(reminderViewController, animated: true)
        case 6: // 设置
            let settingsViewController = SettingsViewController()
            navigationController?.pushViewController(settingsViewController, animated: true)
        default:
            break
        }
    }
}

// 快捷功能单元格
class QuickAccessCell: UICollectionViewCell {
    // 图标
    private let iconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .white
        return imageView
    }()
    
    // 标题
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGray
        label.textAlignment = .center
        label.numberOfLines = 1
        return label
    }()
    
    // 图标背景
    private let iconBackgroundView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 25
        view.layer.masksToBounds = true
        return view
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        // 添加图标背景
        contentView.addSubview(iconBackgroundView)
        iconBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加图标
        iconBackgroundView.addSubview(iconView)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加标题
        contentView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 图标背景约束
            iconBackgroundView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            iconBackgroundView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            iconBackgroundView.widthAnchor.constraint(equalToConstant: 50),
            iconBackgroundView.heightAnchor.constraint(equalToConstant: 50),
            
            // 图标约束
            iconView.centerXAnchor.constraint(equalTo: iconBackgroundView.centerXAnchor),
            iconView.centerYAnchor.constraint(equalTo: iconBackgroundView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24),
            
            // 标题约束
            titleLabel.topAnchor.constraint(equalTo: iconBackgroundView.bottomAnchor, constant: 8),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])
    }
    
    // 配置单元格
    func configure(with item: (title: String, icon: String, color: UIColor)) {
        titleLabel.text = item.title
        iconView.image = UIImage(systemName: item.icon)
        iconBackgroundView.backgroundColor = item.color
    }
}

// 待办事项单元格
class ToDoCell: UITableViewCell {
    // 标题
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15)
        label.textColor = .systemGray
        return label
    }()
    
    // 时间
    private let timeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13)
        label.textColor = .systemGray3
        return label
    }()
    
    // 完成按钮
    private let completeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setImage(UIImage(systemName: "circle"), for: .normal)
        button.setImage(UIImage(systemName: "checkmark.circle.fill"), for: .selected)
        button.tintColor = .systemBlue
        return button
    }()
    
    // 完成状态回调
    var onCompleteStatusChanged: ((Bool) -> Void)?
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
        
        // 添加完成按钮点击事件
        completeButton.addTarget(self, action: #selector(completeButtonTapped), for: .touchUpInside)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        // 设置单元格背景色
        backgroundColor = .clear
        
        // 添加完成按钮
        contentView.addSubview(completeButton)
        completeButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加标题
        contentView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加时间
        contentView.addSubview(timeLabel)
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 完成按钮约束
            completeButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            completeButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            completeButton.widthAnchor.constraint(equalToConstant: 24),
            completeButton.heightAnchor.constraint(equalToConstant: 24),
            
            // 标题约束
            titleLabel.leadingAnchor.constraint(equalTo: completeButton.trailingAnchor, constant: 12),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            
            // 时间约束
            timeLabel.leadingAnchor.constraint(equalTo: completeButton.trailingAnchor, constant: 12),
            timeLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            timeLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            timeLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }
    
    // 配置单元格
    func configure(with item: (title: String, time: String, isCompleted: Bool)) {
        titleLabel.text = item.title
        timeLabel.text = item.time
        completeButton.isSelected = item.isCompleted
        
        // 根据完成状态设置标题样式
        if item.isCompleted {
            let attributedString = NSAttributedString(string: item.title, attributes: [NSAttributedString.Key.strikethroughStyle: NSUnderlineStyle.single.rawValue, NSAttributedString.Key.strikethroughColor: UIColor.systemGray3])
            titleLabel.attributedText = attributedString
            titleLabel.textColor = .systemGray3
        } else {
            titleLabel.attributedText = nil
            titleLabel.text = item.title
            titleLabel.textColor = .systemGray
        }
    }
    
    // 完成按钮点击
    @objc private func completeButtonTapped() {
        completeButton.isSelected.toggle()
        onCompleteStatusChanged?(completeButton.isSelected)
        
        // 根据新的完成状态更新标题样式
        if let title = titleLabel.text {
            if completeButton.isSelected {
                let attributedString = NSAttributedString(string: title, attributes: [NSAttributedString.Key.strikethroughStyle: NSUnderlineStyle.single.rawValue, NSAttributedString.Key.strikethroughColor: UIColor.systemGray3])
                titleLabel.attributedText = attributedString
                titleLabel.textColor = .systemGray3
            } else {
                titleLabel.attributedText = nil
                titleLabel.text = title
                titleLabel.textColor = .systemGray
            }
        }
    }
}

// UICollectionViewDelegate, UICollectionViewDataSource实现
extension HomeViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return quickAccessItems.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "QuickAccessCell", for: indexPath) as! QuickAccessCell
        cell.configure(with: quickAccessItems[indexPath.item])
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 80, height: 100)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 16, bottom: 0, right: 16)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 处理快捷功能点击
        handleQuickAccessTap(at: indexPath.item)
    }
}

// UITableViewDelegate, UITableViewDataSource实现
extension HomeViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return toDoItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ToDoCell", for: indexPath) as! ToDoCell
        cell.configure(with: toDoItems[indexPath.row])
        
        // 设置完成状态回调
        cell.onCompleteStatusChanged = { [weak self] isCompleted in
            guard let self = self else { return }
            self.toDoItems[indexPath.row].isCompleted = isCompleted
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 60
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // 取消选中状态
        tableView.deselectRow(at: indexPath, animated: true)
        
        // 这里可以跳转到待办事项详情页面
    }
}