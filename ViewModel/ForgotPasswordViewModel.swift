//
//  ForgotPasswordViewModel.swift
//  Puur
//
//  Created by Aashima Anand on 18/11/20.
//

import Foundation
import SKCountryPicker

protocol ForgotPasswordViewModellDelegate: AnyObject {
    func popVC()
}

//OnboardUsingPhoneViewModel
final class ForgotPasswordViewModel {
    
    //MARK: PROPERTIES
    private weak var delegate: ForgotPasswordViewModellDelegate?
    
    //MARK: LIFE CYCLE
    init(delegate: ForgotPasswordViewModellDelegate) {
        self.delegate = delegate
    }
    
    //MARK: PRIVATE FUNCTIONS
    func hitEmailOnboardAPI(email: String) {
        if email.isEmpty || !email.checkIfValid(.email) {
            CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidEmail.localized)
            return
        }
        hitForgotPasswordAPI(email: email)
    }
    
    private func hitForgotPasswordAPI(email: String) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        WebServices.forgotPassword(parameters: [ApiKey.email: email], success: { [weak self] (json) in
            self?.delegate?.popVC()
            CommonFunctions.showToastWithMessage(LocalizedString.resetPasswordMailSentSuccessfullyToYourEmailAddress.localized + "\(email)")
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
        
    }
}
//MARK: EXTENSIONS

