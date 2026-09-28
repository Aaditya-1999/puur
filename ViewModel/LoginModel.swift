////
////  LoginModel.swift
////  MVVM tutorial
////
////  Created by Admin on 14/03/20.
////  Copyright © 2020 Hemant Soni. All rights reserved.
////
//
//import UIKit
//
//protocol LoginViewControllerDelegate: class {
//    func invalidEmailPassword(message: String)
//    func willSubmitLoginRequest()
//    func getResult(responseModel: Any)
//    func didReceiveError(errMessage: String)
//}
//
//class LoginModel: NSObject {
//    // Properties
//    weak var delegate: LoginViewControllerDelegate?
//    var strEmailAddress: String = ""
//    var strPassword: String = ""
//
//    var isEmailEmpty: Bool {
//        return strEmailAddress.isEmpty ? true : false
//    }
//
//    var isEmailCorrect: Bool {
//        return false
//    }
//
//    var isPasswordEmpty: Bool {
//        return strPassword.isEmpty ? true : false
//    }
//    var isEmailValid: Bool {
//        return self.strEmailAddress.checkIfValid(.email)
//    }
//    var isPhoneValid: Bool {
//        return self.strEmailAddress.checkIfValid(.mobileNumber)
//    }
//    var isPasswordContainsMinChar: Bool {
//        return self.strPassword.count > 7
//    }
//    var isPasswordContainsSpecialChar: Bool {
//        return self.strPassword.checkIfValid(.specialCharacter)
//    }
//    var isPasswordContainsUpperCaseLetter: Bool {
//        return self.strPassword.checkIfValid(.capitalLetter)
//    }
//
//    func sendEmailPhoneToViewModel(email strEmailAddress: String?) {
//        self.strEmailAddress = strEmailAddress ?? ""
//        self.validateEmailAddress()
//    }
//    func sendPasswordToViewModel(password strPassword: String?) {
//        self.strPassword = strPassword ?? ""
//        self.validatePassword()
//    }
//    func validateEmailAddress() {
//        if self.strEmailAddress.isEmpty {
//            delegate!.invalidEmailPassword(message: LocalizedString.pleaseEnterMobileNumberOrEmail.localized)
//            return
//        }
//
//        if self.strEmailAddress.isNumberString {
//
//            if !self.strEmailAddress.checkIfValid(.mobileNumber) {
//                delegate!.invalidEmailPassword(message: LocalizedString.pleaseEnterValidPhoneNumber.localized)
//                return
//            }
//        } else {
//            if !self.strEmailAddress.checkIfValid(.email) {
//                delegate!.invalidEmailPassword(message: LocalizedString.pleaseEnterValidEmail.localized)
//                return
//            }
//        }
//    }
//
//    func validatePassword() {
//        if strPassword.isEmpty {
//            delegate!.invalidEmailPassword(message: LocalizedString.pleaseEnterPassword.localized)
//            return
//        }
//
////        if !strPassword.checkIfValid(.password) {
////            if strPassword.count < 8 {
////                delegate!.invalidEmailPassword(message: LocalizedString.pleaseEnterValidLengthPassword.value)
////                return
////            } else {
////                delegate!.invalidEmailPassword(message: LocalizedString.pleaseEnterValidPassword.value)
////                return
////            }
////        }
//        // call API here
//    }
//
//    func callLoginAPI() {
//        CommonFunctions.showActivityLoader()
//        let requestParam = LoginRequestModel(email: strEmailAddress, password: strPassword)
//        let headers = [ApiKey.platform: "2"]
//        WebServices.login(parameters: requestParam.jsonDictionaryRepresentation, success: { [weak self] (loginResponseModel) in
//            guard let `self` = self else { return }
//            printDebug(loginResponseModel)
//            let user = UserModel(loginResponseModel[ApiKey.data])
//            UserModel.main = user
//            WebServices.saveAccessToken(token: loginResponseModel[ApiKey.data][ApiKey.token].stringValue)
//            self.delegate!.getResult(responseModel: loginResponseModel)
//            }, failure: { [weak self] (err, code) in
//                printDebug(err.localizedDescription)
//                guard let `self` = self else { return }
//                self.delegate!.didReceiveError(errMessage: err.localizedDescription)
//        })
//    }
//
//    func callForgotPassAPI() {
//        let requestParam = ForgotRequestModel(email: strEmailAddress)
//        let headers = [ApiKey.platform: "2"]
//        WebServices.forgotPassword(header:headers, parameters: requestParam.jsonDictionaryRepresentation, success: { [weak self] (loginResponseModel) in
//            guard let `self` = self else { return }
//            printDebug(loginResponseModel)
//            self.delegate!.getResult(responseModel: loginResponseModel)
//            }, failure: { [weak self] (err, code) in
//                printDebug(err.localizedDescription)
//                guard let `self` = self else { return }
//                self.delegate!.didReceiveError(errMessage: err.localizedDescription)
//        })
//    }
//}
//
