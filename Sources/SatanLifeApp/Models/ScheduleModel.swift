import Foundation

// 重复类型枚举
enum RepeatType: Int {
    case none = 0 // 不重复
    case daily = 1 // 每天
    case weekly = 2 // 每周
    case monthly = 3 // 每月
    case yearly = 4 // 每年
    
    // 获取重复类型描述
    func description() -> String {
        switch self {
        case .none:
            return "不重复"
        case .daily:
            return "每天"
        case .weekly:
            return "每周"
        case .monthly:
            return "每月"
        case .yearly:
            return "每年"
        }
    }
}

// 行程状态枚举
enum ScheduleStatus: Int {
    case notStarted = 0 // 未开始
    case inProgress = 1 // 进行中
    case completed = 2 // 已完成
    case canceled = 3 // 已取消
    
    // 获取行程状态描述
    func description() -> String {
        switch self {
        case .notStarted:
            return "未开始"
        case .inProgress:
            return "进行中"
        case .completed:
            return "已完成"
        case .canceled:
            return "已取消"
        }
    }
}

// 行程分类
struct ScheduleCategory {
    let id: String
    let name: String
    let color: String
    let icon: String
    
    // 预定义的行程分类
    static let categories = [
        ScheduleCategory(id: "work", name: "工作", color: "#007AFF", icon: "􀏛"),
        ScheduleCategory(id: "meeting", name: "会议", color: "#5856D6", icon: "􀌤"),
        ScheduleCategory(id: "study", name: "学习", color: "#34C759", icon: "􀙳"),
        ScheduleCategory(id: "appointment", name: "约会", color: "#FF2D55", icon: "􀄱"),
        ScheduleCategory(id: "travel", name: "旅行", color: "#FF9500", icon: "􀜺"),
        ScheduleCategory(id: "shopping", name: "购物", color: "#AF52DE", icon: "􀍯"),
        ScheduleCategory(id: "other", name: "其他", color: "#8E8E93", icon: "􀣙")
    ]
    
    // 根据ID查找分类
    static func findCategoryById(_ id: String) -> ScheduleCategory? {
        return categories.first { $0.id == id }
    }
    
    // 根据名称查找分类
    static func findCategoryByName(_ name: String) -> ScheduleCategory? {
        return categories.first { $0.name == name }
    }
}

// 行程安排模型类，继承自基础模型类
class Schedule: BaseModel {
    // 行程特有字段
    var userId: Int64?
    var title: String?
    var description: String?
    var startTime: String?
    var endTime: String?
    var location: String?
    var category: String?
    var isAllDay: Bool?
    var repeatType: Int? // 0: 不重复, 1: 每天, 2: 每周, 3: 每月, 4: 每年
    var reminderTime: Int? // 提前提醒时间（分钟）
    var status: Int? // 0: 未开始, 1: 进行中, 2: 已完成, 3: 已取消
    
    // 自定义CodingKeys以匹配后端字段命名
    enum CodingKeys: String, CodingKey {
        case userId
        case title
        case description
        case startTime
        case endTime
        case location
        case category
        case isAllDay
        case repeatType
        case reminderTime
        case status
    }
    
    // 从字典初始化
    override init?(from dictionary: [String: Any]) {
        super.init(from: dictionary)
        
        // 解析行程特有字段
        self.userId = dictionary["userId"] as? Int64 ?? (dictionary["userId"] as? Int).flatMap { Int64($0) }
        self.title = dictionary["title"] as? String
        self.description = dictionary["description"] as? String
        self.startTime = dictionary["startTime"] as? String
        self.endTime = dictionary["endTime"] as? String
        self.location = dictionary["location"] as? String
        self.category = dictionary["category"] as? String
        
        // 解析isAllDay
        if let isAllDayInt = dictionary["isAllDay"] as? Int {
            self.isAllDay = isAllDayInt != 0
        } else if let isAllDayBool = dictionary["isAllDay"] as? Bool {
            self.isAllDay = isAllDayBool
        }
        
        self.repeatType = dictionary["repeatType"] as? Int
        self.reminderTime = dictionary["reminderTime"] as? Int
        self.status = dictionary["status"] as? Int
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
        if let description = description {
            dictionary["description"] = description
        }
        if let startTime = startTime {
            dictionary["startTime"] = startTime
        }
        if let endTime = endTime {
            dictionary["endTime"] = endTime
        }
        if let location = location {
            dictionary["location"] = location
        }
        if let category = category {
            dictionary["category"] = category
        }
        if let isAllDay = isAllDay {
            dictionary["isAllDay"] = isAllDay ? 1 : 0
        }
        if let repeatType = repeatType {
            dictionary["repeatType"] = repeatType
        }
        if let reminderTime = reminderTime {
            dictionary["reminderTime"] = reminderTime
        }
        if let status = status {
            dictionary["status"] = status
        }
        
        return dictionary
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
    
    // 获取行程状态枚举
    func scheduleStatus() -> ScheduleStatus? {
        guard let status = status else {
            return nil
        }
        return ScheduleStatus(rawValue: status)
    }
    
    // 获取行程状态描述
    func statusDescription() -> String {
        guard let status = scheduleStatus() else {
            return "未开始"
        }
        return status.description()
    }
    
    // 获取分类对象
    func categoryObject() -> ScheduleCategory? {
        guard let categoryId = category else {
            return nil
        }
        return ScheduleCategory.findCategoryById(categoryId)
    }
    
    // 获取分类名称
    func categoryName() -> String {
        if let categoryObject = categoryObject() {
            return categoryObject.name
        }
        return category ?? "未分类"
    }
    
    // 获取开始时间日期对象
    func startTimeObject() -> Date? {
        return startTime?.toDate()
    }
    
    // 获取结束时间日期对象
    func endTimeObject() -> Date? {
        return endTime?.toDate()
    }
    
    // 获取格式化的时间范围字符串
    func formattedTimeRange() -> String {
        guard let startTime = startTimeObject(), let endTime = endTimeObject() else {
            return ""
        }
        
        let dateFormatter = DateFormatter()
        
        // 如果是全天事件
        if let isAllDay = isAllDay, isAllDay {
            dateFormatter.dateFormat = "yyyy-MM-dd"
            let startDateString = dateFormatter.string(from: startTime)
            
            // 检查是否是同一天
            if Calendar.current.isDate(startTime, inSameDayAs: endTime) {
                return startDateString
            } else {
                let endDateString = dateFormatter.string(from: endTime)
                return "\(startDateString) - \(endDateString)"
            }
        } else {
            // 如果是同一天
            if Calendar.current.isDate(startTime, inSameDayAs: endTime) {
                dateFormatter.dateFormat = "MM-dd HH:mm"
                let startTimeString = dateFormatter.string(from: startTime)
                dateFormatter.dateFormat = "HH:mm"
                let endTimeString = dateFormatter.string(from: endTime)
                return "\(startTimeString)-\(endTimeString)"
            } else {
                dateFormatter.dateFormat = "MM-dd HH:mm"
                let startTimeString = dateFormatter.string(from: startTime)
                let endTimeString = dateFormatter.string(from: endTime)
                return "\(startTimeString)-\(endTimeString)"
            }
        }
    }
    
    // 获取提醒时间描述
    func reminderTimeDescription() -> String {
        guard let reminderTime = reminderTime else {
            return "不提醒"
        }
        
        if reminderTime <= 0 {
            return "不提醒"
        } else if reminderTime == 5 {
            return "提前5分钟"
        } else if reminderTime == 10 {
            return "提前10分钟"
        } else if reminderTime == 15 {
            return "提前15分钟"
        } else if reminderTime == 30 {
            return "提前30分钟"
        } else if reminderTime == 60 {
            return "提前1小时"
        } else if reminderTime == 120 {
            return "提前2小时"
        } else if reminderTime == 1440 {
            return "提前1天"
        } else {
            return "提前\(reminderTime)分钟"
        }
    }
    
    // 获取行程持续时间（分钟）
    func durationInMinutes() -> Int? {
        guard let startTime = startTimeObject(), let endTime = endTimeObject() else {
            return nil
        }
        
        let duration = endTime.timeIntervalSince(startTime)
        return Int(duration / 60)
    }
    
    // 验证行程是否有效
    func isValid() -> Bool {
        guard let userId = userId, userId > 0, 
              let title = title, !title.isEmpty, 
              let startTime = startTime, !startTime.isEmpty, 
              let endTime = endTime, !endTime.isEmpty else {
            return false
        }
        
        // 验证开始时间是否早于结束时间
        if let startTimeDate = startTimeObject(), let endTimeDate = endTimeObject() {
            if startTimeDate >= endTimeDate {
                return false
            }
        }
        
        return true
    }
    
    // 复制行程
    func copy() -> Schedule {
        let copy = Schedule()
        
        // 复制基础字段
        copy.id = self.id
        copy.createTime = self.createTime
        copy.updateTime = self.updateTime
        copy.createBy = self.createBy
        copy.updateBy = self.updateBy
        copy.deleted = self.deleted
        copy.tenantId = self.tenantId
        
        // 复制行程特有字段
        copy.userId = self.userId
        copy.title = self.title
        copy.description = self.description
        copy.startTime = self.startTime
        copy.endTime = self.endTime
        copy.location = self.location
        copy.category = self.category
        copy.isAllDay = self.isAllDay
        copy.repeatType = self.repeatType
        copy.reminderTime = self.reminderTime
        copy.status = self.status
        
        return copy
    }
    
    // 比较两个行程是否相等
    override func isEqual(to model: BaseModel?) -> Bool {
        guard let scheduleModel = model as? Schedule else {
            return false
        }
        
        // 先比较id
        if !super.isEqual(to: model) {
            return false
        }
        
        // 比较其他重要字段
        return self.title == scheduleModel.title &&
               self.startTime == scheduleModel.startTime &&
               self.endTime == scheduleModel.endTime &&
               self.location == scheduleModel.location
    }
}