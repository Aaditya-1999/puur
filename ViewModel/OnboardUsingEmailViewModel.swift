//
//  OnboardUsingEmailViewModel.swift
//  Puur
//
//  Created by Aashima Anand on 18/11/20.
//


import Foundation
import UIKit
protocol OnboardUsingEmailViewModelDelegate: AnyObject {
    func push(vc: BaseVC)
}
//OnboardUsingPhoneViewModel
final class OnboardUsingEmailViewModel {
    //MARK: PROPERTIES
    private weak var delegate: OnboardUsingEmailViewModelDelegate?
    private var contactNumber: String = ""
    private var interests: [Survey] = []
    private var isLoginSession: Bool = false
    private var isPasswordValid: Bool = false
    //MARK: LIFE CYCLE
    init(delegate: OnboardUsingEmailViewModelDelegate, interests: [Survey] = [], isLoginSession: Bool) {
        self.delegate = delegate
        self.interests = interests
        self.isLoginSession = isLoginSession
    }
    
    //MARK: PRIVATE FUNCTIONS
    func hitEmailOnboardAPI(email: String, password: String) {
        if email.isEmpty && password.isEmpty {
            CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterEmailAndPassword.localized)
            return
        }else if !isPassValid(){
            CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidPassword.localized)
            return
        }else if !email.checkIfValid(.email){
            CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidEmail.localized)
        }
        isLoginSession ? hitLoginAPI(email: email, password: password) : hitSignUpAPI(email: email, password: password)
    }
    func password(isValid: Bool) {
        isPasswordValid = isValid
    }
    
    func isPassValid() -> Bool {
        return isPasswordValid
    }
    private func hitLoginAPI(email: String, password: String) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let requestParam = LoginRequestModel(email: email, password: password)
        WebServices.login(parameters: requestParam.jsonDictionaryRepresentation, success: { [weak self] (loginResponseModel) in
            guard let self = self else { return }
            let user = UserModel(loginResponseModel[ApiKey.data])
            UserModel.main = user
            AppUserDefaults.save(value: user.masterclassUrl, forKey: .masterVideoURL)
            DispatchQueue.main.async {
                VideoDownloader.shared.download()
            }
            WebServices.saveAccessToken(token: loginResponseModel[ApiKey.data][ApiKey.token].stringValue)
            if UserModel.main.isWelcomed {
                FlowManager.makeMainTabRoot(with: nil)
            } else {
//                let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                let vc = WelcomeVC.instantiate(fromAppStoryboard: .ProfileSetting)
                self.delegate?.push(vc: vc)
            }
            }, failure: { (err, code) in
                WebServices.showErrorMessage(code: code, defaultMsg: LocalizedString.emailOrPasswordIsIncorrect.localized)
        })
    }
    
    private func hitSignUpAPI(email: String, password: String) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let dict: [String: Any] = [
      //      ApiKey.mobileNumber: "",
            ApiKey.interestAspects: interests.map({ Int($0.rawValue) }),
            ApiKey.email: email,
            ApiKey.password: password,
         //   ApiKey.isMobileNumberLogin: false,
         //   ApiKey.deviceId:DeviceDetail.deviceId,
         //   ApiKey.deviceToken:DeviceDetail.deviceToken,
            ApiKey.voipToken : DeviceDetail.voipToken
        ]

        
        WebServices.signup(parameters: dict, success: { [weak self] (json) in
            guard let self = self else { return }
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            WebServices.saveAccessToken(token: json[ApiKey.data][ApiKey.token].stringValue)
            let pushVC = EmailVerificationOTPVC.instantiate(fromAppStoryboard: .ProfileSetting)
            if user.email.isBlank{
                pushVC.email = email
            }else{
                pushVC.email = user.email
            }
            pushVC.isOnboardEmail = true
            self.delegate?.push(vc: pushVC)
        }) { (error, code) in

            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
        
    }
    
}
//MARK: EXTENSIONS

