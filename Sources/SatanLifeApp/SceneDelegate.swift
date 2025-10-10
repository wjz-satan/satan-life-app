import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    
    var window: UIWindow?
    
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        // 确保scene是一个UIWindowScene
        guard let windowScene = (scene as? UIWindowScene) else {
            return
        }
        
        // 初始化窗口
        window = UIWindow(windowScene: windowScene)
        window?.backgroundColor = .white
        
        // 设置根视图控制器
        let tabBarController = MainTabBarController()
        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
        
        // 处理连接选项
        if let userActivity = connectionOptions.userActivities.first ?? session.stateRestorationActivity {
            // 处理用户活动，例如从Universal Links启动
            if !configure(window: window, with: userActivity) {
                print("Failed to configure scene with userActivity: \(userActivity)")
            }
        }
    }
    
    func sceneDidDisconnect(_ scene: UIScene) {
        // 当场景断开连接时调用
        // 释放与该场景关联的任何资源
    }
    
    func sceneDidBecomeActive(_ scene: UIScene) {
        // 当场景变为活动状态时调用
        // 恢复被非活动状态暂停的任务
        // 更新用户界面以反映当前状态
        
        // 检查是否有未读通知
        NotificationManager.shared.checkForUnreadNotifications()
    }
    
    func sceneWillResignActive(_ scene: UIScene) {
        // 当场景即将从活动状态变为非活动状态时调用
        // 保存数据，暂停定时器等
    }
    
    func sceneWillEnterForeground(_ scene: UIScene) {
        // 当场景即将从后台进入前台时调用
        // 取消场景进入后台时的准备工作
        
        // 刷新数据
        refreshDataIfNeeded()
    }
    
    func sceneDidEnterBackground(_ scene: UIScene) {
        // 当场景进入后台时调用
        // 保存数据，释放共享资源，存储足够的场景状态以恢复用户界面
        
        // 保存应用状态
        saveAppState()
        
        // 清理缓存
        CacheManager.shared.cleanupCache()
    }
    
    // MARK: - 状态恢复和用户活动
    
    func stateRestorationActivity(for scene: UIScene) -> NSUserActivity? {
        // 提供一个用户活动对象，用于在应用重新启动时恢复此场景的状态
        let userActivity = NSUserActivity(activityType: "com.satanlife.app.state.restoration")
        
        // 保存必要的状态信息
        if let tabBarController = window?.rootViewController as? UITabBarController {
            userActivity.userInfo = ["selectedTabIndex": tabBarController.selectedIndex]
        }
        
        return userActivity
    }
    
    private func configure(window: UIWindow?, with userActivity: NSUserActivity) -> Bool {
        // 从用户活动中恢复应用状态
        if userActivity.activityType == "com.satanlife.app.state.restoration" {
            if let tabBarController = window?.rootViewController as? UITabBarController,
               let selectedIndex = userActivity.userInfo?["selectedTabIndex"] as? Int {
                tabBarController.selectedIndex = selectedIndex
            }
            return true
        }
        // 处理其他类型的用户活动
        return false
    }
    
    // MARK: - 辅助方法
    
    private func refreshDataIfNeeded() {
        // 检查上次刷新时间，如果超过阈值则刷新数据
        if let lastRefreshDate = UserDefaults.standard.object(forKey: "lastDataRefreshDate") as? Date {
            let timeInterval = Date().timeIntervalSince(lastRefreshDate)
            if timeInterval > 300 { // 5分钟
                DataSyncManager.shared.syncAllData()
            }
        } else {
            // 首次启动，立即刷新数据
            DataSyncManager.shared.syncAllData()
        }
    }
    
    private func saveAppState() {
        // 保存当前的应用状态
        UserDefaults.standard.set(Date(), forKey: "lastAppStateSaveDate")
        
        // 保存当前选中的标签页索引
        if let tabBarController = window?.rootViewController as? UITabBarController {
            UserDefaults.standard.set(tabBarController.selectedIndex, forKey: "lastSelectedTabIndex")
        }
    }
}