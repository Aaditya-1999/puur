//
//  Webservice.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import SwiftyJSON
import SwiftKeychainWrapper
enum JSONType {
    case jsonDict
    case arrJSON
}
enum WebServices { }
typealias escapingBlock<T:Decodable> = (Result<T,NSError>) -> ()

extension WebServices {
    
    // MARK: - Common POST API
    //=======================
    static func commonPostAPI(parameters: JSONDictionary,
                              headers: HTTPHeaders = [:],
                              endPoint: EndPoint,
                              loader: Bool = true,
                              requireAccesstoken: Bool = true,
                              success: @escaping SuccessResponse,
                              failure: @escaping FailureResponse) {
        
        var params = parameters
        if let emailEntered = params[ApiKey.email] as? String {
            params[ApiKey.email] = emailEntered.lowercased()
        }
        
        AppNetworking.POST(endPoint: endPoint.path, parameters: params, headers: headers, loader: loader, requireAccesstoken: requireAccesstoken, success: { (json) in
            CommonFunctions.hideActivityLoader()
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            CommonFunctions.hideActivityLoader()
            failure(error)
        })
    }
    
    // MARK: - Common URL APPENED Post API
    //=====================================================
    static func commonUrlAppendedPostAPI(value: String,
                                         parameters: JSONDictionary,
                                         headers: HTTPHeaders = [:],
                                         endPoint: EndPoint,
                                         loader: Bool = true,
                                         success: @escaping SuccessResponse,
                                         failure: @escaping FailureResponse) {
        
        AppNetworking.POST(endPoint: "\(endPoint.path)/\(value)", parameters: parameters, headers: headers, loader: loader, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    // MARK: - Common GET API
    //=======================
    static func commonGetAPI(parameters: JSONDictionary,
                             headers: HTTPHeaders = [:],
                             endPoint: EndPoint,
                             loader: Bool = true,
                             requireAccesstoken: Bool = true,
                             success: @escaping SuccessResponse,
                             failure: @escaping FailureResponse) {
        
        AppNetworking.GET(endPoint: endPoint.path, parameters: parameters, headers: headers, loader: loader, requireAccesstoken: requireAccesstoken, success: { (json) in
            let code = json[ApiKey.CODE].intValue
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default:
                printDebug(code)
                failure(NSError(code: status, localizedDescription: msg))
            }
            
        }, failure: { (error) -> Void in
            let errorCode = (error as NSError).code
            switch errorCode {
            case ApiCode.tokenExpired:
                failure(error)
            case ApiCode.userDeleted:
                failure(error)
            case ApiCode.accountBlocked:
                failure(error)
            default:
                failure(error)
            }
        })
    }
    
    // MARK: - Common URL APPENED GET API
    //==================================
    static func commonUrlAppendedGetAPI(value: String,
                                        parameters: JSONDictionary,
                                        endPoint: EndPoint,
                                        loader: Bool = true,
                                        success: @escaping SuccessResponse,
                                        failure: @escaping FailureResponse) {
        
        AppNetworking.GET(endPoint: "\(endPoint.path)/\(value)", parameters: parameters, loader: loader, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    
    // MARK: - Common PUT API
    //=======================
    static func commonPutAPI(parameters: JSONDictionary,
                             endPoint: EndPoint,
                             header: HTTPHeaders = [:],
                             loader: Bool = true,
                             requireAccesstoken: Bool = true,
                             success: @escaping SuccessResponse,
                             failure: @escaping FailureResponse) {
        AppNetworking.PUT(endPoint: endPoint.path, parameters: parameters, headers: header, loader: loader,requireAccesstoken: requireAccesstoken, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    
    // MARK: - Common URL APPENED Put API
    //==================================
    static func commonUrlAppendedPutAPI(value: String,
                                        parameters: JSONDictionary,
                                        endPoint: EndPoint,
                                        header: HTTPHeaders = [:],
                                        loader: Bool = true,
                                        success: @escaping SuccessResponse,
                                        failure: @escaping FailureResponse) {
        AppNetworking.PUT(endPoint: "\(endPoint.path)/\(value)", parameters: parameters, headers: header, loader: loader, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    
    // MARK: - Common DELETE API
    //=======================
    static func commonDeleteAPI(value: String, parameters: JSONDictionary,
                                endPoint: EndPoint,
                                header: HTTPHeaders = [:],
                                loader: Bool = true,
                                success: @escaping SuccessResponse,
                                failure: @escaping FailureResponse) {
        AppNetworking.DELETE(endPoint: "\(endPoint.path)/\(value)", parameters: parameters, headers: header, loader: loader, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    
    static func commonDeleteAccount(value: String, parameters: JSONDictionary,
                                    endPoint: EndPoint,
                                    header: HTTPHeaders = [:],
                                    loader: Bool = true,
                                    success: @escaping SuccessResponse,
                                    failure: @escaping FailureResponse) {
        AppNetworking.DELETE(endPoint: "\(endPoint.path)", parameters: parameters, headers: header, loader: loader, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    
    static func commonDeletePostAPI(value: String, parameters: JSONDictionary,
                                    endPoint: EndPoint,
                                    header: HTTPHeaders = [:],
                                    loader: Bool = true,
                                    success: @escaping SuccessResponse,
                                    failure: @escaping FailureResponse) {
        AppNetworking.DELETE(endPoint: "\(endPoint.path)/\(value)", parameters: parameters, headers: header, loader: loader, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    
    // MARK: - Common URL APPENED Delete API
    //==================================
    static func commonUrlAppendedDeleteAPI(value: String,
                                           parameters: JSONDictionary,
                                           endPoint: EndPoint,
                                           header: HTTPHeaders = [:],
                                           loader: Bool = true,
                                           success: @escaping SuccessResponse,
                                           failure: @escaping FailureResponse) {
        AppNetworking.DELETE(endPoint: "\(endPoint.path)/\(value)", parameters: parameters, headers: header, loader: loader, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    // MARK: - Common URL APPENED Delete API without slash
    //==================================
    static func commonUrlAppendedDeleteApi(value: String,
                                           parameters: JSONDictionary,
                                           endPoint: EndPoint,
                                           header: HTTPHeaders = [:],
                                           loader: Bool = true,
                                           success: @escaping SuccessResponse,
                                           failure: @escaping FailureResponse) {
        AppNetworking.DELETE(endPoint: "\(endPoint.path)\(value)", parameters: parameters, headers: header, loader: loader, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    
    // MARK: - Common PATCH API
    //=======================
    static func commonPatchAPI(parameters: JSONDictionary,
                               headers: HTTPHeaders = [:],
                               endPoint: EndPoint,
                               loader: Bool = true,
                               requireAccesstoken: Bool = false,
                               success: @escaping SuccessResponse,
                               failure: @escaping FailureResponse) {
        
        AppNetworking.PATCH(endPoint: endPoint.path, parameters: parameters, headers: headers, loader: loader, requireAccesstoken: requireAccesstoken, success: { (json) in
            let msg = json[ApiKey.message].stringValue
            let status = json[ApiKey.statusCode].intValue
            switch status {
            case ApiCode.success: success(json)
            case ApiCode.tokenExpired: failure(NSError(code: status, localizedDescription: msg))
            case ApiCode.userDeleted: failure(NSError(code: status, localizedDescription: msg))
            case ApiCode.accountBlocked: failure(NSError(code: status, localizedDescription: msg))
            default: failure(NSError(code: status, localizedDescription: msg))
            }
        }, failure: { (error) -> Void in
            failure(error)
        })
    }
    
    static func saveAccessToken(token: String) {
        if token.isEmpty { return }
        AppUserDefaults.save(value: token, forKey: .accessToken)
        KeychainWrapper.standard.set(token, forKey: Keys.accessToken)
        WebServices.getCusomFireBaseToken(params: [:],success: { (json) in
            printDebug(json)
            ChatHelper.loginWithCustom(token: json[ApiKey.data]["firebaseCustomToken"].stringValue)
        }, failure: {  (err, code) in
        })
    }
    
    static func showErrorMessage(code: StatusCode, defaultMsg: String,isFromPhonenumber:Bool=false) {
        switch code {
        case .userBlocked:
            CommonFunctions.showToastWithMessage(LocalizedString.youHaveBeenBlockedByAdmin.localized)
        case .alreadyRegistered:
            if isFromPhonenumber{
                CommonFunctions.showToastWithMessage(LocalizedString.userIsAlreadyRegistered.localized)
            }else{
                CommonFunctions.showToastWithMessage("Email associated with another account.")
            }
        case .unregisteredUser:
            if isFromPhonenumber{
                CommonFunctions.showToastWithMessage("Please log in with a valid phone number")
            }else{
                CommonFunctions.showToastWithMessage(LocalizedString.pleaseLoginValidEmail.localized)
            }
        case .alreadyBooked:
            CommonFunctions.showToastWithMessage(LocalizedString.thisSlotIsUnavailablePleaseTryAnotherOne.localized)
            
        case .badRequest:
            CommonFunctions.showToastWithMessage(defaultMsg)
            
        case .noSlotAvailable:
            CommonFunctions.showToastWithMessage(defaultMsg)
            
        default:
            CommonFunctions.showToastWithMessage(defaultMsg)
        }
    }
}

//APIs Endpoints functions
//========================
extension WebServices {
    
    static func socialLogin(parameters: JSONDictionary,
                            success: @escaping SuccessResponse,
                            failure: @escaping FailureResponseWithStatusCode) {
        self.commonPostAPI(parameters: parameters, endPoint: .socialLogin,loader: true,requireAccesstoken:false, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    
    
    // MARK:- Verify Otp
    //=======================
    static func verifyOtp(parameters: JSONDictionary,
                          requireAccesstoken: Bool,
                          success: @escaping SuccessResponse,
                          failure: @escaping FailureResponseWithStatusCode) {
        commonPutAPI(parameters: parameters, endPoint: .verifyOtp, header: [:], loader: true, requireAccesstoken: requireAccesstoken, success: { (json) in
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            AppUserDefaults.save(value: user.masterclassUrl, forKey: .masterVideoURL)
            DispatchQueue.main.async {
                VideoDownloader.shared.download()
            }
            WebServices.saveAccessToken(token: json[ApiKey.data][ApiKey.token].stringValue)
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error,errorCode)
        }
    }
    
    // MARK:- Resend Otp
    //=======================
    static func resendOtp(parameters: JSONDictionary,
                          requireAccesstoken: Bool,
                          success: @escaping SuccessResponse,
                          failure: @escaping FailureResponse) {
        
        
        self.commonPutAPI(parameters: parameters, endPoint: .resendOtp, header: [:], loader: true, requireAccesstoken: requireAccesstoken, success: success, failure: failure)
    }
    
    // MARK:- Forgot Password
    //=======================
    static func forgotPassword( header: HTTPHeaders = [:],parameters: JSONDictionary,
                                success: @escaping SuccessResponse,
                                failure: @escaping FailureResponseWithStatusCode) {
        commonPutAPI(parameters: parameters, endPoint: .forgotPassword, header: header, loader: true, requireAccesstoken: false, success: success) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
            
        }
    }
    
    // MARK:- Verify Email
    //=======================
    
    static func sendEmailOTP(params: JSONDictionary,
                             requireAccesstoken:Bool,
                             success: @escaping SuccessResponse,
                             failure: @escaping FailureResponseWithStatusCode) {
        
        commonPutAPI(parameters: params, endPoint: .sendEmailOTP, header: [:], loader: true, requireAccesstoken: requireAccesstoken, success: success) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func verifyEmailOTP(params: JSONDictionary,
                               requireAccesstoken:Bool,
                               success: @escaping SuccessResponse,
                               failure: @escaping FailureResponseWithStatusCode) {
        commonPutAPI(parameters: params, endPoint: .verifyEmailOTP, header: [:], loader: true, requireAccesstoken: requireAccesstoken, success: { (json) in
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            AppUserDefaults.save(value: user.masterclassUrl, forKey: .masterVideoURL)
            DispatchQueue.main.async {
                VideoDownloader.shared.download()
            }
            WebServices.saveAccessToken(token: json[ApiKey.data][ApiKey.token].stringValue)
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func getUserDetails(params: JSONDictionary,
                               loader: Bool = false,
                               success: @escaping SuccessResponse,
                               failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .signup, loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func getCusomFireBaseToken(params: JSONDictionary,
                                      success: @escaping SuccessResponse,
                                      failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .setFirebaseCustomToken, loader: false, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func refreshNexmoDetails(params: JSONDictionary,
                                    success: @escaping SuccessResponse,
                                    failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .refreshNexmoDetails, loader: true, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    static func getMasterClassVideo(params: JSONDictionary,
                                    success: @escaping SuccessResponse,
                                    failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .getMasterClass, loader: false, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func editPost(params: JSONDictionary,completion:@escaping SuccessResponse, failure: @escaping FailureResponse) {
        commonPutAPI(parameters: params, endPoint: .post,loader:false) { (json) in
            CommonFunctions.hideActivityLoaderCreatePost()
            completion(json)
        } failure: { (error) in
            failure(error)
        }
    }
    
    static func createPost(params: JSONDictionary,completion:@escaping (escapingBlock<BasicResponseModel>)){
        commonPostAPI(parameters: params, endPoint: .post, loader:false, success: { (json) in
            printDebug("Post Sucessss")
            CommonFunctions.hideActivityLoaderCreatePost()
            parseData(model: BasicResponseModel.self, data: try? json.rawData(), completion: completion)
        }) { (error) in
            printDebug("Post Failed\(error)")
            completion(.failure(error as NSError))
        }
    }
    
    static func getPostList( params:inout JSONDictionary,loader:Bool = true,completion:@escaping (escapingBlock<PostListDataModel>)){
        commonGetAPI(parameters: params, headers: [:], endPoint: .post, loader: loader, requireAccesstoken: true, success: { (response) in
            parseData(model: PostListDataModel.self, data: try? response.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func updatePostLikeFav(params:JSONDictionary,completion:@escaping(escapingBlock<PostLikeModel>)){
        commonPutAPI(parameters: params, endPoint: .likePost, loader: false, success: { (responswe) in
            parseData(model: PostLikeModel.self, data: try? responswe.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func postCallState(params: JSONDictionary, completion:@escaping(escapingBlock<BasicResponseModel>)){
        commonPostAPI(parameters: params, endPoint: .callState, loader: false, success: { (json) in
            parseData(model: BasicResponseModel.self, data: try? json.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func getCallState(params: JSONDictionary, loader:Bool = false,completion:@escaping (escapingBlock<CallStateModel>)) {
        commonGetAPI(parameters: params, endPoint: .callState, loader: loader, success: { (response) in
            parseData(model: CallStateModel.self, data: try? response.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
            
        }
    }
    
    static func deleteCallState(value:String,params: JSONDictionary, completion: @escaping (escapingBlock<DeleteCallStateData>)) {
        commonDeleteAPI(value: value, parameters: [:], endPoint: .callState, success: { (response) in
            parseData(model: DeleteCallStateData.self, data: try? response.rawData(), completion: completion)
        }) { (error) in
            printDebug(error)
        }
    }
    
    static func getUpcomingPUURList(params: JSONDictionary, loader: Bool = true, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        
        guard !UserModel.main.uid.isEmpty else{return}
        commonGetAPI(parameters: params, headers: [:], endPoint: .listPUUR, loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
            
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func getPalTimeSlots(params: JSONDictionary, loader: Bool = true, success: @escaping ((UserSlotsModel)->()), failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .palSlots, loader: loader, requireAccesstoken: true, success: { (json) in
            success(UserSlotsModel(json: json))
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func getPalTimeSlotsnew(params: JSONDictionary, loader: Bool = true, success: @escaping ((UserSlotsModel)->()), failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .getPalforFirstWeek, loader: loader, requireAccesstoken: true, success: { (json) in
            success(UserSlotsModel(json: json))
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    
    static func getPalsForFirstWeek(loader: Bool = true, success: @escaping (([PUURPalModel])->()), failure: @escaping FailureResponseWithStatusCode) {
        var param = JSONDictionary()
        param["type"] = "other"
        let date = Date()
        let tmstmp = date.toUTTCTime()
        param["currentTime"] = tmstmp.timeIntervalSince1970*1000
        
        commonGetAPI(parameters: param, headers: [:], endPoint: .getPalforFirstWeek , loader: loader, requireAccesstoken: true, success: { (json) in
            let pals = json[ApiKey.data][ApiKey.pals].arrayValue.map({ PUURPalModel(json: $0) })
            success(pals)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func getMaleFemalePals(loader: Bool = true, success: @escaping (([PUURPalModel])->()), failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: [:], headers: [:], endPoint: .getMaleFemalePal , loader: loader, requireAccesstoken: true, success: { (json) in
            //let pals = json[ApiKey.data][ApiKey.pals].arrayValue.map({ PUURPalModel(json: $0) })
            let pals = json[ApiKey.data].arrayValue.map({ PUURPalModel(json: $0) })
            success(pals)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    
    
    // submit rating post api calling
    
    static func submitRating(params: JSONDictionary,
                             success: @escaping SuccessResponse,
                             failure: @escaping FailureResponseWithStatusCode){
        
        commonPostAPI(parameters: params, endPoint: .submitRating, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    static func sendVoipPushForCall(params: JSONDictionary,
                                    success: @escaping SuccessResponse,
                                    failure: @escaping FailureResponseWithStatusCode){
        
        commonPostAPI(parameters: params, endPoint: .callingEventData,loader:false, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    static func updatePuurStatus(params: JSONDictionary,
                                 loader: Bool = true,
                                 success: @escaping SuccessResponse,
                                 failure: @escaping FailureResponseWithStatusCode){
        
        commonPutAPI(parameters: params, endPoint: .getMaleFemalePal, header: [:], loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
        
    }
    static func updateDailyPuurSeenStatus(params: JSONDictionary,
                                          loader: Bool = true,
                                          success: @escaping SuccessResponse,
                                          failure: @escaping FailureResponseWithStatusCode){
        
        commonPutAPI(parameters: params, endPoint: .setDailyPuurPostSeen, header: [:], loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
        
    }
    static func updatePuurTime(params: JSONDictionary,
                               loader: Bool = true,
                               success: @escaping SuccessResponse,
                               failure: @escaping FailureResponseWithStatusCode){
        
        commonPutAPI(parameters: params, endPoint: .updatePuurTime, header: [:], loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
        
    }
    static func bookPUUR(params: JSONDictionary,
                         paramsForChat:JSONDictionary,
                         loader: Bool = true,sendChatMessage:Bool = true,
                         success: @escaping SuccessResponse,
                         failure: @escaping FailureResponseWithStatusCode) {
        commonPostAPI(parameters: params, headers: [:], endPoint: .sendPuurInvite, loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
            printDebug(paramsForChat)
            if sendChatMessage{
                if let userId = paramsForChat[ApiKey.palId] as? String, let repeatType = paramsForChat[ApiKey.repeatPuur] as? Int {
                    DispatchQueue.global(qos: .background).async {
                        printDebug(params)
                        let slots = paramsForChat[ApiKey.selectedTimeSlot] as! JSONDictionary
                        CommonFunctions.sendMessage(userId: userId, repeatType: repeatType, selectedSlot: slots, puurId: json[ApiKey.data][ApiKey.underScoreId].stringValue)
                    }
                }
            }
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
        
    }
    
    static func bookMultiplePuur(params:JSONDictionary,loader:Bool = true,success: @escaping SuccessResponse,failure: @escaping FailureResponseWithStatusCode){
        commonPostAPI(parameters: params, headers: [:], endPoint: .sendMultiplePuurInvite, loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
            let data = json[ApiKey.data]["validTimeSlotsDetails"].arrayValue
            for i in 0..<data.count{
                let st = data[i]["data"]["startTime"].stringValue
                let et = data[i]["data"]["endTime"].stringValue
                let selectedTimeSlot: JSONDictionary = [
                    ApiKey.startTime: st.toTimeStamp() ,
                    ApiKey.endTime: et.toTimeStamp()
                ]
                CommonFunctions.sendMessage(userId: data[i]["data"][ApiKey.palId].stringValue,
                                            repeatType: 0,
                                            selectedSlot: selectedTimeSlot,
                                            puurId: data[i]["data"][ApiKey.underScoreId].stringValue)
            }
            
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func postScheduleAsap(params: JSONDictionary, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode){
        
        commonPostAPI(parameters: params, endPoint: .scheduleAsap, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func getPalsForTime(params: JSONDictionary, loader: Bool = true, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .usersSlots , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func reportPosts(params: JSONDictionary, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        
        commonPostAPI(parameters: params, endPoint: .reportPost, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func reportUser(params: JSONDictionary, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        
        commonPostAPI(parameters: params, endPoint: .reportUser, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    //MARK: In App purchase api
    static func purchaseSubscription(params: JSONDictionary,
                                     success: @escaping SuccessResponse,
                                     failure: @escaping FailureResponseWithStatusCode){
        
        commonPostAPI(parameters: params, endPoint: .purchaseSubscription, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func updateEventId(params: JSONDictionary,
                              loader: Bool = true,
                              success: @escaping SuccessResponse,
                              failure: @escaping FailureResponseWithStatusCode){
        
        commonPutAPI(parameters: params, endPoint: .updateEvent, header: [:], loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func syncCalendar(params: JSONDictionary, loader: Bool = false, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonPostAPI(parameters: params, headers: [:], endPoint: .syncCalendar , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func sendEmailOTPForSetting(params: JSONDictionary,
                                       success: @escaping SuccessResponse,
                                       failure: @escaping FailureResponseWithStatusCode) {
        
        commonPutAPI(parameters: params, endPoint: .setEmailFromSetting, header: [:], loader: true, requireAccesstoken: true, success: success) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func verifyEmailOTPForSetting(params: JSONDictionary,
                                         success: @escaping SuccessResponse,
                                         failure: @escaping FailureResponseWithStatusCode) {
        commonPutAPI(parameters: params, endPoint: .verifyUserEmailFromSetting, header: [:], loader: true, requireAccesstoken: true, success: { (json) in
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            WebServices.saveAccessToken(token: json[ApiKey.data][ApiKey.token].stringValue)
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    //setMobileNumberFromSetting
    static func setMobileNumberForSettings(parameters: JSONDictionary,
                                           success: @escaping SuccessResponse,
                                           failure: @escaping FailureResponseWithStatusCode) {
        
        self.commonPutAPI(parameters: parameters, endPoint: .verifyUserMobileNumberFromSetting, header: [:], loader: true, requireAccesstoken: true, success: { (json) in
            success(json)
        }, failure: { (error) -> Void in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error,errorCode)
        })
    }
    //verifyUserMobileNumberFromSetting
    static func verifyOtpForMobileSetting(parameters: JSONDictionary,
                                          success: @escaping SuccessResponse,
                                          failure: @escaping FailureResponseWithStatusCode) {
        commonPutAPI(parameters: parameters, endPoint: .setMobileNumberFromSetting, header: [:], loader: true, requireAccesstoken: true, success: { (json) in
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            WebServices.saveAccessToken(token: json[ApiKey.data][ApiKey.token].stringValue)
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error,errorCode)
        }
    }
    
    static func getMatchesList(params: JSONDictionary, loader: Bool = true, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .matchesPals , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func getConflictList(withPuurId:String, success: @escaping SuccessResponse, failure: @escaping FailureResponse){
        let params:JSONDictionary = [ApiKey.to:withPuurId]
        commonGetAPI(parameters: params, endPoint: .getConflictDetails, success: success, failure: failure)
    }
    
}

// Notifications related
extension WebServices {
    
    // MARK: - Get Basic setting for user Home Data
    //===================================================================================================================
    static func getUnseenNotificationCount(params: JSONDictionary, loader: Bool = false, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .getUnseenNotificationcount , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
            if let subscriptionEndDate =  json[ApiKey.data]["subscriptionEndAtUtcTime"].string{
                UserModel.main.subscriptionEndDate = subscriptionEndDate
            }
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    // MARK: - getNotificationList
    //===================================================================================================================
    static func getNotificationList(params: JSONDictionary, loader: Bool = true, success: @escaping NOTIFICATIONDATA, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .getNotificationList , loader: loader, requireAccesstoken: true, success: { (json) in
            success(NotificationListData(json[ApiKey.data]))
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    // MARK: - Logout Endpoint
    //===================================================================================================================
    static func logoutUser(header: HTTPHeaders,
                           parameters: JSONDictionary,
                           success: @escaping SuccessResponse,
                           failure: @escaping FailureResponseWithStatusCode) {
        
        self.commonPutAPI(parameters: parameters, endPoint: .logout, header: header, loader: true,requireAccesstoken: true, success: { (json) in
            success(json)
        }, failure: { (error) -> Void in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        })
    }
    
    static func deletePost(params: JSONDictionary, completion: @escaping SuccessResponse, failure: @escaping FailureResponse) {
        //        commonDeleteAPI(value: "\(ApiKey.postId)=\(params[ApiKey.postId] ?? "")", parameters: [:], endPoint: .post, success: { (response) in
        commonDeletePostAPI(value: "\(params[ApiKey.postId] ?? "")", parameters: [:], endPoint: .post, success: { (response) in
            completion(response)
        }) { (error) in
            printDebug(error)
        }
    }
    
    static func asapMatch(params: JSONDictionary,
                          success: @escaping SuccessResponse,
                          failure: @escaping FailureResponseWithStatusCode) {
        
        commonPutAPI(parameters: params, endPoint: .asapMatch, header: [:], loader: true, requireAccesstoken: true, success: success) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func syncCanceledPuurFromCalendar(params: JSONDictionary,
                                             success: @escaping SuccessResponse,
                                             failure: @escaping FailureResponseWithStatusCode){
        commonPutAPI(parameters: params, endPoint: .syncCanceledPuurFromCalendar, header: [:], loader: false, requireAccesstoken: true, success: success) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
        
    }
    
    static func postNotification(params:JSONDictionary){
        commonPostAPI(parameters: params, endPoint: .postNotification) { (json) in
            printDebug(json)
        } failure: { (error) in
            printDebug(error.localizedDescription)
        }
        
    }
    
    // MARK:- ChatCALL STATUS
    //=======================
    static func chatCallStatus(parameters: JSONDictionary,
                               success: @escaping SuccessResponse,
                               failure: @escaping FailureResponse) {
        
        
        self.commonPutAPI(parameters: parameters, endPoint: .chatCallStatus, header: [:], loader: true, requireAccesstoken: true, success: success, failure: failure)
    }
    
    static func getCalData(params: JSONDictionary, loader: Bool = true, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .calendarDataOnHome , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func getAllSlots(params: JSONDictionary, loader: Bool = true, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .allSlots , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func getPrevSlots(params: JSONDictionary, loader: Bool = true, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .prevSlots , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func getAllCalendarSlots(params: JSONDictionary, loader: Bool = true, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: ["pastDate":"1672531200000"], headers: [:], endPoint: .puurCalendarSync , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    static func getMontsDots(params: JSONDictionary, loader: Bool = true, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .getCalDots , loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    
    static func deleteAccount(params: JSONDictionary, completion: @escaping SuccessResponse, failure: @escaping FailureResponse) {
        commonDeleteAccount(value: "", parameters: [:], endPoint: .signup, success: { (response) in
            completion(response)
        }) { (error) in
            failure(error)
        }
    }
    
    static func forceUpdate(params: JSONDictionary, loader: Bool = false, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .forceUpdateAPI , loader: loader, requireAccesstoken: false, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiException
            failure(error, errorCode)
        }
    }
    
    //MARK:- GetChannel
    //==================
    static func getChannel(parameters: JSONDictionary,
                           success: @escaping SuccessResponse,
                           failure: @escaping FailureResponseWithStatusCode) {
        commonPostAPI(parameters: parameters, endPoint: .channel, loader: true, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    //MARK:- GetChannel
    //==================
    static func acceptCall(parameters: JSONDictionary,
                           success: @escaping SuccessResponse,
                           failure: @escaping FailureResponseWithStatusCode) {
        commonPutAPI(parameters: parameters, endPoint: .acceptCall, loader: false, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    //MARK:-SET PUUR SELECTION
    //=========================
    static func setPuurSelection(parameters: JSONDictionary,
                                 success: @escaping SuccessResponse,
                                 failure: @escaping FailureResponseWithStatusCode) {
        commonPostAPI(parameters: parameters, endPoint: .newPUUR, loader: true, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func saveShuffledEmotion(params: JSONDictionary,completion:@escaping SuccessResponse, failure: @escaping FailureResponse) {
        commonPutAPI(parameters: params, endPoint: .shuffledEmotion,loader:false) { (json) in
            completion(json)
        } failure: { (error) in
            failure(error)
        }
    }
    
    //MARK:-SET PUUR SELECTION
    //=========================
    static func endVoipCall(parameters: JSONDictionary,
                            success: @escaping SuccessResponse,
                            failure: @escaping FailureResponseWithStatusCode) {
        commonPostAPI(parameters: parameters, endPoint: .endViop, loader: false, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
}

//MARK:- PARSE DATA FUNC
//======================
extension WebServices{
    static func parseData<T:Decodable>(model:T.Type,data:Data?,completion: (Result<T,NSError>) -> ()){
        guard let data = data else {return}
        do{
            let deocder = JSONDecoder()
            deocder.keyDecodingStrategy = .convertFromSnakeCase
            let paresd = try deocder.decode(model, from: data)
            completion(.success(paresd))
        }catch let err{
            printDebug(err)
            completion(.failure(err as NSError))
        }
    }
}


extension WebServices {
    
    static func postComment(params: JSONDictionary,completion:@escaping (escapingBlock<CommentPostBaseModel>)){
        commonPostAPI(parameters: params, endPoint: .comment, loader:false, success: { (json) in
            printDebug("Post Sucessss")
            CommonFunctions.hideActivityLoaderCreatePost()
            parseData(model: CommentPostBaseModel.self, data: try? json.rawData(), completion: completion)
        }) { (error) in
            printDebug("Post Failed\(error)")
            completion(.failure(error as NSError))
        }
    }
    
    static func fetchPostDetailsData(postID: String,loader:Bool = true,completion:@escaping (escapingBlock<PostDetailsBaseModel>)){
        commonUrlAppendedGetAPI(value: postID, parameters: [:], endPoint: .post,loader:loader) { response in
            parseData(model: PostDetailsBaseModel.self, data: try? response.rawData(), completion: completion)
        } failure: { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func getPostCommentList( params:inout JSONDictionary,loader:Bool = true,completion:@escaping (escapingBlock<CommentsListModelBaseModel>)){
        commonGetAPI(parameters: params, headers: [:], endPoint: .comment, loader: loader, requireAccesstoken: true, success: { (response) in
            parseData(model: CommentsListModelBaseModel.self, data: try? response.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func getSubCommentList( params:inout JSONDictionary,loader:Bool = true,completion:@escaping (escapingBlock<CommentsListModelBaseModel>)){
        commonGetAPI(parameters: params, headers: [:], endPoint: .subComment, loader: loader, requireAccesstoken: true, success: { (response) in
            parseData(model: CommentsListModelBaseModel.self, data: try? response.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func likeComment(params:JSONDictionary,completion:@escaping(escapingBlock<PostLikeModel>)){
        commonPutAPI(parameters: params, endPoint: .likeComment, loader: false, success: { (responswe) in
            parseData(model: PostLikeModel.self, data: try? responswe.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func getPostReactionsList( params:inout JSONDictionary,loader:Bool = true,completion:@escaping (escapingBlock<PostReactionBaseDataModel>)){
        commonGetAPI(parameters: params, headers: [:], endPoint: .postReaction, loader: loader, requireAccesstoken: true, success: { (response) in
            parseData(model: PostReactionBaseDataModel.self, data: try? response.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func getCommentReactionsList( params:inout JSONDictionary,loader:Bool = true,completion:@escaping (escapingBlock<PostReactionBaseDataModel>)){
        commonGetAPI(parameters: params, headers: [:], endPoint: .commentReaction, loader: loader, requireAccesstoken: true, success: { (response) in
            parseData(model: PostReactionBaseDataModel.self, data: try? response.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func editComment(params:JSONDictionary,completion:@escaping(escapingBlock<CommentPostBaseModel>)){
        commonPutAPI(parameters: params, endPoint: .comment, loader: false, success: { (responswe) in
            parseData(model: CommentPostBaseModel.self, data: try? responswe.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func deleteComment(commentID: String, params: JSONDictionary, completion: @escaping SuccessResponse, failure: @escaping FailureResponse) {
        commonDeleteAPI(value: commentID, parameters: [:], endPoint: .comment, loader: true, success: { (response) in
            completion(response)
        }) { (error) in
            failure(error)
        }
    }
    
    
    static func hideComment(params:JSONDictionary,completion:@escaping(escapingBlock<PostLikeModel>)){
        commonPutAPI(parameters: params, endPoint: .hideComment, loader: false, success: { (responswe) in
            parseData(model: PostLikeModel.self, data: try? responswe.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    static func reportComment(params: JSONDictionary, success: @escaping SuccessResponse, failure: @escaping FailureResponseWithStatusCode) {
        
        commonPostAPI(parameters: params, endPoint: .reportComment, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func getPostMentionList( params:inout JSONDictionary,loader:Bool = true,completion:@escaping (escapingBlock<PostListDataModel>)){
        commonGetAPI(parameters: params, headers: [:], endPoint: .mentionedPost, loader: loader, requireAccesstoken: true, success: { (response) in
            parseData(model: PostListDataModel.self, data: try? response.rawData(), completion: completion)
        }) { (error) in
            completion(.failure(error as NSError))
        }
    }
    
    // MARK:- BLOCK/UNBLOCK
    //=======================
    static func blockUnblock(parameters: JSONDictionary,
                             requireAccesstoken: Bool,
                             success: @escaping SuccessResponse,
                             failure: @escaping FailureResponse) {
        
        
        self.commonPutAPI(parameters: parameters, endPoint: .blockUser, header: [:], loader: true, requireAccesstoken: requireAccesstoken, success: success, failure: failure)
    }
    
    //MARK:- BlockUser Listing
    static func getBlockList(params: JSONDictionary,
                             loader: Bool = false,
                             success: @escaping SuccessResponse,
                             failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .blockUser, loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    //MARK:- recommendation Listing
    static func getRecommendation(params: JSONDictionary,
                                  loader: Bool = false,
                                  success: @escaping SuccessResponse,
                                  failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .recommendation, loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    
    //MARK:- GET AI USERS
    //==================
    static func getAIUsers(params: JSONDictionary,
                           loader: Bool = false,
                           success: @escaping SuccessResponse,
                           failure: @escaping FailureResponseWithStatusCode) {
        commonGetAPI(parameters: params, headers: [:], endPoint: .getPuurIUsers, loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    //MARK:-SET PUUR SELECTION
    //=========================
    static func getCallbackFormEmma(parameters: JSONDictionary,
                            success: @escaping SuccessResponse,
                            failure: @escaping FailureResponseWithStatusCode) {
        commonPostAPI(parameters: parameters, endPoint: .puurINow, loader: false, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    
    static func updateSessions(params: JSONDictionary,
                                 loader: Bool = true,
                                 success: @escaping SuccessResponse,
                                 failure: @escaping FailureResponseWithStatusCode){
        
        commonPutAPI(parameters: params, endPoint: .removeSession, header: [:], loader: loader, requireAccesstoken: false, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
        
    }
}


//MARK:- NSERROR EXTENSION
//=======================
extension NSError {
    
    convenience init(localizedDescription: String) {
        self.init(domain: "AppNetworkingError", code: 0, userInfo: [NSLocalizedDescriptionKey: localizedDescription])
    }
    
    convenience init(code: Int, localizedDescription: String) {
        self.init(domain: "AppNetworkingError", code: code, userInfo: [NSLocalizedDescriptionKey: localizedDescription])
    }
}
