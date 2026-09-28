//
//  ProfileSettingEmailVC.swift
//  Puur
//
//  Created by Admin on 12/11/20.
//

import UIKit

class ProfileSettingEmailVC: BaseVC, UITextFieldDelegate {

    //MARK:- Outlets
    //================
    @IBOutlet weak var emailView: CustomTextFieldView!
    @IBOutlet weak var viewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var topConstraint: NSLayoutConstraint!
    @IBOutlet weak var subheading: UILabel!
    @IBOutlet weak var headingLabel: UILabel!
    
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var settingLabel: UILabel!
    
    
    var onboardingEmailFlow = false
    var isFromHome = false
    var isEmmaUser: Bool = false
    //MARK:- View Life Cycle Methods
    //==============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        addKeyBoardObserver()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeKeyboardObserver()
    }
    
    @IBAction func nextTapped(_ sender: UIButton) {
        guard let email = emailView.commonTextField.text, !email.isEmpty, email.checkIfValid(.email) else {
            CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidEmail.localized)
            return
        }
        ProfileSettingVM.shared.setDataforSettingStep4(email: email)
        //
//        ProfileSettingVM.shared.sendOTPEmail(userEmail: email, istokenRequired: false, success: { [weak self] (json) in
        ProfileSettingVM.shared.sendOTPForSettingEmail(success: { [weak self] (json) in
            guard let self = self else { return }
            let otpvc = EmailVerificationOTPVC.instantiate(fromAppStoryboard: .ProfileSetting)
            otpvc.email = email
            otpvc.isFromHome = self.isFromHome
            otpvc.isOnboardEmail = self.onboardingEmailFlow
            otpvc.isEmmaUser = isEmmaUser
            self.navigationController?.pushViewController(otpvc, animated: true)
        }) { (error) in
        }
    }
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
}

extension ProfileSettingEmailVC {
    private func initialSetup(){
        setupTextFields()
        headingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        subheading.font = AppFonts.SourceSansProRegular.withSize(16)
        self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
        settingLabel.font = AppFonts.SourceSansProSemiBold.withSize(12)
        emailView.commonTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)

    }
    
    private func setupTextFields(){
        nextBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        self.emailView.setupTextField(vc: self, placeholder: LocalizedString.email.localized, textfieldType: .email)
        self.emailView.commonTextField.returnKeyType = .done
    }
}

extension ProfileSettingEmailVC {
    func textFieldDidEndEditing(_ textField: UITextField) {
        guard let text = textField.text?.byRemovingLeadingTrailingWhiteSpaces else { return }
        if !text.checkIfValid(.email), !text.isEmpty {
            self.emailView.errorLabel.text = LocalizedString.pleaseEnterValidEmail.localized
            self.emailView.errorLabel.isHidden = false
        }else {
            self.emailView.errorLabel.isHidden = true
        }
    }
    @objc func textFieldDidChange(_ sender: UITextField) {
        guard let text = sender.text else { return }
        self.emailView.textFieldTop.constant = sender.text?.count == 0 ? -5 : 0
    }
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension ProfileSettingEmailVC {
    
    func addKeyBoardObserver(){
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillShow(_:)),
                                               name: UIResponder.keyboardWillShowNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillHide(_:)),
                                               name:  UIResponder.keyboardWillHideNotification,
                                               object: nil)
    }
    
    func removeKeyboardObserver(){
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillHideNotification,
                                                  object: nil)
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillShowNotification,
                                                  object: nil)
        
    }
    
    @objc func keyboardWillShow(_ sender: Notification) {
        
        
        if let keyboardSize = (sender.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            
            UIView.animate(withDuration: 0.33, animations: { [weak self] in
                guard let self = self else { return }
                self.viewBottomConstraint.constant = keyboardSize.height
                if self.view.frame.height < 700 {
                    self.topConstraint.constant = -20
                }
                self.view.layoutIfNeeded()
            }, completion: { (true) in
            })
        }
    }
    
    @objc func keyboardWillHide(_ sender: Notification) {
        
        UIView.animate(withDuration: 0.0, animations: { [weak self] in
            guard let self = self else { return }
            self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
            if self.view.frame.height < 700 {
                self.topConstraint.constant = 25
            }

            self.view.layoutIfNeeded()
        },completion: { (true) in
        })
    }
}
