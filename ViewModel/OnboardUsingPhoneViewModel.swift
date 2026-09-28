//
//  OnboardUsingPhoneViewModel.swift
//  Puur
//
//  Created by Aashima Anand on 17/11/20.
//

import Foundation
import SKCountryPicker
protocol OnboardUsingPhoneViewModelDelegate: AnyObject {
    func push(vc: BaseVC)
}
//OnboardUsingPhoneViewModel
final class OnboardUsingPhoneViewModel {
    
    //MARK: PROPERTIES
    private weak var delegate: OnboardUsingPhoneViewModelDelegate?
    private var contactNumber: String = ""
    var countryCode: String = "+1"
    private var verificationType : PhoneNumberVerificationType = .signup
    var country: Country = Country(countryCode: "US")
    private var interests: [Survey] = []
    
    //MARK: LIFE CYCLE
    init(delegate: OnboardUsingPhoneViewModelDelegate, interests: [Survey] = [], verificationType: PhoneNumberVerificationType = .signup) {
        self.delegate = delegate
        self.interests = interests
        self.verificationType = verificationType
    }
    
    //MARK: PRIVATE FUNCTIONS
    func checkIfValid(number: String) {
        self.contactNumber = number
        if number.checkIfValid(.mobileNumber) {
            if verificationType == .signup {
                hitSignUpAPI()
            }else if verificationType == .login {
                hitLoginAPI()
            }else{
                hitUpdateNumberAPI()
            }
        } else {
            if number.byRemovingLeadingTrailingWhiteSpaces.count < 7 {
                CommonFunctions.showToastWithMessage(LocalizedString.phoneNumberCountLimit.localized)
            } else {
                CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidPhoneNumber.localized)
            }
        }
    }
    
    private func hitLoginAPI() {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
//        guard let countryCode = country.dialingCode else {
//            CommonFunctions.showToastWithMessage(LocalizedString.somethingWentWrong.localized)
//            return
//        }
//        let requestParam = LoginRequestModel(email: "\(countryCode)\(contactNumber)", password: "")
        var param = JSONDictionary()
        param[ApiKey.mobileNumber] = "\(countryCode)\(contactNumber)"
        param[ApiKey.deviceId] = DeviceDetail.deviceId
        param[ApiKey.deviceToken] = DeviceDetail.deviceToken
        param[ApiKey.voipToken] = DeviceDetail.voipToken

//        WebServices.login(parameters: requestParam.jsonDictionaryRepresentation, success: { [weak self] (loginResponseModel) in
        WebServices.login(parameters: param, success: { [weak self] (loginResponseModel) in
            guard let self = self else { return }
            let user = UserModel(loginResponseModel[ApiKey.data])
            UserModel.main = user
            WebServices.saveAccessToken(token: loginResponseModel[ApiKey.data][ApiKey.token].stringValue)
            let vc = OTPViewController.instantiate(fromAppStoryboard: .Login)
            vc.viewModel = OTPVM(delegate: vc, mobileNo: self.contactNumber, countryCode: "\(self.countryCode )")
            self.delegate?.push(vc: vc)
        }, failure: { (err, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: err.localizedDescription,isFromPhonenumber: true)
        })
    }
    
    private func hitSignUpAPI() {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let dict: [String: Any] = [
            ApiKey.mobileNumber: "\(countryCode)\(contactNumber)",
//            ApiKey.mobileNumber: "\(country.dialingCode ?? "+1")\(contactNumber)",
            ApiKey.interestAspects: interests.map({ Int($0.rawValue) }),
           // ApiKey.email: "",
           // ApiKey.password: "",
           // ApiKey.isMobileNumberLogin: true,
           // ApiKey.deviceId:DeviceDetail.deviceId,
           // ApiKey.deviceToken:DeviceDetail.deviceToken,
            ApiKey.voipToken : DeviceDetail.voipToken
        ]
        let ph = true
        WebServices.signup(parameters: dict, success: { [weak self] (json) in
            guard let self = self else { return }
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            WebServices.saveAccessToken(token: json[ApiKey.data][ApiKey.token].stringValue)
            let vc = OTPViewController.instantiate(fromAppStoryboard: .Login)
            vc.oTPVerificationType = self.verificationType == .login ? .signup : .verification
            vc.viewModel = OTPVM(delegate: vc, mobileNo: self.contactNumber, countryCode: "\(self.countryCode)")
            
            self.delegate?.push(vc: vc)
        }) { (error, code) in
            if code == StatusCode.alreadyRegistered{
                if ph{
                    CommonFunctions.showToastWithMessage("This phone number is associated with another account. Try using another phone number.")
                }else{
                    CommonFunctions.showToastWithMessage("This email is associated with another account. Try using another email.")
                }
            }else{
                WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
            }
        }
    }
    
    func hitUpdateNumberAPI() {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let dict: [String: Any] = [
            ApiKey.mobileNumber: "\(countryCode)\(contactNumber)",
            ApiKey.isSMS: true
        ]
        
        //DEEPAK: XCODE: 11.3.1
        WebServices.setMobileNumberForSettings(parameters: dict, success: { [weak self] (json) in
            guard let self = self else { return }
            let vc  = OTPViewController.instantiate(fromAppStoryboard: .Login)
            vc.viewModel = OTPVM(delegate: vc, mobileNo: self.contactNumber, countryCode: "\(self.countryCode)", oTPVerificationType: .verification)
            self.delegate?.push(vc: vc)
        }) {  (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
        
    }
    
    func hitVerifyNumberAPI(number : String) {
        
        //DEEPAK: XCODE: 11.3.1
        WebServices.setMobileNumberForSettings(parameters: [ApiKey.mobileNumber: number, ApiKey.isSMS: true], success: { [weak self] (json) in
            guard let self = self else { return }
            let vc  = OTPViewController.instantiate(fromAppStoryboard: .Login)
            vc.viewModel = OTPVM(delegate: vc, mobileNo: number, countryCode: "", oTPVerificationType: .verification)
            self.delegate?.push(vc: vc)
        }) {  (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
        
//        WebServices.setMobileNumberForSettings(parameters: [ApiKey.mobileNumber: number, ApiKey.isSMS: true]) { [weak self] (json) in
//            guard let self = self else { return }
//            let vc  = OTPViewController.instantiate(fromAppStoryboard: .Login)
//            vc.viewModel = OTPVM(delegate: vc, mobileNo: number, countryCode: "", oTPVerificationType: .verification)
//            self.delegate?.push(vc: vc)
//        } failure: { (error, code) in
//            WebServices.showErrorMessage(code: code, defaultMsg: LocalizedString.somethingWentWrong.localized)
//        }
    }
    
    func getVerificationType() -> PhoneNumberVerificationType {
        return verificationType
    }
    
}
//MARK: EXTENSIONS

