import Foundation

// 资产状态枚举
enum AssetStatus: Int {
    case sold = 0 // 已出售
    case inUse = 1 // 在用
    
    // 获取资产状态描述
    func description() -> String {
        switch self {
        case .sold:
            return "已出售"
        case .inUse:
            return "在用"
        }
    }
}

// 资产分类
struct AssetCategory {
    let id: String
    let name: String
    let icon: String
    
    // 预定义的资产分类
    static let categories = [
        AssetCategory(id: "electronics", name: "电子产品", icon: "􀢳"),
        AssetCategory(id: "clothing", name: "服装鞋帽", icon: "􀨺"),
        AssetCategory(id: "furniture", name: "家具家电", icon: "􀌋"),
        AssetCategory(id: "vehicle", name: "交通工具", icon: "􀘓"),
        AssetCategory(id: "property", name: "房产", icon: "􀐐"),
        AssetCategory(id: "jewelry", name: "珠宝首饰", icon: "􀤍"),
        AssetCategory(id: "book", name: "图书音像", icon: "􀠳"),
        AssetCategory(id: "collectible", name: "收藏品", icon: "􀍯"),
        AssetCategory(id: "other", name: "其他", icon: "􀣙")
    ]
    
    // 根据ID查找分类
    static func findCategoryById(_ id: String) -> AssetCategory? {
        return categories.first { $0.id == id }
    }
    
    // 根据名称查找分类
    static func findCategoryByName(_ name: String) -> AssetCategory? {
        return categories.first { $0.name == name }
    }
}

// 资产模型类，继承自基础模型类
class Asset: BaseModel {
    // 资产特有字段
    var userId: Int64?
    var name: String?
    var category: String?
    var value: Double?
    var purchaseDate: String?
    var purchaseLocation: String?
    var description: String?
    var images: [String]? // 图片URL数组
    var status: Int? // 0: 已出售, 1: 在用
    
    // 自定义CodingKeys以匹配后端字段命名
    enum CodingKeys: String, CodingKey {
        case userId
        case name
        case category
        case value
        case purchaseDate
        case purchaseLocation
        case description
        case images
        case status
    }
    
    // 从字典初始化
    override init?(from dictionary: [String: Any]) {
        super.init(from: dictionary)
        
        // 解析资产特有字段
        self.userId = dictionary["userId"] as? Int64 ?? (dictionary["userId"] as? Int).flatMap { Int64($0) }
        self.name = dictionary["name"] as? String
        self.category = dictionary["category"] as? String
        self.value = dictionary["value"] as? Double ?? (dictionary["value"] as? Int).flatMap { Double($0) }
        self.purchaseDate = dictionary["purchaseDate"] as? String
        self.purchaseLocation = dictionary["purchaseLocation"] as? String
        self.description = dictionary["description"] as? String
        
        // 解析images数组
        if let imagesArray = dictionary["images"] as? [String] {
            self.images = imagesArray
        } else if let imagesString = dictionary["images"] as? String {
            // 处理字符串形式的images，假设是JSON字符串
            if let data = imagesString.data(using: .utf8) {
                self.images = try? JSONSerialization.jsonObject(with: data, options: []) as? [String]
            }
        }
        
        self.status = dictionary["status"] as? Int
    }
    
    // 转换为字典
    override func toDictionary() -> [String: Any] {
        var dictionary = super.toDictionary()
        
        if let userId = userId {
            dictionary["userId"] = userId
        }
        if let name = name {
            dictionary["name"] = name
        }
        if let category = category {
            dictionary["category"] = category
        }
        if let value = value {
            dictionary["value"] = value
        }
        if let purchaseDate = purchaseDate {
            dictionary["purchaseDate"] = purchaseDate
        }
        if let purchaseLocation = purchaseLocation {
            dictionary["purchaseLocation"] = purchaseLocation
        }
        if let description = description {
            dictionary["description"] = description
        }
        if let images = images {
            dictionary["images"] = images
        }
        if let status = status {
            dictionary["status"] = status
        }
        
        return dictionary
    }
    
    // 获取资产状态枚举
    func assetStatus() -> AssetStatus? {
        guard let status = status else {
            return nil
        }
        return AssetStatus(rawValue: status)
    }
    
    // 获取资产状态描述
    func statusDescription() -> String {
        guard let status = assetStatus() else {
            return "未知"
        }
        return status.description()
    }
    
    // 获取分类对象
    func categoryObject() -> AssetCategory? {
        guard let categoryId = category else {
            return nil
        }
        return AssetCategory.findCategoryById(categoryId)
    }
    
    // 获取分类名称
    func categoryName() -> String {
        if let categoryObject = categoryObject() {
            return categoryObject.name
        }
        return category ?? "未分类"
    }
    
    // 获取购买日期对象
    func purchaseDateObject() -> Date? {
        return purchaseDate?.toDate()
    }
    
    // 获取格式化的价值字符串
    func formattedValue() -> String {
        guard let value = value else {
            return "¥0.00"
        }
        
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .currency
        numberFormatter.currencySymbol = "¥"
        numberFormatter.minimumFractionDigits = 2
        numberFormatter.maximumFractionDigits = 2
        
        if let formattedNumber = numberFormatter.string(from: NSNumber(value: value)) {
            return formattedNumber
        }
        
        return "¥\(value)"
    }
    
    // 添加图片URL
    func addImage(_ imageURL: String) {
        if images == nil {
            images = []
        }
        
        images!.append(imageURL)
    }
    
    // 移除图片URL
    func removeImage(at index: Int) {
        if images != nil && index >= 0 && index < images!.count {
            images!.remove(at: index)
        }
    }
    
    // 获取第一个图片URL
    func firstImageURL() -> URL? {
        guard let firstImage = images?.first, !firstImage.isEmpty else {
            return nil
        }
        
        if firstImage.hasPrefix("http://") || firstImage.hasPrefix("https://") {
            return URL(string: firstImage)
        } else {
            // 假设后端图片路径是相对路径，需要拼接基础URL
            // 这里需要根据实际项目配置修改
            return URL(string: "http://api.satanlife.com" + firstImage)
        }
    }
    
    // 验证资产是否有效
    func isValid() -> Bool {
        guard let userId = userId, userId > 0, 
              let name = name, !name.isEmpty, 
              let category = category, !category.isEmpty else {
            return false
        }
        return true
    }
    
    // 复制资产
    func copy() -> Asset {
        let copy = Asset()
        
        // 复制基础字段
        copy.id = self.id
        copy.createTime = self.createTime
        copy.updateTime = self.updateTime
        copy.createBy = self.createBy
        copy.updateBy = self.updateBy
        copy.deleted = self.deleted
        copy.tenantId = self.tenantId
        
        // 复制资产特有字段
        copy.userId = self.userId
        copy.name = self.name
        copy.category = self.category
        copy.value = self.value
        copy.purchaseDate = self.purchaseDate
        copy.purchaseLocation = self.purchaseLocation
        copy.description = self.description
        copy.images = self.images
        copy.status = self.status
        
        return copy
    }
    
    // 比较两个资产是否相等
    override func isEqual(to model: BaseModel?) -> Bool {
        guard let assetModel = model as? Asset else {
            return false
        }
        
        // 先比较id
        if !super.isEqual(to: model) {
            return false
        }
        
        // 比较其他重要字段
        return self.name == assetModel.name &&
               self.category == assetModel.category &&
               self.value == assetModel.value &&
               self.purchaseDate == assetModel.purchaseDate
    }
}