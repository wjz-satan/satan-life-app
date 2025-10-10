import UIKit

class LoginViewController: UIViewController {
    // 用户名文本框
    private let usernameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请输入用户名"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.keyboardType = .default
        textField.returnKeyType = .next
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 密码文本框
    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请输入密码"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = true
        textField.returnKeyType = .done
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 登录按钮
    private let loginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("登录", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.isEnabled = false
        return button
    }()
    
    // 注册按钮
    private let registerButton: UIButton = {
        let button = UIButton(type: .system)
        let attributedTitle = NSMutableAttributedString(string: "还没有账号？")
        attributedTitle.append(NSAttributedString(string: "立即注册", attributes: [NSAttributedString.Key.foregroundColor: UIColor.systemBlue]))
        button.setAttributedTitle(attributedTitle, for: .normal)
        return button
    }()
    
    // 忘记密码按钮
    private let forgotPasswordButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("忘记密码？", for: .normal)
        button.setTitleColor(.systemBlue, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14)
        return button
    }()
    
    // 加载指示器
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.color = .systemBlue
        return indicator
    }()
    
    // 主视图
    private let containerView: UIView = {
        let view = UIView()
        view.backgroundColor = .white
        view.layer.cornerRadius = 16
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 2)
        view.layer.shadowRadius = 8
        return view
    }()
    
    // Logo图片
    private let logoImageView: UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(systemName: "person.circle.fill")
        imageView.tintColor = .systemBlue
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 50
        imageView.layer.masksToBounds = true
        imageView.layer.borderWidth = 2
        imageView.layer.borderColor = UIColor.systemBlue.cgColor
        return imageView
    }()
    
    // 标题标签
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "撒旦生活"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .systemBlue
        label.textAlignment = .center
        return label
    }()
    
    // 副标题标签
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "个人综合管理系统"
        label.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        label.textColor = .systemGray
        label.textAlignment = .center
        return label
    }()
    
    // 错误信息标签
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.font = UIFont.systemFont(ofSize: 14)
        label.textAlignment = .center
        label.numberOfLines = 0
        label.isHidden = true
        return label
    }()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置视图背景色
        view.backgroundColor = .systemGray5
        
        // 添加子视图
        setupUI()
        
        // 设置键盘通知
        setupKeyboardNotifications()
        
        // 设置代理
        usernameTextField.delegate = self
        passwordTextField.delegate = self
        
        // 添加文本变化监听
        usernameTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        passwordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        
        // 添加按钮点击事件
        loginButton.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
        registerButton.addTarget(self, action: #selector(registerButtonTapped), for: .touchUpInside)
        forgotPasswordButton.addTarget(self, action: #selector(forgotPasswordButtonTapped), for: .touchUpInside)
        
        // 检查是否有保存的登录信息
        checkSavedCredentials()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 隐藏导航栏
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 显示导航栏
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
    // 设置UI
    private func setupUI() {
        // 添加主容器视图
        view.addSubview(containerView)
        containerView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加Logo
        containerView.addSubview(logoImageView)
        logoImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加标题和副标题
        containerView.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        containerView.addSubview(subtitleLabel)
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加错误信息标签
        containerView.addSubview(errorLabel)
        errorLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加用户名文本框
        containerView.addSubview(usernameTextField)
        usernameTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加密码文本框
        containerView.addSubview(passwordTextField)
        passwordTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加忘记密码按钮
        containerView.addSubview(forgotPasswordButton)
        forgotPasswordButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加登录按钮
        containerView.addSubview(loginButton)
        loginButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加注册按钮
        view.addSubview(registerButton)
        registerButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加加载指示器
        view.addSubview(activityIndicator)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        
        // 设置约束
        NSLayoutConstraint.activate([
            // 主容器视图约束
            containerView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            containerView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -40),
            containerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 30),
            containerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -30),
            
            // Logo约束
            logoImageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
            logoImageView.topAnchor.constraint(equalTo: containerView.topAnchor, constant: -50),
            logoImageView.widthAnchor.constraint(equalToConstant: 100),
            logoImageView.heightAnchor.constraint(equalToConstant: 100),
            
            // 标题约束
            titleLabel.topAnchor.constraint(equalTo: logoImageView.bottomAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // 副标题约束
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 8),
            subtitleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            subtitleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // 错误信息约束
            errorLabel.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 16),
            errorLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            errorLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // 用户名文本框约束
            usernameTextField.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16),
            usernameTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            usernameTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            usernameTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // 密码文本框约束
            passwordTextField.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 16),
            passwordTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            passwordTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            passwordTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // 忘记密码按钮约束
            forgotPasswordButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 8),
            forgotPasswordButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // 登录按钮约束
            loginButton.topAnchor.constraint(equalTo: forgotPasswordButton.bottomAnchor, constant: 24),
            loginButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            loginButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            loginButton.heightAnchor.constraint(equalToConstant: 48),
            loginButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -30),
            
            // 注册按钮约束
            registerButton.topAnchor.constraint(equalTo: containerView.bottomAnchor, constant: 24),
            registerButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            // 加载指示器约束
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    // 设置键盘通知
    private func setupKeyboardNotifications() {
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(keyboardWillShow),
                                               name: UIResponder.keyboardWillShowNotification,
                                               object: nil)
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(keyboardWillHide),
                                               name: UIResponder.keyboardWillHideNotification,
                                               object: nil)
    }
    
    // 键盘显示
    @objc private func keyboardWillShow(notification: Notification) {
        guard let keyboardFrame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect else {
            return
        }
        
        // 计算需要上移的距离
        let loginButtonFrame = loginButton.convert(loginButton.bounds, to: view)
        let keyboardTopY = view.frame.height - keyboardFrame.height
        let overlap = loginButtonFrame.maxY - keyboardTopY
        
        if overlap > 0 {
            view.frame.origin.y = -overlap - 20
        }
    }
    
    // 键盘隐藏
    @objc private func keyboardWillHide() {
        view.frame.origin.y = 0
    }
    
    // 文本框内容变化
    @objc private func textFieldDidChange() {
        // 检查用户名和密码是否都不为空
        let isUsernameValid = !(usernameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isPasswordValid = !(passwordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        
        // 启用或禁用登录按钮
        loginButton.isEnabled = isUsernameValid && isPasswordValid
        
        // 重置错误信息
        if errorLabel.isHidden == false {
            errorLabel.isHidden = true
        }
    }
    
    // 登录按钮点击
    @objc private func loginButtonTapped() {
        // 隐藏键盘
        view.endEditing(true)
        
        // 显示加载指示器
        activityIndicator.startAnimating()
        loginButton.isEnabled = false
        
        // 获取用户名和密码
        guard let username = usernameTextField.text?.trimmingCharacters(in: .whitespaces),
              let password = passwordTextField.text?.trimmingCharacters(in: .whitespaces),
              !username.isEmpty,
              !password.isEmpty else {
            // 显示错误信息
            showError("请输入用户名和密码")
            return
        }
        
        // 调用UserManager进行登录
        UserManager.shared.login(username: username, password: password) { [weak self] success, errorMessage in
            // 在主线程更新UI
            DispatchQueue.main.async {
                // 隐藏加载指示器
                self?.activityIndicator.stopAnimating()
                self?.loginButton.isEnabled = true
                
                if success {
                    // 登录成功，跳转到主页
                    self?.navigateToMainApp()
                } else {
                    // 显示错误信息
                    self?.showError(errorMessage ?? "登录失败，请重试")
                }
            }
        }
    }
    
    // 注册按钮点击
    @objc private func registerButtonTapped() {
        // 跳转到注册页面
        let registerViewController = RegisterViewController()
        navigationController?.pushViewController(registerViewController, animated: true)
    }
    
    // 忘记密码按钮点击
    @objc private func forgotPasswordButtonTapped() {
        // 跳转到忘记密码页面
        let forgotPasswordViewController = ForgotPasswordViewController()
        navigationController?.pushViewController(forgotPasswordViewController, animated: true)
    }
    
    // 跳转到主应用
    private func navigateToMainApp() {
        // 创建主标签栏控制器
        let mainTabBarController = MainTabBarController()
        
        // 设置为根视图控制器
        UIApplication.shared.windows.first?.rootViewController = mainTabBarController
        UIApplication.shared.windows.first?.makeKeyAndVisible()
    }
    
    // 显示错误信息
    private func showError(_ message: String) {
        errorLabel.text = message
        errorLabel.isHidden = false
        
        // 添加错误动画
        errorLabel.alpha = 0
        UIView.animate(withDuration: 0.3) {
            self.errorLabel.alpha = 1
        }
    }
    
    // 检查保存的登录信息
    private func checkSavedCredentials() {
        // 从UserDefaults中获取保存的用户名
        if let savedUsername = UserDefaults.standard.string(forKey: "savedUsername") {
            usernameTextField.text = savedUsername
            textFieldDidChange()
        }
    }
    
    // 点击空白处隐藏键盘
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        view.endEditing(true)
    }
}

// UITextFieldDelegate实现
extension LoginViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameTextField {
            // 用户名文本框按回车，聚焦到密码文本框
            passwordTextField.becomeFirstResponder()
        } else if textField == passwordTextField {
            // 密码文本框按回车，执行登录
            loginButtonTapped()
        }
        return true
    }
}