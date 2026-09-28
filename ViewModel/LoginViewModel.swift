//
//  LoginModel.swift
//  MVVM tutorial
//
//  Created by Admin on 14/03/20.
//  Copyright © 2020 Hemant Soni. All rights reserved.
//

import UIKit
import FirebaseAnalytics
import Loaf

protocol LoginViewModelDelegate: AnyObject {
    func push(vc: BaseVC)
}

final class LoginViewModel: NSObject {
    // Properties
    weak var delegate: LoginViewModelDelegate?
    var strEmailAddress: String = ""
    var strPassword: String = ""
    private var loginErrorToastWorkItem: DispatchWorkItem?
    
    var isEmailEmpty: Bool {
        return strEmailAddress.isEmpty
    }
    
    var isPasswordEmpty: Bool {
        return strPassword.isEmpty
    }
    var isEmailValid: Bool {
        return self.strEmailAddress.checkIfValid(.email)
    }
    
    init(delegate: LoginViewModelDelegate) {
        self.delegate = delegate
    }
    
    func checkIfDataValid(email: String, password: String) {
        strEmailAddress = email
        strPassword = password
        if !isEmailEmpty && !isPasswordEmpty && isEmailValid {
            callLoginAPI()
        } else {
            if !isEmailEmpty && !isPasswordEmpty {
                if !isEmailValid {
                    CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidEmail.localized)
                } else {
                    CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidEmailOrPassword.localized)
                }
                
            } else {
                CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterEmailAndPassword.localized)
            }
        }
    }
    
    
    func callLoginAPI() {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let requestParam = LoginRequestModel(email: strEmailAddress, password: strPassword)
        WebServices.login(parameters: requestParam.jsonDictionaryRepresentation, success: { [weak self] (loginResponseModel) in
            guard let self = self else { return }
            self.loginErrorToastWorkItem?.cancel()
            let user = UserModel(loginResponseModel[ApiKey.data])
            UserModel.main = user
            let type = loginResponseModel["type"].stringValue
            Analytics.setUserID(user.uid)
            //            AppUserDefaults.save(value: user.isAlarmPopUp, forKey: .alarmPopup)
            WebServices.saveAccessToken(token: loginResponseModel[ApiKey.data][ApiKey.token].stringValue)
            
            if UserModel.main.isMobileNumberVerified || UserModel.main.isEmailVerified  || type != "SEND_MAIL" {
                if UserModel.main.isWelcomed {
                    FlowManager.makeMainTabRoot(with: nil)
                } else {
                    //                    let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                    let vc = WelcomeVC.instantiate(fromAppStoryboard: .ProfileSetting)
                    self.delegate?.push(vc: vc)                }
            } else {
                let pushVC = EmailVerificationOTPVC.instantiate(fromAppStoryboard: .ProfileSetting)
                if user.email.isBlank{
                    pushVC.email = self.strEmailAddress
                }else{
                    pushVC.email = user.email
                }
                pushVC.isOnboardEmail = true
                self.delegate?.push(vc: pushVC)
            }
        }, failure: { [weak self] (err, code) in
            guard let self = self else { return }
            self.loginErrorToastWorkItem?.cancel()
            let workItem = DispatchWorkItem {
                guard let window = AppDelegate.shared.window,
                      let rootVC = window.rootViewController else { return }
                Loaf.dismiss(sender: rootVC, animated: false)
                WebServices.showErrorMessage(code: code, defaultMsg: err.localizedDescription)
            }
            self.loginErrorToastWorkItem = workItem
            // Small delay keeps this aligned with loader dismissal.
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15, execute: workItem)
        })
    }
    
    
}


struct CountryModel: Decodable{
    let dialCode:String
    let countryCode:String
    let country:String
    
    init(_ data: JSONDictionary) {
        dialCode = data["dial_code"] as? String ?? ""
        country = data["name"] as? String ?? ""
        countryCode = data["code"] as? String ?? ""
    }
    
    init() {
        dialCode =  ""
        country =  ""
        countryCode =  ""
    }
    
    static func loadCountryData()->[CountryModel]{
        let file = Bundle.main.path(forResource: "countryCodeData", ofType: "json")
        do{
            let data = try Data(contentsOf: URL(fileURLWithPath: file!))
            let jsonData = try JSONSerialization.jsonObject(with: data, options: []) as? JSONDictionaryArray
            return (jsonData ?? []).map{ CountryModel($0) }
        }catch(let err){
            printDebug(err.localizedDescription)
        }
       
        return []
    }
}
