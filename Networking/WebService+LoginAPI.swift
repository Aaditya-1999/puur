//
// WebService+LoginAPI.swift
// Created by Admin on 18/06/2020.
//

import UIKit
import SwiftyJSON
import SwiftKeychainWrapper
extension WebServices {
    
    //MARK:- LOGIN API
    //================
    static func login(parameters: JSONDictionary,
                      success: @escaping SuccessResponse,
                      failure: @escaping FailureResponseWithStatusCode) {
        
        self.commonPostAPI(parameters: parameters, endPoint: .login, loader: true,requireAccesstoken: false, success: { (json) in
            success(json)
        }, failure: { (error) -> Void in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error,errorCode)
        })
    }
    //MARK:- SIGN API
    //================
    static func signup(parameters: JSONDictionary,
                       success: @escaping SuccessResponse,
                       failure: @escaping FailureResponseWithStatusCode) {
        self.commonPostAPI(parameters: parameters, endPoint: .signup,requireAccesstoken:false, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
    }
    
    static func updateUser(parameters: JSONDictionary, loader: Bool,
                           success: @escaping SuccessResponse,
                           failure: @escaping FailureResponseWithStatusCode) {
        
        commonPutAPI(parameters: parameters, endPoint: .signup, header: [:], loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
        
    }
    
    static func updateProfile2User(parameters: JSONDictionary, loader: Bool,
                                   success: @escaping SuccessResponse,
                                   failure: @escaping FailureResponseWithStatusCode) {
        
        commonPutAPI(parameters: parameters, endPoint: .signup, header: [:], loader: loader, requireAccesstoken: true, success: { (json) in
            success(json)
        }) { (error) in
            let errorCode: StatusCode = StatusCode(rawValue: (error as NSError).code) ?? .apiValidationFailed
            failure(error, errorCode)
        }
        
    }
}


