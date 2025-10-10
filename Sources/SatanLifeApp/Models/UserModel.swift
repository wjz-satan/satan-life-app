import Foundation

// 用户模型类，继承自基础模型类
class UserModel: BaseModel {
    // 用户特有字段
    var username: String?
    var password: String?
    var nickname: String?
    var email: String?
    var phone: String?
    var avatar: String?
    var gender: Int?
    var birthday: String?
    var status: Int?
    var lastLoginTime: String?
    var loginIp: String?
    var roleIds: [Int64]?
    
    // 自定义CodingKeys以匹配后端字段命名
    enum CodingKeys: String, CodingKey {
        case username
        case password
        case nickname
        case email
        case phone
        case avatar
        case gender
        case birthday
        case status
        case lastLoginTime
        case loginIp
        case roleIds
    }
    
    // 从字典初始化
    override init?(from dictionary: [String: Any]) {
        super.init(from: dictionary)
        
        // 解析用户特有字段
        self.username = dictionary["username"] as? String
        self.password = dictionary["password"] as? String
        self.nickname = dictionary["nickname"] as? String
        self.email = dictionary["email"] as? String
        self.phone = dictionary["phone"] as? String
        self.avatar = dictionary["avatar"] as? String
        self.gender = dictionary["gender"] as? Int
        self.birthday = dictionary["birthday"] as? String
        self.status = dictionary["status"] as? Int
        self.lastLoginTime = dictionary["lastLoginTime"] as? String
        self.loginIp = dictionary["loginIp"] as? String
        
        // 解析roleIds数组
        if let roleIdsArray = dictionary["roleIds"] as? [Int64] {
            self.roleIds = roleIdsArray
        } else if let roleIdsArray = dictionary["roleIds"] as? [Int] {
            self.roleIds = roleIdsArray.map { Int64($0) }
        }
    }
    
    // 转换为字典
    override func toDictionary() -> [String: Any] {
        var dictionary = super.toDictionary()
        
        if let username = username {
            dictionary["username"] = username
        }
        if let password = password {
            dictionary["password"] = password
        }
        if let nickname = nickname {
            dictionary["nickname"] = nickname
        }
        if let email = email {
            dictionary["email"] = email
        }
        if let phone = phone {
            dictionary["phone"] = phone
        }
        if let avatar = avatar {
            dictionary["avatar"] = avatar
        }
        if let gender = gender {
            dictionary["gender"] = gender
        }
        if let birthday = birthday {
            dictionary["birthday"] = birthday
        }
        if let status = status {
            dictionary["status"] = status
        }
        if let lastLoginTime = lastLoginTime {
            dictionary["lastLoginTime"] = lastLoginTime
        }
        if let loginIp = loginIp {
            dictionary["loginIp"] = loginIp
        }
        if let roleIds = roleIds {
            dictionary["roleIds"] = roleIds
        }
        
        return dictionary
    }
    
    // 获取用户显示名称（优先使用昵称，否则使用用户名）
    func displayName() -> String {
        if let nickname = nickname, !nickname.isEmpty {
            return nickname
        } else if let username = username, !username.isEmpty {
            return username
        } else {
            return "用户"
        }
    }
    
    // 获取用户头像URL
    func avatarURL() -> URL? {
        if let avatar = avatar, !avatar.isEmpty {
            if avatar.hasPrefix("http://") || avatar.hasPrefix("https://") {
                return URL(string: avatar)
            } else {
                // 假设后端图片路径是相对路径，需要拼接基础URL
                // 这里需要根据实际项目配置修改
                return URL(string: "http://api.satanlife.com" + avatar)
            }
        }
        return nil
    }
    
    // 获取性别描述
    func genderDescription() -> String {
        switch gender {
        case 1:
            return "男"
        case 2:
            return "女"
        default:
            return "未知"
        }
    }
    
    // 获取用户状态描述
    func statusDescription() -> String {
        switch status {
        case 0:
            return "禁用"
        case 1:
            return "启用"
        default:
            return "未知"
        }
    }
    
    // 获取生日日期对象
    func birthdayDate() -> Date? {
        return birthday?.toDate()
    }
    
    // 获取最后登录时间日期对象
    func lastLoginDate() -> Date? {
        return lastLoginTime?.toDate()
    }
    
    // 验证用户信息是否完整
    func isValid() -> Bool {
        guard let username = username, !username.isEmpty, 
              let password = password, !password.isEmpty else {
            return false
        }
        return true
    }
    
    // 验证用户是否已绑定手机号
    func isPhoneBound() -> Bool {
        return phone != nil && !phone!.isEmpty
    }
    
    // 验证用户是否已绑定邮箱
    func isEmailBound() -> Bool {
        return email != nil && !email!.isEmpty
    }
    
    // 复制用户模型
    func copy() -> UserModel {
        let copy = UserModel()
        
        // 复制基础字段
        copy.id = self.id
        copy.createTime = self.createTime
        copy.updateTime = self.updateTime
        copy.createBy = self.createBy
        copy.updateBy = self.updateBy
        copy.deleted = self.deleted
        copy.tenantId = self.tenantId
        
        // 复制用户特有字段
        copy.username = self.username
        copy.password = self.password
        copy.nickname = self.nickname
        copy.email = self.email
        copy.phone = self.phone
        copy.avatar = self.avatar
        copy.gender = self.gender
        copy.birthday = self.birthday
        copy.status = self.status
        copy.lastLoginTime = self.lastLoginTime
        copy.loginIp = self.loginIp
        copy.roleIds = self.roleIds
        
        return copy
    }
    
    // 比较两个用户模型是否相等
    override func isEqual(to model: BaseModel?) -> Bool {
        guard let userModel = model as? UserModel else {
            return false
        }
        
        // 先比较id
        if !super.isEqual(to: model) {
            return false
        }
        
        // 比较其他重要字段
        return self.username == userModel.username &&
               self.email == userModel.email &&
               self.phone == userModel.phone
    }
}