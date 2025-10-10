import Foundation

// 备忘录模型类，继承自基础模型类
class Note: BaseModel {
    // 备忘录特有字段
    var userId: Int64?
    var title: String?
    var content: String?
    var category: String?
    var tags: [String]?
    var isImportant: Bool?
    
    // 自定义CodingKeys以匹配后端字段命名
    enum CodingKeys: String, CodingKey {
        case userId
        case title
        case content
        case category
        case tags
        case isImportant
    }
    
    // 从字典初始化
    override init?(from dictionary: [String: Any]) {
        super.init(from: dictionary)
        
        // 解析备忘录特有字段
        self.userId = dictionary["userId"] as? Int64 ?? (dictionary["userId"] as? Int).flatMap { Int64($0) }
        self.title = dictionary["title"] as? String
        self.content = dictionary["content"] as? String
        self.category = dictionary["category"] as? String
        
        // 解析isImportant
        if let isImportantInt = dictionary["isImportant"] as? Int {
            self.isImportant = isImportantInt != 0
        } else if let isImportantBool = dictionary["isImportant"] as? Bool {
            self.isImportant = isImportantBool
        }
        
        // 解析tags数组
        if let tagsArray = dictionary["tags"] as? [String] {
            self.tags = tagsArray
        } else if let tagsString = dictionary["tags"] as? String {
            // 处理字符串形式的tags，假设使用逗号分隔
            self.tags = tagsString.split(separator: ",").map { String($0).trimmingCharacters(in: .whitespaces) }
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
        if let content = content {
            dictionary["content"] = content
        }
        if let category = category {
            dictionary["category"] = category
        }
        if let isImportant = isImportant {
            dictionary["isImportant"] = isImportant ? 1 : 0
        }
        if let tags = tags {
            dictionary["tags"] = tags
        }
        
        return dictionary
    }
    
    // 获取备忘录标题（如果标题为空，返回"无标题"）
    func displayTitle() -> String {
        if let title = title, !title.isEmpty {
            return title
        }
        return "无标题"
    }
    
    // 获取备忘录内容预览
    func contentPreview() -> String {
        guard let content = content, !content.isEmpty else {
            return ""
        }
        
        // 移除HTML标签（如果内容包含HTML）
        let strippedContent = content.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
        
        // 限制预览长度
        let maxLength = 100
        if strippedContent.count <= maxLength {
            return strippedContent
        } else {
            let index = strippedContent.index(strippedContent.startIndex, offsetBy: maxLength)
            return strippedContent[..<index] + "..."
        }
    }
    
    // 获取创建时间日期对象
    func createDateObject() -> Date? {
        return createTime?.toDate()
    }
    
    // 获取更新时间日期对象
    func updateDateObject() -> Date? {
        return updateTime?.toDate()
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
    
    // 将标签转换为逗号分隔的字符串
    func tagsString() -> String {
        guard let tags = tags, !tags.isEmpty else {
            return ""
        }
        return tags.joined(separator: ", ")
    }
    
    // 验证备忘录是否有效
    func isValid() -> Bool {
        guard let userId = userId, userId > 0, 
              let title = title, !title.isEmpty, 
              let content = content, !content.isEmpty else {
            return false
        }
        return true
    }
    
    // 复制备忘录
    func copy() -> Note {
        let copy = Note()
        
        // 复制基础字段
        copy.id = self.id
        copy.createTime = self.createTime
        copy.updateTime = self.updateTime
        copy.createBy = self.createBy
        copy.updateBy = self.updateBy
        copy.deleted = self.deleted
        copy.tenantId = self.tenantId
        
        // 复制备忘录特有字段
        copy.userId = self.userId
        copy.title = self.title
        copy.content = self.content
        copy.category = self.category
        copy.tags = self.tags
        copy.isImportant = self.isImportant
        
        return copy
    }
    
    // 比较两个备忘录是否相等
    override func isEqual(to model: BaseModel?) -> Bool {
        guard let noteModel = model as? Note else {
            return false
        }
        
        // 先比较id
        if !super.isEqual(to: model) {
            return false
        }
        
        // 比较其他重要字段
        return self.title == noteModel.title &&
               self.content == noteModel.content &&
               self.isImportant == noteModel.isImportant
    }
}

// 备忘录分类
struct NoteCategory {
    let id: String
    let name: String
    let color: String
    let icon: String
    
    // 预定义的备忘录分类
    static let categories = [
        NoteCategory(id: "work", name: "工作", color: "#007AFF", icon: "􀏛"),
        NoteCategory(id: "study", name: "学习", color: "#34C759", icon: "􀙳"),
        NoteCategory(id: "life", name: "生活", color: "#FF9500", icon: "􀂻"),
        NoteCategory(id: "travel", name: "旅行", color: "#5856D6", icon: "􀜺"),
        NoteCategory(id: "finance", name: "财务", color: "#FF2D55", icon: "􀐱"),
        NoteCategory(id: "health", name: "健康", color: "#4CD964", icon: "􀢯"),
        NoteCategory(id: "other", name: "其他", color: "#8E8E93", icon: "􀣙")
    ]
    
    // 根据ID查找分类
    static func findCategoryById(_ id: String) -> NoteCategory? {
        return categories.first { $0.id == id }
    }
    
    // 根据名称查找分类
    static func findCategoryByName(_ name: String) -> NoteCategory? {
        return categories.first { $0.name == name }
    }
}