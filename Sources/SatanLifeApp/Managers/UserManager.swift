import Foundation

// 用户管理器，负责管理用户的登录状态、会话信息等
class UserManager {
    // 单例实例
    static let shared = UserManager()
    
    // 当前登录用户
    var currentUser: UserModel? {
        didSet {
            // 当用户状态改变时，保存到本地
            saveCurrentUserToLocal()
        }
    }
    
    // 会话令牌
    var sessionToken: String? {
        get {
            return UserDefaults.standard.string(forKey: "sessionToken")
        }
        set {
            UserDefaults.standard.set(newValue, forKey: "sessionToken")
            UserDefaults.standard.synchronize()
        }
    }
    
    // 是否已登录
    var isLoggedIn: Bool {
        return currentUser != nil && sessionToken != nil
    }
    
    // 初始化方法
    private init() {
        // 从本地加载当前用户
        loadCurrentUserFromLocal()
    }
    
    // 登录方法
    func login(username: String, password: String, completion: @escaping (Bool, String?) -> Void) {
        // 1. 从数据库检查用户凭证
        if let user = DatabaseManager.shared.getUser(username: username) {
            // 2. 验证密码
            if user.password == password {
                // 3. 验证成功，设置当前用户
                currentUser = user
                
                // 4. 生成会话令牌
                sessionToken = generateSessionToken()
                
                // 5. 记录登录时间
                updateLastLoginTime()
                
                // 6. 完成回调
                completion(true, nil)
                return
            } else {
                // 密码错误
                completion(false, "密码错误")
                return
            }
        } else {
            // 用户不存在
            completion(false, "用户不存在")
            return
        }
    }
    
    // 注册方法
    func register(username: String, password: String, nickname: String, email: String? = nil, phone: String? = nil, completion: @escaping (Bool, String?) -> Void) {
        // 1. 检查用户是否已存在
        if DatabaseManager.shared.getUser(username: username) != nil {
            completion(false, "用户名已存在")
            return
        }
        
        // 2. 创建新用户
        let newUser = UserModel(
            id: UUID().uuidString,
            username: username,
            password: password,
            nickname: nickname,
            email: email,
            phone: phone,
            avatar: nil,
            gender: nil,
            birthday: nil,
            registerTime: Date(),
            lastLoginTime: Date(),
            status: .active
        )
        
        // 3. 保存用户到数据库
        if DatabaseManager.shared.insertUser(user: newUser) {
            // 4. 保存用户到CoreData
            CoreDataManager.shared.saveUser(user: newUser)
            
            // 5. 完成回调
            completion(true, nil)
        } else {
            completion(false, "注册失败，请重试")
        }
    }
    
    // 登出方法
    func logout() {
        // 1. 清除当前用户
        currentUser = nil
        
        // 2. 清除会话令牌
        sessionToken = nil
        
        // 3. 清除本地存储的用户信息
        UserDefaults.standard.removeObject(forKey: "currentUser")
        UserDefaults.standard.removeObject(forKey: "sessionToken")
        UserDefaults.standard.synchronize()
        
        // 4. 清除其他相关数据（如缓存等）
        clearUserCache()
    }
    
    // 重置密码方法
    func resetPassword(username: String, newPassword: String, completion: @escaping (Bool, String?) -> Void) {
        // 1. 检查用户是否存在
        if let user = DatabaseManager.shared.getUser(username: username) {
            // 2. 更新用户密码
            var updatedUser = user
            updatedUser.password = newPassword
            
            // 3. 保存更新后的用户
            if DatabaseManager.shared.updateUser(user: updatedUser) {
                // 4. 更新CoreData中的用户
                CoreDataManager.shared.updateUser(user: updatedUser)
                
                // 5. 如果是当前登录用户，更新当前用户信息
                if currentUser?.id == user.id {
                    currentUser = updatedUser
                }
                
                // 6. 完成回调
                completion(true, nil)
            } else {
                completion(false, "密码重置失败，请重试")
            }
        } else {
            completion(false, "用户不存在")
        }
    }
    
    // 更新用户信息方法
    func updateUserInfo(nickname: String? = nil, email: String? = nil, phone: String? = nil, avatar: String? = nil, gender: String? = nil, birthday: Date? = nil, completion: @escaping (Bool, String?) -> Void) {
        // 1. 检查是否已登录
        guard var user = currentUser else {
            completion(false, "请先登录")
            return
        }
        
        // 2. 更新用户信息
        if let nickname = nickname {
            user.nickname = nickname
        }
        
        if let email = email {
            user.email = email
        }
        
        if let phone = phone {
            user.phone = phone
        }
        
        if let avatar = avatar {
            user.avatar = avatar
        }
        
        if let gender = gender {
            user.gender = gender
        }
        
        if let birthday = birthday {
            user.birthday = birthday
        }
        
        // 3. 保存更新后的用户
        if DatabaseManager.shared.updateUser(user: user) {
            // 4. 更新CoreData中的用户
            CoreDataManager.shared.updateUser(user: user)
            
            // 5. 更新当前用户信息
            currentUser = user
            
            // 6. 完成回调
            completion(true, nil)
        } else {
            completion(false, "用户信息更新失败，请重试")
        }
    }
    
    // 生成会话令牌
    private func generateSessionToken() -> String {
        // 生成一个随机的会话令牌
        return UUID().uuidString
    }
    
    // 更新最后登录时间
    private func updateLastLoginTime() {
        guard var user = currentUser else {
            return
        }
        
        user.lastLoginTime = Date()
        
        // 保存更新后的用户
        DatabaseManager.shared.updateUser(user: user)
        
        // 更新CoreData中的用户
        CoreDataManager.shared.updateUser(user: user)
        
        // 更新当前用户信息
        currentUser = user
    }
    
    // 保存当前用户到本地
    private func saveCurrentUserToLocal() {
        guard let user = currentUser else {
            // 如果没有当前用户，清除本地存储
            UserDefaults.standard.removeObject(forKey: "currentUser")
            UserDefaults.standard.synchronize()
            return
        }
        
        // 将用户信息转换为JSON数据
        if let userData = try? JSONEncoder().encode(user) {
            // 保存到UserDefaults
            UserDefaults.standard.set(userData, forKey: "currentUser")
            UserDefaults.standard.synchronize()
        }
    }
    
    // 从本地加载当前用户
    private func loadCurrentUserFromLocal() {
        // 从UserDefaults获取用户数据
        if let userData = UserDefaults.standard.data(forKey: "currentUser") {
            // 将JSON数据转换为用户对象
            if let user = try? JSONDecoder().decode(UserModel.self, from: userData) {
                // 验证会话令牌
                if sessionToken != nil {
                    currentUser = user
                }
            }
        }
    }
    
    // 清除用户缓存
    private func clearUserCache() {
        // 清除用户相关的缓存数据
        // 这里可以根据实际需求添加清除缓存的逻辑
    }
    
    // 获取用户权限
    func getUserPermissions() -> [String] {
        // 这里可以根据用户角色返回不同的权限列表
        // 目前简化处理，所有登录用户都有相同的权限
        if isLoggedIn {
            return ["read_data", "write_data", "modify_profile", "delete_data"]
        } else {
            return ["read_public_data"]
        }
    }
    
    // 检查用户是否有某个权限
    func hasPermission(_ permission: String) -> Bool {
        let permissions = getUserPermissions()
        return permissions.contains(permission)
    }
    
    // 获取用户头像URL
    func getUserAvatarURL() -> URL? {
        guard let avatar = currentUser?.avatar, !avatar.isEmpty else {
            // 如果用户没有设置头像，返回默认头像
            return URL(string: "https://example.com/default-avatar.png")
        }
        
        // 这里假设avatar是一个完整的URL字符串
        return URL(string: avatar)
    }
    
    // 获取用户显示名称
    func getUserDisplayName() -> String {
        return currentUser?.nickname ?? currentUser?.username ?? "匿名用户"
    }
    
    // 获取用户性别
    func getUserGender() -> String {
        return currentUser?.gender ?? "未知"
    }
    
    // 获取用户年龄
    func getUserAge() -> Int? {
        guard let birthday = currentUser?.birthday else {
            return nil
        }
        
        let calendar = Calendar.current
        let now = Date()
        let ageComponents = calendar.dateComponents([.year], from: birthday, to: now)
        return ageComponents.year
    }
    
    // 获取用户注册时长
    func getUserRegistrationDuration() -> TimeInterval {
        guard let registerTime = currentUser?.registerTime else {
            return 0
        }
        
        return Date().timeIntervalSince(registerTime)
    }
    
    // 获取用户注册时长描述
    func getUserRegistrationDurationDescription() -> String {
        let duration = getUserRegistrationDuration()
        
        // 转换为天
        let days = Int(duration / 86400)
        
        if days < 1 {
            return "不到1天"
        } else if days == 1 {
            return "1天"
        } else if days < 30 {
            return "\(days)天"
        } else if days < 365 {
            let months = Int(days / 30)
            return "\(months)个月"
        } else {
            let years = Int(days / 365)
            let remainingMonths = Int((days % 365) / 30)
            if remainingMonths == 0 {
                return "\(years)年"
            } else {
                return "\(years)年\(remainingMonths)个月"
            }
        }
    }
    
    // 验证用户输入
    func validateUserInput(username: String? = nil, password: String? = nil, email: String? = nil, phone: String? = nil) -> (Bool, String?) {
        // 验证用户名
        if let username = username {
            if username.isEmpty {
                return (false, "用户名不能为空")
            }
            
            if username.count < 3 || username.count > 20 {
                return (false, "用户名长度必须在3-20个字符之间")
            }
            
            // 检查用户名是否只包含字母、数字、下划线
            let usernameRegex = "^[a-zA-Z0-9_]{3,20}$"
            let usernameTest = NSPredicate(format: "SELF MATCHES %@", usernameRegex)
            if !usernameTest.evaluate(with: username) {
                return (false, "用户名只能包含字母、数字和下划线")
            }
        }
        
        // 验证密码
        if let password = password {
            if password.isEmpty {
                return (false, "密码不能为空")
            }
            
            if password.count < 6 || password.count > 20 {
                return (false, "密码长度必须在6-20个字符之间")
            }
            
            // 检查密码是否包含字母和数字
            let passwordRegex = "^(?=.*[A-Za-z])(?=.*\\d)[A-Za-z\\d]{6,20}$"
            let passwordTest = NSPredicate(format: "SELF MATCHES %@", passwordRegex)
            if !passwordTest.evaluate(with: password) {
                return (false, "密码必须包含字母和数字")
            }
        }
        
        // 验证邮箱
        if let email = email {
            if !email.isEmpty {
                let emailRegex = "^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
                let emailTest = NSPredicate(format: "SELF MATCHES %@", emailRegex)
                if !emailTest.evaluate(with: email) {
                    return (false, "邮箱格式不正确")
                }
            }
        }
        
        // 验证手机号
        if let phone = phone {
            if !phone.isEmpty {
                let phoneRegex = "^1[3-9]\\d{9}$"
                let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
                if !phoneTest.evaluate(with: phone) {
                    return (false, "手机号格式不正确")
                }
            }
        }
        
        // 所有验证通过
        return (true, nil)
    }
    
    // 获取密码强度
    func getPasswordStrength(_ password: String) -> (strength: String, level: Int) {
        // 密码强度等级：0-弱，1-中，2-强
        var strengthLevel = 0
        
        // 长度检查
        if password.count >= 8 {
            strengthLevel += 1
        }
        
        // 包含字母和数字检查
        let hasLetter = password.rangeOfCharacter(from: .letters) != nil
        let hasNumber = password.rangeOfCharacter(from: .decimalDigits) != nil
        if hasLetter && hasNumber {
            strengthLevel += 1
        }
        
        // 包含特殊字符检查
        let hasSpecialChar = password.rangeOfCharacter(from: CharacterSet(charactersIn: "!@#$%^&*()-_=+[]{}|;:,.<>?\"'`~")) != nil
        if hasSpecialChar {
            strengthLevel += 1
        }
        
        // 返回密码强度
        switch strengthLevel {
        case 0:
            return ("弱", 0)
        case 1:
            return ("中", 1)
        case 2:
            return ("强", 2)
        default:
            return ("非常强", 3)
        }
    }
}