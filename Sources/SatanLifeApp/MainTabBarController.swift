import UIKit

class MainTabBarController: UITabBarController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置标签栏样式
        setupTabBarStyle()
        
        // 添加子控制器
        setupViewControllers()
        
        // 设置代理
        delegate = self
    }
    
    // 设置标签栏样式
    private func setupTabBarStyle() {
        // 设置标签栏背景色
        tabBar.backgroundColor = .white
        
        // 禁用半透明效果
        tabBar.isTranslucent = false
        
        // 设置标签栏阴影
        tabBar.layer.shadowColor = UIColor.black.cgColor
        tabBar.layer.shadowOffset = CGSize(width: 0, height: -1)
        tabBar.layer.shadowOpacity = 0.05
        tabBar.layer.shadowRadius = 2
    }
    
    // 添加子控制器
    private func setupViewControllers() {
        // 创建各个模块的导航控制器
        let homeNavigationController = createNavigationController(
            rootViewController: HomeViewController(),
            title: "首页",
            imageName: "house.fill",
            selectedImageName: "house.fill"
        )
        
        let financeNavigationController = createNavigationController(
            rootViewController: FinanceViewController(),
            title: "财务",
            imageName: "creditcard.fill",
            selectedImageName: "creditcard.fill"
        )
        
        let healthNavigationController = createNavigationController(
            rootViewController: HealthViewController(),
            title: "健康",
            imageName: "heart.fill",
            selectedImageName: "heart.fill"
        )
        
        let assetNavigationController = createNavigationController(
            rootViewController: AssetViewController(),
            title: "资产",
            imageName: "briefcase.fill",
            selectedImageName: "briefcase.fill"
        )
        
        let noteNavigationController = createNavigationController(
            rootViewController: NoteViewController(),
            title: "笔记",
            imageName: "note.text.fill",
            selectedImageName: "note.text.fill"
        )
        
        let tripNavigationController = createNavigationController(
            rootViewController: TripViewController(),
            title: "行程",
            imageName: "map.fill",
            selectedImageName: "map.fill"
        )
        
        let settingsNavigationController = createNavigationController(
            rootViewController: SettingsViewController(),
            title: "设置",
            imageName: "gear.fill",
            selectedImageName: "gear.fill"
        )
        
        // 设置子控制器
        viewControllers = [
            homeNavigationController,
            financeNavigationController,
            healthNavigationController,
            assetNavigationController,
            noteNavigationController,
            tripNavigationController,
            settingsNavigationController
        ]
        
        // 检查上次选中的标签页
        if let lastSelectedIndex = UserDefaults.standard.object(forKey: "lastSelectedTabIndex") as? Int {
            selectedIndex = lastSelectedIndex
        }
    }
    
    // 创建导航控制器
    private func createNavigationController(
        rootViewController: UIViewController,
        title: String,
        imageName: String,
        selectedImageName: String
    ) -> UINavigationController {
        // 设置根视图控制器标题和标签
        rootViewController.title = title
        
        // 创建导航控制器
        let navigationController = UINavigationController(rootViewController: rootViewController)
        
        // 设置标签栏图标
        let image = UIImage(systemName: imageName)
        let selectedImage = UIImage(systemName: selectedImageName)
        navigationController.tabBarItem = UITabBarItem(title: title, image: image, selectedImage: selectedImage)
        
        // 设置标签栏标题颜色
        let normalAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.gray
        ]
        let selectedAttributes: [NSAttributedString.Key: Any] = [
            .foregroundColor: UIColor.systemBlue
        ]
        navigationController.tabBarItem.setTitleTextAttributes(normalAttributes, for: .normal)
        navigationController.tabBarItem.setTitleTextAttributes(selectedAttributes, for: .selected)
        
        // 设置导航栏样式
        navigationController.navigationBar.prefersLargeTitles = true
        navigationController.navigationItem.largeTitleDisplayMode = .always
        
        return navigationController
    }
}

// MARK: - UITabBarControllerDelegate

extension MainTabBarController: UITabBarControllerDelegate {
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
        // 保存选中的标签页索引
        UserDefaults.standard.set(selectedIndex, forKey: "lastSelectedTabIndex")
        
        // 检查是否是第一次选中该标签页，如果是则刷新数据
        if let navigationController = viewController as? UINavigationController,
           let rootViewController = navigationController.viewControllers.first {
            // 这里可以根据不同的视图控制器类型执行不同的操作
            if let refreshableViewController = rootViewController as? Refreshable {
                refreshableViewController.refreshData()
            }
        }
    }
}

// MARK: - 刷新协议

protocol Refreshable {
    func refreshData()
}