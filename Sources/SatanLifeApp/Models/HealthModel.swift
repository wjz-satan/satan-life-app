import Foundation

// 健康数据类型枚举
enum HealthDataType: String {
    case weight = "weight" // 体重
    case height = "height" // 身高
    case bloodPressure = "blood_pressure" // 血压
    case heartRate = "heart_rate" // 心率
    case bloodSugar = "blood_sugar" // 血糖
    case bodyTemperature = "body_temperature" // 体温
    case sleep = "sleep" // 睡眠
    case steps = "steps" // 步数
    case exercise = "exercise" // 运动
    case diet = "diet" // 饮食
    
    // 获取健康数据类型描述
    func description() -> String {
        switch self {
        case .weight:
            return "体重"
        case .height:
            return "身高"
        case .bloodPressure:
            return "血压"
        case .heartRate:
            return "心率"
        case .bloodSugar:
            return "血糖"
        case .bodyTemperature:
            return "体温"
        case .sleep:
            return "睡眠"
        case .steps:
            return "步数"
        case .exercise:
            return "运动"
        case .diet:
            return "饮食"
        }
    }
    
    // 获取默认单位
    func defaultUnit() -> String {
        switch self {
        case .weight:
            return "kg"
        case .height:
            return "cm"
        case .bloodPressure:
            return "mmHg"
        case .heartRate:
            return "bpm"
        case .bloodSugar:
            return "mmol/L"
        case .bodyTemperature:
            return "°C"
        case .sleep:
            return "小时"
        case .steps:
            return "步"
        case .exercise:
            return "分钟"
        case .diet:
            return "kcal"
        }
    }
}

// 健康数据模型类，继承自基础模型类
class HealthData: BaseModel {
    // 健康数据特有字段
    var userId: Int64?
    var type: String?
    var value: String?
    var unit: String?
    var date: String?
    var notes: String?
    
    // 自定义CodingKeys以匹配后端字段命名
    enum CodingKeys: String, CodingKey {
        case userId
        case type
        case value
        case unit
        case date
        case notes
    }
    
    // 从字典初始化
    override init?(from dictionary: [String: Any]) {
        super.init(from: dictionary)
        
        // 解析健康数据特有字段
        self.userId = dictionary["userId"] as? Int64 ?? (dictionary["userId"] as? Int).flatMap { Int64($0) }
        self.type = dictionary["type"] as? String
        self.value = dictionary["value"] as? String
        self.unit = dictionary["unit"] as? String
        self.date = dictionary["date"] as? String
        self.notes = dictionary["notes"] as? String
    }
    
    // 转换为字典
    override func toDictionary() -> [String: Any] {
        var dictionary = super.toDictionary()
        
        if let userId = userId {
            dictionary["userId"] = userId
        }
        if let type = type {
            dictionary["type"] = type
        }
        if let value = value {
            dictionary["value"] = value
        }
        if let unit = unit {
            dictionary["unit"] = unit
        }
        if let date = date {
            dictionary["date"] = date
        }
        if let notes = notes {
            dictionary["notes"] = notes
        }
        
        return dictionary
    }
    
    // 获取健康数据类型枚举
    func healthDataType() -> HealthDataType? {
        guard let type = type else {
            return nil
        }
        return HealthDataType(rawValue: type)
    }
    
    // 获取健康数据类型描述
    func typeDescription() -> String {
        guard let type = healthDataType() else {
            return "未知"
        }
        return type.description()
    }
    
    // 获取格式化的值字符串
    func formattedValue() -> String {
        guard let value = value else {
            return "0"
        }
        
        if let unit = unit, !unit.isEmpty {
            return "\(value) \(unit)"
        } else if let type = healthDataType() {
            return "\(value) \(type.defaultUnit())"
        }
        
        return value
    }
    
    // 获取日期对象
    func dateObject() -> Date? {
        return date?.toDate()
    }
    
    // 获取数值形式的值
    func numericValue() -> Double? {
        return Double(value ?? "")
    }
    
    // 验证健康数据是否有效
    func isValid() -> Bool {
        guard let userId = userId, userId > 0, 
              let type = type, !type.isEmpty, 
              let value = value, !value.isEmpty, 
              let date = date, !date.isEmpty else {
            return false
        }
        return true
    }
    
    // 复制健康数据
    func copy() -> HealthData {
        let copy = HealthData()
        
        // 复制基础字段
        copy.id = self.id
        copy.createTime = self.createTime
        copy.updateTime = self.updateTime
        copy.createBy = self.createBy
        copy.updateBy = self.updateBy
        copy.deleted = self.deleted
        copy.tenantId = self.tenantId
        
        // 复制健康数据特有字段
        copy.userId = self.userId
        copy.type = self.type
        copy.value = self.value
        copy.unit = self.unit
        copy.date = self.date
        copy.notes = self.notes
        
        return copy
    }
    
    // 比较两个健康数据是否相等
    override func isEqual(to model: BaseModel?) -> Bool {
        guard let healthModel = model as? HealthData else {
            return false
        }
        
        // 先比较id
        if !super.isEqual(to: model) {
            return false
        }
        
        // 比较其他重要字段
        return self.type == healthModel.type &&
               self.value == healthModel.value &&
               self.date == healthModel.date
    }
}

// 血压数据模型（特殊的健康数据）
class BloodPressureData {
    var systolic: Double? // 收缩压
    var diastolic: Double? // 舒张压
    var unit: String = "mmHg"
    
    // 从字符串解析血压数据（格式："收缩压/舒张压"）
    init?(from valueString: String) {
        let components = valueString.split(separator: "/")
        if components.count == 2 {
            self.systolic = Double(components[0].trimmingCharacters(in: .whitespaces))
            self.diastolic = Double(components[1].trimmingCharacters(in: .whitespaces))
        } else {
            return nil
        }
    }
    
    // 构造函数
    init(systolic: Double, diastolic: Double) {
        self.systolic = systolic
        self.diastolic = diastolic
    }
    
    // 转换为字符串
    func toString() -> String {
        guard let systolic = systolic, let diastolic = diastolic else {
            return ""
        }
        return "\(systolic)/\(diastolic)"
    }
    
    // 获取血压状态
    func status() -> String {
        guard let systolic = systolic, let diastolic = diastolic else {
            return "未知"
        }
        
        if systolic < 120 && diastolic < 80 {
            return "正常"
        } else if systolic < 140 && diastolic < 90 {
            return "高血压前期"
        } else if systolic < 160 && diastolic < 100 {
            return "高血压1级"
        } else if systolic < 180 && diastolic < 110 {
            return "高血压2级"
        } else {
            return "高血压3级"
        }
    }
    
    // 验证血压数据是否有效
    func isValid() -> Bool {
        guard let systolic = systolic, let diastolic = diastolic else {
            return false
        }
        return systolic > 0 && diastolic > 0 && systolic > diastolic
    }
}

// 睡眠数据模型（特殊的健康数据）
class SleepData {
    var duration: Double? // 睡眠时长（小时）
    var deepSleep: Double? // 深度睡眠时长（小时）
    var lightSleep: Double? // 浅度睡眠时长（小时）
    var startTime: Date? // 入睡时间
    var endTime: Date? // 起床时间
    
    // 从字符串解析睡眠数据（格式："总时长,深度睡眠,浅度睡眠"）
    init?(from valueString: String) {
        let components = valueString.split(separator: ",")
        if components.count >= 1 {
            self.duration = Double(components[0].trimmingCharacters(in: .whitespaces))
            if components.count >= 2 {
                self.deepSleep = Double(components[1].trimmingCharacters(in: .whitespaces))
            }
            if components.count >= 3 {
                self.lightSleep = Double(components[2].trimmingCharacters(in: .whitespaces))
            }
        } else {
            return nil
        }
    }
    
    // 构造函数
    init(duration: Double, deepSleep: Double? = nil, lightSleep: Double? = nil) {
        self.duration = duration
        self.deepSleep = deepSleep
        self.lightSleep = lightSleep
    }
    
    // 转换为字符串
    func toString() -> String {
        guard let duration = duration else {
            return ""
        }
        
        var result = "\(duration)"
        if let deepSleep = deepSleep {
            result += ",\(deepSleep)"
            if let lightSleep = lightSleep {
                result += ",\(lightSleep)"
            }
        }
        
        return result
    }
    
    // 获取睡眠质量评估
    func quality() -> String {
        guard let duration = duration else {
            return "未知"
        }
        
        if duration < 6 {
            return "睡眠不足"
        } else if duration < 8 {
            return "良好"
        } else if duration <= 9 {
            return "优质"
        } else {
            return "睡眠过多"
        }
    }
    
    // 验证睡眠数据是否有效
    func isValid() -> Bool {
        guard let duration = duration else {
            return false
        }
        return duration > 0
    }
}