//
//  OTPVM.swift
//  NowCrowd
//
//  Created by MACSSD on 23/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import Foundation

protocol OTPVMDelegate : AnyObject {
    func willVerifyOTP()
    func oTPVerificationSuccess(_ settingModel : SettingModel)
    func oTPVerificationFailed(message : String)
    
    func willResendOtp()
    func resendOtpSuccess(isSMS: Bool)
    func resendOtpFailed(message: String)
}


final class OTPVM {
    private var mobileNumber: String = ""
    weak var delegate : OTPVMDelegate?
    private var email: String = ""
    private var oTPVerificationType : OTPVerificationType = .signup
    init(delegate: OTPVMDelegate, mobileNo: String, countryCode: String, oTPVerificationType : OTPVerificationType = .signup) {
        self.delegate = delegate
        self.mobileNumber = "(\(countryCode))" + "\(mobileNo)"
        self.oTPVerificationType = oTPVerificationType
    }
    
    init(delegate: OTPVMDelegate, email: String) {
        self.delegate = delegate
        self.email = email
    }
    func fetchMobileNumber() -> String {
        return mobileNumber
    }
    func verifyOtp(_ parameters: JSONDictionary,isTokenRequired:Bool) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        self.delegate?.willVerifyOTP()
        WebServices.verifyOtp(parameters: parameters, requireAccesstoken: isTokenRequired, success: { (json) in
            self.delegate?.oTPVerificationSuccess(SettingModel(json[ApiKey.data]))
        }) { (error, code) -> (Void) in
            if code == .apiValidationFailed {
                CommonFunctions.showToastWithMessage(LocalizedString.validOTP.localized)
            } else {
                self.delegate?.oTPVerificationFailed(message: error.localizedDescription)
            }
        }
    }
   
    func resendOtp(isSMS: Bool,isTokenRequired:Bool) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        self.delegate?.willResendOtp()
        let dict: [String: Any] = [
            ApiKey.mobileNumber: mobileNumber.replace(string: "(", withString: "").replace(string: ")", withString: ""),
            ApiKey.isSMS: isSMS
        ]
        WebServices.resendOtp(parameters: dict, requireAccesstoken: isTokenRequired, success: { (json) in
            self.delegate?.resendOtpSuccess(isSMS: isSMS)
        }) { (error) -> (Void) in
            self.delegate?.resendOtpFailed(message: error.localizedDescription)
        }
    }
    
    func resendOTPForSettingAPI(isSMS: Bool) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let dict: [String: Any] = [
            ApiKey.mobileNumber: mobileNumber.replace(string: "(", withString: "").replace(string: ")", withString: ""),
            ApiKey.isSMS: isSMS
        ]
        self.delegate?.willResendOtp()
        
        //DEEPAK: XCODE: 11.3.1
        WebServices.setMobileNumberForSettings(parameters: dict, success: { [weak self] (json) in
            guard let self = self else { return }
            self.delegate?.resendOtpSuccess(isSMS: isSMS)
        }) { [weak self] (error, _) in
            self?.delegate?.resendOtpFailed(message: error.localizedDescription)
        }
        
        
//        WebServices.setMobileNumberForSettings(parameters: dict) { [weak self] (json) in
//            guard let self = self else { return }
//            self.delegate?.resendOtpSuccess(isSMS: isSMS)
//        } failure: { (error, code) in
//            self.delegate?.resendOtpFailed(message: error.localizedDescription)
//        }
    }
    
    func verifyOTPForSetting(_ parameters: JSONDictionary) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        self.delegate?.willVerifyOTP()
        WebServices.verifyOtpForMobileSetting(parameters: parameters, success: { (json) in
            self.delegate?.oTPVerificationSuccess(SettingModel(json[ApiKey.data]))
        }) { (error, code) -> (Void) in
            if code == .apiValidationFailed {
                CommonFunctions.showToastWithMessage(LocalizedString.validOTP.localized)
            } else {
                self.delegate?.oTPVerificationFailed(message: error.localizedDescription)
            }
        }
    }
    func getOTPVerificationType() -> OTPVerificationType{
        return oTPVerificationType
    }
}
