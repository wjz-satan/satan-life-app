import UIKit

class RegisterViewController: UIViewController {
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
        textField.placeholder = "请设置密码"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = true
        textField.returnKeyType = .next
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 确认密码文本框
    private let confirmPasswordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请再次输入密码"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = true
        textField.returnKeyType = .done
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 邮箱文本框
    private let emailTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请输入邮箱（选填）"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.keyboardType = .emailAddress
        textField.returnKeyType = .next
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 手机号文本框
    private let phoneTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请输入手机号（选填）"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.keyboardType = .phonePad
        textField.returnKeyType = .next
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 注册按钮
    private let registerButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("注册", for: .normal)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.isEnabled = false
        return button
    }()
    
    // 返回登录按钮
    private let backToLoginButton: UIButton = {
        let button = UIButton(type: .system)
        let attributedTitle = NSMutableAttributedString(string: "已有账号？")
        attributedTitle.append(NSAttributedString(string: "返回登录", attributes: [NSAttributedString.Key.foregroundColor: UIColor.systemBlue]))
        button.setAttributedTitle(attributedTitle, for: .normal)
        return button
    }()
    
    // 加载指示器
    private let activityIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.color = .systemGreen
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
        imageView.tintColor = .systemGreen
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 50
        imageView.layer.masksToBounds = true
        imageView.layer.borderWidth = 2
        imageView.layer.borderColor = UIColor.systemGreen.cgColor
        return imageView
    }()
    
    // 标题标签
    private let titleLabel: UILabel = {
        let label = UILabel()
        label.text = "用户注册"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .systemGreen
        label.textAlignment = .center
        return label
    }()
    
    // 副标题标签
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "创建您的个人账号"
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
    
    // 密码强度指示器
    private let passwordStrengthView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4
        view.layer.masksToBounds = true
        view.backgroundColor = .systemGray3
        view.isHidden = true
        return view
    }()
    
    // 密码强度进度条
    private let passwordStrengthProgressView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4
        view.layer.masksToBounds = true
        view.backgroundColor = .systemGray3
        return view
    }()
    
    // 密码强度标签
    private let passwordStrengthLabel: UILabel = {
        let label = UILabel()
        label.text = "密码强度：弱"
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .systemGray
        label.textAlignment = .left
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
        confirmPasswordTextField.delegate = self
        emailTextField.delegate = self
        phoneTextField.delegate = self
        
        // 添加文本变化监听
        usernameTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        passwordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        confirmPasswordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        emailTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        phoneTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        
        // 密码强度检测
        passwordTextField.addTarget(self, action: #selector(checkPasswordStrength), for: .editingChanged)
        
        // 添加按钮点击事件
        registerButton.addTarget(self, action: #selector(registerButtonTapped), for: .touchUpInside)
        backToLoginButton.addTarget(self, action: #selector(backToLoginButtonTapped), for: .touchUpInside)
        
        // 设置返回按钮
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "chevron.left"),
                                                          style: .plain,
                                                          target: self,
                                                          action: #selector(backButtonTapped))
        navigationItem.leftBarButtonItem?.tintColor = .systemBlue
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 隐藏导航栏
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
        
        // 添加密码强度指示器
        containerView.addSubview(passwordStrengthView)
        passwordStrengthView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加密码强度进度条
        passwordStrengthView.addSubview(passwordStrengthProgressView)
        passwordStrengthProgressView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加密码强度标签
        containerView.addSubview(passwordStrengthLabel)
        passwordStrengthLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加确认密码文本框
        containerView.addSubview(confirmPasswordTextField)
        confirmPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加邮箱文本框
        containerView.addSubview(emailTextField)
        emailTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加手机号文本框
        containerView.addSubview(phoneTextField)
        phoneTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加注册按钮
        containerView.addSubview(registerButton)
        registerButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加返回登录按钮
        view.addSubview(backToLoginButton)
        backToLoginButton.translatesAutoresizingMaskIntoConstraints = false
        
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
            
            // 密码强度指示器约束
            passwordStrengthView.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 8),
            passwordStrengthView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            passwordStrengthView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            passwordStrengthView.heightAnchor.constraint(equalToConstant: 8),
            
            // 密码强度进度条约束
            passwordStrengthProgressView.topAnchor.constraint(equalTo: passwordStrengthView.topAnchor),
            passwordStrengthProgressView.leadingAnchor.constraint(equalTo: passwordStrengthView.leadingAnchor),
            passwordStrengthProgressView.heightAnchor.constraint(equalTo: passwordStrengthView.heightAnchor),
            passwordStrengthProgressView.widthAnchor.constraint(equalTo: passwordStrengthView.widthAnchor, multiplier: 0.33),
            
            // 密码强度标签约束
            passwordStrengthLabel.topAnchor.constraint(equalTo: passwordStrengthView.bottomAnchor, constant: 4),
            passwordStrengthLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            passwordStrengthLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            
            // 确认密码文本框约束
            confirmPasswordTextField.topAnchor.constraint(equalTo: passwordStrengthLabel.bottomAnchor, constant: 12),
            confirmPasswordTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            confirmPasswordTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            confirmPasswordTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // 邮箱文本框约束
            emailTextField.topAnchor.constraint(equalTo: confirmPasswordTextField.bottomAnchor, constant: 16),
            emailTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            emailTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            emailTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // 手机号文本框约束
            phoneTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 16),
            phoneTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            phoneTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            phoneTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // 注册按钮约束
            registerButton.topAnchor.constraint(equalTo: phoneTextField.bottomAnchor, constant: 24),
            registerButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            registerButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            registerButton.heightAnchor.constraint(equalToConstant: 48),
            registerButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -30),
            
            // 返回登录按钮约束
            backToLoginButton.topAnchor.constraint(equalTo: containerView.bottomAnchor, constant: 24),
            backToLoginButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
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
        let registerButtonFrame = registerButton.convert(registerButton.bounds, to: view)
        let keyboardTopY = view.frame.height - keyboardFrame.height
        let overlap = registerButtonFrame.maxY - keyboardTopY
        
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
        // 检查用户名和密码是否都不为空，且密码一致
        let isUsernameValid = !(usernameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isPasswordValid = !(passwordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isConfirmPasswordValid = !(confirmPasswordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isPasswordMatch = passwordTextField.text == confirmPasswordTextField.text
        
        // 启用或禁用注册按钮
        registerButton.isEnabled = isUsernameValid && isPasswordValid && isConfirmPasswordValid && isPasswordMatch
        
        // 重置错误信息
        if errorLabel.isHidden == false {
            errorLabel.isHidden = true
        }
    }
    
    // 检查密码强度
    @objc private func checkPasswordStrength() {
        guard let password = passwordTextField.text else {
            passwordStrengthView.isHidden = true
            return
        }
        
        if password.isEmpty {
            passwordStrengthView.isHidden = true
            return
        }
        
        passwordStrengthView.isHidden = false
        
        // 简单的密码强度检测
        let hasMinLength = password.count >= 8
        let hasUppercase = password.contains { $0.isUppercase }
        let hasLowercase = password.contains { $0.isLowercase }
        let hasNumber = password.contains { $0.isNumber }
        let hasSpecialCharacter = password.contains { !$0.isLetter && !$0.isNumber }
        
        // 计算密码强度得分
        var strengthScore = 0
        if hasMinLength { strengthScore += 1 }
        if hasUppercase { strengthScore += 1 }
        if hasLowercase { strengthScore += 1 }
        if hasNumber { strengthScore += 1 }
        if hasSpecialCharacter { strengthScore += 1 }
        
        // 更新密码强度指示器
        var strengthMultiplier: CGFloat = 0
        var strengthText = "密码强度：弱"
        var strengthColor = UIColor.systemRed
        
        switch strengthScore {
        case 1, 2:
            strengthMultiplier = 0.33
            strengthText = "密码强度：弱"
            strengthColor = UIColor.systemRed
        case 3:
            strengthMultiplier = 0.66
            strengthText = "密码强度：中"
            strengthColor = UIColor.systemOrange
        case 4, 5:
            strengthMultiplier = 1.0
            strengthText = "密码强度：强"
            strengthColor = UIColor.systemGreen
        default:
            strengthMultiplier = 0.33
            strengthText = "密码强度：弱"
            strengthColor = UIColor.systemRed
        }
        
        // 动画更新UI
        UIView.animate(withDuration: 0.3) {
            self.passwordStrengthProgressView.widthAnchor.constraint(equalTo: self.passwordStrengthView.widthAnchor, multiplier: strengthMultiplier).isActive = true
            self.passwordStrengthProgressView.backgroundColor = strengthColor
            self.passwordStrengthLabel.text = strengthText
            self.passwordStrengthLabel.textColor = strengthColor
            self.view.layoutIfNeeded()
        }
    }
    
    // 注册按钮点击
    @objc private func registerButtonTapped() {
        // 隐藏键盘
        view.endEditing(true)
        
        // 显示加载指示器
        activityIndicator.startAnimating()
        registerButton.isEnabled = false
        
        // 获取用户输入
        guard let username = usernameTextField.text?.trimmingCharacters(in: .whitespaces),
              let password = passwordTextField.text?.trimmingCharacters(in: .whitespaces),
              !username.isEmpty,
              !password.isEmpty else {
            // 显示错误信息
            showError("请填写用户名和密码")
            return
        }
        
        // 验证密码一致性
        if passwordTextField.text != confirmPasswordTextField.text {
            showError("两次输入的密码不一致")
            return
        }
        
        // 验证密码强度（至少8位）
        if password.count < 8 {
            showError("密码长度至少为8位")
            return
        }
        
        // 获取邮箱和手机号
        let email = emailTextField.text?.trimmingCharacters(in: .whitespaces)
        let phone = phoneTextField.text?.trimmingCharacters(in: .whitespaces)
        
        // 调用UserManager进行注册
        UserManager.shared.register(username: username, password: password, email: email, phone: phone) { [weak self] success, errorMessage in
            // 在主线程更新UI
            DispatchQueue.main.async {
                // 隐藏加载指示器
                self?.activityIndicator.stopAnimating()
                self?.registerButton.isEnabled = true
                
                if success {
                    // 注册成功，显示成功信息并返回登录页面
                    self?.showSuccessMessage("注册成功，请登录")
                } else {
                    // 显示错误信息
                    self?.showError(errorMessage ?? "注册失败，请重试")
                }
            }
        }
    }
    
    // 返回登录按钮点击
    @objc private func backToLoginButtonTapped() {
        // 返回登录页面
        navigationController?.popViewController(animated: true)
    }
    
    // 返回按钮点击
    @objc private func backButtonTapped() {
        // 返回上一页
        navigationController?.popViewController(animated: true)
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
    
    // 显示成功信息
    private func showSuccessMessage(_ message: String) {
        // 创建成功提示
        let alert = UIAlertController(title: "成功", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default) {
            [weak self] _ in
            // 点击确定后返回登录页面
            self?.navigationController?.popViewController(animated: true)
        })
        
        // 显示提示
        present(alert, animated: true, completion: nil)
    }
    
    // 点击空白处隐藏键盘
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        view.endEditing(true)
    }
}

// UITextFieldDelegate实现
extension RegisterViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameTextField {
            passwordTextField.becomeFirstResponder()
        } else if textField == passwordTextField {
            confirmPasswordTextField.becomeFirstResponder()
        } else if textField == confirmPasswordTextField {
            emailTextField.becomeFirstResponder()
        } else if textField == emailTextField {
            phoneTextField.becomeFirstResponder()
        } else if textField == phoneTextField {
            registerButtonTapped()
        }
        return true
    }
}