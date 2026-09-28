//
//  VerifyEmailVC.swift
//  Puur
//
//  Created by Admin on 12/01/21.
//

import UIKit

class VerifyEmailVC: BaseVC {

    //MARK:- IBOutlets
    //===================
    @IBOutlet weak var emailField: UITextField!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var errorImage: UIImageView!
    @IBOutlet weak var subHeadingLabel: UILabel!
    @IBOutlet weak var verifyBtn: UIButton!
    
    //MARK:- Varibles
    //================
    var emailUpdationType : EmailUpdation = .verifyEmail
    
    //MARK:- View Life Cycle method
    //==============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }

    //MARK:- IBActions
    //===================
    @IBAction func verifyNowAction(_ sender: UIButton) {
        guard let email = emailField.text else {return}
        if email.isEmpty {
            CommonFunctions.showToastWithMessage(LocalizedString.enterEmailAddress.localized)
        }else {
            if email.checkIfValid(.email){
                ProfileSettingVM.shared.setDataforSettingStep4(email: email)
                
                switch ProfileSettingVM.shared.getemailUpdationType(){
                case .updateEmail, .verifyEmail:
                        ProfileSettingVM.shared.sendOTPForSettingEmail(success: { [weak self] (json) in
                        guard let self = self else { return }
                        let otpvc = EmailVerificationOTPVC.instantiate(fromAppStoryboard: .ProfileSetting)
                        otpvc.email = email
                        otpvc.isAccountInfoEmail = true
                        self.navigationController?.pushViewController(otpvc, animated: true)
                    }) { (error) in
                        
                    }
                    break
                case .loginEmail:
                    ProfileSettingVM.shared.sendOTPEmail(userEmail: email, istokenRequired: false, success: { [weak self] (json) in
                        guard let self = self else { return }
                        let otpvc = EmailVerificationOTPVC.instantiate(fromAppStoryboard: .ProfileSetting)
                        otpvc.email = email
                        self.navigationController?.pushViewController(otpvc, animated: true)
                    }) { (error) in
                    }
                }

            }else{
                CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidEmail.localized)
            }
        }
    }
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    
}

extension VerifyEmailVC {
    private func initialSetup() {
        switch ProfileSettingVM.shared.getemailUpdationType(){
        case .updateEmail:
            headingLabel.text = LocalizedString.updateEmail.localized
            subHeadingLabel.text = LocalizedString.updateEmailSubheading.localized
            errorLabel.isHidden = true
            errorImage.isHidden = true
        case .verifyEmail, .loginEmail :
            headingLabel.text = LocalizedString.verifyEmailHeading.localized
            subHeadingLabel.text = LocalizedString.updateEmailSubheading.localized
            errorLabel.isHidden = false
            errorImage.isHidden = false
        }
        setupText()
        setUpColors()
    }
    
    private func setupText(){
        emailField.text = UserModel.main.email
        errorLabel.text = LocalizedString.unverified.localized
        subHeadingLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        verifyBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)

    }
    
    private func setUpColors() {
        errorLabel.textColor = AppColors.coralPink
    }
}
