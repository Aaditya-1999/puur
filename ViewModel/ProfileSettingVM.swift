//
//  ProfileSettingNameVM.swift
//  Puur
//
//  Created by Admin on 13/11/20.
//

import Foundation
import UIKit


final class ProfileSettingVM {
    private var firstName: String = ""
    private var lastName: String = ""
    private var shouldShowLastName: Bool = true
    private var gender: Gender = .female
    private var email: String = ""
    private var image: String = ""
    var otherUSerID: String = ""
    var puurBookingDetails: JSONDictionary = [:]
    var puurBookingDetailsForChat: JSONDictionary = [:]
    var bookPuurData : PUURModel = PUURModel()
    private var emailUpdationType: EmailUpdation = .loginEmail
    static let shared = ProfileSettingVM()
    private init() {}
    
    func setEmailUpdationType(emailUpdationType: EmailUpdation) {
        self.emailUpdationType = emailUpdationType
    }
    
    func setDataforSettingStep1(firstName: String, lastName: String, shouldShowLastName: Bool) {
        self.firstName = firstName
        self.lastName = lastName
        self.shouldShowLastName = shouldShowLastName
    }
    
    func setDataforSettingStep2(image: String){
        self.image = image
    }
    
    func setDataforSettingStep3(gender: Gender) {
        self.gender = gender
    }
    func setDataforSettingStep4(email: String) {
        self.email = email
    }
    
    func setDataForPUURBooking(dict: JSONDictionary) {
        self.puurBookingDetails = dict
        
    }
    func setDataForPUURChat(dict: JSONDictionary) {
        self.puurBookingDetailsForChat = dict
        
    }
    
    func bookPUUR(showToast: Bool = true,completion: ((Bool, String,StatusCode)->())?) {
        
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        WebServices.bookPUUR(params: puurBookingDetails, paramsForChat: puurBookingDetailsForChat, loader: true, success: { (json) in
            var dict = ProfileSettingVM.shared.puurBookingDetails
            dict[ApiKey.puurId] = json[ApiKey.data][ApiKey.underScoreId].stringValue
            dict[ApiKey.commonSubscriptionEndAt] = json[ApiKey.data][ApiKey.commonSubscriptionEndAt].stringValue
            self.setDataForPUURBooking(dict: dict)
            self.bookPuurData = PUURModel(json: json[ApiKey.data])
            completion?(true, "",.noOne)
        }) { (error, status) in
            if showToast {
            WebServices.showErrorMessage(code: status, defaultMsg: error.localizedDescription)
            }
            completion?(false,error.localizedDescription,status)
        }
    }
    
    func bookMultiplePUUR(showToast: Bool = true,completion: ((Bool, String,StatusCode)->())?) {
        
        WebServices.bookMultiplePuur(params: puurBookingDetails, loader: true, success: { (json) in
            
            completion?(true, "",.noOne)
        }) { (error, status) in
            if showToast {
            WebServices.showErrorMessage(code: status, defaultMsg: error.localizedDescription)
            }
            completion?(false, LocalizedString.thisSlotIsUnavailablePleaseTryAnotherOne.localized,status)
        }
    }
    
    
    
    func updateUserData(loader: Bool = true, success: @escaping SuccessResponse, failure:  @escaping  FailureResponse) {
        var dict: [String: Any] = [ApiKey.isShowLastName: shouldShowLastName
                                  // ,ApiKey.gender: gender.rawValue
        ]
        if !firstName.isEmpty {
            dict[ApiKey.firstName] = firstName
        }
        if !lastName.isEmpty {
            dict[ApiKey.lastName] = lastName
        }
        if !email.isEmpty {
            dict[ApiKey.email] = email
        }
        
        if !image.isEmpty {
            dict[ApiKey.profilePicture] = image
        }
        
        //        WebServices.updateUser(parameters: dict, loader: true) { (json) in
        //            let user = UserModel(json[ApiKey.data])
        //            UserModel.main = user
        //            success(json)
        //        } failure: {(error, code) in
        //            WebServices.showErrorMessage(code: code, defaultMsg: LocalizedString.sorryWeCouldntUpdateYourProfile.localized)
        //            failure(error)
        //        }
        
        WebServices.updateUser(parameters: dict, loader: loader, success: { (json) in
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            success(json)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: LocalizedString.sorryWeCouldntUpdateYourProfile.localized)
            failure(error)
        }
        
    }
    
    func sendOTPEmail(userEmail:String,istokenRequired:Bool,success: @escaping SuccessResponse, failure:  @escaping  FailureResponse) {
//        WebServices.sendEmailOTP(params: [ApiKey.email: email, ApiKey.underScoreId: UserModel.main.uid]) { (json) in
//            success(json)
//        } failure: { (error, code) in
//            WebServices.showErrorMessage(code: code, defaultMsg: LocalizedString.somethingWentWrong.localized)
//            failure(error)
//
//        }
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
//        WebServices.sendEmailOTP(params: [ApiKey.email: email, ApiKey.underScoreId: UserModel.main.uid], success: { (json) in
        WebServices.sendEmailOTP(params: [ApiKey.email: userEmail], requireAccesstoken: istokenRequired, success: { (json) in
        success(json)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
            failure(error)
        }
        
    }
    
    func verifyEmailOTP(param: JSONDictionary,istokenRequired:Bool, success: @escaping SuccessResponse, failure:  @escaping  FailureResponse) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        WebServices.verifyEmailOTP(params: param, requireAccesstoken: istokenRequired, success: success) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription,isFromPhonenumber:false)
            failure(error)
        }
    }
    
    func getemailUpdationType() -> EmailUpdation{
        return emailUpdationType
    }
    
    func sendOTPForSettingEmail(success: @escaping SuccessResponse, failure:  @escaping  FailureResponse) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
//        WebServices.sendEmailOTPForSetting(params: [ApiKey.email: email, ApiKey.underScoreId: UserModel.main.uid], success: { (json) in
            WebServices.sendEmailOTPForSetting(params: [ApiKey.email: email], success: { (json) in
            success(json)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
            failure(error)
        }
    }
    
    func verifyEmailOTPForSetting(param: JSONDictionary, success: @escaping SuccessResponse, failure:  @escaping  FailureResponse) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        WebServices.verifyEmailOTPForSetting(params: param, success: success) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
            failure(error)
        }
    }
    
    // uplaod profile image to backend
    func uploadImage(image: UIImage, completion: ((_ isUploaded: Bool)->Void)? = nil) {
        CommonFunctions.showActivityLoader()
        image.upload(progress: { (progress) in
            printDebug(progress)
        }, completion: { [weak self] (urlString, err) in
            guard let _self = self else { return }
            guard let url = urlString , err == nil else { return }
            _self.setDataforSettingStep2(image: url)
            DispatchQueue.main.async {
                _self.updateUserData(success: { (json) in
                    printDebug(json)
                    completion?(true)
                    CommonFunctions.hideActivityLoader()
                }) { (error) in
                    CommonFunctions.showToastWithMessage(error.localizedDescription)
                    completion?(false)
                    CommonFunctions.hideActivityLoader()
                }
            }
        })
    }
    
}
