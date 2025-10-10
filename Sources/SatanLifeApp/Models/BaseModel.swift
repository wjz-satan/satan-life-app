import Foundation

// 基础模型类，包含所有实体的公共字段
class BaseModel: Codable {
    // 公共字段
    var id: Int64?
    var createTime: String?
    var updateTime: String?
    var createBy: String?
    var updateBy: String?
    var deleted: Bool?
    var tenantId: Int64?
    
    // 初始化方法
    init() {}
    
    // 自定义CodingKeys以匹配后端字段命名
    enum CodingKeys: String, CodingKey {
        case id
        case createTime
        case updateTime
        case createBy
        case updateBy
        case deleted
        case tenantId
    }
    
    // 从字典初始化
    convenience init?(from dictionary: [String: Any]) {
        self.init()
        
        // 解析基本字段
        self.id = dictionary["id"] as? Int64
        self.createTime = dictionary["createTime"] as? String
        self.updateTime = dictionary["updateTime"] as? String
        self.createBy = dictionary["createBy"] as? String
        self.updateBy = dictionary["updateBy"] as? String
        self.deleted = dictionary["deleted"] as? Bool
        self.tenantId = dictionary["tenantId"] as? Int64
    }
    
    // 转换为字典
    func toDictionary() -> [String: Any] {
        var dictionary: [String: Any] = [:]
        
        if let id = id {
            dictionary["id"] = id
        }
        if let createTime = createTime {
            dictionary["createTime"] = createTime
        }
        if let updateTime = updateTime {
            dictionary["updateTime"] = updateTime
        }
        if let createBy = createBy {
            dictionary["createBy"] = createBy
        }
        if let updateBy = updateBy {
            dictionary["updateBy"] = updateBy
        }
        if let deleted = deleted {
            dictionary["deleted"] = deleted
        }
        if let tenantId = tenantId {
            dictionary["tenantId"] = tenantId
        }
        
        return dictionary
    }
    
    // 日期转换扩展
    extension Date {
        // 转换为字符串
        func toString(format: String = "yyyy-MM-dd HH:mm:ss") -> String {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = format
            dateFormatter.locale = Locale.current
            return dateFormatter.string(from: self)
        }
        
        // 转换为ISO 8601格式字符串
        func toISOString() -> String {
            let dateFormatter = ISO8601DateFormatter()
            dateFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
            return dateFormatter.string(from: self)
        }
    }
    
    // 字符串转换为日期
    extension String {
        func toDate(format: String = "yyyy-MM-dd HH:mm:ss") -> Date? {
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = format
            dateFormatter.locale = Locale.current
            return dateFormatter.date(from: self)
        }
    }
    
    // 比较两个模型是否相等（基于id）
    func isEqual(to model: BaseModel?) -> Bool {
        guard let model = model else {
            return false
        }
        return self.id == model.id
    }
}