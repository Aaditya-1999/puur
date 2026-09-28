//  Networking.swift

import Foundation
import SwiftyJSON

typealias JSONDictionary = [String: Any]
typealias HTTPHeaders = [String: String]
typealias SuccessResponse = (_ json: JSON) -> Void
typealias FailureResponseWithStatusCode = (Error, Int) -> Void

class Networking {
    
    enum HTTPMethod: String {
        case get = "GET"
        case post = "POST"
        case put = "PUT"
        case delete = "DELETE"
    }
    
    enum ApiCode {
        static var success200: Int { return 200 }
        static var success201: Int { return 201 }
        static var success202: Int { return 202 }
        static var success204: Int { return 204 }
    }
    
    //MARK: Variables
    static let shared: Networking = {
        let networking = Networking()
        return networking
    }()
    var timeOutInterval = TimeInterval(60)
    var deleteAllAppendEndpoint = "/delete-all"
    var getBearerToken: String {
        return ApiKey.Bearer + self.accessToken
    }
    var getEndPoint: String {
        return baseUrl + endPoint
    }
    var getBasicHeader: HTTPHeaders {
        return [ApiKey.apiKey: ApiKey.apiKeyValue,
                ApiKey.acceptLanguage: ApiKey.acceptLanguageValue,
                ApiKey._contentType: ApiKey.contentTypeValue,
                ApiKey.authorization: getBearerToken,
                ApiKey.platform: ApiKey.platformValue,
                ApiKey.timezone: "\(TimeZone.current.identifier)",
                ApiKey.offset: "\(TimeZone.current.secondsFromGMT() * 1000)"]
    }
    /// Needs to be initialized from the outside
    var baseUrl : String = ""
    var accessToken: String = ""
    var endPoint: String = ""
}

private extension Networking {
    
    func printDebug<T>(_ obj: T) {
        #if DEBUG
            print(obj)
        #endif
    }
    
    func encodeParamaters(params: [String: Any]) -> String {
        var result = ""
        for key in params.keys {
            result.append(key+"=\(params[key] ?? "")&")
        }
        if !result.isEmpty {
            result.remove(at: result.index(before: result.endIndex))
        }
        return result
    }
}

extension Networking {
    
    func executeRequest(endPointAppend: String = "", header: HTTPHeaders? = nil, parameters: JSONDictionary? = nil, parametersArray: [JSONDictionary]? = nil, queryParameters: JSONDictionary = [:], method: HTTPMethod, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        
        /// Params
        guard let url = (self.getEndPoint + endPointAppend + "?" + encodeParamaters(params: queryParameters)).addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) else {
            return
        }
        /// URL
        guard let url = URL(string: url) else {
            let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Url or parameters not valid"])
            failure(error, error.code)
            return
        }
        /// Request
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.allHTTPHeaderFields = header == nil ? getBasicHeader : header
        
        if let params = parameters {
            request.httpBody = try? JSONSerialization.data(withJSONObject: params)
        }
        
        if let paramsArray = parametersArray {
            request.httpBody = try? JSONSerialization.data(withJSONObject: paramsArray)
        }
        
        /// Session
        let session = URLSession.shared
        session.configuration.timeoutIntervalForRequest = timeOutInterval
        let dataTask = URLSession.shared.dataTask(with: request) { (data, response, error) in
            if error == nil {
                do {
                    if let jsonData = data {
                        if let jsonDataDict  = try JSONSerialization.jsonObject(with: jsonData, options: JSONSerialization.ReadingOptions.allowFragments) as? [String: Any] {
                            self.printDebug(jsonDataDict)
                            if let httpResponse = response as? HTTPURLResponse {
                                switch httpResponse.statusCode {
                                case ApiCode.success200, ApiCode.success201 , ApiCode.success202 , ApiCode.success204:
                                    DispatchQueue.main.async(execute: { () -> Void in
                                        success(JSON(jsonDataDict))
                                    })
                                default:
                                    let error = NSError.init(domain: "", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: JSON(jsonDataDict)["message"].stringValue])
                                    DispatchQueue.main.async(execute: { () -> Void in
                                        failure(error, error.code)
                                    })
                                }
                            }
                        }
                    } else {
                        let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data found"])
                        failure(error, error.code)
                    }
                } catch let err as NSError {
                    let responseString = String(data: data!, encoding: .utf8)
                    self.printDebug("responseString = \(responseString ?? "")")
                    DispatchQueue.main.async(execute: { () -> Void in
                        failure(err, 0)
                    })
                }
            } else {
                if let httpResponse = response as? HTTPURLResponse {
                    self.printDebug(httpResponse)
                }
                if let err = error {
                    DispatchQueue.main.async(execute: { () -> Void in
                        failure(err, (response as? HTTPURLResponse)?.statusCode ?? 0)
                    })
                } else {
                    let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "Something went wrong"])
                    failure(error, error.code)
                }
            }
        }
        dataTask.resume()
    }
}
