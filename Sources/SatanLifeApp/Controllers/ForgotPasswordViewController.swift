import UIKit

class ForgotPasswordViewController: UIViewController {
    // 用户名/邮箱/手机号文本框
    private let usernameTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请输入用户名/邮箱/手机号"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.keyboardType = .default
        textField.returnKeyType = .done
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 验证码文本框
    private let verificationCodeTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请输入验证码"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.keyboardType = .numberPad
        textField.returnKeyType = .done
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 新密码文本框
    private let newPasswordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请设置新密码"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = true
        textField.returnKeyType = .done
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 确认新密码文本框
    private let confirmPasswordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "请再次输入新密码"
        textField.borderStyle = .roundedRect
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.isSecureTextEntry = true
        textField.returnKeyType = .done
        textField.clearButtonMode = .whileEditing
        return textField
    }()
    
    // 获取验证码按钮
    private let getVerificationCodeButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("获取验证码", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14, weight: .medium)
        button.isEnabled = false
        return button
    }()
    
    // 重置密码按钮
    private let resetPasswordButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("重置密码", for: .normal)
        button.backgroundColor = .systemGreen
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.layer.masksToBounds = true
        button.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .semibold)
        button.isEnabled = false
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
        imageView.image = UIImage(systemName: "lock.circle.fill")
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
        label.text = "忘记密码"
        label.font = UIFont.systemFont(ofSize: 24, weight: .bold)
        label.textColor = .systemBlue
        label.textAlignment = .center
        return label
    }()
    
    // 副标题标签
    private let subtitleLabel: UILabel = {
        let label = UILabel()
        label.text = "重置您的账号密码"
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
    
    // 验证码倒计时器
    private var countdownTimer: Timer?
    private var countdownSeconds: Int = 60
    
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
        verificationCodeTextField.delegate = self
        newPasswordTextField.delegate = self
        confirmPasswordTextField.delegate = self
        
        // 添加文本变化监听
        usernameTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        verificationCodeTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        newPasswordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        confirmPasswordTextField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
        
        // 密码强度检测
        newPasswordTextField.addTarget(self, action: #selector(checkPasswordStrength), for: .editingChanged)
        
        // 添加按钮点击事件
        getVerificationCodeButton.addTarget(self, action: #selector(getVerificationCodeButtonTapped), for: .touchUpInside)
        resetPasswordButton.addTarget(self, action: #selector(resetPasswordButtonTapped), for: .touchUpInside)
        
        // 设置返回按钮
        navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(systemName: "chevron.left"),
                                                          style: .plain,
                                                          target: self,
                                                          action: #selector(backButtonTapped))
        navigationItem.leftBarButtonItem?.tintColor = .systemBlue
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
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
        
        // 添加用户名/邮箱/手机号文本框
        containerView.addSubview(usernameTextField)
        usernameTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加验证码文本框和按钮
        let verificationCodeContainer = UIView()
        verificationCodeContainer.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(verificationCodeContainer)
        
        verificationCodeContainer.addSubview(verificationCodeTextField)
        verificationCodeTextField.translatesAutoresizingMaskIntoConstraints = false
        
        verificationCodeContainer.addSubview(getVerificationCodeButton)
        getVerificationCodeButton.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加新密码文本框
        containerView.addSubview(newPasswordTextField)
        newPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加密码强度指示器
        containerView.addSubview(passwordStrengthView)
        passwordStrengthView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加密码强度进度条
        passwordStrengthView.addSubview(passwordStrengthProgressView)
        passwordStrengthProgressView.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加密码强度标签
        containerView.addSubview(passwordStrengthLabel)
        passwordStrengthLabel.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加确认新密码文本框
        containerView.addSubview(confirmPasswordTextField)
        confirmPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
        
        // 添加重置密码按钮
        containerView.addSubview(resetPasswordButton)
        resetPasswordButton.translatesAutoresizingMaskIntoConstraints = false
        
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
            
            // 用户名/邮箱/手机号文本框约束
            usernameTextField.topAnchor.constraint(equalTo: errorLabel.bottomAnchor, constant: 16),
            usernameTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            usernameTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            usernameTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // 验证码容器约束
            verificationCodeContainer.topAnchor.constraint(equalTo: usernameTextField.bottomAnchor, constant: 16),
            verificationCodeContainer.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            verificationCodeContainer.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            verificationCodeContainer.heightAnchor.constraint(equalToConstant: 44),
            
            // 验证码文本框约束
            verificationCodeTextField.topAnchor.constraint(equalTo: verificationCodeContainer.topAnchor),
            verificationCodeTextField.leadingAnchor.constraint(equalTo: verificationCodeContainer.leadingAnchor),
            verificationCodeTextField.bottomAnchor.constraint(equalTo: verificationCodeContainer.bottomAnchor),
            verificationCodeTextField.widthAnchor.constraint(equalTo: verificationCodeContainer.widthAnchor, multiplier: 0.55),
            
            // 获取验证码按钮约束
            getVerificationCodeButton.topAnchor.constraint(equalTo: verificationCodeContainer.topAnchor),
            getVerificationCodeButton.leadingAnchor.constraint(equalTo: verificationCodeTextField.trailingAnchor, constant: 12),
            getVerificationCodeButton.bottomAnchor.constraint(equalTo: verificationCodeContainer.bottomAnchor),
            getVerificationCodeButton.trailingAnchor.constraint(equalTo: verificationCodeContainer.trailingAnchor),
            
            // 新密码文本框约束
            newPasswordTextField.topAnchor.constraint(equalTo: verificationCodeContainer.bottomAnchor, constant: 16),
            newPasswordTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            newPasswordTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            newPasswordTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // 密码强度指示器约束
            passwordStrengthView.topAnchor.constraint(equalTo: newPasswordTextField.bottomAnchor, constant: 8),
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
            
            // 确认新密码文本框约束
            confirmPasswordTextField.topAnchor.constraint(equalTo: passwordStrengthLabel.bottomAnchor, constant: 12),
            confirmPasswordTextField.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            confirmPasswordTextField.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            confirmPasswordTextField.heightAnchor.constraint(equalToConstant: 44),
            
            // 重置密码按钮约束
            resetPasswordButton.topAnchor.constraint(equalTo: confirmPasswordTextField.bottomAnchor, constant: 24),
            resetPasswordButton.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 20),
            resetPasswordButton.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -20),
            resetPasswordButton.heightAnchor.constraint(equalToConstant: 48),
            resetPasswordButton.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -30),
            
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
        let resetPasswordButtonFrame = resetPasswordButton.convert(resetPasswordButton.bounds, to: view)
        let keyboardTopY = view.frame.height - keyboardFrame.height
        let overlap = resetPasswordButtonFrame.maxY - keyboardTopY
        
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
        // 检查用户名和验证码是否都不为空
        let isUsernameValid = !(usernameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isVerificationCodeValid = !(verificationCodeTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isNewPasswordValid = !(newPasswordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isConfirmPasswordValid = !(confirmPasswordTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
        let isPasswordMatch = newPasswordTextField.text == confirmPasswordTextField.text
        
        // 启用或禁用获取验证码按钮
        getVerificationCodeButton.isEnabled = isUsernameValid
        
        // 启用或禁用重置密码按钮
        resetPasswordButton.isEnabled = isUsernameValid && isVerificationCodeValid && isNewPasswordValid && isConfirmPasswordValid && isPasswordMatch
        
        // 重置错误信息
        if errorLabel.isHidden == false {
            errorLabel.isHidden = true
        }
    }
    
    // 检查密码强度
    @objc private func checkPasswordStrength() {
        guard let password = newPasswordTextField.text else {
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
    
    // 获取验证码按钮点击
    @objc private func getVerificationCodeButtonTapped() {
        // 隐藏键盘
        view.endEditing(true)
        
        // 获取用户名/邮箱/手机号
        guard let username = usernameTextField.text?.trimmingCharacters(in: .whitespaces),
              !username.isEmpty else {
            // 显示错误信息
            showError("请输入用户名/邮箱/手机号")
            return
        }
        
        // 显示加载指示器
        activityIndicator.startAnimating()
        getVerificationCodeButton.isEnabled = false
        
        // 调用UserManager获取验证码
        UserManager.shared.getVerificationCode(for: username) { [weak self] success, errorMessage in
            // 在主线程更新UI
            DispatchQueue.main.async {
                // 隐藏加载指示器
                self?.activityIndicator.stopAnimating()
                
                if success {
                    // 获取验证码成功，开始倒计时
                    self?.startCountdown()
                    
                    // 显示成功提示
                    let alert = UIAlertController(title: "成功", message: "验证码已发送，请查收", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "确定", style: .default, handler: nil))
                    self?.present(alert, animated: true, completion: nil)
                } else {
                    // 显示错误信息
                    self?.showError(errorMessage ?? "获取验证码失败，请重试")
                    self?.getVerificationCodeButton.isEnabled = true
                }
            }
        }
    }
    
    // 开始倒计时
    private func startCountdown() {
        // 重置倒计时器
        countdownTimer?.invalidate()
        countdownSeconds = 60
        
        // 更新按钮状态
        getVerificationCodeButton.isEnabled = false
        getVerificationCodeButton.setTitle("重新获取(60s)", for: .normal)
        getVerificationCodeButton.backgroundColor = .systemGray3
        
        // 创建倒计时器
        countdownTimer = Timer.scheduledTimer(timeInterval: 1,
                                              target: self,
                                              selector: #selector(updateCountdown),
                                              userInfo: nil,
                                              repeats: true)
        
        // 确保计时器在后台也能运行
        RunLoop.current.add(countdownTimer!, forMode: .common)
    }
    
    // 更新倒计时
    @objc private func updateCountdown() {
        countdownSeconds -= 1
        
        if countdownSeconds > 0 {
            // 更新倒计时显示
            getVerificationCodeButton.setTitle("重新获取(\(countdownSeconds)s)", for: .normal)
        } else {
            // 倒计时结束，重置按钮状态
            countdownTimer?.invalidate()
            getVerificationCodeButton.isEnabled = !(usernameTextField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true)
            getVerificationCodeButton.setTitle("获取验证码", for: .normal)
            getVerificationCodeButton.backgroundColor = .systemBlue
        }
    }
    
    // 重置密码按钮点击
    @objc private func resetPasswordButtonTapped() {
        // 隐藏键盘
        view.endEditing(true)
        
        // 显示加载指示器
        activityIndicator.startAnimating()
        resetPasswordButton.isEnabled = false
        
        // 获取用户输入
        guard let username = usernameTextField.text?.trimmingCharacters(in: .whitespaces),
              let verificationCode = verificationCodeTextField.text?.trimmingCharacters(in: .whitespaces),
              let newPassword = newPasswordTextField.text?.trimmingCharacters(in: .whitespaces),
              let confirmPassword = confirmPasswordTextField.text?.trimmingCharacters(in: .whitespaces),
              !username.isEmpty,
              !verificationCode.isEmpty,
              !newPassword.isEmpty,
              !confirmPassword.isEmpty else {
            // 显示错误信息
            showError("请填写所有必填字段")
            return
        }
        
        // 验证密码一致性
        if newPassword != confirmPassword {
            showError("两次输入的密码不一致")
            return
        }
        
        // 验证密码强度（至少8位）
        if newPassword.count < 8 {
            showError("密码长度至少为8位")
            return
        }
        
        // 调用UserManager重置密码
        UserManager.shared.resetPassword(username: username, verificationCode: verificationCode, newPassword: newPassword) { [weak self] success, errorMessage in
            // 在主线程更新UI
            DispatchQueue.main.async {
                // 隐藏加载指示器
                self?.activityIndicator.stopAnimating()
                self?.resetPasswordButton.isEnabled = true
                
                if success {
                    // 重置密码成功，显示成功信息并返回登录页面
                    self?.showSuccessMessage("密码重置成功，请登录")
                } else {
                    // 显示错误信息
                    self?.showError(errorMessage ?? "密码重置失败，请重试")
                }
            }
        }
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
    
    // 视图销毁时清理计时器
    deinit {
        countdownTimer?.invalidate()
        NotificationCenter.default.removeObserver(self)
    }
}

// UITextFieldDelegate实现
extension ForgotPasswordViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usernameTextField {
            verificationCodeTextField.becomeFirstResponder()
        } else if textField == verificationCodeTextField {
            newPasswordTextField.becomeFirstResponder()
        } else if textField == newPasswordTextField {
            confirmPasswordTextField.becomeFirstResponder()
        } else if textField == confirmPasswordTextField {
            resetPasswordButtonTapped()
        }
        return true
    }
}