import Foundation

// 数据库管理器，负责管理应用的本地数据存储、查询、更新和删除等操作
class DatabaseManager {
    // 单例实例
    static let shared = DatabaseManager()
    
    // 文件管理器
    private let fileManager = FileManager.default
    
    // 数据库文件路径
    private var databasePath: String {
        // 获取文档目录
        guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            fatalError("无法访问文档目录")
        }
        
        // 确保数据库目录存在
        let databaseDirectory = documentsDirectory.appendingPathComponent("Database", isDirectory: true)
        if !fileManager.fileExists(atPath: databaseDirectory.path) {
            do {
                try fileManager.createDirectory(at: databaseDirectory, withIntermediateDirectories: true, attributes: nil)
            } catch {
                fatalError("创建数据库目录失败: \(error.localizedDescription)")
            }
        }
        
        return databaseDirectory.path
    }
    
    // 数据模型文件路径
    private func getFilePath(for fileName: String) -> String {
        return "\(databasePath)/\(fileName).json"
    }
    
    // 读取数据
    private func readData<T: Codable>(from fileName: String, type: T.Type) -> T? {
        let filePath = getFilePath(for: fileName)
        
        // 检查文件是否存在
        guard fileManager.fileExists(atPath: filePath) else {
            return nil
        }
        
        // 读取文件数据
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: filePath)) else {
            return nil
        }
        
        // 解析JSON数据
        do {
            let decoder = JSONDecoder()
            // 设置日期解码策略
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode(type, from: data)
        } catch {
            print("解析\(fileName)数据失败: \(error.localizedDescription)")
            return nil
        }
    }
    
    // 写入数据
    private func writeData<T: Codable>(_ data: T, to fileName: String) -> Bool {
        let filePath = getFilePath(for: fileName)
        
        // 编码数据为JSON
        do {
            let encoder = JSONEncoder()
            // 设置日期编码策略
            encoder.dateEncodingStrategy = .iso8601
            let jsonData = try encoder.encode(data)
            
            // 写入文件
            try jsonData.write(to: URL(fileURLWithPath: filePath))
            return true
        } catch {
            print("写入\(fileName)数据失败: \(error.localizedDescription)")
            return false
        }
    }
    
    // 用户相关操作
    // 获取用户
    func getUser(username: String) -> UserModel? {
        // 读取所有用户
        guard let users = readData(from: "users", type: [String: UserModel].self) else {
            return nil
        }
        
        // 查找指定用户名的用户
        return users[username]
    }
    
    // 获取用户（通过ID）
    func getUser(id: String) -> UserModel? {
        // 读取所有用户
        guard let users = readData(from: "users", type: [String: UserModel].self) else {
            return nil
        }
        
        // 遍历查找指定ID的用户
        for user in users.values {
            if user.id == id {
                return user
            }
        }
        
        return nil
    }
    
    // 获取所有用户
    func getAllUsers() -> [UserModel] {
        guard let users = readData(from: "users", type: [String: UserModel].self) else {
            return []
        }
        
        return Array(users.values)
    }
    
    // 插入用户
    func insertUser(user: UserModel) -> Bool {
        // 读取所有用户
        var users = readData(from: "users", type: [String: UserModel].self) ?? [:]
        
        // 检查用户是否已存在
        if users[user.username] != nil {
            return false
        }
        
        // 添加用户
        users[user.username] = user
        
        // 保存用户数据
        return writeData(users, to: "users")
    }
    
    // 更新用户
    func updateUser(user: UserModel) -> Bool {
        // 读取所有用户
        var users = readData(from: "users", type: [String: UserModel].self) ?? [:]
        
        // 检查用户是否存在
        if users[user.username] == nil {
            return false
        }
        
        // 更新用户
        users[user.username] = user
        
        // 保存用户数据
        return writeData(users, to: "users")
    }
    
    // 删除用户
    func deleteUser(username: String) -> Bool {
        // 读取所有用户
        var users = readData(from: "users", type: [String: UserModel].self) ?? [:]
        
        // 检查用户是否存在
        if users[username] == nil {
            return false
        }
        
        // 删除用户
        users.removeValue(forKey: username)
        
        // 保存用户数据
        return writeData(users, to: "users")
    }
    
    // 财务记录相关操作
    // 获取用户的财务记录
    func getFinanceRecords(userId: String, date: Date? = nil) -> [FinanceRecord] {
        // 构建文件名
        let fileName = "finance_records_\(userId)"
        
        // 读取所有财务记录
        guard let records = readData(from: fileName, type: [String: FinanceRecord].self) else {
            return []
        }
        
        // 如果指定了日期，筛选该日期的记录
        if let targetDate = date {
            let calendar = Calendar.current
            let targetDateComponents = calendar.dateComponents([.year, .month, .day], from: targetDate)
            
            return records.values.filter {
                let recordDateComponents = calendar.dateComponents([.year, .month, .day], from: $0.createTime)
                return recordDateComponents.year == targetDateComponents.year &&
                       recordDateComponents.month == targetDateComponents.month &&
                       recordDateComponents.day == targetDateComponents.day
            }
        } else {
            // 返回所有记录
            return Array(records.values).sorted { $0.createTime > $1.createTime }
        }
    }
    
    // 获取财务记录（通过ID）
    func getFinanceRecord(userId: String, recordId: String) -> FinanceRecord? {
        // 构建文件名
        let fileName = "finance_records_\(userId)"
        
        // 读取所有财务记录
        guard let records = readData(from: fileName, type: [String: FinanceRecord].self) else {
            return nil
        }
        
        // 返回指定ID的记录
        return records[recordId]
    }
    
    // 插入财务记录
    func insertFinanceRecord(record: FinanceRecord) -> Bool {
        // 构建文件名
        let fileName = "finance_records_\(record.userId)"
        
        // 读取所有财务记录
        var records = readData(from: fileName, type: [String: FinanceRecord].self) ?? [:]
        
        // 添加记录
        records[record.id] = record
        
        // 保存记录数据
        return writeData(records, to: fileName)
    }
    
    // 更新财务记录
    func updateFinanceRecord(record: FinanceRecord) -> Bool {
        // 构建文件名
        let fileName = "finance_records_\(record.userId)"
        
        // 读取所有财务记录
        var records = readData(from: fileName, type: [String: FinanceRecord].self) ?? [:]
        
        // 检查记录是否存在
        if records[record.id] == nil {
            return false
        }
        
        // 更新记录
        records[record.id] = record
        
        // 保存记录数据
        return writeData(records, to: fileName)
    }
    
    // 删除财务记录
    func deleteFinanceRecord(userId: String, recordId: String) -> Bool {
        // 构建文件名
        let fileName = "finance_records_\(userId)"
        
        // 读取所有财务记录
        var records = readData(from: fileName, type: [String: FinanceRecord].self) ?? [:]
        
        // 检查记录是否存在
        if records[recordId] == nil {
            return false
        }
        
        // 删除记录
        records.removeValue(forKey: recordId)
        
        // 保存记录数据
        return writeData(records, to: fileName)
    }
    
    // 健康数据相关操作
    // 获取用户的健康数据
    func getHealthData(userId: String, type: HealthDataType? = nil, date: Date? = nil) -> [HealthData] {
        // 构建文件名
        let fileName = "health_data_\(userId)"
        
        // 读取所有健康数据
        guard let data = readData(from: fileName, type: [String: HealthData].self) else {
            return []
        }
        
        var result = Array(data.values)
        
        // 如果指定了类型，筛选该类型的数据
        if let targetType = type {
            result = result.filter { $0.type == targetType }
        }
        
        // 如果指定了日期，筛选该日期的数据
        if let targetDate = date {
            let calendar = Calendar.current
            let targetDateComponents = calendar.dateComponents([.year, .month, .day], from: targetDate)
            
            result = result.filter {
                let dataDateComponents = calendar.dateComponents([.year, .month, .day], from: $0.createTime)
                return dataDateComponents.year == targetDateComponents.year &&
                       dataDateComponents.month == targetDateComponents.month &&
                       dataDateComponents.day == targetDateComponents.day
            }
        }
        
        // 按时间排序
        return result.sorted { $0.createTime > $1.createTime }
    }
    
    // 获取健康数据（通过ID）
    func getHealthData(userId: String, dataId: String) -> HealthData? {
        // 构建文件名
        let fileName = "health_data_\(userId)"
        
        // 读取所有健康数据
        guard let data = readData(from: fileName, type: [String: HealthData].self) else {
            return nil
        }
        
        // 返回指定ID的数据
        return data[dataId]
    }
    
    // 插入健康数据
    func insertHealthData(data: HealthData) -> Bool {
        // 构建文件名
        let fileName = "health_data_\(data.userId)"
        
        // 读取所有健康数据
        var healthData = readData(from: fileName, type: [String: HealthData].self) ?? [:]
        
        // 添加数据
        healthData[data.id] = data
        
        // 保存数据
        return writeData(healthData, to: fileName)
    }
    
    // 更新健康数据
    func updateHealthData(data: HealthData) -> Bool {
        // 构建文件名
        let fileName = "health_data_\(data.userId)"
        
        // 读取所有健康数据
        var healthData = readData(from: fileName, type: [String: HealthData].self) ?? [:]
        
        // 检查数据是否存在
        if healthData[data.id] == nil {
            return false
        }
        
        // 更新数据
        healthData[data.id] = data
        
        // 保存数据
        return writeData(healthData, to: fileName)
    }
    
    // 删除健康数据
    func deleteHealthData(userId: String, dataId: String) -> Bool {
        // 构建文件名
        let fileName = "health_data_\(userId)"
        
        // 读取所有健康数据
        var healthData = readData(from: fileName, type: [String: HealthData].self) ?? [:]
        
        // 检查数据是否存在
        if healthData[dataId] == nil {
            return false
        }
        
        // 删除数据
        healthData.removeValue(forKey: dataId)
        
        // 保存数据
        return writeData(healthData, to: fileName)
    }
    
    // 资产相关操作
    // 获取用户的资产
    func getAssets(userId: String, category: AssetCategory? = nil, status: AssetStatus? = nil) -> [Asset] {
        // 构建文件名
        let fileName = "assets_\(userId)"
        
        // 读取所有资产
        guard let assets = readData(from: fileName, type: [String: Asset].self) else {
            return []
        }
        
        var result = Array(assets.values)
        
        // 如果指定了类别，筛选该类别的资产
        if let targetCategory = category {
            result = result.filter { $0.category == targetCategory.name }
        }
        
        // 如果指定了状态，筛选该状态的资产
        if let targetStatus = status {
            result = result.filter { $0.status == targetStatus }
        }
        
        // 按创建时间排序
        return result.sorted { $0.createTime > $1.createTime }
    }
    
    // 获取资产（通过ID）
    func getAsset(userId: String, assetId: String) -> Asset? {
        // 构建文件名
        let fileName = "assets_\(userId)"
        
        // 读取所有资产
        guard let assets = readData(from: fileName, type: [String: Asset].self) else {
            return nil
        }
        
        // 返回指定ID的资产
        return assets[assetId]
    }
    
    // 插入资产
    func insertAsset(asset: Asset) -> Bool {
        // 构建文件名
        let fileName = "assets_\(asset.userId)"
        
        // 读取所有资产
        var assets = readData(from: fileName, type: [String: Asset].self) ?? [:]
        
        // 添加资产
        assets[asset.id] = asset
        
        // 保存资产
        return writeData(assets, to: fileName)
    }
    
    // 更新资产
    func updateAsset(asset: Asset) -> Bool {
        // 构建文件名
        let fileName = "assets_\(asset.userId)"
        
        // 读取所有资产
        var assets = readData(from: fileName, type: [String: Asset].self) ?? [:]
        
        // 检查资产是否存在
        if assets[asset.id] == nil {
            return false
        }
        
        // 更新资产
        assets[asset.id] = asset
        
        // 保存资产
        return writeData(assets, to: fileName)
    }
    
    // 删除资产
    func deleteAsset(userId: String, assetId: String) -> Bool {
        // 构建文件名
        let fileName = "assets_\(userId)"
        
        // 读取所有资产
        var assets = readData(from: fileName, type: [String: Asset].self) ?? [:]
        
        // 检查资产是否存在
        if assets[assetId] == nil {
            return false
        }
        
        // 删除资产
        assets.removeValue(forKey: assetId)
        
        // 保存资产
        return writeData(assets, to: fileName)
    }
    
    // 备忘录相关操作
    // 获取用户的备忘录
    func getNotes(userId: String, category: String? = nil) -> [Note] {
        // 构建文件名
        let fileName = "notes_\(userId)"
        
        // 读取所有备忘录
        guard let notes = readData(from: fileName, type: [String: Note].self) else {
            return []
        }
        
        var result = Array(notes.values)
        
        // 如果指定了类别，筛选该类别的备忘录
        if let targetCategory = category {
            result = result.filter { $0.category == targetCategory }
        }
        
        // 按更新时间排序
        return result.sorted { $0.updateTime > $1.updateTime }
    }
    
    // 获取备忘录（通过ID）
    func getNote(userId: String, noteId: String) -> Note? {
        // 构建文件名
        let fileName = "notes_\(userId)"
        
        // 读取所有备忘录
        guard let notes = readData(from: fileName, type: [String: Note].self) else {
            return nil
        }
        
        // 返回指定ID的备忘录
        return notes[noteId]
    }
    
    // 插入备忘录
    func insertNote(note: Note) -> Bool {
        // 构建文件名
        let fileName = "notes_\(note.userId)"
        
        // 读取所有备忘录
        var notes = readData(from: fileName, type: [String: Note].self) ?? [:]
        
        // 添加备忘录
        notes[note.id] = note
        
        // 保存备忘录
        return writeData(notes, to: fileName)
    }
    
    // 更新备忘录
    func updateNote(note: Note) -> Bool {
        // 构建文件名
        let fileName = "notes_\(note.userId)"
        
        // 读取所有备忘录
        var notes = readData(from: fileName, type: [String: Note].self) ?? [:]
        
        // 检查备忘录是否存在
        if notes[note.id] == nil {
            return false
        }
        
        // 更新备忘录
        notes[note.id] = note
        
        // 保存备忘录
        return writeData(notes, to: fileName)
    }
    
    // 删除备忘录
    func deleteNote(userId: String, noteId: String) -> Bool {
        // 构建文件名
        let fileName = "notes_\(userId)"
        
        // 读取所有备忘录
        var notes = readData(from: fileName, type: [String: Note].self) ?? [:]
        
        // 检查备忘录是否存在
        if notes[noteId] == nil {
            return false
        }
        
        // 删除备忘录
        notes.removeValue(forKey: noteId)
        
        // 保存备忘录
        return writeData(notes, to: fileName)
    }
    
    // 行程相关操作
    // 获取用户的行程
    func getSchedules(userId: String, category: String? = nil, status: ScheduleStatus? = nil, date: Date? = nil) -> [Schedule] {
        // 构建文件名
        let fileName = "schedules_\(userId)"
        
        // 读取所有行程
        guard let schedules = readData(from: fileName, type: [String: Schedule].self) else {
            return []
        }
        
        var result = Array(schedules.values)
        
        // 如果指定了类别，筛选该类别的行程
        if let targetCategory = category {
            result = result.filter { $0.category == targetCategory }
        }
        
        // 如果指定了状态，筛选该状态的行程
        if let targetStatus = status {
            result = result.filter { $0.status == targetStatus }
        }
        
        // 如果指定了日期，筛选该日期的行程
        if let targetDate = date {
            let calendar = Calendar.current
            let targetDateComponents = calendar.dateComponents([.year, .month, .day], from: targetDate)
            
            result = result.filter {
                guard let startTime = $0.startTime else {
                    return false
                }
                let scheduleDateComponents = calendar.dateComponents([.year, .month, .day], from: startTime)
                return scheduleDateComponents.year == targetDateComponents.year &&
                       scheduleDateComponents.month == targetDateComponents.month &&
                       scheduleDateComponents.day == targetDateComponents.day
            }
        }
        
        // 按开始时间排序
        return result.sorted { $0.startTime ?? Date() > $1.startTime ?? Date() }
    }
    
    // 获取行程（通过ID）
    func getSchedule(userId: String, scheduleId: String) -> Schedule? {
        // 构建文件名
        let fileName = "schedules_\(userId)"
        
        // 读取所有行程
        guard let schedules = readData(from: fileName, type: [String: Schedule].self) else {
            return nil
        }
        
        // 返回指定ID的行程
        return schedules[scheduleId]
    }
    
    // 插入行程
    func insertSchedule(schedule: Schedule) -> Bool {
        // 构建文件名
        let fileName = "schedules_\(schedule.userId)"
        
        // 读取所有行程
        var schedules = readData(from: fileName, type: [String: Schedule].self) ?? [:]
        
        // 添加行程
        schedules[schedule.id] = schedule
        
        // 保存行程
        return writeData(schedules, to: fileName)
    }
    
    // 更新行程
    func updateSchedule(schedule: Schedule) -> Bool {
        // 构建文件名
        let fileName = "schedules_\(schedule.userId)"
        
        // 读取所有行程
        var schedules = readData(from: fileName, type: [String: Schedule].self) ?? [:]
        
        // 检查行程是否存在
        if schedules[schedule.id] == nil {
            return false
        }
        
        // 更新行程
        schedules[schedule.id] = schedule
        
        // 保存行程
        return writeData(schedules, to: fileName)
    }
    
    // 删除行程
    func deleteSchedule(userId: String, scheduleId: String) -> Bool {
        // 构建文件名
        let fileName = "schedules_\(userId)"
        
        // 读取所有行程
        var schedules = readData(from: fileName, type: [String: Schedule].self) ?? [:]
        
        // 检查行程是否存在
        if schedules[scheduleId] == nil {
            return false
        }
        
        // 删除行程
        schedules.removeValue(forKey: scheduleId)
        
        // 保存行程
        return writeData(schedules, to: fileName)
    }
    
    // 提醒相关操作
    // 获取用户的提醒
    func getReminders(userId: String, status: String? = nil, date: Date? = nil) -> [Reminder] {
        // 构建文件名
        let fileName = "reminders_\(userId)"
        
        // 读取所有提醒
        guard let reminders = readData(from: fileName, type: [String: Reminder].self) else {
            return []
        }
        
        var result = Array(reminders.values)
        
        // 如果指定了状态，筛选该状态的提醒
        if let targetStatus = status {
            result = result.filter { $0.status == targetStatus }
        }
        
        // 如果指定了日期，筛选该日期的提醒
        if let targetDate = date {
            let calendar = Calendar.current
            let targetDateComponents = calendar.dateComponents([.year, .month, .day], from: targetDate)
            
            result = result.filter {
                let reminderDateComponents = calendar.dateComponents([.year, .month, .day], from: $0.reminderTime)
                return reminderDateComponents.year == targetDateComponents.year &&
                       reminderDateComponents.month == targetDateComponents.month &&
                       reminderDateComponents.day == targetDateComponents.day
            }
        }
        
        // 按提醒时间排序
        return result.sorted { $0.reminderTime < $1.reminderTime }
    }
    
    // 获取提醒（通过ID）
    func getReminder(userId: String, reminderId: String) -> Reminder? {
        // 构建文件名
        let fileName = "reminders_\(userId)"
        
        // 读取所有提醒
        guard let reminders = readData(from: fileName, type: [String: Reminder].self) else {
            return nil
        }
        
        // 返回指定ID的提醒
        return reminders[reminderId]
    }
    
    // 插入提醒
    func insertReminder(reminder: Reminder) -> Bool {
        // 构建文件名
        let fileName = "reminders_\(reminder.userId)"
        
        // 读取所有提醒
        var reminders = readData(from: fileName, type: [String: Reminder].self) ?? [:]
        
        // 添加提醒
        reminders[reminder.id] = reminder
        
        // 保存提醒
        return writeData(reminders, to: fileName)
    }
    
    // 更新提醒
    func updateReminder(reminder: Reminder) -> Bool {
        // 构建文件名
        let fileName = "reminders_\(reminder.userId)"
        
        // 读取所有提醒
        var reminders = readData(from: fileName, type: [String: Reminder].self) ?? [:]
        
        // 检查提醒是否存在
        if reminders[reminder.id] == nil {
            return false
        }
        
        // 更新提醒
        reminders[reminder.id] = reminder
        
        // 保存提醒
        return writeData(reminders, to: fileName)
    }
    
    // 删除提醒
    func deleteReminder(userId: String, reminderId: String) -> Bool {
        // 构建文件名
        let fileName = "reminders_\(userId)"
        
        // 读取所有提醒
        var reminders = readData(from: fileName, type: [String: Reminder].self) ?? [:]
        
        // 检查提醒是否存在
        if reminders[reminderId] == nil {
            return false
        }
        
        // 删除提醒
        reminders.removeValue(forKey: reminderId)
        
        // 保存提醒
        return writeData(reminders, to: fileName)
    }
    
    // 导出数据
    func exportData(completion: @escaping (URL?) -> Void) {
        // 获取文档目录
        guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            completion(nil)
            return
        }
        
        // 创建导出文件路径
        let timestamp = Date().timeIntervalSince1970
        let exportFileName = "SatanLifeApp_Backup_\(timestamp).zip"
        let exportFilePath = documentsDirectory.appendingPathComponent(exportFileName)
        
        // 获取数据库目录
        let databaseDirectory = URL(fileURLWithPath: databasePath)
        
        // 执行导出操作（这里简化处理，实际应用中可以使用ZipArchive等库）
        // 这里只是复制数据库目录到导出文件
        do {
            // 检查导出文件是否存在
            if fileManager.fileExists(atPath: exportFilePath.path) {
                try fileManager.removeItem(at: exportFilePath)
            }
            
            // 复制数据库目录到导出文件
            // 注意：这里只是示例，实际应该使用正确的压缩方法
            try fileManager.copyItem(at: databaseDirectory, to: exportFilePath)
            
            completion(exportFilePath)
        } catch {
            print("导出数据失败: \(error.localizedDescription)")
            completion(nil)
        }
    }
    
    // 导入数据
    func importData(from fileURL: URL, completion: @escaping (Bool) -> Void) {
        // 获取数据库目录
        let databaseDirectory = URL(fileURLWithPath: databasePath)
        
        // 执行导入操作（这里简化处理，实际应用中可以使用ZipArchive等库）
        // 这里只是复制导入文件到数据库目录
        do {
            // 检查数据库目录是否存在
            if fileManager.fileExists(atPath: databaseDirectory.path) {
                // 删除现有数据库目录
                try fileManager.removeItem(at: databaseDirectory)
            }
            
            // 创建数据库目录
            try fileManager.createDirectory(at: databaseDirectory, withIntermediateDirectories: true, attributes: nil)
            
            // 复制导入文件到数据库目录
            // 注意：这里只是示例，实际应该使用正确的解压方法
            try fileManager.copyItem(at: fileURL, to: databaseDirectory)
            
            completion(true)
        } catch {
            print("导入数据失败: \(error.localizedDescription)")
            completion(false)
        }
    }
    
    // 清空所有数据
    func clearAllData() -> Bool {
        // 获取数据库目录
        let databaseDirectory = URL(fileURLWithPath: databasePath)
        
        // 检查数据库目录是否存在
        guard fileManager.fileExists(atPath: databaseDirectory.path) else {
            return true
        }
        
        // 删除数据库目录
        do {
            try fileManager.removeItem(at: databaseDirectory)
            return true
        } catch {
            print("清空数据失败: \(error.localizedDescription)")
            return false
        }
    }
    
    // 获取数据库大小
    func getDatabaseSize() -> Int64 {
        // 获取数据库目录
        let databaseDirectory = URL(fileURLWithPath: databasePath)
        
        // 检查数据库目录是否存在
        guard fileManager.fileExists(atPath: databaseDirectory.path) else {
            return 0
        }
        
        // 计算目录大小
        do {
            let attributes = try fileManager.attributesOfItem(atPath: databaseDirectory.path)
            if let size = attributes[.size] as? Int64 {
                return size
            }
        } catch {
            print("获取数据库大小失败: \(error.localizedDescription)")
        }
        
        return 0
    }
    
    // 获取数据库大小描述
    func getDatabaseSizeDescription() -> String {
        let size = getDatabaseSize()
        
        // 转换为合适的单位
        if size < 1024 {
            return "\(size) B"
        } else if size < 1048576 {
            let kbSize = Double(size) / 1024.0
            return String(format: "%.2f KB", kbSize)
        } else if size < 1073741824 {
            let mbSize = Double(size) / 1048576.0
            return String(format: "%.2f MB", mbSize)
        } else {
            let gbSize = Double(size) / 1073741824.0
            return String(format: "%.2f GB", gbSize)
        }
    }
    
    // 检查数据库完整性
    func checkDatabaseIntegrity() -> Bool {
        // 检查关键文件是否存在
        let requiredFiles = ["users"]
        
        for file in requiredFiles {
            let filePath = getFilePath(for: file)
            if !fileManager.fileExists(atPath: filePath) {
                return false
            }
        }
        
        // 检查数据格式是否正确
        for file in requiredFiles {
            if file == "users" {
                if readData(from: file, type: [String: UserModel].self) == nil {
                    return false
                }
            }
        }
        
        return true
    }
    
    // 备份数据
    func backupData(completion: @escaping (URL?) -> Void) {
        // 获取文档目录
        guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            completion(nil)
            return
        }
        
        // 创建备份目录
        let backupDirectory = documentsDirectory.appendingPathComponent("Backups", isDirectory: true)
        if !fileManager.fileExists(atPath: backupDirectory.path) {
            do {
                try fileManager.createDirectory(at: backupDirectory, withIntermediateDirectories: true, attributes: nil)
            } catch {
                print("创建备份目录失败: \(error.localizedDescription)")
                completion(nil)
                return
            }
        }
        
        // 创建备份文件名
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestamp = dateFormatter.string(from: Date())
        let backupFileName = "Backup_\(timestamp).zip"
        let backupFilePath = backupDirectory.appendingPathComponent(backupFileName)
        
        // 执行备份操作（这里简化处理，实际应用中可以使用ZipArchive等库）
        exportData { (exportURL) in
            guard let exportURL = exportURL else {
                completion(nil)
                return
            }
            
            do {
                // 移动导出文件到备份目录
                if self.fileManager.fileExists(atPath: backupFilePath.path) {
                    try self.fileManager.removeItem(at: backupFilePath)
                }
                
                try self.fileManager.moveItem(at: exportURL, to: backupFilePath)
                
                completion(backupFilePath)
            } catch {
                print("备份数据失败: \(error.localizedDescription)")
                completion(nil)
            }
        }
    }
    
    // 恢复数据
    func restoreData(from backupURL: URL, completion: @escaping (Bool) -> Void) {
        // 执行恢复操作
        importData(from: backupURL) { (success) in
            completion(success)
        }
    }
    
    // 获取所有备份
    func getAllBackups() -> [URL] {
        // 获取文档目录
        guard let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return []
        }
        
        // 获取备份目录
        let backupDirectory = documentsDirectory.appendingPathComponent("Backups", isDirectory: true)
        
        // 检查备份目录是否存在
        guard fileManager.fileExists(atPath: backupDirectory.path) else {
            return []
        }
        
        // 读取备份文件
        do {
            let backupFiles = try fileManager.contentsOfDirectory(at: backupDirectory, includingPropertiesForKeys: nil, options: [])
            return backupFiles.sorted { $0.lastPathComponent > $1.lastPathComponent }
        } catch {
            print("获取备份列表失败: \(error.localizedDescription)")
            return []
        }
    }
    
    // 删除备份
    func deleteBackup(at backupURL: URL) -> Bool {
        // 检查备份文件是否存在
        guard fileManager.fileExists(atPath: backupURL.path) else {
            return false
        }
        
        // 删除备份文件
        do {
            try fileManager.removeItem(at: backupURL)
            return true
        } catch {
            print("删除备份失败: \(error.localizedDescription)")
            return false
        }
    }
}