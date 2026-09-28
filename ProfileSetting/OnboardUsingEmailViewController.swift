//
//  WelcomeInfoScreen.swift
//  Puur
//
//  Created by Admin on 13/11/20.
//

import UIKit

class OnboardUsingEmailViewController: BaseVC{
    
    //MARK:- Varibles
    //================
    var viewModel: OnboardUsingEmailViewModel!
    let optionsText = LocalizedString.haveAnAccountLogin.localized
    
    //MARK:- Outlets
    //===============
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var emailView: CustomTextFieldView!
    @IBOutlet weak var passwordView: CustomTextFieldView!
    @IBOutlet weak var warningStackView: UIStackView!
    @IBOutlet weak var passwordLengthWaringView: UIView!
    @IBOutlet weak var atleastCharacterWaringView: UIView!
    @IBOutlet weak var passwordLengthImageView: UIImageView!
    @IBOutlet weak var numberWarningView: UIView!
    @IBOutlet weak var emailWarningView: UIView!
    @IBOutlet weak var passwordLengthLabel: UILabel!
    @IBOutlet weak var atleastCharacterImageView: UIImageView!
    @IBOutlet weak var emailWaringImageView: UIImageView!
    @IBOutlet weak var numberWarningImageView: UIImageView!
    @IBOutlet weak var atleastCharacterLabel: UILabel!
    @IBOutlet weak var emailWaringLabel: UILabel!
    @IBOutlet weak var numberWarningLabel: UILabel!
    @IBOutlet weak var viewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var passwordTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var loginLabel: UILabel!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var passwordLabelLeadingConstraint: NSLayoutConstraint!
    @IBOutlet weak var welcomePUURLabel: UILabel!
    
    @IBAction func didntBtn(_ sender: Any) {
    }
    
    
    //MARK:- View Life Cycle
    //========================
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
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        emailView.commonTextField.becomeFirstResponder()
    }
    
    @IBAction func nextTapped(_ sender: UIButton) {
        numberWarningView.isHidden = true
        emailWarningView.isHidden = true
        atleastCharacterWaringView.isHidden = true
        if emailView.commonTextField.text?.count == 0 && passwordView.commonTextField.text?.count == 0{
            warningStackView.isHidden = false
            passwordLengthLabel.textColor = AppColors.coralPink
            passwordLengthImageView.isHidden = true
            passwordLabelLeadingConstraint.constant = -18
            passwordLengthLabel.text = LocalizedString.pleaseEnterEmailAndPassword.localized
        }else if emailView.commonTextField.text?.count == 0 || passwordView.commonTextField.text?.count == 0{
            warningStackView.isHidden = false
            passwordLengthLabel.textColor = AppColors.coralPink
            passwordLengthImageView.isHidden = true
            passwordLabelLeadingConstraint.constant = -18
            passwordLengthLabel.text = emailView.commonTextField.text?.count == 0 ? LocalizedString.pleaseEnterValidEmail.localized : LocalizedString.passwordIsRequired.localized
        }else {
            warningStackView.isHidden = true
            guard let email = emailView.commonTextField?.text, let pass = passwordView.commonTextField?.text else {
                CommonFunctions.showToastWithMessage(LocalizedString.pleaseEnterValidEmailOrPassword.localized)
                return
            }
            
            viewModel.hitEmailOnboardAPI(email: email, password: pass)
        }
    }
    
    
    @IBAction func backBtn(_ sender: UIButton) {
        self.pop()
    }
}

//MARK:- Private Function
//=======================
extension OnboardUsingEmailViewController {
    private func initialSetup(){
        setupTextFields()
        self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
        setupLoginAttributedText()
        fontsetup()
    }
    
    func fontsetup(){
        passwordLengthLabel.font = AppFonts.SourceSansProRegular.withSize(13)
        atleastCharacterLabel.font = AppFonts.SourceSansProRegular.withSize(13)
        emailWaringLabel.font = AppFonts.SourceSansProRegular.withSize(13)
        numberWarningLabel.font = AppFonts.SourceSansProRegular.withSize(13)
    }
    
    private func setupLoginAttributedText() {
        loginLabel.text = optionsText
//        self.loginLabel.textColor =  UIColor.black
        self.loginLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        let underlineAttriString = NSMutableAttributedString(string: optionsText)
        let range1 = (optionsText as NSString).range(of: LocalizedString.logIn.localized)
        underlineAttriString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range1)
        let fontName  = AppFonts.SourceSansProSemiBold.withSize(15)
        underlineAttriString.addAttribute(NSAttributedString.Key.font, value: fontName, range: range1)
        underlineAttriString.addAttribute(NSAttributedString.Key.foregroundColor, value: AppColors.blackThree, range: range1)
        loginLabel.attributedText = underlineAttriString
        loginLabel.isUserInteractionEnabled = true
        loginLabel.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel(gesture:))))
    }
    
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        self.view.endEditing(true)
        let vc = LoginViewController.instantiate(fromAppStoryboard: .Login)
        vc.viewModel = LoginViewModel(delegate: vc)
        navigationController?.pushViewController(vc, animated: true)
//        let termsRange = (optionsText as NSString).range(of: LocalizedString.logIn.localized)
//        if gesture.didTapAttributedTextInLabel(label: loginLabel, inRange: termsRange) {
//            let vc = LoginViewController.instantiate(fromAppStoryboard: .Login)
//            vc.viewModel = LoginViewModel(delegate: vc)
//            navigationController?.pushViewController(vc, animated: true)
//        }
    }
    
    private func setupTextFields(){
        self.emailView.setupTextField(vc: self, placeholder: LocalizedString.email.localized, textfieldType: .email)
        self.emailView.commonTextField.returnKeyType = .done
        self.passwordView.setupTextField(vc: self, placeholder: LocalizedString.createPassword.localized, textfieldType: .password)
        self.passwordView.commonTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        emailView.commonTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        welcomePUURLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        nextButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        loginLabel.font = AppFonts.SourceSansProSemiBold.withSize(15)

    }
    
    @objc func textFieldDidChange(_ textField: UITextField) {
        passwordLengthImageView.isHidden = false
        passwordLabelLeadingConstraint.constant = 5
        guard let text = textField.text else { return }
        if textField === passwordView.commonTextField {
            self.passwordView.textFieldTop.constant = textField.text?.count == 0 ? -5 : 0
        }else {
            self.emailView.textFieldTop.constant = textField.text?.count == 0 ? -5 : 0
            if text.isEmpty || !text.checkIfValid(.email){
                self.emailView.commonTextField.rightViewMode = .never
            }else {
                self.emailView.commonTextField.setImageToRightView(img: #imageLiteral(resourceName: "icEmailCorrect"), size: CGSize(width: 20, height: 20))
            }
        }
        guard let passText = passwordView.commonTextField.text, !passText.isEmpty else { return }
        warningStackView.isHidden = false
        viewModel.password(isValid: passText.count > 7 && (passText != (emailView.commonTextField.text ?? "")) && passText.checkIfValid(.password))
        numberWarningView.isHidden = viewModel.isPassValid()
        emailWarningView.isHidden = viewModel.isPassValid()
        atleastCharacterWaringView.isHidden = viewModel.isPassValid()
        passwordLengthImageView.image = viewModel.isPassValid() ? #imageLiteral(resourceName: "icGreyCheck") : #imageLiteral(resourceName: "icCaution")
        passwordLengthLabel.textColor = viewModel.isPassValid() ? AppColors.rgb35_31_32_opacity4 : #colorLiteral(red: 1, green: 0.4117647059, blue: 0.4705882353, alpha: 1)
        numberWarningImageView.image = passText.checkIfValid(.password) ? #imageLiteral(resourceName: "icGreyCheck") : #imageLiteral(resourceName: "icCrossRed")
        numberWarningLabel.textColor = passText.checkIfValid(.password) ? AppColors.rgb35_31_32_opacity4 : #colorLiteral(red: 1, green: 0.4117647059, blue: 0.4705882353, alpha: 1)
        emailWaringImageView.image = (passText != (emailView.commonTextField.text ?? "")) ? #imageLiteral(resourceName: "icGreyCheck") : #imageLiteral(resourceName: "icCrossRed")
        emailWaringLabel.textColor = (passText != (emailView.commonTextField.text ?? "")) ? AppColors.rgb35_31_32_opacity4 : #colorLiteral(red: 1, green: 0.4117647059, blue: 0.4705882353, alpha: 1)
        atleastCharacterImageView.image = passText.count > 7 ? #imageLiteral(resourceName: "icGreyCheck") : #imageLiteral(resourceName: "icCrossRed")
        atleastCharacterLabel.textColor = passText.count > 7 ? AppColors.rgb35_31_32_opacity4 : #colorLiteral(red: 1, green: 0.4117647059, blue: 0.4705882353, alpha: 1)
        passwordLengthLabel.text = viewModel.isPassValid() ? LocalizedString.passwordStrengthgood.localized : LocalizedString.passwordStrengthweak.localized
        
    }
}

extension OnboardUsingEmailViewController: UITextFieldDelegate{
    func textFieldDidEndEditing(_ textField: UITextField) {
        guard let text = textField.text else { return }
        if textField === emailView.commonTextField {
            if text.isEmpty || !text.checkIfValid(.email){
                self.emailView.commonTextField.rightViewMode = .never
                nextButton.isEnabled = false
                self.emailView.commonTextField.setImageToRightView(img: #imageLiteral(resourceName: "icCaution"), size: CGSize(width: 20, height: 20))
            }else {
                self.emailView.commonTextField.setImageToRightView(img: #imageLiteral(resourceName: "icEmailCorrect"), size: CGSize(width: 20, height: 20))
                nextButton.isEnabled = true
            }
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == passwordView.commonTextField {
            if textField.text?.count ?? 0 < 20 {
                return true
            }else {
                let char = string.cString(using: String.Encoding.utf8)!
                let isBackSpace = strcmp(char, "\\b")
                if isBackSpace == -92 {
                    printDebug("Backspace was pressed")
                    return true
                }
                return false
            }
        }
        return true
    }
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension OnboardUsingEmailViewController {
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
                self.view.layoutIfNeeded()
            }, completion: { (true) in
            })
        }
    }
    
    @objc func keyboardWillHide(_ sender: Notification) {
        
        UIView.animate(withDuration: 0.0, animations: { [weak self] in
            guard let self = self else { return }
            self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
            self.view.layoutIfNeeded()
        },completion: { (true) in
        })
    }
}

extension OnboardUsingEmailViewController: OnboardUsingEmailViewModelDelegate {
    func push(vc: BaseVC) {
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
}
