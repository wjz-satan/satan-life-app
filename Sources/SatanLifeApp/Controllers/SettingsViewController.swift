import UIKit
import Alamofire

class SettingsViewController: UIViewController {
    
    // 表格视图
    private let tableView: UITableView = {
        let tableView = UITableView()
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        return tableView
    }()
    
    // 分区数据
    private let sections = [
        SettingSection(title: "账户管理", items: [
            SettingItem(title: "个人资料", icon: "person.circle", accessory: .disclosureIndicator),
            SettingItem(title: "账户安全", icon: "lock.circle", accessory: .disclosureIndicator),
            SettingItem(title: "隐私设置", icon: "shield.circle", accessory: .disclosureIndicator)
        ]),
        SettingSection(title: "应用设置", items: [
            SettingItem(title: "通知设置", icon: "bell.circle", accessory: .disclosureIndicator),
            SettingItem(title: "数据备份与恢复", icon: "icloud.circle", accessory: .disclosureIndicator),
            SettingItem(title: "清除缓存", icon: "trash.circle", accessory: .none)
        ]),
        SettingSection(title: "关于", items: [
            SettingItem(title: "关于应用", icon: "info.circle", accessory: .disclosureIndicator),
            SettingItem(title: "检查更新", icon: "arrow.down.circle", accessory: .none),
            SettingItem(title: "用户协议", icon: "doc.text", accessory: .disclosureIndicator),
            SettingItem(title: "隐私政策", icon: "doc.text", accessory: .disclosureIndicator)
        ]),
        SettingSection(title: "", items: [
            SettingItem(title: "退出登录", icon: "rectangle.portrait.and.arrow.right", accessory: .none, isDestructive: true)
        ])
    ]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置导航栏标题
        title = "设置"
        
        // 设置背景色
        view.backgroundColor = .systemGroupedBackground
        
        // 添加表格视图
        view.addSubview(tableView)
        
        // 设置约束
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        // 注册单元格
        tableView.register(SettingCell.self, forCellReuseIdentifier: "SettingCell")
        
        // 设置代理和数据源
        tableView.delegate = self
        tableView.dataSource = self
    }
    
    // 处理设置项点击
    private func handleSettingItemTap(at indexPath: IndexPath) {
        let item = sections[indexPath.section].items[indexPath.row]
        
        switch item.title {
        case "个人资料":
            // 跳转到个人资料页面
            let profileViewController = ProfileViewController()
            navigationController?.pushViewController(profileViewController, animated: true)
        case "账户安全":
            // 跳转到账户安全页面
            let securityViewController = SecurityViewController()
            navigationController?.pushViewController(securityViewController, animated: true)
        case "隐私设置":
            // 跳转到隐私设置页面
            let privacyViewController = PrivacyViewController()
            navigationController?.pushViewController(privacyViewController, animated: true)
        case "通知设置":
            // 跳转到通知设置页面
            let notificationViewController = NotificationSettingsViewController()
            navigationController?.pushViewController(notificationViewController, animated: true)
        case "数据备份与恢复":
            // 跳转到数据备份与恢复页面
            let backupViewController = BackupRestoreViewController()
            navigationController?.pushViewController(backupViewController, animated: true)
        case "清除缓存":
            // 清除缓存
            clearCache()
        case "关于应用":
            // 跳转到关于应用页面
            let aboutViewController = AboutViewController()
            navigationController?.pushViewController(aboutViewController, animated: true)
        case "检查更新":
            // 检查更新
            checkForUpdates()
        case "用户协议":
            // 跳转到用户协议页面
            let agreementViewController = WebViewController(title: "用户协议", url: "https://example.com/agreement")
            navigationController?.pushViewController(agreementViewController, animated: true)
        case "隐私政策":
            // 跳转到隐私政策页面
            let policyViewController = WebViewController(title: "隐私政策", url: "https://example.com/policy")
            navigationController?.pushViewController(policyViewController, animated: true)
        case "退出登录":
            // 退出登录
            logout()
        default:
            break
        }
    }
    
    // 清除缓存
    private func clearCache() {
        let alert = UIAlertController(title: "清除缓存", message: "确定要清除应用缓存吗？", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "确定", style: .destructive, handler: { [weak self] _ in
            // 清除缓存逻辑
            self?.showToast(message: "缓存已清除")
        }))
        present(alert, animated: true, completion: nil)
    }
    
    // 检查更新
    private func checkForUpdates() {
        // 显示加载指示器
        let activityIndicator = UIActivityIndicatorView(style: .medium)
        activityIndicator.center = view.center
        activityIndicator.hidesWhenStopped = true
        view.addSubview(activityIndicator)
        activityIndicator.startAnimating()
        
        // 模拟检查更新
        DispatchQueue.global().async {
            // 模拟网络请求延迟
            Thread.sleep(forTimeInterval: 1.5)
            
            DispatchQueue.main.async {
                activityIndicator.stopAnimating()
                
                // 显示检查结果
                let alert = UIAlertController(title: "检查更新", message: "已是最新版本", preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: "确定", style: .default, handler: nil))
                self.present(alert, animated: true, completion: nil)
            }
        }
    }
    
    // 退出登录
    private func logout() {
        let alert = UIAlertController(title: "退出登录", message: "确定要退出登录吗？", preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "取消", style: .cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "确定", style: .destructive, handler: { [weak self] _ in
            // 清除用户信息
            UserManager.shared.logout()
            
            // 跳转到登录页面
            let loginViewController = LoginViewController()
            loginViewController.modalPresentationStyle = .fullScreen
            self?.present(loginViewController, animated: true, completion: nil)
        }))
        present(alert, animated: true, completion: nil)
    }
    
    // 显示提示信息
    private func showToast(message: String) {
        let toast = UIView()
        toast.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        toast.layer.cornerRadius = 8
        toast.translatesAutoresizingMaskIntoConstraints = false
        
        let label = UILabel()
        label.text = message
        label.textColor = .white
        label.font = UIFont.systemFont(ofSize: 14)
        label.translatesAutoresizingMaskIntoConstraints = false
        toast.addSubview(label)
        
        view.addSubview(toast)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: toast.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: toast.centerYAnchor),
            label.leadingAnchor.constraint(equalTo: toast.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: toast.trailingAnchor, constant: -16),
            
            toast.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            toast.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -50),
            toast.heightAnchor.constraint(greaterThanOrEqualToConstant: 40)
        ])
        
        // 淡入淡出动画
        toast.alpha = 0
        UIView.animate(withDuration: 0.3, animations: {
            toast.alpha = 1
        }, completion: { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                UIView.animate(withDuration: 0.3, animations: {
                    toast.alpha = 0
                }, completion: { _ in
                    toast.removeFromSuperview()
                })
            }
        })
    }
}

// 设置分区模型
struct SettingSection {
    let title: String
    let items: [SettingItem]
}

// 设置项模型
struct SettingItem {
    let title: String
    let icon: String
    let accessory: UITableViewCell.AccessoryType
    let isDestructive: Bool = false
}

// 设置单元格
class SettingCell: UITableViewCell {
    // 图标
    private let iconView: UIImageView = {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.tintColor = .systemBlue
        return imageView
    }()
    
    // 标题
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16)
        label.textColor = .systemGray
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        // 设置单元格背景色
        backgroundColor = .clear
        
        // 添加图标
        contentView.addSubview(iconView)
        iconView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加标题
        contentView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            iconView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            iconView.widthAnchor.constraint(equalToConstant: 24),
            iconView.heightAnchor.constraint(equalToConstant: 24),
            
            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16)
        ])
    }
    
    // 配置单元格
    func configure(with item: SettingItem) {
        titleLabel.text = item.title
        iconView.image = UIImage(systemName: item.icon)
        accessoryType = item.accessory
        
        // 设置文本颜色
        if item.isDestructive {
            titleLabel.textColor = .systemRed
        } else {
            titleLabel.textColor = .systemGray
        }
    }
}

// UITableViewDelegate, UITableViewDataSource实现
extension SettingsViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return sections.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return sections[section].items.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "SettingCell", for: indexPath) as! SettingCell
        cell.configure(with: sections[indexPath.section].items[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if sections[section].title.isEmpty {
            return nil
        }
        
        let headerView = UIView()
        headerView.backgroundColor = .clear
        
        let titleLabel = UILabel()
        titleLabel.text = sections[section].title
        titleLabel.font = UIFont.systemFont(ofSize: 14)
        titleLabel.textColor = .systemGray4
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        headerView.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            titleLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            titleLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            titleLabel.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -8)
        ])
        
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return sections[section].title.isEmpty ? 0 : 40
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // 取消选中状态
        tableView.deselectRow(at: indexPath, animated: true)
        
        // 处理设置项点击
        handleSettingItemTap(at: indexPath)
    }
}

// 个人资料页面
class ProfileViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "个人资料"
        view.backgroundColor = .white
        
        let label = UILabel()
        label.text = "个人资料页面"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

// 账户安全页面
class SecurityViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "账户安全"
        view.backgroundColor = .white
        
        let label = UILabel()
        label.text = "账户安全页面"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

// 隐私设置页面
class PrivacyViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "隐私设置"
        view.backgroundColor = .white
        
        let label = UILabel()
        label.text = "隐私设置页面"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

// 通知设置页面
class NotificationSettingsViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "通知设置"
        view.backgroundColor = .white
        
        let label = UILabel()
        label.text = "通知设置页面"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

// 数据备份与恢复页面
class BackupRestoreViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "数据备份与恢复"
        view.backgroundColor = .white
        
        let label = UILabel()
        label.text = "数据备份与恢复页面"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}

// 关于应用页面
class AboutViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "关于应用"
        view.backgroundColor = .white
        
        // 应用图标
        let appIcon = UIImageView()
        appIcon.image = UIImage(systemName: "app.badge")
        appIcon.contentMode = .scaleAspectFit
        appIcon.tintColor = .systemBlue
        appIcon.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(appIcon)
        
        // 应用名称
        let appName = UILabel()
        appName.text = "SatanLifeApp"
        appName.font = UIFont.boldSystemFont(ofSize: 20)
        appName.textAlignment = .center
        appName.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(appName)
        
        // 应用版本
        let appVersion = UILabel()
        appVersion.text = "版本 1.0.0"
        appVersion.font = UIFont.systemFont(ofSize: 14)
        appVersion.textColor = .systemGray
        appVersion.textAlignment = .center
        appVersion.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(appVersion)
        
        // 设置约束
        NSLayoutConstraint.activate([
            appIcon.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            appIcon.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 50),
            appIcon.widthAnchor.constraint(equalToConstant: 80),
            appIcon.heightAnchor.constraint(equalToConstant: 80),
            
            appName.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            appName.topAnchor.constraint(equalTo: appIcon.bottomAnchor, constant: 20),
            
            appVersion.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            appVersion.topAnchor.constraint(equalTo: appName.bottomAnchor, constant: 10)
        ])
    }
}

// Web视图控制器
class WebViewController: UIViewController {
    
    private let webView = UIWebView()
    private let urlString: String
    
    init(title: String, url: String) {
        self.urlString = url
        super.init(nibName: nil, bundle: nil)
        self.title = title
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .white
        
        // 添加web视图
        webView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(webView)
        
        // 设置约束
        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
        
        // 加载URL
        if let url = URL(string: urlString) {
            webView.loadRequest(URLRequest(url: url))
        }
    }
}

// 登录页面
class LoginViewController: UIViewController {
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        title = "登录"
        view.backgroundColor = .white
        
        let label = UILabel()
        label.text = "登录页面"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
}