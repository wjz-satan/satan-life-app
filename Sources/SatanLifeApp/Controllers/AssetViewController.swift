import UIKit

class AssetViewController: UIViewController {
    // 资产类型选择器
    private let assetTypeSegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["全部", "电子产品", "家具家电", "服装鞋帽", "交通工具", "其他物品"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 添加资产按钮
    private let addAssetButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("添加资产", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 8
        return button
    }()
    
    // 资产列表
    private let assetTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    // 资产类型
    enum AssetType: Int {
        case all = 0
        case electronics
        case furniture
        case clothing
        case transportation
        case other
    }
    
    // 当前选择的资产类型
    private var currentAssetType: AssetType = .all
    
    // 资产数据
    private var assets: [Asset] = [
        // 模拟数据
        Asset(id: "1", userId: "user1", name: "iPhone 13", category: "电子产品", value: 5999.00, purchaseDate: Date(), status: .good, description: "个人手机", imageUrl: nil)
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = "资产管理"
        
        // 添加子视图
        setupUI()
        
        // 设置表格视图代理和数据源
        assetTableView.delegate = self
        assetTableView.dataSource = self
        assetTableView.register(AssetCell.self, forCellReuseIdentifier: "AssetCell")
        
        // 添加资产类型选择器事件
        assetTypeSegmentControl.addTarget(self, action: #selector(assetTypeSegmentControlValueChanged), for: .valueChanged)
        
        // 添加添加资产按钮事件
        addAssetButton.addTarget(self, action: #selector(addAssetButtonTapped), for: .touchUpInside)
        
        // 加载资产数据
        loadAssets()
    }
    
    // 设置UI
    private func setupUI() {
        // 添加资产类型选择器
        view.addSubview(assetTypeSegmentControl)
        assetTypeSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加添加资产按钮
        view.addSubview(addAssetButton)
        addAssetButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产列表
        view.addSubview(assetTableView)
        assetTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 资产类型选择器约束
            assetTypeSegmentControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            assetTypeSegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            assetTypeSegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 添加资产按钮约束
            addAssetButton.topAnchor.constraint(equalTo: assetTypeSegmentControl.bottomAnchor, constant: 16),
            addAssetButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            addAssetButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            addAssetButton.heightAnchor.constraint(equalToConstant: 48),
            
            // 资产列表约束
            assetTableView.topAnchor.constraint(equalTo: addAssetButton.bottomAnchor, constant: 16),
            assetTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            assetTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            assetTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // 资产类型选择器值改变事件
    @objc private func assetTypeSegmentControlValueChanged(_ sender: UISegmentedControl) {
        // 更新当前选择的资产类型
        guard let assetType = AssetType(rawValue: sender.selectedSegmentIndex) else {
            return
        }
        
        currentAssetType = assetType
        
        // 加载资产数据
        loadAssets()
    }
    
    // 添加资产按钮点击事件
    @objc private func addAssetButtonTapped() {
        // 跳转到添加资产页面
        let addAssetViewController = AddAssetViewController()
        addAssetViewController.delegate = self
        navigationController?.pushViewController(addAssetViewController, animated: true)
    }
    
    // 加载资产数据
    private func loadAssets() {
        // 从数据库加载资产数据
        let allAssets = DatabaseManager.shared.getAssets()
        
        // 如果数据库为空，使用模拟数据
        let assetsToLoad = allAssets.isEmpty ? loadMockAssets() : allAssets
        
        // 根据当前选择的资产类型筛选资产
        if currentAssetType == .all {
            assets = assetsToLoad
        } else {
            let category = getCategoryFromAssetType(assetType: currentAssetType)
            assets = assetsToLoad.filter { $0.category == category }
        }
        
        // 按购买日期排序（最新的在前）
        assets.sort { $0.purchaseDate > $1.purchaseDate }
        
        // 刷新表格视图
        assetTableView.reloadData()
    }
    
    // 加载模拟资产数据
    private func loadMockAssets() -> [Asset] {
        return [
            Asset(id: "1", userId: "user1", name: "iPhone 13", category: "电子产品", value: 5999.00, purchaseDate: Date(), status: .good, description: "个人手机", imageUrl: nil),
            Asset(id: "2", userId: "user1", name: "MacBook Pro", category: "电子产品", value: 12999.00, purchaseDate: Date().addingTimeInterval(-86400 * 30), status: .good, description: "工作电脑", imageUrl: nil),
            Asset(id: "3", userId: "user1", name: "沙发", category: "家具家电", value: 3500.00, purchaseDate: Date().addingTimeInterval(-86400 * 90), status: .normal, description: "客厅三人沙发", imageUrl: nil),
            Asset(id: "4", userId: "user1", name: "冰箱", category: "家具家电", value: 4200.00, purchaseDate: Date().addingTimeInterval(-86400 * 180), status: .good, description: "双开门冰箱", imageUrl: nil),
            Asset(id: "5", userId: "user1", name: "运动鞋", category: "服装鞋帽", value: 899.00, purchaseDate: Date().addingTimeInterval(-86400 * 15), status: .good, description: "跑步鞋", imageUrl: nil),
            Asset(id: "6", userId: "user1", name: "自行车", category: "交通工具", value: 1200.00, purchaseDate: Date().addingTimeInterval(-86400 * 60), status: .normal, description: "通勤自行车", imageUrl: nil),
            Asset(id: "7", userId: "user1", name: "书籍", category: "其他物品", value: 120.00, purchaseDate: Date().addingTimeInterval(-86400 * 10), status: .good, description: "编程书籍", imageUrl: nil)
        ]
    }
    
    // 根据资产类型获取类别名称
    private func getCategoryFromAssetType(assetType: AssetType) -> String {
        switch assetType {
        case .all:
            return ""
        case .electronics:
            return "电子产品"
        case .furniture:
            return "家具家电"
        case .clothing:
            return "服装鞋帽"
        case .transportation:
            return "交通工具"
        case .other:
            return "其他物品"
        }
    }
    
    // 显示资产详情
    private func showAssetDetail(asset: Asset) {
        let alert = UIAlertController(title: asset.name, message: "资产详情", preferredStyle: .alert)
        
        // 添加资产信息
        let message = "类别: \(asset.category)\n价值: ¥\(String(format: "%.2f", asset.value))\n购买日期: \(formatDate(date: asset.purchaseDate))\n状态: \(asset.status.description)\n描述: \(asset.description ?? "无")"
        
        alert.message = message
        
        // 添加编辑按钮
        alert.addAction(UIAlertAction(title: "编辑", style: .default) { [weak self] _ in
            guard let self = self else { return }
            
            // 跳转到编辑资产页面
            let editAssetViewController = AddAssetViewController()
            editAssetViewController.delegate = self
            editAssetViewController.assetToEdit = asset
            self.navigationController?.pushViewController(editAssetViewController, animated: true)
        })
        
        // 添加删除按钮
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showDeleteConfirmation(asset: asset)
        })
        
        // 添加取消按钮
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        present(alert, animated: true, completion: nil)
    }
    
    // 显示删除确认弹窗
    private func showDeleteConfirmation(asset: Asset) {
        let alert = UIAlertController(title: "确认删除", message: "确定要删除资产 \(asset.name) 吗？", preferredStyle: .alert)
        
        // 添加删除按钮
        alert.addAction(UIAlertAction(title: "删除", style: .destructive) { [weak self] _ in
            guard let self = self else { return }
            
            // 从数组中删除资产
            if let index = self.assets.firstIndex(where: { $0.id == asset.id }) {
                self.assets.remove(at: index)
            }
            
            // 从数据库删除资产
            DatabaseManager.shared.deleteAsset(id: asset.id)
            
            // 从CoreData删除资产
            CoreDataManager.shared.deleteAsset(id: asset.id)
            
            // 刷新表格视图
            self.assetTableView.reloadData()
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

// 资产单元格
class AssetCell: UITableViewCell {
    // 资产图片
    private let assetImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFill
        imageView.layer.cornerRadius = 8
        imageView.layer.masksToBounds = true
        imageView.backgroundColor = .systemGray2
        imageView.image = UIImage(systemName: "photo")
        imageView.tintColor = .systemGray
        return imageView
    }()
    
    // 资产名称
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .systemGray
        return label
    }()
    
    // 资产类别
    private let categoryLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .systemGray3
        return label
    }()
    
    // 资产价值
    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .systemBlue
        label.textAlignment = .right
        return label
    }()
    
    // 资产状态
    private let statusLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGreen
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
        backgroundColor = .white
        
        // 设置单元格圆角
        layer.cornerRadius = 12
        layer.masksToBounds = true
        
        // 添加资产图片
        contentView.addSubview(assetImageView)
        assetImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产名称
        contentView.addSubview(nameLabel)
        nameLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产类别
        contentView.addSubview(categoryLabel)
        categoryLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产价值
        contentView.addSubview(valueLabel)
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产状态
        contentView.addSubview(statusLabel)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 资产图片约束
            assetImageView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            assetImageView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            assetImageView.widthAnchor.constraint(equalToConstant: 80),
            assetImageView.heightAnchor.constraint(equalToConstant: 80),
            
            // 资产名称约束
            nameLabel.leadingAnchor.constraint(equalTo: assetImageView.trailingAnchor, constant: 12),
            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            
            // 资产类别约束
            categoryLabel.leadingAnchor.constraint(equalTo: assetImageView.trailingAnchor, constant: 12),
            categoryLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            
            // 资产价值约束
            valueLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            valueLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 16),
            valueLabel.leadingAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            // 资产状态约束
            statusLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            statusLabel.topAnchor.constraint(equalTo: valueLabel.bottomAnchor, constant: 4),
            statusLabel.leadingAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }
    
    // 配置单元格
    func configure(with asset: Asset) {
        nameLabel.text = asset.name
        categoryLabel.text = asset.category
        valueLabel.text = "¥\(String(format: "%.2f", asset.value))"
        statusLabel.text = asset.status.description
        
        // 根据资产状态设置状态标签颜色
        switch asset.status {
        case .good:
            statusLabel.textColor = .systemGreen
        case .normal:
            statusLabel.textColor = .systemBlue
        case .poor:
            statusLabel.textColor = .systemOrange
        case .broken:
            statusLabel.textColor = .systemRed
        }
        
        // 设置资产图片
        if let imageUrl = asset.imageUrl {
            // 这里应该加载图片
            // 暂时使用默认图片
            // loadImage(from: imageUrl)
        }
        
        // 根据资产类别设置默认图标
        switch asset.category {
        case "电子产品":
            assetImageView.image = UIImage(systemName: "iphone")
        case "家具家电":
            assetImageView.image = UIImage(systemName: "couch")
        case "服装鞋帽":
            assetImageView.image = UIImage(systemName: "shirt")
        case "交通工具":
            assetImageView.image = UIImage(systemName: "bicycle")
        default:
            assetImageView.image = UIImage(systemName: "box")
        }
    }
}

// 添加/编辑资产页面
class AddAssetViewController: UIViewController {
    // 资产名称输入框
    private let nameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "资产名称"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = .systemGray
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        return textField
    }()
    
    // 资产名称输入框背景
    private let nameInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 资产类别选择器
    private let categorySegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["电子产品", "家具家电", "服装鞋帽", "交通工具", "其他物品"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 资产价值输入框
    private let valueTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "资产价值"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = .systemGray
        textField.keyboardType = .decimalPad
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        return textField
    }()
    
    // 资产价值输入框背景
    private let valueInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
    }()
    
    // 购买日期选择器
    private let purchaseDatePicker: UIDatePicker = {
        let datePicker = UIDatePicker()
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.locale = Locale(identifier: "zh_CN")
        return datePicker
    }()
    
    // 资产状态选择器
    private let statusSegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["良好", "一般", "较差", "损坏"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 资产描述输入框
    private let descriptionTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "资产描述（可选）"
        textField.font = UIFont.systemFont(ofSize: 16)
        textField.textColor = .systemGray
        textField.leftView = UIView(frame: CGRect(x: 0, y: 0, width: 12, height: 0))
        textField.leftViewMode = .always
        return textField
    }()
    
    // 资产描述输入框背景
    private let descriptionInputBackgroundView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 8
        return view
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
    
    // 要编辑的资产
    var assetToEdit: Asset?
    
    // 代理
    weak var delegate: AssetViewController?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = assetToEdit == nil ? "添加资产" : "编辑资产"
        
        // 添加子视图
        setupUI()
        
        // 添加保存按钮事件
        saveButton.addTarget(self, action: #selector(saveButtonTapped), for: .touchUpInside)
        
        // 如果是编辑模式，加载资产数据
        if let asset = assetToEdit {
            loadAssetData(asset: asset)
        }
    }
    
    // 设置UI
    private func setupUI() {
        // 添加资产名称输入框背景
        view.addSubview(nameInputBackgroundView)
        nameInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产名称输入框
        nameInputBackgroundView.addSubview(nameTextField)
        nameTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产类别选择器
        view.addSubview(categorySegmentControl)
        categorySegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产价值输入框背景
        view.addSubview(valueInputBackgroundView)
        valueInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产价值输入框
        valueInputBackgroundView.addSubview(valueTextField)
        valueTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加购买日期选择器
        view.addSubview(purchaseDatePicker)
        purchaseDatePicker.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产状态选择器
        view.addSubview(statusSegmentControl)
        statusSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产描述输入框背景
        view.addSubview(descriptionInputBackgroundView)
        descriptionInputBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加资产描述输入框
        descriptionInputBackgroundView.addSubview(descriptionTextField)
        descriptionTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加保存按钮
        view.addSubview(saveButton)
        saveButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 资产名称输入框背景约束
            nameInputBackgroundView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            nameInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            nameInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            nameInputBackgroundView.heightAnchor.constraint(equalToConstant: 48),
            
            // 资产名称输入框约束
            nameTextField.centerXAnchor.constraint(equalTo: nameInputBackgroundView.centerXAnchor),
            nameTextField.centerYAnchor.constraint(equalTo: nameInputBackgroundView.centerYAnchor),
            nameTextField.leadingAnchor.constraint(equalTo: nameInputBackgroundView.leadingAnchor, constant: 12),
            nameTextField.trailingAnchor.constraint(equalTo: nameInputBackgroundView.trailingAnchor, constant: -12),
            
            // 资产类别选择器约束
            categorySegmentControl.topAnchor.constraint(equalTo: nameInputBackgroundView.bottomAnchor, constant: 16),
            categorySegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            categorySegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 资产价值输入框背景约束
            valueInputBackgroundView.topAnchor.constraint(equalTo: categorySegmentControl.bottomAnchor, constant: 16),
            valueInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            valueInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            valueInputBackgroundView.heightAnchor.constraint(equalToConstant: 48),
            
            // 资产价值输入框约束
            valueTextField.centerXAnchor.constraint(equalTo: valueInputBackgroundView.centerXAnchor),
            valueTextField.centerYAnchor.constraint(equalTo: valueInputBackgroundView.centerYAnchor),
            valueTextField.leadingAnchor.constraint(equalTo: valueInputBackgroundView.leadingAnchor, constant: 12),
            valueTextField.trailingAnchor.constraint(equalTo: valueInputBackgroundView.trailingAnchor, constant: -12),
            
            // 购买日期选择器约束
            purchaseDatePicker.topAnchor.constraint(equalTo: valueInputBackgroundView.bottomAnchor, constant: 16),
            purchaseDatePicker.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            purchaseDatePicker.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            purchaseDatePicker.heightAnchor.constraint(equalToConstant: 150),
            
            // 资产状态选择器约束
            statusSegmentControl.topAnchor.constraint(equalTo: purchaseDatePicker.bottomAnchor, constant: 16),
            statusSegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statusSegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 资产描述输入框背景约束
            descriptionInputBackgroundView.topAnchor.constraint(equalTo: statusSegmentControl.bottomAnchor, constant: 16),
            descriptionInputBackgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            descriptionInputBackgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            descriptionInputBackgroundView.heightAnchor.constraint(equalToConstant: 48),
            
            // 资产描述输入框约束
            descriptionTextField.centerXAnchor.constraint(equalTo: descriptionInputBackgroundView.centerXAnchor),
            descriptionTextField.centerYAnchor.constraint(equalTo: descriptionInputBackgroundView.centerYAnchor),
            descriptionTextField.leadingAnchor.constraint(equalTo: descriptionInputBackgroundView.leadingAnchor, constant: 12),
            descriptionTextField.trailingAnchor.constraint(equalTo: descriptionInputBackgroundView.trailingAnchor, constant: -12),
            
            // 保存按钮约束
            saveButton.topAnchor.constraint(equalTo: descriptionInputBackgroundView.bottomAnchor, constant: 24),
            saveButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            saveButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            saveButton.heightAnchor.constraint(equalToConstant: 48)
        ])
    }
    
    // 加载资产数据
    private func loadAssetData(asset: Asset) {
        nameTextField.text = asset.name
        
        // 设置资产类别
        switch asset.category {
        case "电子产品":
            categorySegmentControl.selectedSegmentIndex = 0
        case "家具家电":
            categorySegmentControl.selectedSegmentIndex = 1
        case "服装鞋帽":
            categorySegmentControl.selectedSegmentIndex = 2
        case "交通工具":
            categorySegmentControl.selectedSegmentIndex = 3
        default:
            categorySegmentControl.selectedSegmentIndex = 4
        }
        
        valueTextField.text = String(format: "%.2f", asset.value)
        purchaseDatePicker.date = asset.purchaseDate
        
        // 设置资产状态
        switch asset.status {
        case .good:
            statusSegmentControl.selectedSegmentIndex = 0
        case .normal:
            statusSegmentControl.selectedSegmentIndex = 1
        case .poor:
            statusSegmentControl.selectedSegmentIndex = 2
        case .broken:
            statusSegmentControl.selectedSegmentIndex = 3
        }
        
        descriptionTextField.text = asset.description
    }
    
    // 保存按钮点击事件
    @objc private func saveButtonTapped() {
        // 验证输入
        guard let name = nameTextField.text, !name.isEmpty else {
            showAlert(title: "错误", message: "请输入资产名称")
            return
        }
        
        guard let valueText = valueTextField.text, let value = Double(valueText), value > 0 else {
            showAlert(title: "错误", message: "请输入有效的资产价值")
            return
        }
        
        // 获取资产类别
        let categories = ["电子产品", "家具家电", "服装鞋帽", "交通工具", "其他物品"]
        let category = categories[categorySegmentControl.selectedSegmentIndex]
        
        // 获取购买日期
        let purchaseDate = purchaseDatePicker.date
        
        // 获取资产状态
        let status: AssetStatus
        switch statusSegmentControl.selectedSegmentIndex {
        case 0:
            status = .good
        case 1:
            status = .normal
        case 2:
            status = .poor
        case 3:
            status = .broken
        default:
            status = .good
        }
        
        // 获取资产描述
        let description = descriptionTextField.text
        
        if let asset = assetToEdit {
            // 编辑模式
            let updatedAsset = Asset(
                id: asset.id,
                userId: asset.userId,
                name: name,
                category: category,
                value: value,
                purchaseDate: purchaseDate,
                status: status,
                description: description,
                imageUrl: asset.imageUrl
            )
            
            // 更新数据库
            DatabaseManager.shared.updateAsset(asset: updatedAsset)
            
            // 更新CoreData
            CoreDataManager.shared.updateAsset(asset: updatedAsset)
        } else {
            // 添加模式
            let newAsset = Asset(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                name: name,
                category: category,
                value: value,
                purchaseDate: purchaseDate,
                status: status,
                description: description,
                imageUrl: nil
            )
            
            // 保存到数据库
            DatabaseManager.shared.insertAsset(asset: newAsset)
            
            // 保存到CoreData
            CoreDataManager.shared.saveAsset(asset: newAsset)
        }
        
        // 显示成功提示
        showAlert(title: "成功", message: assetToEdit == nil ? "资产添加成功" : "资产更新成功") {
            // 返回上一页
            self.navigationController?.popViewController(animated: true)
            
            // 刷新资产列表
            self.delegate?.loadAssets()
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
extension AssetViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return assets.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AssetCell", for: indexPath) as! AssetCell
        cell.configure(with: assets[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // 取消选中状态
        tableView.deselectRow(at: indexPath, animated: true)
        
        // 显示资产详情
        showAssetDetail(asset: assets[indexPath.row])
    }
    
    // 支持左滑删除
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] (action, view, completionHandler) in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showDeleteConfirmation(asset: self.assets[indexPath.row])
            
            completionHandler(true)
        }
        
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        return configuration
    }
}