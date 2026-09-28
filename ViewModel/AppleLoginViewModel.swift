
//  AppleLoginModel.swift
//  GoogleLogin
//
//  Created by Appinventiv on 10/09/17.
//  Copyright © 2020 Appinventiv. All rights reserved.

import UIKit
import AuthenticationServices

class AppleLoginViewModel : NSObject {
    
    
    // MARK: Variables and properties...
    static let shared = AppleLoginViewModel()
    fileprivate(set) var currentAppleUser: AppleLoginModel?
    fileprivate weak var contentView:UIView!
    var success : ((_ appleUser : AppleLoginModel) -> ())?
    var failure : ((_ error : Error) -> ())?
    
    private override init() {}
     
    // MARK: - Method for apple login...
    // MARK: ============================
    func login(fromView view : UIView,
               success : @escaping(_ appleUser : AppleLoginModel) -> (),
               failure : @escaping(_ error : Error) -> ()) {
        if #available(iOS 13.0, *) {
            self.contentView = view
            let appleIDProvider = ASAuthorizationAppleIDProvider()
            let request = appleIDProvider.createRequest()
            request.requestedScopes = [.fullName, .email]
            
            let authorizationController = ASAuthorizationController(authorizationRequests: [request])
            authorizationController.delegate = self
            authorizationController.presentationContextProvider = self
            authorizationController.performRequests()
            self.success = success
            self.failure = failure
        } else {
            // Fallback on earlier versions
        }
         
    }
}

// MARK: - Apple Sign in delegate methods...
// MARK: ===============================================================

@available(iOS 13.0, *)
extension AppleLoginViewModel: ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as?  ASAuthorizationAppleIDCredential {
            let userIdentifier = appleIDCredential.user
            let email = appleIDCredential.email ?? ""
            let user = AppleLoginModel(withDictionary: [ApiKey.id:userIdentifier,ApiKey.first_name:appleIDCredential.fullName?.givenName ?? "", ApiKey.last_name:appleIDCredential.fullName?.familyName ?? "", ApiKey.email:email])
            currentAppleUser = user
            success?(user)
            
        } else {
            CommonFunctions.showToastWithMessage(LocalizedString.somethingWentWrong.localized)
        }
    }
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        //        CommonFunctions.showToastWithMessage(error.localizedDescription)
    }
    func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        return contentView.window!
    }
} 

