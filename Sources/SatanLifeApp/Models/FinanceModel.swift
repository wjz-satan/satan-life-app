import Foundation

// 财务类型枚举
enum FinanceType: Int {
    case expense = 0 // 支出
    case income = 1 // 收入
    
    // 获取财务类型描述
    func description() -> String {
        switch self {
        case .expense:
            return "支出"
        case .income:
            return "收入"
        }
    }
}

// 财务分类
struct FinanceCategory {
    let id: String
    let name: String
    let type: FinanceType
    let icon: String
    
    // 预定义的财务分类
    static let expenseCategories = [
        FinanceCategory(id: "food", name: "餐饮", type: .expense, icon: "􀭳"),
        FinanceCategory(id: "transport", name: "交通", type: .expense, icon: "􀘓"),
        FinanceCategory(id: "shopping", name: "购物", type: .expense, icon: "􀍯"),
        FinanceCategory(id: "entertainment", name: "娱乐", type: .expense, icon: "􀈹"),
        FinanceCategory(id: "medical", name: "医疗", type: .expense, icon: "􀍅"),
        FinanceCategory(id: "education", name: "教育", type: .expense, icon: "􀙳"),
        FinanceCategory(id: "housing", name: "住房", type: .expense, icon: "􀐐"),
        FinanceCategory(id: "utilities", name: "水电费", type: .expense, icon: "􀊴"),
        FinanceCategory(id: "other", name: "其他支出", type: .expense, icon: "􀣙")
    ]
    
    static let incomeCategories = [
        FinanceCategory(id: "salary", name: "工资", type: .income, icon: "􀐷"),
        FinanceCategory(id: "bonus", name: "奖金", type: .income, icon: "􀏟"),
        FinanceCategory(id: "investment", name: "投资收益", type: .income, icon: "􀓓"),
        FinanceCategory(id: "partTime", name: "兼职", type: .income, icon: "􀌾"),
        FinanceCategory(id: "other", name: "其他收入", type: .income, icon: "􀣙")
    ]
    
    // 根据ID查找分类
    static func findCategoryById(_ id: String, type: FinanceType) -> FinanceCategory? {
        let categories = type == .expense ? expenseCategories : incomeCategories
        return categories.first { $0.id == id }
    }
    
    // 根据名称查找分类
    static func findCategoryByName(_ name: String, type: FinanceType) -> FinanceCategory? {
        let categories = type == .expense ? expenseCategories : incomeCategories
        return categories.first { $0.name == name }
    }
}

// 财务记录模型类，继承自基础模型类
class FinanceRecord: BaseModel {
    // 财务记录特有字段
    var userId: Int64?
    var type: Int? // 0: 支出, 1: 收入
    var category: String?
    var amount: Double?
    var currency: String?
    var date: String?
    var description: String?
    var tags: [String]?
    var location: String?
    
    // 自定义CodingKeys以匹配后端字段命名
    enum CodingKeys: String, CodingKey {
        case userId
        case type
        case category
        case amount
        case currency
        case date
        case description
        case tags
        case location
    }
    
    // 从字典初始化
    override init?(from dictionary: [String: Any]) {
        super.init(from: dictionary)
        
        // 解析财务记录特有字段
        self.userId = dictionary["userId"] as? Int64 ?? (dictionary["userId"] as? Int).flatMap { Int64($0) }
        self.type = dictionary["type"] as? Int
        self.category = dictionary["category"] as? String
        self.amount = dictionary["amount"] as? Double ?? (dictionary["amount"] as? Int).flatMap { Double($0) }
        self.currency = dictionary["currency"] as? String
        self.date = dictionary["date"] as? String
        self.description = dictionary["description"] as? String
        
        // 解析tags数组
        if let tagsArray = dictionary["tags"] as? [String] {
            self.tags = tagsArray
        } else if let tagsString = dictionary["tags"] as? String {
            // 处理字符串形式的tags，假设使用逗号分隔
            self.tags = tagsString.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
        }
        
        self.location = dictionary["location"] as? String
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
        if let category = category {
            dictionary["category"] = category
        }
        if let amount = amount {
            dictionary["amount"] = amount
        }
        if let currency = currency {
            dictionary["currency"] = currency
        }
        if let date = date {
            dictionary["date"] = date
        }
        if let description = description {
            dictionary["description"] = description
        }
        if let tags = tags {
            dictionary["tags"] = tags
        }
        if let location = location {
            dictionary["location"] = location
        }
        
        return dictionary
    }
    
    // 获取财务类型枚举
    func financeType() -> FinanceType? {
        guard let type = type else {
            return nil
        }
        return FinanceType(rawValue: type)
    }
    
    // 获取财务类型描述
    func typeDescription() -> String {
        guard let type = financeType() else {
            return "未知"
        }
        return type.description()
    }
    
    // 获取分类对象
    func categoryObject() -> FinanceCategory? {
        guard let type = financeType(), let categoryId = category else {
            return nil
        }
        return FinanceCategory.findCategoryById(categoryId, type: type)
    }
    
    // 获取分类名称
    func categoryName() -> String {
        if let categoryObject = categoryObject() {
            return categoryObject.name
        }
        return category ?? "未分类"
    }
    
    // 获取日期对象
    func dateObject() -> Date? {
        return date?.toDate()
    }
    
    // 获取格式化的金额字符串
    func formattedAmount() -> String {
        guard let amount = amount else {
            return "¥0.00"
        }
        
        let currencySymbol = currencySymbol()
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .decimal
        numberFormatter.minimumFractionDigits = 2
        numberFormatter.maximumFractionDigits = 2
        
        if let formattedNumber = numberFormatter.string(from: NSNumber(value: amount)) {
            return "\(currencySymbol)\(formattedNumber)"
        }
        
        return "\(currencySymbol)\(amount)"
    }
    
    // 获取货币符号
    func currencySymbol() -> String {
        switch currency?.lowercased() {
        case "cny", "rmb":
            return "¥"
        case "usd":
            return "$"
        case "eur":
            return "€"
        case "gbp":
            return "£"
        case "jpy":
            return "¥"
        default:
            return "¥"
        }
    }
    
    // 添加标签
    func addTag(_ tag: String) {
        if tags == nil {
            tags = []
        }
        
        if !tags!.contains(tag) {
            tags!.append(tag)
        }
    }
    
    // 移除标签
    func removeTag(_ tag: String) {
        if tags != nil {
            tags!.removeAll { $0 == tag }
        }
    }
    
    // 检查是否包含标签
    func containsTag(_ tag: String) -> Bool {
        guard let tags = tags else {
            return false
        }
        return tags.contains(tag)
    }
    
    // 验证财务记录是否有效
    func isValid() -> Bool {
        guard let userId = userId, userId > 0, 
              let type = type, (type == 0 || type == 1), 
              let category = category, !category.isEmpty, 
              let amount = amount, amount > 0, 
              let date = date, !date.isEmpty else {
            return false
        }
        return true
    }
    
    // 复制财务记录
    func copy() -> FinanceRecord {
        let copy = FinanceRecord()
        
        // 复制基础字段
        copy.id = self.id
        copy.createTime = self.createTime
        copy.updateTime = self.updateTime
        copy.createBy = self.createBy
        copy.updateBy = self.updateBy
        copy.deleted = self.deleted
        copy.tenantId = self.tenantId
        
        // 复制财务记录特有字段
        copy.userId = self.userId
        copy.type = self.type
        copy.category = self.category
        copy.amount = self.amount
        copy.currency = self.currency
        copy.date = self.date
        copy.description = self.description
        copy.tags = self.tags
        copy.location = self.location
        
        return copy
    }
    
    // 比较两个财务记录是否相等
    override func isEqual(to model: BaseModel?) -> Bool {
        guard let financeModel = model as? FinanceRecord else {
            return false
        }
        
        // 先比较id
        if !super.isEqual(to: model) {
            return false
        }
        
        // 比较其他重要字段
        return self.type == financeModel.type &&
               self.category == financeModel.category &&
               self.amount == financeModel.amount &&
               self.date == financeModel.date
    }
}