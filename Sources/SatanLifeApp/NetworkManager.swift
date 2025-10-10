import Foundation
import Alamofire

// 网络请求结果枚举
enum NetworkResult<T> {
    case success(T)
    case failure(Error)
}

// 网络错误枚举
enum NetworkError: Error {
    case invalidURL
    case requestFailed
    case responseError(statusCode: Int)
    case jsonParsingError
    case networkError
    case tokenExpired
    case serverError(message: String)
    
    var localizedDescription: String {
        switch self {
        case .invalidURL:
            return "无效的URL"
        case .requestFailed:
            return "请求失败"
        case .responseError(let statusCode):
            return "服务器返回错误状态码: \(statusCode)"
        case .jsonParsingError:
            return "数据解析失败"
        case .networkError:
            return "网络连接失败，请检查您的网络设置"
        case .tokenExpired:
            return "登录已过期，请重新登录"
        case .serverError(let message):
            return message
        }
    }
}

// 网络管理类
class NetworkManager {
    // 单例实例
    static let shared = NetworkManager()
    
    // Alamofire会话管理器
    private var sessionManager: Session
    
    // 基础URL
    private let baseURL = "http://localhost:8080"
    
    // 私有化构造函数
    private init() {
        // 创建会话配置
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 60
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        
        // 创建会话管理器
        sessionManager = Session(configuration: configuration)
    }
    
    // 设置网络配置
    func setup() {
        // 这里可以设置全局的网络配置
        // 例如：设置请求拦截器、响应处理器等
    }
    
    // 获取请求头
    private func getHeaders() -> HTTPHeaders {
        var headers = HTTPHeaders()
        headers["Content-Type"] = "application/json"
        
        // 添加认证令牌
        if let token = UserManager.shared.token {
            headers["Authorization"] = "Bearer \(token)"
        }
        
        return headers
    }
    
    // 通用GET请求
    func get<T: Mappable>(_ path: String, parameters: [String: Any]? = nil, completion: @escaping (NetworkResult<T>) -> Void) {
        let url = baseURL + path
        
        sessionManager.request(url, method: .get, parameters: parameters, encoding: URLEncoding.default, headers: getHeaders())
            .validate(statusCode: 200..<300)
            .responseJSON {
                response in
                self.handleResponse(response, completion: completion)
            }
    }
    
    // 通用POST请求
    func post<T: Mappable>(_ path: String, parameters: [String: Any]? = nil, completion: @escaping (NetworkResult<T>) -> Void) {
        let url = baseURL + path
        
        sessionManager.request(url, method: .post, parameters: parameters, encoding: JSONEncoding.default, headers: getHeaders())
            .validate(statusCode: 200..<300)
            .responseJSON {
                response in
                self.handleResponse(response, completion: completion)
            }
    }
    
    // 通用PUT请求
    func put<T: Mappable>(_ path: String, parameters: [String: Any]? = nil, completion: @escaping (NetworkResult<T>) -> Void) {
        let url = baseURL + path
        
        sessionManager.request(url, method: .put, parameters: parameters, encoding: JSONEncoding.default, headers: getHeaders())
            .validate(statusCode: 200..<300)
            .responseJSON {
                response in
                self.handleResponse(response, completion: completion)
            }
    }
    
    // 通用DELETE请求
    func delete<T: Mappable>(_ path: String, parameters: [String: Any]? = nil, completion: @escaping (NetworkResult<T>) -> Void) {
        let url = baseURL + path
        
        sessionManager.request(url, method: .delete, parameters: parameters, encoding: JSONEncoding.default, headers: getHeaders())
            .validate(statusCode: 200..<300)
            .responseJSON {
                response in
                self.handleResponse(response, completion: completion)
            }
    }
    
    // 处理响应
    private func handleResponse<T: Mappable>(_ response: AFDataResponse<Any>, completion: @escaping (NetworkResult<T>) -> Void) {
        switch response.result {
        case .success(let value):
            // 检查是否是标准的响应格式
            if let responseDict = value as? [String: Any] {
                // 检查是否包含错误码
                if let code = responseDict["code"] as? Int {
                    if code == 200 {
                        // 成功响应
                        if let data = responseDict["data"] {
                            do {
                                let jsonData = try JSONSerialization.data(withJSONObject: data, options: [])
                                let jsonString = String(data: jsonData, encoding: .utf8) ?? ""
                                let model = T(JSONString: jsonString)
                                
                                if let model = model {
                                    completion(.success(model))
                                } else {
                                    completion(.failure(NetworkError.jsonParsingError))
                                }
                            } catch {
                                completion(.failure(NetworkError.jsonParsingError))
                            }
                        } else {
                            // 没有data字段，但请求成功
                            do {
                                let jsonData = try JSONSerialization.data(withJSONObject: responseDict, options: [])
                                let jsonString = String(data: jsonData, encoding: .utf8) ?? ""
                                let model = T(JSONString: jsonString)
                                
                                if let model = model {
                                    completion(.success(model))
                                } else {
                                    completion(.failure(NetworkError.jsonParsingError))
                                }
                            } catch {
                                completion(.failure(NetworkError.jsonParsingError))
                            }
                        }
                    } else {
                        // 业务错误
                        let message = responseDict["message"] as? String ?? "服务器返回错误"
                        completion(.failure(NetworkError.serverError(message: message)))
                    }
                } else {
                    // 非标准响应格式，尝试直接解析
                    do {
                        let jsonData = try JSONSerialization.data(withJSONObject: value, options: [])
                        let jsonString = String(data: jsonData, encoding: .utf8) ?? ""
                        let model = T(JSONString: jsonString)
                        
                        if let model = model {
                            completion(.success(model))
                        } else {
                            completion(.failure(NetworkError.jsonParsingError))
                        }
                    } catch {
                        completion(.failure(NetworkError.jsonParsingError))
                    }
                }
            } else {
                completion(.failure(NetworkError.jsonParsingError))
            }
        case .failure(let error):
            // 网络错误
            if let afError = error as? AFError {
                switch afError {
                case .responseValidationFailed(let reason):
                    if case .unacceptableStatusCode(let code) = reason {
                        // 处理特定状态码
                        if code == 401 {
                            // 令牌过期，需要重新登录
                            UserManager.shared.logout()
                            NotificationCenter.default.post(name: NSNotification.Name("tokenExpired"), object: nil)
                            completion(.failure(NetworkError.tokenExpired))
                        } else {
                            completion(.failure(NetworkError.responseError(statusCode: code)))
                        }
                    } else {
                        completion(.failure(NetworkError.requestFailed))
                    }
                case .sessionTaskFailed(let underlyingError):
                    // 检查是否是网络连接问题
                    if let urlError = underlyingError as? URLError {
                        if urlError.code == .notConnectedToInternet || urlError.code == .networkConnectionLost {
                            completion(.failure(NetworkError.networkError))
                        } else {
                            completion(.failure(NetworkError.requestFailed))
                        }
                    } else {
                        completion(.failure(NetworkError.requestFailed))
                    }
                default:
                    completion(.failure(NetworkError.requestFailed))
                }
            } else {
                completion(.failure(NetworkError.requestFailed))
            }
        }
    }
    
    // 上传文件
    func uploadFile(_ path: String, fileURL: URL, parameters: [String: Any]? = nil, completion: @escaping (NetworkResult<[String: Any]>) -> Void) {
        let url = baseURL + path
        
        sessionManager.upload(multipartFormData: {
            multipartFormData in
            
            // 添加文件
            do {
                let data = try Data(contentsOf: fileURL)
                let fileName = fileURL.lastPathComponent
                multipartFormData.append(data, withName: "file", fileName: fileName, mimeType: "application/octet-stream")
            } catch {
                print("文件读取失败: \(error)")
            }
            
            // 添加其他参数
            if let parameters = parameters {
                for (key, value) in parameters {
                    if let data = (value as? String)?.data(using: .utf8) {
                        multipartFormData.append(data, withName: key)
                    }
                }
            }
        }, to: url, method: .post, headers: getHeaders()) {
            encodingResult in
            switch encodingResult {
            case .success(let upload, _, _):
                upload.validate(statusCode: 200..<300)
                    .responseJSON {
                        response in
                        self.handleResponse(response, completion: completion)
                    }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    // 下载文件
    func downloadFile(_ urlString: String, destinationURL: URL, completion: @escaping (NetworkResult<URL>) -> Void) {
        sessionManager.download(urlString, method: .get, headers: getHeaders())
            .downloadProgress {
                progress in
                print("下载进度: \(progress.fractionCompleted)")
            }
            .responseURL {
                response in
                switch response.result {
                case .success(let url):
                    do {
                        // 将临时文件移动到目标位置
                        try FileManager.default.moveItem(at: url, to: destinationURL)
                        completion(.success(destinationURL))
                    } catch {
                        completion(.failure(error))
                    }
                case .failure(let error):
                    completion(.failure(error))
                }
            }
    }
    
    // 取消所有请求
    func cancelAllRequests() {
        sessionManager.cancelAllRequests()
    }
}