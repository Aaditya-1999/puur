//
//  AppNetworking.swift 
//  Created by Admin on 17/06/2020.
//

import Foundation
import SwiftyJSON
import Photos
import SwiftKeychainWrapper
typealias JSONDictionary = [String: Any]
typealias JSONDictionaryArray = [JSONDictionary]
typealias HTTPHeaders = [String: String]
typealias SuccessResponse = (_ json: JSON) -> Void
typealias FailureResponse = (Error) -> Void
typealias FailureResponseWithStatusCode = (Error, StatusCode) -> Void
typealias ResponseMessage = (_ message: String) -> Void
typealias JSONDict = [String: Any]
typealias JSONArray = [String: Any]
typealias callStateSuccess = (_ callStateModel: CallStateModel) -> Void
typealias NOTIFICATIONDATA = (_ data: NotificationListData) -> Void

extension Notification.Name {
    static let NotConnectedToInternet = Notification.Name("NotConnectedToInternet")
    static let networkNotReachable = Notification.Name("NetworkNotReachable")
    static let networkReachable = Notification.Name("NetworkReachable")
}
enum StatusCode: Int {
    case success = 200
    case apiValidationFailed = 204
    case requestFailed = 401
    case parameterMissing = 422
    case apiException = 500
    case alreadyRegistered = 202
    case userBlocked = 403
    case unregisteredUser = 205
    case alreadyBooked = 203
    case noInternet = -1009
    case logouut = 438
    case badRequest = 400
    case blockedd = 707
    case blockedByOther = 708
    case sameCall = 432
    case noSlotAvailable = 433
    case noOne = 800
}

enum AppNetworking {
    static var timeOutInterval = TimeInterval(60)
    static var userName = ""
    static var password = ""
    static var passwordSeparator = "**********"
    static func isConnected() -> Bool {
        do {
            return try Reachability().connection != .unavailable
        } catch {
            return false
        }
    }
    
    private static func executeRequest(jsonType: JSONType = .jsonDict, _ request: NSMutableURLRequest, _ success: @escaping (JSON) -> Void, _ failure: @escaping (Error) -> Void) {
        let session = URLSession.shared
        request.cachePolicy = .reloadIgnoringCacheData
        session.configuration.timeoutIntervalForRequest = timeOutInterval
        
        let dataTask = session.dataTask(with: request as URLRequest, completionHandler: { (data, response, error) in
            if error == nil {
                do {
                    switch jsonType {
                    case .jsonDict:
                        if let jsonData = data {
                            
                            if let jsonDataDict  = try JSONSerialization.jsonObject(with: jsonData, options: JSONSerialization.ReadingOptions.allowFragments) as? [String: Any] {
                                let json = JSON(jsonDataDict)
                                let statusCode = json[ApiKey.statusCode].intValue
                                printDebug(jsonDataDict)
                                switch statusCode {
                                case ApiCode.success:
                                    DispatchQueue.main.async(execute: { () -> Void in
                                        success(json)
                                    })
                                case ApiCode.tokenExpired, ApiCode.blocked, ApiCode.accountBlocked:
                                    let error = NSError.init(domain: "", code: statusCode, userInfo: [NSLocalizedDescriptionKey: JSON(jsonDataDict)[ApiKey.message].stringValue])
                                    DispatchQueue.main.async(execute: { () -> Void in
                                        failure(error)
                                        AppDelegate.shared.logoutUser()
                                       //CommonFunctions.showToastWithMessage(json["msg"].stringValue)
                                    })
                                case ApiCode.logouut:
                                    AppDelegate.shared.logoutUser()
                                    
                                default:
                                    let type = JSON(jsonDataDict)[ApiKey.type].stringValue
                                    let error = NSError.init(domain: type, code: statusCode, userInfo: [NSLocalizedDescriptionKey: JSON(jsonDataDict)[ApiKey.message].stringValue])
                                    DispatchQueue.main.async(execute: { () -> Void in
                                        failure(error)
                                    })
                                }
                            }
                            
                        } else {
                            let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "No data found"])
                            DispatchQueue.main.async(execute: { () -> Void in
                                failure(error)
                            })
                        }
                    case .arrJSON:
                        if let jsonData = data {
                            
                            if let jsonDataDict  = try JSONSerialization.jsonObject(with: jsonData, options: JSONSerialization.ReadingOptions.allowFragments) as? [[String: Any]] {
                                
                                printDebug(jsonDataDict)
                                if let httpResponse = response as? HTTPURLResponse {
                                    printDebug("httpResponse.statusCode :\(httpResponse.statusCode)")
                                    
                                    switch httpResponse.statusCode {
                                    case ApiCode.success:
                                        DispatchQueue.main.async(execute: { () -> Void in
                                            
                                            success(JSON(jsonDataDict))
                                        })
                                    case ApiCode.tokenExpired:
                                        DispatchQueue.main.async(execute: { () -> Void in
                                            //                                            FlowManager.logoutUser(LocalizedString.sessionExpired.value)
                                            AppDelegate.shared.logoutUser()
                                        })
                                    default:
                                        let error = NSError.init(domain: "", code: httpResponse.statusCode, userInfo: [NSLocalizedDescriptionKey: JSON(jsonDataDict)[ApiKey.message].stringValue])
                                        DispatchQueue.main.async(execute: { () -> Void in
                                            failure(error)
                                        })
                                    }
                                }
                                
                            }
                            
                        } else {
                            let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: LocalizedString.noDataFound.localized])
                            failure(error)
                        }
                    }
                } catch let err as NSError {
                    
                    let responseString = String(data: data!, encoding: .utf8)
                    printDebug("responseString = \(responseString ?? "")")
                    
                    DispatchQueue.main.async(execute: { () -> Void in
                        failure(err)
                    })
                }
            } else {
                if let httpResponse = response as? HTTPURLResponse {
                    printDebug(httpResponse)
                }
                if let err = error {
                    DispatchQueue.main.async(execute: { () -> Void in
                        if (err as NSError).code == ApiCode.noInternet {
                            let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: "You seem to have no internet connectivity."])
                            failure(error)
                        } else {
                            failure(err)
                        }
                    })
                } else {
                    let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: LocalizedString.somethingWentWrong.localized])
                    failure(error)
                }
            }
        })
        
        dataTask.resume()
    }
    
    fileprivate static func checkRefereshTokenAndExecute(_ request: NSMutableURLRequest, _ loader: Bool, _ success: @escaping (JSON) -> Void, _ failure: @escaping (Error) -> Void) {
        executeRequest(request, { (json) in
            CommonFunctions.hideActivityLoader()
            
            let code = json[ApiKey.code].intValue
            if code == ApiCode.tokenExpired {
                //                WebServices.refreshToken(success: { (json) in
                //                    executeRequest(request, success, failure)
                //                }, failure: failure)
            } else {
                success(json)
            }
        }, { (err) in
            CommonFunctions.hideActivityLoader()
            failure(err)
        })
    }
    
    private static func REQUEST(withUrl url: URL?, jsonType: JSONType = .jsonDict, method: String, postData: Data?, header: [String: String], loader: Bool, requireAccesstoken: Bool = true, success: @escaping (JSON) -> Void, failure: @escaping (Error) -> Void) {
        guard let url = url else {
            let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: LocalizedString.invalidUrlParams.localized])
            failure(error)
            return
        }
        
        let request = NSMutableURLRequest(url: url,
                                          cachePolicy: .useProtocolCachePolicy,
                                          timeoutInterval: timeOutInterval)
        request.httpMethod = method
        
        var updatedHeaders = header
        let currentTimeZoneInString = CommonFunctions.getCurrentTimeZoneString()
 //       guard let data = "user@puur.com:Rdj9sc4J24ZHHNP0zHpYmurYtz8i0ZqL5Amj".data(using: String.Encoding.utf8) else { return  }
                guard let data = "myauthbasic@puur.com:Rdj9sc4J12345F24ZHHNP0zHpYmurYtz8i0ZqL5Amj".data(using: String.Encoding.utf8) else { return  }
        let base64 = data.base64EncodedString()
        if requireAccesstoken {
            if let strToken: String = AppUserDefaults.value(forKey: .accessToken).string {
                updatedHeaders[ApiKey.Authorization] =  "Bearer \(strToken)"
            }
        } else {
            updatedHeaders[ApiKey.Authorization] =  "Basic \(base64)"
        }
        updatedHeaders["timezone"] = "\(TimeZone.current.secondsFromGMT())"
        printDebug(currentTimeZoneInString)
        updatedHeaders["Language"] = "en"
        updatedHeaders["timezoneString"] = currentTimeZoneInString
        updatedHeaders["api_key"] = "29cdfff7"
        var param = JSONDictionary()
        param["isValid"] = true
        let dt = Date().unixTimestamp
        param["randomCode"] = CommonFunctions.randomizeAvailableLetters(tileArraySize: 4)
        if let userId = "\(dt)".components(separatedBy: ".").first  {
            param["time"] = userId
        }
        let randomHi = CommonFunctions.convertJSONToNString(dict: param)
        let enc =  CommonFunctions.encryptParams(data: randomHi) //
        updatedHeaders["requestid"] = enc
        updatedHeaders["version"] = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
        request.allHTTPHeaderFields = updatedHeaders
        request.allHTTPHeaderFields?.removeValue(forKey: "Content-Type")
        request.allHTTPHeaderFields?.removeValue(forKey: "Accept")
        request.httpBody = postData
        if loader { CommonFunctions.showActivityLoader() }
        printDebug("================METHOD================")
        printDebug(method)
        printDebug("================API URL================")
        printDebug(url)
        printDebug("================HEADER=================")
        printDebug(updatedHeaders)
        printDebug("================httpBody===============")
        printDebug(postData)
        executeRequest(jsonType: jsonType, request, { (json) in
            if !AppUserDefaults.value(forKey: .newInvite).boolValue {
                CommonFunctions.hideActivityLoader()
            }
            success(json)
        }, { (err) in
            CommonFunctions.hideActivityLoader()
            failure(err)
        })
    }
    
    private static func REQUESTWithCustomHeader(withUrl url: URL?, jsonType: JSONType = .jsonDict, method: String, postData: Data?, header: [String: String], loader: Bool, requireAccesstoken: Bool = true, success: @escaping (JSON) -> Void, failure: @escaping (Error) -> Void) {
        
        guard let url = url else {
            let error = NSError.init(domain: "", code: 0, userInfo: [NSLocalizedDescriptionKey: LocalizedString.invalidUrlParams.localized])
            failure(error)
            return
        }
        
        let request = NSMutableURLRequest(url: url,
                                          cachePolicy: .useProtocolCachePolicy,
                                          timeoutInterval: timeOutInterval)
        request.httpMethod = method
        
        request.allHTTPHeaderFields = header
        request.httpBody = postData
        if loader { CommonFunctions.showActivityLoader() }
        
        printDebug("================API URL================")
        printDebug(url)
        printDebug("================HEADER=================")
        printDebug(header)
        printDebug("================httpBody===============")
        printDebug(postData)
        executeRequest(jsonType: jsonType, request, { (json) in
            CommonFunctions.hideActivityLoader()
            success(json)
        }, { (err) in
            CommonFunctions.hideActivityLoader()
            failure(err)
        })
    }
    
    static func GET(endPoint: String,
                    parameters: [String: Any] = [:],
                    headers: HTTPHeaders = [:],
                    loader: Bool = true,
                    requireAccesstoken: Bool = true,
                    success: @escaping (JSON) -> Void,
                    failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        var updatedHeaders = headers
        updatedHeaders[ApiKey.contentType] =  "application/json; charset=utf-8"
        updatedHeaders[ApiKey.accept] =  "application/json"
        updatedHeaders[ApiKey.platform] =  "2"
        guard let urlString = (endPoint + "?" + encodeParamaters(params: parameters)).addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) else {
            return
        }
        
        let uri = URL(string: urlString)
        
        REQUEST(withUrl: uri,
                method: "GET",
                postData: nil,
                header: updatedHeaders,
                loader: loader,
                requireAccesstoken: requireAccesstoken,
                success: success,
                failure: failure)
    }
    
    static func GETWithoutHeaders(endPoint: String,
                                  parameters: [String: Any] = [:],
                                  loader: Bool = true,
                                  jsonType: JSONType = .jsonDict,
                                  success: @escaping (JSON) -> Void,
                                  failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        guard let urlString = (endPoint + "?" + encodeParamaters(params: parameters)).addingPercentEncoding(withAllowedCharacters: CharacterSet.urlQueryAllowed) else {
            return
        }
        
        let uri = URL(string: urlString)
        
        REQUEST(withUrl: uri,
                jsonType: jsonType,
                method: "GET",
                postData: nil,
                header: [:],
                loader: loader,
                success: success,
                failure: failure)
    }
    
    static func PATCH(endPoint: String,
                      parameters: [String: Any] = [:],
                      headers: HTTPHeaders = [:],
                      loader: Bool = true,
                      requireAccesstoken: Bool = true,
                      success: @escaping (JSON) -> Void,
                      failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        printDebug("=======================================")
        printDebug("===============ENDPOINT==============")
        printDebug(endPoint)
        printDebug("=======================================")
        
        let uri = URL(string: endPoint)
        
        //let postData = encodeParamaters(params: parameters).data(using: String.Encoding.utf8)
        
        let postData = try? JSONSerialization.data(withJSONObject: parameters)
        
        var updatedHeaders = headers
        updatedHeaders[ApiKey.contentType] =  "application/json; charset=utf-8"
        updatedHeaders[ApiKey.accept] =  "application/json"
        updatedHeaders[ApiKey.platform] =  "2"
        REQUEST(withUrl: uri,
                method: "PATCH",
                postData: postData,
                header: updatedHeaders,
                loader: loader,
                requireAccesstoken: requireAccesstoken,
                success: success,
                failure: failure)
    }
    
    static func POST(endPoint: String,
                     parameters: [String: Any] = [:],
                     headers: HTTPHeaders = [:],
                     loader: Bool = true,
                     requireAccesstoken: Bool = true,
                     success: @escaping (JSON) -> Void,
                     failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        printDebug("=======================================")
        printDebug("===============ENDPOINT==============")
        printDebug(endPoint)
        printDebug("=======================================")
        
        let uri = URL(string: endPoint)
        
        //let postData = encodeParamaters(params: parameters).data(using: String.Encoding.utf8)
        
        let postData = try? JSONSerialization.data(withJSONObject: parameters)
        
        var updatedHeaders = headers
        updatedHeaders[ApiKey.contentType] =  "application/json; charset=utf-8"
        updatedHeaders[ApiKey.accept] =  "application/json"
        updatedHeaders[ApiKey.platform] =  "2"
        REQUEST(withUrl: uri,
                method: "POST",
                postData: postData,
                header: updatedHeaders,
                loader: loader,
                requireAccesstoken: requireAccesstoken,
                success: success,
                failure: failure)
    }
    
    static func POSTWithoutHeaders(endPoint: String,
                                   parameters: [String: Any] = [:],
                                   headers: HTTPHeaders = [:],
                                   loader: Bool = true,
                                   success: @escaping (JSON) -> Void,
                                   failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        printDebug("=======================================")
        printDebug("===============ENDPOINT==============")
        printDebug(endPoint)
        printDebug("=======================================")
        
        let uri = URL(string: endPoint)
        
        //let postData = encodeParamaters(params: parameters).data(using: String.Encoding.utf8)
        
        let postData = try? JSONSerialization.data(withJSONObject: parameters)
        
        REQUEST(withUrl: uri,
                method: "POST",
                postData: postData,
                header: [:],
                loader: loader,
                success: success,
                failure: failure)
    }
    
    static func POSTWithImage(endPoint: String,
                              parameters: [String: Any] = [:],
                              image: [String: UIImage] = [:],
                              headers: HTTPHeaders = [:],
                              loader: Bool = true,
                              success: @escaping (JSON) -> Void,
                              failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        let uri = URL(string: endPoint)
        
        let boundary = generateBoundary()
        let postData = createDataBody(withParameters: parameters, media: image, boundary: boundary)
        var updatedHeader = headers
        
        updatedHeader["Content-Type"] = "multipart/form-data; boundary=\(boundary)"
        updatedHeader[ApiKey.accept] =  "application/json"
        
        REQUEST(withUrl: uri,
                method: "POST",
                postData: postData,
                header: updatedHeader,
                loader: loader,
                success: success,
                failure: failure)
    }
    
    static func POSTWithDocument(endPoint: String,
                                 parameters: [String: Any] = [:],
                                 document: [String: String] = [:],
                                 headers: HTTPHeaders = [:],
                                 loader: Bool = true,
                                 success: @escaping (JSON) -> Void,
                                 failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        let uri = URL(string: endPoint)
        
        let boundary = generateBoundary()
        let postData = createDataBodyForDocument(withParameters: parameters, media: document, boundary: boundary)
        var updatedHeader = headers
        
        updatedHeader["Content-Type"] = "multipart/form-data; boundary=\(boundary)"
        updatedHeader[ApiKey.accept] =  "application/json"
        
        REQUEST(withUrl: uri,
                method: "POST",
                postData: postData,
                header: updatedHeader,
                loader: loader,
                success: success,
                failure: failure)
    }
    
    static func PUT(endPoint: String,
                    parameters: [String: Any] = [:],
                    headers: HTTPHeaders = [:],
                    loader: Bool = true,
                    requireAccesstoken: Bool = true,
                    success: @escaping (JSON) -> Void,
                    failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        let uri = URL(string: endPoint)
        
        let postData = try? JSONSerialization.data(withJSONObject: parameters)
        
        var updatedHeaders = headers
        updatedHeaders[ApiKey.contentType] =  "application/json; charset=utf-8"
        updatedHeaders[ApiKey.accept] =  "application/json"
        updatedHeaders[ApiKey.platform] =  "2"
        REQUEST(withUrl: uri,
                method: "PUT",
                postData: postData,
                header: updatedHeaders,
                loader: loader,
                requireAccesstoken: requireAccesstoken,
                success: success,
                failure: failure)
    }
    
    static func DELETE(endPoint: String,
                       parameters: [String: Any] = [:],
                       headers: HTTPHeaders = [:],
                       loader: Bool = true,
                       success: @escaping (JSON) -> Void,
                       failure: @escaping (Error) -> Void) {
        
        printDebug("=======================================")
        printDebug("===============PARAMETERS==============")
        printDebug(parameters)
        printDebug("=======================================")
        
        let uri = URL(string: endPoint)
        
        let postData = encodeParamaters(params: parameters).data(using: String.Encoding.utf8)
        var updatedHeaders = headers
        updatedHeaders[ApiKey.contentType] =  "application/json; charset=utf-8"
        updatedHeaders[ApiKey.accept] =  "application/json"
        updatedHeaders[ApiKey.platform] =  "2"
        REQUEST(withUrl: uri,
                method: "DELETE",
                postData: postData,
                header: updatedHeaders,
                loader: loader,
                success: success,
                failure: failure)
    }
    
    static private func encodeParamaters(params: [String: Any]) -> String {
        
        var result = ""
        
        for key in params.keys {
            
            result.append(key+"=\(params[key] ?? "")&")
            
        }
        
        if !result.isEmpty {
            result.remove(at: result.index(before: result.endIndex))
        }
        
        return result
    }
    
    static func generateBoundary() -> String {
        return "Boundary-\(NSUUID().uuidString)"
    }
    
    static func createDataBody(withParameters params: [String: Any]?, media: [String: UIImage]?, boundary: String) -> Data {
        
        let lineBreak = "\r\n"
        var body = Data()
        
        if let parameters = params {
            for (key, value) in parameters {
                body.append("--\(boundary + lineBreak)")
                body.append("Content-Disposition: form-data; name=\"\(key)\"\(lineBreak + lineBreak)")
                body.append("\(value)\(lineBreak)")
            }
        }
        
        if let media = media {
            for photo in media.keys {
                body.append("--\(boundary + lineBreak)")
                body.append("Content-Disposition: form-data; name=\"\(photo)\"; filename=\" image.jpg\"\(lineBreak)")
                body.append("Content-Type: image/jpeg\(lineBreak + lineBreak)")
                
                let data = media[photo]!.jpegData(compressionQuality: 0.7)
                body.append(data!)
                body.append(lineBreak)
            }
        }
        
        body.append("--\(boundary)--\(lineBreak)")
        
        return body
    }
    
    static func createDataBodyForDocument(withParameters params: [String: Any]?, media: [String: String]?, boundary: String) -> Data {
        
        let lineBreak = "\r\n"
        var body = Data()
        
        if let parameters = params {
            for (key, value) in parameters {
                body.append("--\(boundary + lineBreak)")
                body.append("Content-Disposition: form-data; name=\"\(key)\"\(lineBreak + lineBreak)")
                body.append("\(value)\(lineBreak)")
            }
        }
        if let media = media {
            for photo in media.keys {
                guard let documentURL = URL(string: media[photo]!) else {continue}
                body.append("--\(boundary + lineBreak)")
                body.append("Content-Disposition: form-data; name=\"\(photo)\"; filename=\" \(documentURL.lastPathComponent)\"\(lineBreak)")
                body.append("Content-Type: document/\(documentURL.pathExtension)\(lineBreak + lineBreak)")
                do {
                    let data = try Data(contentsOf: URL(fileURLWithPath: media[photo]!))
                    body.append(data)
                    body.append(lineBreak)
                } catch {
                }
            }
        }
        body.append("--\(boundary)--\(lineBreak)")
        return body
    }
    static func createDataBodyForVideo(withParameters params: [String: Any]?, media: [String: URL]?, boundary: String) -> Data {
        let lineBreak = "\r\n"
        var body = Data()
        if let parameters = params {
            for (key, value) in parameters {
                body.append("--\(boundary + lineBreak)")
                body.append("Content-Disposition: form-data; name=\"\(key)\"\(lineBreak + lineBreak)")
                body.append("\(value)\(lineBreak)")
            }
        }
        if let media = media {
            for photo in media.keys {
                body.append("--\(boundary + lineBreak)")
                body.append("Content-Disposition: form-data; name=\"\(photo)\"; filename=\" image.mp4\"\(lineBreak)")
                body.append("Content-Type: video/mp4\(lineBreak + lineBreak)")
                do {
                    let data = try Data(contentsOf: media[photo]! as URL)
                    body.append(data)
                    body.append(lineBreak)
                } catch {
                }
            }
        }
        body.append("--\(boundary)--\(lineBreak)")
        return body
    }
}

extension Data {
    /// Append string to NSMutableData
    /// Rather than littering my code with calls to `dataUsingEncoding` to convert strings to NSData, and then add that data to the NSMutableData, this wraps it in a nice convenient little extension to NSMutableData. This converts using UTF-8.
    /// - parameter string:       The string to be added to the `NSMutableData`.
    
    mutating func append(_ string: String) {
        if let data = string.data(using: .utf8) {
            append(data)
        }
    }
}

