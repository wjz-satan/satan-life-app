import UIKit

class FinanceViewController: UIViewController {
    // 收入/支出切换器
    private let segmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["收入", "支出"])
        control.selectedSegmentIndex = 1 // 默认选择支出
        control.tintColor = .systemBlue
        return control
    }()
    
    // 金额输入框
    private let amountTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "0.00"
        textField.font = UIFont.systemFont(ofSize: 36, weight: .bold)
        textField.textAlignment = .center
        textField.keyboardType = .decimalPad
        textField.tintColor = .systemBlue
        textField.text = "0.00"
        return textField
    }()
    
    // 金额输入背景
    private let amountInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        return view
    }()
    
    // 类别选择按钮网格
    private let categoryCollectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 12
        layout.minimumInteritemSpacing = 12
        
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        collectionView.backgroundColor = .clear
        collectionView.showsVerticalScrollIndicator = false
        return collectionView
    }()
    
    // 备注输入框
    private let noteTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "添加备注（可选）"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = .systemGray
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        return textField
    }()
    
    // 备注输入框背景
    private let noteInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 确认按钮
    private let confirmButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("确认", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .bold)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 8
        return button
    }()
    
    // 交易记录列表
    private let transactionTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    // 收入类别数据
    private let incomeCategories: [(name: String, icon: String, color: UIColor)] = [
        ("工资", "briefcase.fill", UIColor.systemBlue),
        ("奖金", "gift.fill", UIColor.systemGreen),
        ("投资收益", "chart.line.uptrend.xyaxis", UIColor.systemPurple),
        ("兼职", "person.2.fill", UIColor.systemOrange),
        ("红包", "envelope.fill", UIColor.systemRed),
        ("其他收入", "ellipsis", UIColor.systemGray)
    ]
    
    // 支出类别数据
    private let expenseCategories: [(name: String, icon: String, color: UIColor)] = [
        ("餐饮", "fork.knife", UIColor.systemRed),
        ("交通", "car.fill", UIColor.systemBlue),
        ("购物", "bag.fill", UIColor.systemPurple),
        ("娱乐", "gamecontroller.fill", UIColor.systemGreen),
        ("住房", "house.fill", UIColor.systemOrange),
        ("医疗", "stethoscope", UIColor.systemPink),
        ("教育", "graduationcap.fill", UIColor.systemTeal),
        ("其他支出", "ellipsis", UIColor.systemGray)
    ]
    
    // 当前选中的类别索引
    private var selectedCategoryIndex: Int = 0
    
    // 当前交易类型（true表示收入，false表示支出）
    private var isIncome: Bool = false
    
    // 交易记录数据
    private var transactionRecords: [FinanceRecord] = [
        // 模拟数据
        FinanceRecord(id: "1", userId: "user1", type: .expense, category: "餐饮", amount: 58.50, date: Date(), note: "午餐")
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = "财务管理"
        
        // 添加子视图
        setupUI()
        
        // 设置集合视图代理和数据源
        categoryCollectionView.delegate = self
        categoryCollectionView.dataSource = self
        categoryCollectionView.register(CategoryCell.self, forCellWithReuseIdentifier: "CategoryCell")
        
        // 设置表格视图代理和数据源
        transactionTableView.delegate = self
        transactionTableView.dataSource = self
        transactionTableView.register(TransactionCell.self, forCellReuseIdentifier: "TransactionCell")
        
        // 添加切换器值改变事件
        segmentControl.addTarget(self, action: #selector(segmentControlValueChanged), for: .valueChanged)
        
        // 添加确认按钮点击事件
        confirmButton.addTarget(self, action: #selector(confirmButtonTapped), for: .touchUpInside)
        
        // 添加金额输入框编辑事件
        amountTextField.addTarget(self, action: #selector(amountTextFieldDidChange), for: .editingChanged)
        
        // 加载交易记录
        loadTransactionRecords()
    }
    
    // 设置UI
    private func setupUI() {
        // 添加收入/支出切换器
        view.addSubview(segmentControl)
        segmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加金额输入背景
        view.addSubview(amountInputBackgroundView)
        amountInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加金额输入框
        amountInputBackgroundView.addSubview(amountTextField)
        amountTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加类别选择按钮网格
        view.addSubview(categoryCollectionView)
        categoryCollectionView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备注输入框背景
        view.addSubview(noteInputBackgroundView)
        noteInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备注输入框
        noteInputBackgroundView.addSubview(noteTextField)
        noteTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加确认按钮
        view.addSubview(confirmButton)
        confirmButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加交易记录列表
        view.addSubview(transactionTableView)
        transactionTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 收入/支出切换器约束
            segmentControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            segmentControl.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            segmentControl.widthAnchor.constraint(equalToConstant: 200),
            
            // 金额输入背景约束
            amountInputBackgroundView.topAnchor.constraint(equalTo: segmentControl.bottomAnchor, constant: 20),
            amountInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            amountInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            amountInputBackgroundView.heightAnchor.constraint(equalToConstant: 100),
            
            // 金额输入框约束
            amountTextField.centerXAnchor.constraint(equalTo: amountInputBackgroundView.centerXAnchor),
            amountTextField.centerYAnchor.constraint(equalTo: amountInputBackgroundView.centerYAnchor),
            amountTextField.leadingAnchor.constraint(equalTo: amountInputBackgroundView.leadingAnchor, constant: 16),
            amountTextField.trailingAnchor.constraint(equalTo: amountInputBackgroundView.trailingAnchor, constant: -16),
            
            // 类别选择按钮网格约束
            categoryCollectionView.topAnchor.constraint(equalTo: amountInputBackgroundView.bottomAnchor, constant: 20),
            categoryCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categoryCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            categoryCollectionView.heightAnchor.constraint(equalToConstant: 180),
            
            // 备注输入框背景约束
            noteInputBackgroundView.topAnchor.constraint(equalTo: categoryCollectionView.bottomAnchor, constant: 20),
            noteInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            noteInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            noteInputBackgroundView.heightAnchor.constraint(equalToConstant: 48),
            
            // 备注输入框约束
            noteTextField.centerXAnchor.constraint(equalTo: noteInputBackgroundView.centerXAnchor),
            noteTextField.centerYAnchor.constraint(equalTo: noteInputBackgroundView.centerYAnchor),
            noteTextField.leadingAnchor.constraint(equalTo: noteInputBackgroundView.leadingAnchor, constant: 12),
            noteTextField.trailingAnchor.constraint(equalTo: noteInputBackgroundView.trailingAnchor, constant: -12),
            
            // 确认按钮约束
            confirmButton.topAnchor.constraint(equalTo: noteInputBackgroundView.bottomAnchor, constant: 20),
            confirmButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            confirmButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            confirmButton.heightAnchor.constraint(equalToConstant: 48),
            
            // 交易记录列表约束
            transactionTableView.topAnchor.constraint(equalTo: confirmButton.bottomAnchor, constant: 20),
            transactionTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            transactionTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            transactionTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // 切换器值改变事件
    @objc private func segmentControlValueChanged(_ sender: UISegmentedControl) {
        // 更新交易类型
        isIncome = (sender.selectedSegmentIndex == 0)
        
        // 重置选中的类别索引
        selectedCategoryIndex = 0
        
        // 重新加载类别集合视图
        categoryCollectionView.reloadData()
        
        // 更新确认按钮颜色
        updateConfirmButtonColor()
    }
    
    // 金额输入框编辑事件
    @objc private func amountTextFieldDidChange(_ sender: UITextField) {
        // 确保金额格式正确
        if let text = sender.text, !text.isEmpty {
            // 移除非数字和非小数点字符
            let filteredText = text.filter { "0123456789.".contains($0) }
            
            // 确保只有一个小数点
            let components = filteredText.components(separatedBy: ".")
            var formattedText = ""
            
            if components.count > 0 {
                formattedText = components[0]
                
                if components.count > 1 {
                    formattedText += "." + components[1].prefix(2) // 保留两位小数
                }
            }
            
            // 如果没有输入，默认为0.00
            if formattedText.isEmpty {
                formattedText = "0.00"
            } else if !formattedText.contains(".") {
                formattedText += ".00"
            } else {
                // 确保小数点后有两位数字
                let decimalComponents = formattedText.components(separatedBy: ".")
                if decimalComponents.count == 2 {
                    if decimalComponents[1].count == 1 {
                        formattedText += "0"
                    }
                }
            }
            
            // 更新文本（避免无限循环）
            if formattedText != sender.text {
                sender.text = formattedText
            }
        } else {
            sender.text = "0.00"
        }
    }
    
    // 确认按钮点击事件
    @objc private func confirmButtonTapped() {
        // 获取金额
        guard let amountText = amountTextField.text, let amount = Double(amountText) else {
            showAlert(title: "错误", message: "请输入有效的金额")
            return
        }
        
        // 确保金额大于0
        if amount <= 0 {
            showAlert(title: "错误", message: "金额必须大于0")
            return
        }
        
        // 获取当前选中的类别
        let categories = isIncome ? incomeCategories : expenseCategories
        let category = categories[selectedCategoryIndex]
        
        // 获取备注
        let note = noteTextField.text ?? ""
        
        // 创建交易记录
        let newRecord = FinanceRecord()
        newRecord.id = UUID().uuidString
        if let userId = UserManager.shared.currentUser?.id {
            newRecord.userId = Int64(userId) ?? 0
        }
        newRecord.type = isIncome ? 1 : 0 // 1: 收入, 0: 支出
        newRecord.category = category.name
        newRecord.amount = amount
        newRecord.date = Date().toISOString()
        newRecord.description = note
        
        // 保存交易记录
        saveTransactionRecord(record: newRecord)
        
        // 显示成功提示
        showAlert(title: "成功", message: "\(isIncome ? "收入" : "支出")记录已添加") {
            // 清空输入
            self.amountTextField.text = "0.00"
            self.noteTextField.text = ""
            
            // 重新加载交易记录
            self.loadTransactionRecords()
        }
    }
    
    // 保存交易记录
    private func saveTransactionRecord(record: FinanceRecord) {
        // 这里应该将记录保存到数据库
        // 暂时添加到本地数组
        transactionRecords.append(record)
        
        // 保存到DatabaseManager
        DatabaseManager.shared.insertFinanceRecord(record: record)
        
        // 同步到CoreData
        CoreDataManager.shared.saveTransaction(record: record)
    }
    
    // 加载交易记录
    private func loadTransactionRecords() {
        // 这里应该从数据库加载记录
        // 暂时使用模拟数据
        
        // 从DatabaseManager加载
        if let userId = UserManager.shared.currentUser?.id, let int64UserId = Int64(userId) {
            transactionRecords = DatabaseManager.shared.getFinanceRecords(userId: userId)
        } else {
            transactionRecords = []
        }
        
        // 如果数据库为空，使用模拟数据
        if transactionRecords.isEmpty {
            transactionRecords = [
                FinanceRecord(id: "1", userId: 1, type: 0, category: "餐饮", amount: 58.50, date: Date().toISOString(), description: "午餐"),
                FinanceRecord(id: "2", userId: 1, type: 0, category: "交通", amount: 15.00, date: Date().addingTimeInterval(-86400).toISOString(), description: "地铁"),
                FinanceRecord(id: "3", userId: 1, type: 1, category: "工资", amount: 8000.00, date: Date().addingTimeInterval(-172800).toISOString(), description: "月工资")
            ]
        }
        
        // 按日期排序（最新的在前）
        transactionRecords.sort { $0.date > $1.date }
        
        // 刷新表格视图
        transactionTableView.reloadData()
    }
    
    // 更新确认按钮颜色
    private func updateConfirmButtonColor() {
        confirmButton.backgroundColor = isIncome ? .systemGreen : .systemRed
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

// 类别单元格
class CategoryCell: UICollectionViewCell {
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
    
    // 选中指示器
    private let selectedIndicatorView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4
        view.backgroundColor = .systemBlue
        view.isHidden = true
        return view
    }()
    
    override var isSelected: Bool {
        didSet {
            // 更新选中状态
            selectedIndicatorView.isHidden = !isSelected
            iconBackgroundView.layer.borderWidth = isSelected ? 2 : 0
            iconBackgroundView.layer.borderColor = isSelected ? UIColor.systemBlue.cgColor : UIColor.clear.cgColor
        }
    }
    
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
        
        // 添加选中指示器
        contentView.addSubview(selectedIndicatorView)
        selectedIndicatorView.translatesAutoresizingMaskIntoConstraints = false
        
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
            
            // 选中指示器约束
            selectedIndicatorView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            selectedIndicatorView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -4),
            selectedIndicatorView.widthAnchor.constraint(equalToConstant: 24),
            selectedIndicatorView.heightAnchor.constraint(equalToConstant: 8)
        ])
    }
    
    // 配置单元格
    func configure(with item: (name: String, icon: String, color: UIColor), isSelected: Bool) {
        titleLabel.text = item.name
        iconView.image = UIImage(systemName: item.icon)
        iconBackgroundView.backgroundColor = item.color
        self.isSelected = isSelected
    }
}

// 交易记录单元格
class TransactionCell: UITableViewCell {
    // 类别图标
    private let categoryIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .white
        return imageView
    }()
    
    // 类别图标背景
    private let categoryIconBackgroundView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.layer.masksToBounds = true
        return view
    }()
    
    // 类别名称
    private let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        label.textColor = .systemGray
        return label
    }()
    
    // 备注
    private let noteLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 13)
        label.textColor = .systemGray3
        return label
    }()
    
    // 金额
    private let amountLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .systemRed
        label.textAlignment = .right
        return label
    }()
    
    // 日期
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGray3
        label.textAlignment = .right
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
        backgroundColor = .clear
        
        // 添加类别图标背景
        contentView.addSubview(categoryIconBackgroundView)
        categoryIconBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加类别图标
        categoryIconBackgroundView.addSubview(categoryIconView)
        categoryIconView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加类别名称
        contentView.addSubview(categoryLabel)
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加备注
        contentView.addSubview(noteLabel)
        noteLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加金额
        contentView.addSubview(amountLabel)
        amountLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加日期
        contentView.addSubview(dateLabel)
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 类别图标背景约束
            categoryIconBackgroundView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            categoryIconBackgroundView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            categoryIconBackgroundView.widthAnchor.constraint(equalToConstant: 40),
            categoryIconBackgroundView.heightAnchor.constraint(equalToConstant: 40),
            
            // 类别图标约束
            categoryIconView.centerXAnchor.constraint(equalTo: categoryIconBackgroundView.centerXAnchor),
            categoryIconView.centerYAnchor.constraint(equalTo: categoryIconBackgroundView.centerYAnchor),
            categoryIconView.widthAnchor.constraint(equalToConstant: 20),
            categoryIconView.heightAnchor.constraint(equalToConstant: 20),
            
            // 类别名称约束
            categoryLabel.leadingAnchor.constraint(equalTo: categoryIconBackgroundView.trailingAnchor, constant: 12),
            categoryLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            
            // 备注约束
            noteLabel.leadingAnchor.constraint(equalTo: categoryIconBackgroundView.trailingAnchor, constant: 12),
            noteLabel.topAnchor.constraint(equalTo: categoryLabel.bottomAnchor, constant: 4),
            noteLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            noteLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -80),
            
            // 金额约束
            amountLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            amountLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            amountLabel.leadingAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            // 日期约束
            dateLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            dateLabel.topAnchor.constraint(equalTo: amountLabel.bottomAnchor, constant: 4),
            dateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            dateLabel.leadingAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }
    
    // 配置单元格
    func configure(with record: FinanceRecord) {
        // 设置类别信息
        categoryLabel.text = record.category
        noteLabel.text = record.note
        
        // 设置金额（收入为绿色，支出为红色）
        if record.type == .income {
            amountLabel.text = "+¥\(String(format: "%.2f", record.amount))"
            amountLabel.textColor = .systemGreen
        } else {
            amountLabel.text = "-¥\(String(format: "%.2f", record.amount))"
            amountLabel.textColor = .systemRed
        }
        
        // 设置日期
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM-dd HH:mm"
        dateLabel.text = dateFormatter.string(from: record.date)
        
        // 设置图标和颜色
        // 这里应该根据类别设置对应的图标和颜色
        // 暂时使用默认值
        if record.type == .income {
            categoryIconView.image = UIImage(systemName: "arrow.down.to.line")
            categoryIconBackgroundView.backgroundColor = .systemGreen
        } else {
            categoryIconView.image = UIImage(systemName: "arrow.up.to.line")
            categoryIconBackgroundView.backgroundColor = .systemRed
        }
    }
}

// UICollectionViewDelegate, UICollectionViewDataSource实现
extension FinanceViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return isIncome ? incomeCategories.count : expenseCategories.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
        let categories = isIncome ? incomeCategories : expenseCategories
        cell.configure(with: categories[indexPath.item], isSelected: (indexPath.item == selectedCategoryIndex))
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.frame.width - 36) / 4 // 4列，左右各16，中间12间距
        return CGSize(width: width, height: 80)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        // 更新选中的类别索引
        selectedCategoryIndex = indexPath.item
        
        // 刷新集合视图
        collectionView.reloadData()
    }
}

// UITableViewDelegate, UITableViewDataSource实现
extension FinanceViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return transactionRecords.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TransactionCell", for: indexPath) as! TransactionCell
        cell.configure(with: transactionRecords[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // 取消选中状态
        tableView.deselectRow(at: indexPath, animated: true)
        
        // 这里可以跳转到交易记录详情页面
    }
    
    // 支持左滑删除
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] (action, view, completionHandler) in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showAlert(title: "确认删除", message: "确定要删除这条交易记录吗？") {
                // 删除记录
                self.transactionRecords.remove(at: indexPath.row)
                
                // 从数据库删除
                if let userId = UserManager.shared.currentUser?.id {
                    DatabaseManager.shared.deleteFinanceRecord(userId: userId, recordId: self.transactionRecords[indexPath.row].id)
                }
                
                // 从CoreData删除
                CoreDataManager.shared.deleteTransaction(id: self.transactionRecords[indexPath.row].id)
                
                // 更新表格视图
                tableView.deleteRows(at: [indexPath], with: .automatic)
            }
            
            completionHandler(true)
        }
        
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        return configuration
    }
}