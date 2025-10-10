import Foundation
import ObjectMapper

// 用户实体类
class User: Mappable {
    // 基础字段（来自BaseEntity）
    var id: Int64?
    var createTime: Date?
    var updateTime: Date?
    var createBy: Int64?
    var updateBy: Int64?
    var deleted: Int?
    var tenantId: Int64?
    
    // 用户特有字段
    var username: String?
    var password: String?
    var nickname: String?
    var email: String?
    var phone: String?
    var avatar: String?
    var gender: Int? // 0：未知，1：男，2：女
    var birthday: Date?
    var status: Int? // 0：禁用，1：启用
    var lastLoginTime: Date?
    var loginIp: String?
    var roleIds: [Int64]?
    
    // 认证信息
    var token: String?
    var tokenExpireTime: Date?
    
    // 构造函数
    required init?(map: Map) {
        // 必须实现的构造函数
    }
    
    // 对象映射
    func mapping(map: Map) {
        // 基础字段
        id <- map["id"]
        createTime <- (map["createTime"], DateTransform())
        updateTime <- (map["updateTime"], DateTransform())
        createBy <- map["createBy"]
        updateBy <- map["updateBy"]
        deleted <- map["deleted"]
        tenantId <- map["tenantId"]
        
        // 用户特有字段
        username <- map["username"]
        password <- map["password"]
        nickname <- map["nickname"]
        email <- map["email"]
        phone <- map["phone"]
        avatar <- map["avatar"]
        gender <- map["gender"]
        birthday <- (map["birthday"], DateTransform())
        status <- map["status"]
        lastLoginTime <- (map["lastLoginTime"], DateTransform())
        loginIp <- map["loginIp"]
        roleIds <- map["roleIds"]
        
        // 认证信息
        token <- map["token"]
        tokenExpireTime <- (map["tokenExpireTime"], DateTransform())
    }
    
    // 性别描述
    var genderDescription: String {
        guard let gender = gender else {
            return "未知"
        }
        switch gender {
        case 1:
            return "男"
        case 2:
            return "女"
        default:
            return "未知"
        }
    }
    
    // 状态描述
    var statusDescription: String {
        guard let status = status else {
            return "未知"
        }
        return status == 1 ? "启用" : "禁用"
    }
}

// 用户管理类
class UserManager {
    // 单例实例
    static let shared = UserManager()
    
    // 当前用户
    private var currentUser: User?
    
    // 存储键
    private let kCurrentUserKey = "kCurrentUserKey"
    private let kTokenKey = "kTokenKey"
    private let kTokenExpireTimeKey = "kTokenExpireTimeKey"
    
    // 私有化构造函数
    private init() {
        // 从本地加载用户信息
        loadUserFromLocal()
    }
    
    // 是否已登录
    var isLoggedIn: Bool {
        return token != nil && !isTokenExpired()
    }
    
    // 获取令牌
    var token: String? {
        return currentUser?.token ?? UserDefaults.standard.string(forKey: kTokenKey)
    }
    
    // 获取当前用户
    var user: User? {
        return currentUser
    }
    
    // 登录
    func login(username: String, password: String, completion: @escaping (NetworkResult<User>) -> Void) {
        // 构建请求参数
        let parameters = [
            "username": username,
            "password": password
        ]
        
        // 发送登录请求
        NetworkManager.shared.post("/api/user/login", parameters: parameters) {
            (result: NetworkResult<[String: Any]>) in
            switch result {
            case .success(let response):
                // 解析响应数据
                if let data = response["data"] as? [String: Any] {
                    let user = User(map: Map(mappingType: .fromJSON, JSON: data))
                    
                    if let user = user {
                        // 保存令牌信息
                        if let token = data["token"] as? String {
                            user.token = token
                        }
                        
                        // 保存过期时间（假设7天后过期）
                        let expireTime = Calendar.current.date(byAdding: .day, value: 7, to: Date())
                        user.tokenExpireTime = expireTime
                        
                        // 保存用户信息
                        self.saveUser(user)
                        
                        completion(.success(user))
                    } else {
                        completion(.failure(NetworkError.jsonParsingError))
                    }
                } else {
                    completion(.failure(NetworkError.jsonParsingError))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // 注册
    func register(username: String, password: String, email: String? = nil, phone: String? = nil, completion: @escaping (NetworkResult<[String: Any]>) -> Void) {
        // 构建请求参数
        var parameters = [
            "username": username,
            "password": password
        ]
        
        if let email = email {
            parameters["email"] = email
        }
        
        if let phone = phone {
            parameters["phone"] = phone
        }
        
        // 发送注册请求
        NetworkManager.shared.post("/api/user/register", parameters: parameters) {
            (result: NetworkResult<[String: Any]>) in
            completion(result)
        }
    }
    
    // 获取用户信息
    func getUserInfo(userId: Int64, completion: @escaping (NetworkResult<User>) -> Void) {
        // 构建请求参数
        let parameters = [
            "userId": userId
        ]
        
        // 发送请求
        NetworkManager.shared.get("/api/user/info", parameters: parameters) {
            (result: NetworkResult<[String: Any]>) in
            switch result {
            case .success(let response):
                // 解析响应数据
                if let data = response["data"] as? [String: Any] {
                    let user = User(map: Map(mappingType: .fromJSON, JSON: data))
                    
                    if let user = user {
                        // 更新当前用户信息
                        if let currentUserId = self.currentUser?.id, currentUserId == userId {
                            self.saveUser(user)
                        }
                        
                        completion(.success(user))
                    } else {
                        completion(.failure(NetworkError.jsonParsingError))
                    }
                } else {
                    completion(.failure(NetworkError.jsonParsingError))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // 更新用户信息
    func updateUserInfo(user: User, completion: @escaping (NetworkResult<[String: Any]>) -> Void) {
        // 转换用户对象为字典
        guard let parameters = user.toJSON() else {
            completion(.failure(NetworkError.jsonParsingError))
            return
        }
        
        // 发送更新请求
        NetworkManager.shared.put("/api/user/update", parameters: parameters) {
            (result: NetworkResult<[String: Any]>) in
            switch result {
            case .success(let response):
                // 解析响应数据
                if let data = response["data"] as? [String: Any] {
                    let updatedUser = User(map: Map(mappingType: .fromJSON, JSON: data))
                    
                    if let updatedUser = updatedUser {
                        // 保存更新后的用户信息
                        self.saveUser(updatedUser)
                    }
                }
                
                completion(result)
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // 修改密码
    func changePassword(userId: Int64, oldPassword: String, newPassword: String, completion: @escaping (NetworkResult<[String: Any]>) -> Void) {
        // 构建请求参数
        let parameters = [
            "userId": userId,
            "oldPassword": oldPassword,
            "newPassword": newPassword
        ]
        
        // 发送请求
        NetworkManager.shared.put("/api/user/password/change", parameters: parameters) {
            (result: NetworkResult<[String: Any]>) in
            completion(result)
        }
    }
    
    // 重置密码
    func resetPassword(username: String, email: String, newPassword: String, completion: @escaping (NetworkResult<[String: Any]>) -> Void) {
        // 构建请求参数
        let parameters = [
            "username": username,
            "email": email,
            "newPassword": newPassword
        ]
        
        // 发送请求
        NetworkManager.shared.post("/api/user/password/reset", parameters: parameters) {
            (result: NetworkResult<[String: Any]>) in
            completion(result)
        }
    }
    
    // 绑定手机号
    func bindPhone(userId: Int64, phone: String, code: String, completion: @escaping (NetworkResult<[String: Any]>) -> Void) {
        // 构建请求参数
        let parameters = [
            "userId": userId,
            "phone": phone,
            "code": code
        ]
        
        // 发送请求
        NetworkManager.shared.post("/api/user/phone/bind", parameters: parameters) {
            (result: NetworkResult<[String: Any]>) in
            switch result {
            case .success:
                // 更新用户手机号
                if let currentUser = self.currentUser, currentUser.id == userId {
                    currentUser.phone = phone
                    self.saveUser(currentUser)
                }
                
                completion(result)
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // 绑定邮箱
    func bindEmail(userId: Int64, email: String, code: String, completion: @escaping (NetworkResult<[String: Any]>) -> Void) {
        // 构建请求参数
        let parameters = [
            "userId": userId,
            "email": email,
            "code": code
        ]
        
        // 发送请求
        NetworkManager.shared.post("/api/user/email/bind", parameters: parameters) {
            (result: NetworkResult<[String: Any]>) in
            switch result {
            case .success:
                // 更新用户邮箱
                if let currentUser = self.currentUser, currentUser.id == userId {
                    currentUser.email = email
                    self.saveUser(currentUser)
                }
                
                completion(result)
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // 登出
    func logout() {
        // 清除用户信息
        currentUser = nil
        
        // 清除本地存储
        UserDefaults.standard.removeObject(forKey: kCurrentUserKey)
        UserDefaults.standard.removeObject(forKey: kTokenKey)
        UserDefaults.standard.removeObject(forKey: kTokenExpireTimeKey)
        UserDefaults.standard.synchronize()
        
        // 发布登出通知
        NotificationCenter.default.post(name: NSNotification.Name("userDidLogout"), object: nil)
    }
    
    // 保存用户信息
    private func saveUser(_ user: User) {
        // 更新当前用户
        currentUser = user
        
        // 保存到本地
        if let userJSON = user.toJSONString() {
            UserDefaults.standard.set(userJSON, forKey: kCurrentUserKey)
        }
        
        // 保存令牌
        if let token = user.token {
            UserDefaults.standard.set(token, forKey: kTokenKey)
        }
        
        // 保存令牌过期时间
        if let expireTime = user.tokenExpireTime {
            UserDefaults.standard.set(expireTime, forKey: kTokenExpireTimeKey)
        }
        
        // 同步到磁盘
        UserDefaults.standard.synchronize()
        
        // 发布用户登录成功通知
        NotificationCenter.default.post(name: NSNotification.Name("userDidLogin"), object: user)
    }
    
    // 从本地加载用户信息
    private func loadUserFromLocal() {
        if let userJSON = UserDefaults.standard.string(forKey: kCurrentUserKey) {
            currentUser = User(JSONString: userJSON)
        }
    }
    
    // 检查令牌是否过期
    private func isTokenExpired() -> Bool {
        guard let expireTime = currentUser?.tokenExpireTime else {
            return true
        }
        
        return Date() > expireTime
    }
    
    // 刷新令牌
    func refreshToken(completion: @escaping (Bool) -> Void) {
        // 这里实现令牌刷新逻辑
        // 实际项目中需要调用刷新令牌的API
        // 为了简化，这里直接返回成功
        completion(true)
    }
}