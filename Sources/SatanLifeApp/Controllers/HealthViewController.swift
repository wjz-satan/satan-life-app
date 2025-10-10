import UIKit
import HealthKit

class HealthViewController: UIViewController {
    // 健康数据类型选择器
    private let dataTypeSegmentControl: UISegmentedControl = {
        let control = UISegmentedControl(items: ["步数", "睡眠", "血压", "体重", "心率"])
        control.selectedSegmentIndex = 0
        control.tintColor = .systemBlue
        return control
    }()
    
    // 数据图表视图
    private let chartView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 4
        return view
    }()
    
    // 图表标题
    private let chartTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "最近7天步数"
        label.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        label.textColor = .systemBlue
        return label
    }()
    
    // 当前数据显示
    private let currentDataLabel: UILabel = {
        let label = UILabel()
        label.text = "0步"
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textColor = .systemBlue
        label.textAlignment = .center
        return label
    }()
    
    // 数据输入按钮
    private let inputButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("添加记录", for: .normal)
        button.setTitleColor(.white, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        button.backgroundColor = .systemBlue
        button.layer.cornerRadius = 8
        return button
    }()
    
    // 健康数据记录列表
    private let healthDataTableView: UITableView = {
        let tableView = UITableView()
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        return tableView
    }()
    
    // 健康数据类型
    enum DataType: Int {
        case steps = 0
        case sleep
        case bloodPressure
        case weight
        case heartRate
    }
    
    // 当前选择的数据类型
    private var currentDataType: DataType = .steps
    
    // 健康数据记录
    private var healthDataRecords: [HealthData] = [
        // 模拟数据
        HealthData(id: "1", userId: "user1", type: .steps, value: "5200", date: Date()),
        HealthData(id: "2", userId: "user1", type: .steps, value: "6800", date: Date().addingTimeInterval(-86400)),
        HealthData(id: "3", userId: "user1", type: .steps, value: "4500", date: Date().addingTimeInterval(-172800))
    ]
    
    // HealthKit健康管理器
    private let healthStore = HKHealthStore()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 设置导航栏标题
        title = "健康管理"
        
        // 添加子视图
        setupUI()
        
        // 设置表格视图代理和数据源
        healthDataTableView.delegate = self
        healthDataTableView.dataSource = self
        healthDataTableView.register(HealthDataCell.self, forCellReuseIdentifier: "HealthDataCell")
        
        // 添加数据类型选择器事件
        dataTypeSegmentControl.addTarget(self, action: #selector(dataTypeSegmentControlValueChanged), for: .valueChanged)
        
        // 添加数据输入按钮事件
        inputButton.addTarget(self, action: #selector(inputButtonTapped), for: .touchUpInside)
        
        // 请求健康数据权限
        requestHealthDataPermission()
        
        // 加载健康数据
        loadHealthData()
        
        // 绘制图表
        drawChart()
    }
    
    // 设置UI
    private func setupUI() {
        // 添加健康数据类型选择器
        view.addSubview(dataTypeSegmentControl)
        dataTypeSegmentControl.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加数据图表视图
        view.addSubview(chartView)
        chartView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加图表标题
        chartView.addSubview(chartTitleLabel)
        chartTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加当前数据显示
        chartView.addSubview(currentDataLabel)
        currentDataLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加数据输入按钮
        view.addSubview(inputButton)
        inputButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加健康数据记录列表
        view.addSubview(healthDataTableView)
        healthDataTableView.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 健康数据类型选择器约束
            dataTypeSegmentControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            dataTypeSegmentControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            dataTypeSegmentControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            
            // 数据图表视图约束
            chartView.topAnchor.constraint(equalTo: dataTypeSegmentControl.bottomAnchor, constant: 20),
            chartView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            chartView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            chartView.heightAnchor.constraint(equalToConstant: 200),
            
            // 图表标题约束
            chartTitleLabel.topAnchor.constraint(equalTo: chartView.topAnchor, constant: 16),
            chartTitleLabel.leadingAnchor.constraint(equalTo: chartView.leadingAnchor, constant: 16),
            
            // 当前数据显示约束
            currentDataLabel.centerXAnchor.constraint(equalTo: chartView.centerXAnchor),
            currentDataLabel.centerYAnchor.constraint(equalTo: chartView.centerYAnchor),
            
            // 数据输入按钮约束
            inputButton.topAnchor.constraint(equalTo: chartView.bottomAnchor, constant: 20),
            inputButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            inputButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            inputButton.heightAnchor.constraint(equalToConstant: 48),
            
            // 健康数据记录列表约束
            healthDataTableView.topAnchor.constraint(equalTo: inputButton.bottomAnchor, constant: 20),
            healthDataTableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            healthDataTableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            healthDataTableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    // 数据类型选择器值改变事件
    @objc private func dataTypeSegmentControlValueChanged(_ sender: UISegmentedControl) {
        // 更新当前选择的数据类型
        guard let dataType = DataType(rawValue: sender.selectedSegmentIndex) else {
            return
        }
        
        currentDataType = dataType
        
        // 更新图表标题
        updateChartTitle()
        
        // 加载健康数据
        loadHealthData()
        
        // 绘制图表
        drawChart()
    }
    
    // 数据输入按钮点击事件
    @objc private func inputButtonTapped() {
        // 根据当前数据类型显示不同的输入界面
        switch currentDataType {
        case .steps:
            showStepsInputAlert()
        case .sleep:
            showSleepInputAlert()
        case .bloodPressure:
            showBloodPressureInputAlert()
        case .weight:
            showWeightInputAlert()
        case .heartRate:
            showHeartRateInputAlert()
        }
    }
    
    // 请求健康数据权限
    private func requestHealthDataPermission() {
        // 检查设备是否支持HealthKit
        if HKHealthStore.isHealthDataAvailable() {
            // 定义需要读取的数据类型
            let readTypes: Set<HKObjectType> = [
                HKObjectType.quantityType(forIdentifier: .stepCount)!, // 步数
                HKObjectType.quantityType(forIdentifier: .heartRate)!, // 心率
                HKObjectType.quantityType(forIdentifier: .bodyMass)!, // 体重
                HKObjectType.categoryType(forIdentifier: .sleepAnalysis)! // 睡眠
            ]
            
            // 请求权限
            healthStore.requestAuthorization(toShare: nil, read: readTypes) { (success, error) in
                if success {
                    print("健康数据权限请求成功")
                } else {
                    print("健康数据权限请求失败: \(error?.localizedDescription ?? "未知错误")")
                }
            }
        }
    }
    
    // 加载健康数据
    private func loadHealthData() {
        // 从数据库加载数据
        healthDataRecords = DatabaseManager.shared.getHealthData(type: currentDataType)
        
        // 如果数据库为空，使用模拟数据
        if healthDataRecords.isEmpty {
            loadMockData()
        }
        
        // 按日期排序（最新的在前）
        healthDataRecords.sort { $0.date > $1.date }
        
        // 更新当前数据显示
        updateCurrentDataDisplay()
        
        // 刷新表格视图
        healthDataTableView.reloadData()
    }
    
    // 加载模拟数据
    private func loadMockData() {
        let today = Date()
        
        switch currentDataType {
        case .steps:
            healthDataRecords = [
                HealthData(id: "1", userId: "user1", type: .steps, value: "5200", date: today),
                HealthData(id: "2", userId: "user1", type: .steps, value: "6800", date: today.addingTimeInterval(-86400)),
                HealthData(id: "3", userId: "user1", type: .steps, value: "4500", date: today.addingTimeInterval(-172800)),
                HealthData(id: "4", userId: "user1", type: .steps, value: "7200", date: today.addingTimeInterval(-259200)),
                HealthData(id: "5", userId: "user1", type: .steps, value: "3800", date: today.addingTimeInterval(-345600)),
                HealthData(id: "6", userId: "user1", type: .steps, value: "8500", date: today.addingTimeInterval(-432000)),
                HealthData(id: "7", userId: "user1", type: .steps, value: "6100", date: today.addingTimeInterval(-518400))
            ]
        case .sleep:
            healthDataRecords = [
                HealthData(id: "1", userId: "user1", type: .sleep, value: "8.5", date: today),
                HealthData(id: "2", userId: "user1", type: .sleep, value: "7.2", date: today.addingTimeInterval(-86400)),
                HealthData(id: "3", userId: "user1", type: .sleep, value: "6.8", date: today.addingTimeInterval(-172800))
            ]
        case .bloodPressure:
            healthDataRecords = [
                HealthData(id: "1", userId: "user1", type: .bloodPressure, value: "120/80", date: today),
                HealthData(id: "2", userId: "user1", type: .bloodPressure, value: "125/85", date: today.addingTimeInterval(-86400)),
                HealthData(id: "3", userId: "user1", type: .bloodPressure, value: "118/78", date: today.addingTimeInterval(-172800))
            ]
        case .weight:
            healthDataRecords = [
                HealthData(id: "1", userId: "user1", type: .weight, value: "65.5", date: today),
                HealthData(id: "2", userId: "user1", type: .weight, value: "66.0", date: today.addingTimeInterval(-86400)),
                HealthData(id: "3", userId: "user1", type: .weight, value: "65.8", date: today.addingTimeInterval(-172800))
            ]
        case .heartRate:
            healthDataRecords = [
                HealthData(id: "1", userId: "user1", type: .heartRate, value: "72", date: today),
                HealthData(id: "2", userId: "user1", type: .heartRate, value: "78", date: today.addingTimeInterval(-86400)),
                HealthData(id: "3", userId: "user1", type: .heartRate, value: "68", date: today.addingTimeInterval(-172800))
            ]
        }
    }
    
    // 更新图表标题
    private func updateChartTitle() {
        switch currentDataType {
        case .steps:
            chartTitleLabel.text = "最近7天步数"
        case .sleep:
            chartTitleLabel.text = "最近7天睡眠"
        case .bloodPressure:
            chartTitleLabel.text = "最近7天血压"
        case .weight:
            chartTitleLabel.text = "最近7天体重"
        case .heartRate:
            chartTitleLabel.text = "最近7天心率"
        }
    }
    
    // 更新当前数据显示
    private func updateCurrentDataDisplay() {
        if let latestRecord = healthDataRecords.first {
            switch currentDataType {
            case .steps:
                currentDataLabel.text = "\(latestRecord.value)步"
            case .sleep:
                currentDataLabel.text = "\(latestRecord.value)小时"
            case .bloodPressure:
                currentDataLabel.text = "\(latestRecord.value) mmHg"
            case .weight:
                currentDataLabel.text = "\(latestRecord.value) kg"
            case .heartRate:
                currentDataLabel.text = "\(latestRecord.value) BPM"
            }
        } else {
            // 如果没有数据，显示默认值
            switch currentDataType {
            case .steps:
                currentDataLabel.text = "0步"
            case .sleep:
                currentDataLabel.text = "0小时"
            case .bloodPressure:
                currentDataLabel.text = "0/0 mmHg"
            case .weight:
                currentDataLabel.text = "0 kg"
            case .heartRate:
                currentDataLabel.text = "0 BPM"
            }
        }
    }
    
    // 绘制图表
    private func drawChart() {
        // 清除之前的图表
        for subview in chartView.subviews {
            if subview is UIView && subview != chartTitleLabel && subview != currentDataLabel {
                subview.removeFromSuperview()
            }
        }
        
        // 获取最近7天的数据
        let last7DaysData = getLast7DaysData()
        
        // 计算图表区域
        let chartWidth = chartView.frame.width - 32
        let chartHeight = chartView.frame.height - 80
        let chartOriginX = 16.0
        let chartOriginY = 40.0
        
        // 绘制坐标轴
        let xAxis = UIView(frame: CGRect(x: chartOriginX, y: chartOriginY + chartHeight, width: chartWidth, height: 1))
        xAxis.backgroundColor = .systemGray3
        chartView.addSubview(xAxis)
        
        let yAxis = UIView(frame: CGRect(x: chartOriginX, y: chartOriginY, width: 1, height: chartHeight))
        yAxis.backgroundColor = .systemGray3
        chartView.addSubview(yAxis)
        
        // 如果没有数据，不绘制图表
        if last7DaysData.isEmpty {
            return
        }
        
        // 计算最大值
        let maxValue = calculateMaxValue(data: last7DaysData)
        
        // 绘制柱状图或折线图
        let barWidth = (chartWidth - 60) / 7 // 7天，左右各留一些空间
        let gap = (chartWidth - 7 * barWidth) / 8 // 间距
        
        for (index, data) in last7DaysData.enumerated() {
            // 计算高度
            var valueHeight = 0.0
            if let value = Double(data.value) {
                valueHeight = (value / maxValue) * chartHeight
            }
            
            // 绘制柱子
            let barView = UIView(frame: CGRect(x: chartOriginX + gap + CGFloat(index) * (barWidth + gap), y: chartOriginY + chartHeight - CGFloat(valueHeight), width: barWidth, height: CGFloat(valueHeight)))
            barView.backgroundColor = .systemBlue
            barView.layer.cornerRadius = 4
            chartView.addSubview(barView)
            
            // 添加数值标签
            let valueLabel = UILabel(frame: CGRect(x: barView.frame.origin.x, y: barView.frame.origin.y - 20, width: barWidth, height: 20))
            valueLabel.text = data.value
            valueLabel.font = UIFont.systemFont(ofSize: 12)
            valueLabel.textColor = .systemGray
            valueLabel.textAlignment = .center
            chartView.addSubview(valueLabel)
            
            // 添加日期标签
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MM/dd"
            let dateLabel = UILabel(frame: CGRect(x: barView.frame.origin.x, y: chartOriginY + chartHeight + 4, width: barWidth, height: 20))
            dateLabel.text = dateFormatter.string(from: data.date)
            dateLabel.font = UIFont.systemFont(ofSize: 12)
            dateLabel.textColor = .systemGray3
            dateLabel.textAlignment = .center
            chartView.addSubview(dateLabel)
        }
    }
    
    // 获取最近7天的数据
    private func getLast7DaysData() -> [HealthData] {
        var last7DaysData: [HealthData] = []
        let today = Calendar.current.startOfDay(for: Date())
        
        for i in 0..<7 {
            if let date = Calendar.current.date(byAdding: .day, value: -i, to: today) {
                // 查找当天的数据
                if let record = healthDataRecords.first(where: { Calendar.current.isDate($0.date, inSameDayAs: date) }) {
                    last7DaysData.append(record)
                } else {
                    // 如果没有当天的数据，添加一个空记录
                    let emptyRecord = HealthData(id: UUID().uuidString, userId: "user1", type: currentDataType, value: "0", date: date)
                    last7DaysData.append(emptyRecord)
                }
            }
        }
        
        // 反转数组，使最早的日期在前面
        return last7DaysData.reversed()
    }
    
    // 计算最大值
    private func calculateMaxValue(data: [HealthData]) -> Double {
        var maxValue = 100.0 // 默认最小值，避免除以0
        
        for record in data {
            if let value = Double(record.value) {
                if currentDataType == .bloodPressure {
                    // 对于血压，取收缩压的最大值
                    let components = record.value.components(separatedBy: "/")
                    if components.count == 2, let systolicPressure = Double(components[0]) {
                        maxValue = max(maxValue, systolicPressure)
                    }
                } else {
                    maxValue = max(maxValue, value)
                }
            }
        }
        
        // 增加10%的余量
        return maxValue * 1.1
    }
    
    // 显示步数输入弹窗
    private func showStepsInputAlert() {
        let alert = UIAlertController(title: "添加步数记录", message: "请输入今日步数", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "步数"
            textField.keyboardType = .numberPad
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
            guard let self = self, let stepsText = alert.textFields?.first?.text, let steps = Int(stepsText), steps > 0 else {
                self?.showAlert(title: "错误", message: "请输入有效的步数")
                return
            }
            
            // 创建健康数据记录
            let newRecord = HealthData(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                type: .steps,
                value: stepsText,
                date: Date()
            )
            
            // 保存健康数据记录
            self.saveHealthDataRecord(record: newRecord)
        })
        
        present(alert, animated: true, completion: nil)
    }
    
    // 显示睡眠输入弹窗
    private func showSleepInputAlert() {
        let alert = UIAlertController(title: "添加睡眠记录", message: "请输入今日睡眠时间（小时）", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "小时"
            textField.keyboardType = .decimalPad
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
            guard let self = self, let sleepText = alert.textFields?.first?.text, let sleepHours = Double(sleepText), sleepHours > 0 else {
                self?.showAlert(title: "错误", message: "请输入有效的睡眠时间")
                return
            }
            
            // 创建健康数据记录
            let newRecord = HealthData(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                type: .sleep,
                value: String(format: "%.1f", sleepHours),
                date: Date()
            )
            
            // 保存健康数据记录
            self.saveHealthDataRecord(record: newRecord)
        })
        
        present(alert, animated: true, completion: nil)
    }
    
    // 显示血压输入弹窗
    private func showBloodPressureInputAlert() {
        let alert = UIAlertController(title: "添加血压记录", message: "请输入血压值（如：120/80）", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "血压值"
            textField.keyboardType = .numbersAndPunctuation
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
            guard let self = self, let bloodPressureText = alert.textFields?.first?.text, !bloodPressureText.isEmpty else {
                self?.showAlert(title: "错误", message: "请输入有效的血压值")
                return
            }
            
            // 验证血压格式
            let components = bloodPressureText.components(separatedBy: "/")
            if components.count != 2, let systolicPressure = Int(components[0]), let diastolicPressure = Int(components[1]), systolicPressure > 0, diastolicPressure > 0 {
                self?.showAlert(title: "错误", message: "请输入有效的血压值格式（如：120/80）")
                return
            }
            
            // 创建健康数据记录
            let newRecord = HealthData(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                type: .bloodPressure,
                value: bloodPressureText,
                date: Date()
            )
            
            // 保存健康数据记录
            self.saveHealthDataRecord(record: newRecord)
        })
        
        present(alert, animated: true, completion: nil)
    }
    
    // 显示体重输入弹窗
    private func showWeightInputAlert() {
        let alert = UIAlertController(title: "添加体重记录", message: "请输入今日体重（kg）", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "体重"
            textField.keyboardType = .decimalPad
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
            guard let self = self, let weightText = alert.textFields?.first?.text, let weight = Double(weightText), weight > 0 else {
                self?.showAlert(title: "错误", message: "请输入有效的体重")
                return
            }
            
            // 创建健康数据记录
            let newRecord = HealthData(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                type: .weight,
                value: String(format: "%.1f", weight),
                date: Date()
            )
            
            // 保存健康数据记录
            self.saveHealthDataRecord(record: newRecord)
        })
        
        present(alert, animated: true, completion: nil)
    }
    
    // 显示心率输入弹窗
    private func showHeartRateInputAlert() {
        let alert = UIAlertController(title: "添加心率记录", message: "请输入今日心率（BPM）", preferredStyle: .alert)
        
        alert.addTextField { textField in
            textField.placeholder = "心率"
            textField.keyboardType = .numberPad
        }
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        
        alert.addAction(UIAlertAction(title: "确定", style: .default) { [weak self] _ in
            guard let self = self, let heartRateText = alert.textFields?.first?.text, let heartRate = Int(heartRateText), heartRate > 0 else {
                self?.showAlert(title: "错误", message: "请输入有效的心率")
                return
            }
            
            // 创建健康数据记录
            let newRecord = HealthData(
                id: UUID().uuidString,
                userId: UserManager.shared.currentUser?.id ?? "",
                type: .heartRate,
                value: heartRateText,
                date: Date()
            )
            
            // 保存健康数据记录
            self.saveHealthDataRecord(record: newRecord)
        })
        
        present(alert, animated: true, completion: nil)
    }
    
    // 保存健康数据记录
    private func saveHealthDataRecord(record: HealthData) {
        // 添加到本地数组
        healthDataRecords.append(record)
        
        // 保存到DatabaseManager
        DatabaseManager.shared.insertHealthData(record: record)
        
        // 同步到CoreData
        CoreDataManager.shared.saveHealthData(record: record)
        
        // 更新UI
        loadHealthData()
        drawChart()
        
        // 显示成功提示
        showAlert(title: "成功", message: "健康记录已添加")
    }
    
    // 显示提示框
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default, handler: nil))
        present(alert, animated: true, completion: nil)
    }
}

// 健康数据单元格
class HealthDataCell: UITableViewCell {
    // 数据类型图标
    private let typeIconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .white
        return imageView
    }()
    
    // 数据类型图标背景
    private let typeIconBackgroundView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.layer.masksToBounds = true
        return view
    }()
    
    // 数据类型名称
    private let typeLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 15, weight: .medium)
        label.textColor = .systemGray
        return label
    }()
    
    // 数据值
    private let valueLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.textColor = .systemBlue
        label.textAlignment = .right
        return label
    }()
    
    // 日期
    private let dateLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGray3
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
        
        // 添加数据类型图标背景
        contentView.addSubview(typeIconBackgroundView)
        typeIconBackgroundView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加数据类型图标
        typeIconBackgroundView.addSubview(typeIconView)
        typeIconView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加数据类型名称
        contentView.addSubview(typeLabel)
        typeLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加数据值
        contentView.addSubview(valueLabel)
        valueLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加日期
        contentView.addSubview(dateLabel)
        dateLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 数据类型图标背景约束
            typeIconBackgroundView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            typeIconBackgroundView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            typeIconBackgroundView.widthAnchor.constraint(equalToConstant: 40),
            typeIconBackgroundView.heightAnchor.constraint(equalToConstant: 40),
            
            // 数据类型图标约束
            typeIconView.centerXAnchor.constraint(equalTo: typeIconBackgroundView.centerXAnchor),
            typeIconView.centerYAnchor.constraint(equalTo: typeIconBackgroundView.centerYAnchor),
            typeIconView.widthAnchor.constraint(equalToConstant: 20),
            typeIconView.heightAnchor.constraint(equalToConstant: 20),
            
            // 数据类型名称约束
            typeLabel.leadingAnchor.constraint(equalTo: typeIconBackgroundView.trailingAnchor, constant: 12),
            typeLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            
            // 日期约束
            dateLabel.leadingAnchor.constraint(equalTo: typeIconBackgroundView.trailingAnchor, constant: 12),
            dateLabel.topAnchor.constraint(equalTo: typeLabel.bottomAnchor, constant: 4),
            dateLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12),
            
            // 数据值约束
            valueLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            valueLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            valueLabel.leadingAnchor.constraint(equalTo: contentView.centerXAnchor)
        ])
    }
    
    // 配置单元格
    func configure(with record: HealthData) {
        // 设置数据类型信息
        switch record.type {
        case .steps:
            typeLabel.text = "步数"
            typeIconView.image = UIImage(systemName: "figure.walk")
            typeIconBackgroundView.backgroundColor = .systemGreen
            valueLabel.text = "\(record.value)步"
        case .sleep:
            typeLabel.text = "睡眠"
            typeIconView.image = UIImage(systemName: "moon.fill")
            typeIconBackgroundView.backgroundColor = .systemPurple
            valueLabel.text = "\(record.value)小时"
        case .bloodPressure:
            typeLabel.text = "血压"
            typeIconView.image = UIImage(systemName: "heart.fill")
            typeIconBackgroundView.backgroundColor = .systemRed
            valueLabel.text = "\(record.value) mmHg"
        case .weight:
            typeLabel.text = "体重"
            typeIconView.image = UIImage(systemName: "scalemass.fill")
            typeIconBackgroundView.backgroundColor = .systemOrange
            valueLabel.text = "\(record.value) kg"
        case .heartRate:
            typeLabel.text = "心率"
            typeIconView.image = UIImage(systemName: "heart.text.square.fill")
            typeIconBackgroundView.backgroundColor = .systemPink
            valueLabel.text = "\(record.value) BPM"
        default:
            typeLabel.text = "其他"
            typeIconView.image = UIImage(systemName: "ellipsis")
            typeIconBackgroundView.backgroundColor = .systemGray
            valueLabel.text = record.value
        }
        
        // 设置日期
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM-dd HH:mm"
        dateLabel.text = dateFormatter.string(from: record.date)
    }
}

// UITableViewDelegate, UITableViewDataSource实现
extension HealthViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return healthDataRecords.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "HealthDataCell", for: indexPath) as! HealthDataCell
        cell.configure(with: healthDataRecords[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // 取消选中状态
        tableView.deselectRow(at: indexPath, animated: true)
        
        // 这里可以跳转到健康数据详情页面
    }
    
    // 支持左滑删除
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "删除") { [weak self] (action, view, completionHandler) in
            guard let self = self else { return }
            
            // 显示确认删除弹窗
            self.showAlert(title: "确认删除", message: "确定要删除这条健康记录吗？") {
                // 删除记录
                self.healthDataRecords.remove(at: indexPath.row)
                
                // 从数据库删除
                DatabaseManager.shared.deleteHealthData(id: self.healthDataRecords[indexPath.row].id)
                
                // 从CoreData删除
                CoreDataManager.shared.deleteHealthData(id: self.healthDataRecords[indexPath.row].id)
                
                // 更新表格视图
                tableView.deleteRows(at: [indexPath], with: .automatic)
            }
            
            completionHandler(true)
        }
        
        let configuration = UISwipeActionsConfiguration(actions: [deleteAction])
        return configuration
    }
}