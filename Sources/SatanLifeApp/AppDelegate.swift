import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    var window: UIWindow?
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // 设置应用样式
        setupAppearance()
        
        // 初始化数据库
        setupDatabase()
        
        // 初始化网络配置
        setupNetwork()
        
        // 初始化主窗口
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.backgroundColor = .white
        
        // 设置根视图控制器
        let tabBarController = MainTabBarController()
        window?.rootViewController = tabBarController
        window?.makeKeyAndVisible()
        
        return true
    }
    
    // 设置应用样式
    private func setupAppearance() {
        // 设置导航栏样式
        UINavigationBar.appearance().barTintColor = .white
        UINavigationBar.appearance().tintColor = .systemBlue
        UINavigationBar.appearance().titleTextAttributes = [
            NSAttributedString.Key.foregroundColor: UIColor.black,
            NSAttributedString.Key.font: UIFont.boldSystemFont(ofSize: 18)
        ]
        
        // 设置标签栏样式
        UITabBar.appearance().barTintColor = .white
        UITabBar.appearance().tintColor = .systemBlue
        
        // 设置表格视图样式
        UITableView.appearance().backgroundColor = .systemGroupedBackground
    }
    
    // 初始化数据库
    private func setupDatabase() {
        // 这里会初始化SQLite数据库
        do {
            let dbManager = DatabaseManager.shared
            try dbManager.setupDatabase()
        } catch {
            print("数据库初始化失败: \(error)")
        }
    }
    
    // 初始化网络配置
    private func setupNetwork() {
        // 设置Alamofire的基础配置
        NetworkManager.shared.setup()
    }
    
    // MARK: UISceneSession Lifecycle
    
    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }
    
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
}