import Foundation
import SQLite

// 数据库错误枚举
enum DatabaseError: Error {
    case connectionFailed
    case tableCreationFailed
    case queryFailed
    case insertFailed
    case updateFailed
    case deleteFailed
    case invalidData
}

// 数据库管理类
class DatabaseManager {
    // 单例实例
    static let shared = DatabaseManager()
    
    // 数据库连接
    private var db: Connection?
    
    // 数据库文件名
    private let databaseFileName = "satan_life.db"
    
    // 数据库路径
    private var databasePath: String {
        let documentsDirectory = NSSearchPathForDirectoriesInDomains(
            .documentDirectory, .userDomainMask, true
        ).first! as String
        
        return documentsDirectory.appending("/").appending(databaseFileName)
    }
    
    // 私有化构造函数
    private init() {
        // 初始化数据库连接
        do {
            db = try Connection(databasePath)
        } catch {
            print("数据库连接失败: \(error)")
        }
    }
    
    // 设置数据库
    func setupDatabase() throws {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        // 开启外键约束
        try db.run("PRAGMA foreign_keys = ON;")
        
        // 创建表
        try createTables()
        
        print("数据库设置成功: \(databasePath)")
    }
    
    // 创建表
    private func createTables() throws {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        do {
            // 创建用户表
            try db.run(UserTable.createTable)
            print("用户表创建成功")
            
            // 创建财务记录表
            try db.run(FinanceRecordTable.createTable)
            print("财务记录表创建成功")
            
            // 创建健康数据表
            try db.run(HealthDataTable.createTable)
            print("健康数据表创建成功")
            
            // 创建物品资产表
            try db.run(AssetTable.createTable)
            print("物品资产表创建成功")
            
            // 创建备忘录表
            try db.run(NoteTable.createTable)
            print("备忘录表创建成功")
            
            // 创建行程安排表
            try db.run(ScheduleTable.createTable)
            print("行程安排表创建成功")
            
            // 创建提醒表
            try db.run(ReminderTable.createTable)
            print("提醒表创建成功")
        } catch {
            print("表创建失败: \(error)")
            throw DatabaseError.tableCreationFailed
        }
    }
    
    // 执行查询
    func executeQuery<T>(_ query: String, parameters: [String: Binding] = [:], mapper: (Statement.Element) -> T?) throws -> [T] {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        do {
            let statement = try db.prepare(query)
            var results: [T] = []
            
            for row in statement {"params":parameters} {
                if let result = mapper(row) {
                    results.append(result)
                }
            }
            
            return results
        } catch {
            print("查询执行失败: \(error)")
            throw DatabaseError.queryFailed
        }
    }
    
    // 执行插入
    func executeInsert(_ query: String, parameters: [String: Binding] = [:]) throws -> Int64 {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        do {
            let statement = try db.prepare(query)
            let rowId = try statement.run(parameters)
            return rowId
        } catch {
            print("插入执行失败: \(error)")
            throw DatabaseError.insertFailed
        }
    }
    
    // 执行更新
    func executeUpdate(_ query: String, parameters: [String: Binding] = [:]) throws -> Int {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        do {
            let statement = try db.prepare(query)
            let changes = try statement.run(parameters)
            return Int(changes)
        } catch {
            print("更新执行失败: \(error)")
            throw DatabaseError.updateFailed
        }
    }
    
    // 执行删除
    func executeDelete(_ query: String, parameters: [String: Binding] = [:]) throws -> Int {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        do {
            let statement = try db.prepare(query)
            let changes = try statement.run(parameters)
            return Int(changes)
        } catch {
            print("删除执行失败: \(error)")
            throw DatabaseError.deleteFailed
        }
    }
    
    // 执行事务
    func executeTransaction(_ block: () throws -> Void) throws {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        do {
            try db.transaction(block)
        } catch {
            print("事务执行失败: \(error)")
            throw error
        }
    }
    
    // 备份数据库
    func backupDatabase() throws -> URL {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        // 关闭数据库连接
        db.close()
        
        do {
            // 创建备份文件路径
            let backupFileName = "satan_life_backup_\(Date().timeIntervalSince1970).db"
            let backupDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let backupURL = backupDirectory.appendingPathComponent(backupFileName)
            
            // 复制数据库文件
            try FileManager.default.copyItem(atPath: databasePath, toPath: backupURL.path)
            
            // 重新打开数据库连接
            db = try Connection(databasePath)
            
            return backupURL
        } catch {
            // 重新打开数据库连接
            db = try? Connection(databasePath)
            
            print("数据库备份失败: \(error)")
            throw error
        }
    }
    
    // 恢复数据库
    func restoreDatabase(from backupURL: URL) throws {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        // 关闭数据库连接
        db.close()
        
        do {
            // 检查备份文件是否存在
            if !FileManager.default.fileExists(atPath: backupURL.path) {
                throw NSError(domain: "DatabaseManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "备份文件不存在"])
            }
            
            // 删除当前数据库文件
            if FileManager.default.fileExists(atPath: databasePath) {
                try FileManager.default.removeItem(atPath: databasePath)
            }
            
            // 复制备份文件到数据库路径
            try FileManager.default.copyItem(atPath: backupURL.path, toPath: databasePath)
            
            // 重新打开数据库连接
            db = try Connection(databasePath)
        } catch {
            // 重新打开数据库连接
            db = try? Connection(databasePath)
            
            print("数据库恢复失败: \(error)")
            throw error
        }
    }
    
    // 真空数据库（优化空间）
    func vacuumDatabase() throws {
        guard let db = db else {
            throw DatabaseError.connectionFailed
        }
        
        do {
            try db.run("VACUUM;")
        } catch {
            print("数据库真空操作失败: \(error)")
            throw error
        }
    }
}

// 表定义

// 用户表
struct UserTable {
    static let tableName = "user"
    
    // 表创建语句
    static let createTable = """
        CREATE TABLE IF NOT EXISTS \(tableName) (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            nickname TEXT,
            email TEXT,
            phone TEXT,
            avatar TEXT,
            gender INTEGER DEFAULT 0,
            birthday TEXT,
            status INTEGER DEFAULT 1,
            last_login_time TEXT,
            login_ip TEXT,
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
    """
}

// 财务记录表
struct FinanceRecordTable {
    static let tableName = "finance_record"
    
    // 表创建语句
    static let createTable = """
        CREATE TABLE IF NOT EXISTS \(tableName) (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            type INTEGER NOT NULL, -- 0: 支出, 1: 收入
            category TEXT NOT NULL,
            amount REAL NOT NULL,
            currency TEXT DEFAULT 'CNY',
            date TEXT NOT NULL,
            description TEXT,
            tags TEXT,
            location TEXT,
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE
        )
    """
}

// 健康数据表
struct HealthDataTable {
    static let tableName = "health_data"
    
    // 表创建语句
    static let createTable = """
        CREATE TABLE IF NOT EXISTS \(tableName) (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            type TEXT NOT NULL, -- weight, blood_pressure, heart_rate, etc.
            value TEXT NOT NULL,
            unit TEXT,
            date TEXT NOT NULL,
            notes TEXT,
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE
        )
    """
}

// 物品资产表
struct AssetTable {
    static let tableName = "asset"
    
    // 表创建语句
    static let createTable = """
        CREATE TABLE IF NOT EXISTS \(tableName) (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            value REAL,
            purchase_date TEXT,
            purchase_location TEXT,
            description TEXT,
            images TEXT, -- JSON数组存储图片URL
            status INTEGER DEFAULT 1, -- 0: 已出售, 1: 在用
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE
        )
    """
}

// 备忘录表
struct NoteTable {
    static let tableName = "note"
    
    // 表创建语句
    static let createTable = """
        CREATE TABLE IF NOT EXISTS \(tableName) (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            content TEXT NOT NULL,
            category TEXT,
            tags TEXT,
            is_important INTEGER DEFAULT 0,
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE
        )
    """
}

// 行程安排表
struct ScheduleTable {
    static let tableName = "schedule"
    
    // 表创建语句
    static let createTable = """
        CREATE TABLE IF NOT EXISTS \(tableName) (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            description TEXT,
            start_time TEXT NOT NULL,
            end_time TEXT NOT NULL,
            location TEXT,
            category TEXT,
            is_all_day INTEGER DEFAULT 0,
            repeat_type INTEGER DEFAULT 0, -- 0: 不重复, 1: 每天, 2: 每周, 3: 每月, 4: 每年
            reminder_time INTEGER, -- 提前提醒时间（分钟）
            status INTEGER DEFAULT 0, -- 0: 未开始, 1: 进行中, 2: 已完成, 3: 已取消
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE
        )
    """
}

// 提醒表
struct ReminderTable {
    static let tableName = "reminder"
    
    // 表创建语句
    static let createTable = """
        CREATE TABLE IF NOT EXISTS \(tableName) (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            user_id INTEGER NOT NULL,
            title TEXT NOT NULL,
            message TEXT,
            reminder_time TEXT NOT NULL,
            repeat_type INTEGER DEFAULT 0,
            is_enabled INTEGER DEFAULT 1,
            created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (user_id) REFERENCES user(id) ON DELETE CASCADE
        )
    """
}