import Foundation
import CoreData

// CoreData错误枚举
enum CoreDataError: Error {
    case persistentStoreError
    case contextError
    case saveError
    case fetchError
    case deleteError
    case invalidData
}

// CoreData管理类
class CoreDataManager {
    // 单例实例
    static let shared = CoreDataManager()
    
    // 私有化构造函数
    private init() {
        // 初始化CoreData
        _ = persistentContainer
    }
    
    // CoreData容器
    private lazy var persistentContainer: NSPersistentContainer = {
        /*
         The persistent container for the application. This implementation
         creates and returns a container, having loaded the store for the
         application to it.
         */
        let container = NSPersistentContainer(name: "SatanLifeModel")
        container.loadPersistentStores(completionHandler: { (storeDescription, error) in
            if let error = error as NSError? {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate.
                // You should not use this function in a shipping application, although it may be useful during development.
                
                /*
                 Typical reasons for an error here include:
                 * The parent directory does not exist, cannot be created, or disallows writing.
                 * The persistent store is not accessible, due to permissions or data protection when the device is locked.
                 * The device is out of space.
                 * The store could not be migrated to the current model version.
                 Check the error message to determine what the actual problem was.
                 */
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        })
        return container
    }()
    
    // 托管对象上下文
    var managedObjectContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    // 新的背景上下文
    func newBackgroundContext() -> NSManagedObjectContext {
        return persistentContainer.newBackgroundContext()
    }
    
    // 保存上下文
    func saveContext() throws {
        let context = managedObjectContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {                
                print("CoreData保存失败: \(error)")
                throw CoreDataError.saveError
            }
        }
    }
    
    // 保存背景上下文
    func saveBackgroundContext(_ context: NSManagedObjectContext) throws {
        if context.hasChanges {
            do {
                try context.save()
            } catch {                
                print("CoreData背景上下文保存失败: \(error)")
                throw CoreDataError.saveError
            }
        }
    }
    
    // 执行获取请求
    func fetch<T: NSManagedObject>(_ entity: T.Type, predicate: NSPredicate? = nil, sortDescriptors: [NSSortDescriptor]? = nil, limit: Int? = nil) throws -> [T] {
        let fetchRequest = T.fetchRequest() as! NSFetchRequest<T>
        
        if let predicate = predicate {
            fetchRequest.predicate = predicate
        }
        
        if let sortDescriptors = sortDescriptors {
            fetchRequest.sortDescriptors = sortDescriptors
        }
        
        if let limit = limit {
            fetchRequest.fetchLimit = limit
        }
        
        do {
            let results = try managedObjectContext.fetch(fetchRequest)
            return results
        } catch {
            print("CoreData获取失败: \(error)")
            throw CoreDataError.fetchError
        }
    }
    
    // 执行背景上下文获取请求
    func fetch<T: NSManagedObject>(_ entity: T.Type, in context: NSManagedObjectContext, predicate: NSPredicate? = nil, sortDescriptors: [NSSortDescriptor]? = nil, limit: Int? = nil) throws -> [T] {
        let fetchRequest = T.fetchRequest() as! NSFetchRequest<T>
        
        if let predicate = predicate {
            fetchRequest.predicate = predicate
        }
        
        if let sortDescriptors = sortDescriptors {
            fetchRequest.sortDescriptors = sortDescriptors
        }
        
        if let limit = limit {
            fetchRequest.fetchLimit = limit
        }
        
        do {
            let results = try context.fetch(fetchRequest)
            return results
        } catch {
            print("CoreData背景上下文获取失败: \(error)")
            throw CoreDataError.fetchError
        }
    }
    
    // 创建新实体
    func create<T: NSManagedObject>(_ entity: T.Type) throws -> T {
        do {
            guard let entity = NSEntityDescription.insertNewObject(forEntityName: String(describing: T.self), into: managedObjectContext) as? T else {
                throw CoreDataError.invalidData
            }
            return entity
        } catch {
            print("CoreData创建实体失败: \(error)")
            throw CoreDataError.invalidData
        }
    }
    
    // 在背景上下文中创建新实体
    func create<T: NSManagedObject>(_ entity: T.Type, in context: NSManagedObjectContext) throws -> T {
        do {
            guard let entity = NSEntityDescription.insertNewObject(forEntityName: String(describing: T.self), into: context) as? T else {
                throw CoreDataError.invalidData
            }
            return entity
        } catch {
            print("CoreData背景上下文创建实体失败: \(error)")
            throw CoreDataError.invalidData
        }
    }
    
    // 删除实体
    func delete(_ object: NSManagedObject) throws {
        managedObjectContext.delete(object)
        try saveContext()
    }
    
    // 在背景上下文中删除实体
    func delete(_ object: NSManagedObject, in context: NSManagedObjectContext) throws {
        context.delete(object)
        try saveBackgroundContext(context)
    }
    
    // 批量删除
    func batchDelete<T: NSManagedObject>(_ entity: T.Type, predicate: NSPredicate? = nil) throws {
        let fetchRequest = T.fetchRequest() as! NSFetchRequest<NSFetchRequestResult>
        
        if let predicate = predicate {
            fetchRequest.predicate = predicate
        }
        
        let batchDeleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        batchDeleteRequest.resultType = .resultTypeObjectIDs
        
        do {
            let result = try managedObjectContext.execute(batchDeleteRequest) as? NSBatchDeleteResult
            
            if let objectIDs = result?.result as? [NSManagedObjectID] {
                let changes = [NSDeletedObjectsKey: objectIDs]
                NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [managedObjectContext])
            }
        } catch {
            print("CoreData批量删除失败: \(error)")
            throw CoreDataError.deleteError
        }
    }
    
    // 备份CoreData存储
    func backupCoreData() throws -> URL {
        do {
            // 获取持久化存储URL
            guard let storeURL = persistentContainer.persistentStoreDescriptions.first?.url else {
                throw CoreDataError.persistentStoreError
            }
            
            // 创建备份目录
            let backupDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let backupFileName = "satan_life_coredata_backup_\(Date().timeIntervalSince1970).sqlite"
            let backupURL = backupDirectory.appendingPathComponent(backupFileName)
            
            // 确保背景任务完成
            persistentContainer.performBackgroundTask { (context) in
                if context.hasChanges {
                    try? context.save()
                }
            }
            
            // 复制持久化存储文件
            try FileManager.default.copyItem(at: storeURL, to: backupURL)
            
            // 复制相关文件
            let storeWalURL = URL(fileURLWithPath: storeURL.path + "-wal")
            let storeShmURL = URL(fileURLWithPath: storeURL.path + "-shm")
            
            if FileManager.default.fileExists(atPath: storeWalURL.path) {
                try FileManager.default.copyItem(at: storeWalURL, to: URL(fileURLWithPath: backupURL.path + "-wal"))
            }
            
            if FileManager.default.fileExists(atPath: storeShmURL.path) {
                try FileManager.default.copyItem(at: storeShmURL, to: URL(fileURLWithPath: backupURL.path + "-shm"))
            }
            
            return backupURL
        } catch {
            print("CoreData备份失败: \(error)")
            throw error
        }
    }
    
    // 恢复CoreData存储
    func restoreCoreData(from backupURL: URL) throws {
        do {
            // 获取持久化存储URL
            guard let storeURL = persistentContainer.persistentStoreDescriptions.first?.url else {
                throw CoreDataError.persistentStoreError
            }
            
            // 检查备份文件是否存在
            if !FileManager.default.fileExists(atPath: backupURL.path) {
                throw NSError(domain: "CoreDataManager", code: 404, userInfo: [NSLocalizedDescriptionKey: "备份文件不存在"])
            }
            
            // 重置持久化存储
            for store in persistentContainer.persistentStores {
                try persistentContainer.persistentStoreCoordinator.remove(store)
            }
            
            // 删除当前的存储文件
            let storeWalURL = URL(fileURLWithPath: storeURL.path + "-wal")
            let storeShmURL = URL(fileURLWithPath: storeURL.path + "-shm")
            
            if FileManager.default.fileExists(atPath: storeURL.path) {
                try FileManager.default.removeItem(at: storeURL)
            }
            
            if FileManager.default.fileExists(atPath: storeWalURL.path) {
                try FileManager.default.removeItem(at: storeWalURL)
            }
            
            if FileManager.default.fileExists(atPath: storeShmURL.path) {
                try FileManager.default.removeItem(at: storeShmURL)
            }
            
            // 复制备份文件
            try FileManager.default.copyItem(at: backupURL, to: storeURL)
            
            let backupWalURL = URL(fileURLWithPath: backupURL.path + "-wal")
            let backupShmURL = URL(fileURLWithPath: backupURL.path + "-shm")
            
            if FileManager.default.fileExists(atPath: backupWalURL.path) {
                try FileManager.default.copyItem(at: backupWalURL, to: storeWalURL)
            }
            
            if FileManager.default.fileExists(atPath: backupShmURL.path) {
                try FileManager.default.copyItem(at: backupShmURL, to: storeShmURL)
            }
            
            // 重新加载持久化存储
            try persistentContainer.persistentStoreCoordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: storeURL, options: nil)
            
            // 重置上下文
            managedObjectContext.reset()
        } catch {
            print("CoreData恢复失败: \(error)")
            throw error
        }
    }
    
    // 清理CoreData缓存
    func cleanCoreData() throws {
        do {
            // 重置上下文
            managedObjectContext.reset()
            
            // 保存空上下文
            try managedObjectContext.save()
        } catch {
            print("CoreData清理失败: \(error)")
            throw error
        }
    }
}

// CoreData扩展

extension NSManagedObject {
    // 保存当前实体
    func save() throws {
        try CoreDataManager.shared.saveContext()
    }
    
    // 删除当前实体
    func delete() throws {
        try CoreDataManager.shared.delete(self)
    }
}

extension NSManagedObjectContext {
    // 执行异步操作
    func performAsync(_ block: @escaping () -> Void) {
        self.perform { block() }
    }
    
    // 执行异步操作并等待结果
    func performAndWaitAsync(_ block: @escaping () -> Void) {
        self.performAndWait { block() }
    }
}