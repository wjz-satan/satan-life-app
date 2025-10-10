import Foundation

// 提醒模型类，继承自基础模型类
class Reminder: BaseModel {
    // 提醒特有字段
    var userId: Int64?
    var title: String?
    var message: String?
    var reminderTime: String?
    var repeatType: Int? // 0: 不重复, 1: 每天, 2: 每周, 3: 每月, 4: 每年
    var isEnabled: Bool?
    
    // 自定义CodingKeys以匹配后端字段命名
    enum CodingKeys: String, CodingKey {
        case userId
        case title
        case message
        case reminderTime
        case repeatType
        case isEnabled
    }
    
    // 从字典初始化
    override init?(from dictionary: [String: Any]) {
        super.init(from: dictionary)
        
        // 解析提醒特有字段
        self.userId = dictionary["userId"] as? Int64 ?? (dictionary["userId"] as? Int).flatMap { Int64($0) }
        self.title = dictionary["title"] as? String
        self.message = dictionary["message"] as? String
        self.reminderTime = dictionary["reminderTime"] as? String
        self.repeatType = dictionary["repeatType"] as? Int
        
        // 解析isEnabled
        if let isEnabledInt = dictionary["isEnabled"] as? Int {
            self.isEnabled = isEnabledInt != 0
        } else if let isEnabledBool = dictionary["isEnabled"] as? Bool {
            self.isEnabled = isEnabledBool
        }
    }
    
    // 转换为字典
    override func toDictionary() -> [String: Any] {
        var dictionary = super.toDictionary()
        
        if let userId = userId {
            dictionary["userId"] = userId
        }
        if let title = title {
            dictionary["title"] = title
        }
        if let message = message {
            dictionary["message"] = message
        }
        if let reminderTime = reminderTime {
            dictionary["reminderTime"] = reminderTime
        }
        if let repeatType = repeatType {
            dictionary["repeatType"] = repeatType
        }
        if let isEnabled = isEnabled {
            dictionary["isEnabled"] = isEnabled ? 1 : 0
        }
        
        return dictionary
    }
    
    // 获取提醒时间日期对象
    func reminderTimeObject() -> Date? {
        return reminderTime?.toDate()
    }
    
    // 获取重复类型枚举
    func repeatTypeEnum() -> RepeatType? {
        guard let repeatType = repeatType else {
            return nil
        }
        return RepeatType(rawValue: repeatType)
    }
    
    // 获取重复类型描述
    func repeatTypeDescription() -> String {
        guard let repeatType = repeatTypeEnum() else {
            return "不重复"
        }
        return repeatType.description()
    }
    
    // 获取格式化的提醒时间字符串
    func formattedReminderTime() -> String {
        guard let reminderTime = reminderTimeObject() else {
            return ""
        }
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        return dateFormatter.string(from: reminderTime)
    }
    
    // 获取相对时间描述（如：今天 14:30，明天 09:00）
    func relativeTimeDescription() -> String {
        guard let reminderTime = reminderTimeObject() else {
            return ""
        }
        
        let now = Date()
        let calendar = Calendar.current
        
        // 检查是否是今天
        if calendar.isDateInToday(reminderTime) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "HH:mm"
            return "今天 \(dateFormatter.string(from: reminderTime))"
        }
        
        // 检查是否是明天
        if calendar.isDateInTomorrow(reminderTime) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "HH:mm"
            return "明天 \(dateFormatter.string(from: reminderTime))"
        }
        
        // 检查是否是本周内
        if let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now)),
           reminderTime >= startOfWeek && reminderTime < calendar.date(byAdding: .weekOfYear, value: 1, to: startOfWeek)! {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "EEEE HH:mm"
            dateFormatter.locale = Locale(identifier: "zh_CN")
            return dateFormatter.string(from: reminderTime)
        }
        
        // 检查是否是本月内
        if calendar.isDate(reminderTime, equalTo: now, toGranularity: .month) {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "MM月dd日 HH:mm"
            return dateFormatter.string(from: reminderTime)
        }
        
        // 其他情况
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm"
        return dateFormatter.string(from: reminderTime)
    }
    
    // 验证提醒是否有效
    func isValid() -> Bool {
        guard let userId = userId, userId > 0, 
              let title = title, !title.isEmpty, 
              let reminderTime = reminderTime, !reminderTime.isEmpty else {
            return false
        }
        
        // 验证提醒时间是否在当前时间之后
        if let reminderTimeDate = reminderTimeObject(), reminderTimeDate < Date() {
            // 如果是重复提醒，则允许过去的时间
            if let repeatType = repeatType, repeatType > 0 {
                return true
            }
            return false
        }
        
        return true
    }
    
    // 复制提醒
    func copy() -> Reminder {
        let copy = Reminder()
        
        // 复制基础字段
        copy.id = self.id
        copy.createTime = self.createTime
        copy.updateTime = self.updateTime
        copy.createBy = self.createBy
        copy.updateBy = self.updateBy
        copy.deleted = self.deleted
        copy.tenantId = self.tenantId
        
        // 复制提醒特有字段
        copy.userId = self.userId
        copy.title = self.title
        copy.message = self.message
        copy.reminderTime = self.reminderTime
        copy.repeatType = self.repeatType
        copy.isEnabled = self.isEnabled
        
        return copy
    }
    
    // 比较两个提醒是否相等
    override func isEqual(to model: BaseModel?) -> Bool {
        guard let reminderModel = model as? Reminder else {
            return false
        }
        
        // 先比较id
        if !super.isEqual(to: model) {
            return false
        }
        
        // 比较其他重要字段
        return self.title == reminderModel.title &&
               self.reminderTime == reminderModel.reminderTime &&
               self.repeatType == reminderModel.repeatType
    }
}