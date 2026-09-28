//
//  ForgotPasswordVC.swift
//  Puur
//
//  Created by Admin on 18/11/20.
//

import UIKit

class ForgotPasswordVC: BaseVC {
    
    //MARK:- Varibles
    //=================
    private let text = LocalizedString.backToLogin.localized
    var viewModel: ForgotPasswordViewModel!
    
    //MARK:- Outlets
    //===============
    @IBOutlet weak var nextBtn: UIButton!
//    @IBOutlet weak var emailOrPhonefield: UITextField!
    @IBOutlet weak var loginLabel: UILabel!
    @IBOutlet weak var viewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var errorLabel: UILabel!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var emailOrPhonefield: CustomTextFieldView!
    
    //MARK:- View Life Cycle Method
    //=============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        emailOrPhonefield.becomeFirstResponder()
//        emailOrPhonefield.returnKeyType = .next
        addKeyBoardObserver()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeKeyboardObserver()
    }
    
    //MARK:- IBACTIONS
    //=============================
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    @IBAction func nextTapped(_ sender: UIButton) {
        hitForgotAPI()
    }
    
}
//MARK:- KEYBOARDSHOW HIDE
//========================

//MARK:- Private Functions
//=========================
extension ForgotPasswordVC {
    
    private func hitForgotAPI(){
        if !(emailOrPhonefield.commonTextField.text?.checkIfValid(.email) ?? true){
            self.emailOrPhonefield.errorLabel.text = emailOrPhonefield.commonTextField.text?.isEmpty ?? true ? LocalizedString.emailIsRequired.localized : LocalizedString.pleaseEnterValidEmail.localized
            self.emailOrPhonefield.errorLabel.isHidden = false
        }else {
            self.emailOrPhonefield.errorLabel.isHidden = true
            viewModel.hitEmailOnboardAPI(email: emailOrPhonefield.commonTextField.text ?? "")
        }
    }
    
    private func initialSetup() {
        setColors()
        setFonts()
        setTexts()
        setupLoginAttributedText()
        self.emailOrPhonefield.setupTextField(vc: self, placeholder: LocalizedString.email.localized, textfieldType: .email)
        emailOrPhonefield.commonTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        emailOrPhonefield.commonTextField.addTarget(self, action: #selector(textFieldShouldReturn(_:)), for: .editingDidEndOnExit)
        self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
    }
    
    private func setColors() {
        nextBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        headingLabel.textColor = AppColors.rgb35_31_32
        loginLabel.textColor = AppColors.rgb35_31_32
    }
    private func setFonts() {
        nextBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        headingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        loginLabel.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    private func setTexts() {
//        headingLabel.text = LocalizedString.forgotYourPasword.localized
        nextBtn.setTitle(LocalizedString.next.localized, for: .normal)
        loginLabel.text = text
    }
    private func setupLoginAttributedText() {
        let underlineAttriString = NSMutableAttributedString(string: text)
        let range1 = (text as NSString).range(of: LocalizedString.logIn.localized)
        underlineAttriString.addAttribute(NSAttributedString.Key.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: range1)
        underlineAttriString.addAttribute(NSAttributedString.Key.font, value: UIFont.init(name: AppFonts.PlayfairDisplay_Bold.rawValue, size: 15)!, range: range1)
        underlineAttriString.addAttribute(NSAttributedString.Key.foregroundColor, value: AppColors.blackThree, range: range1)
        loginLabel.attributedText = underlineAttriString
        loginLabel.isUserInteractionEnabled = true
        loginLabel.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel(gesture:))))
    }
    
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        let termsRange = (text as NSString).range(of: LocalizedString.logIn.localized)
        if gesture.didTapAttributedTextInLabel(label: loginLabel, inRange: termsRange) {
            self.pop()
        }
    }
    
    @objc func textFieldDidChange(_ textField: UITextField) {
        self.emailOrPhonefield.textFieldTop.constant = textField.text?.count == 0 ? -5 : 0
    }
    
    @objc func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
            hitForgotAPI()
        return true
    }
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension ForgotPasswordVC {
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
            
            UIView.animate(withDuration: 0.33, animations: {
                self.viewBottomConstraint.constant = keyboardSize.height
                self.view.layoutIfNeeded()
            }, completion: { (true) in
            })
        }
    }
    
    @objc func keyboardWillHide(_ sender: Notification) {
        
        UIView.animate(withDuration: 0.0, animations: {
            self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
            self.view.layoutIfNeeded()
        },completion: { (true) in
        })
    }
}

//MARK:- ForgotPasswordViewModelDelegate
//========================
extension ForgotPasswordVC: ForgotPasswordViewModellDelegate {
    
    func popVC() {
        self.navigationController?.popViewController(animated: true)
    }
    
}

extension ForgotPasswordVC: UITextFieldDelegate {
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField == emailOrPhonefield.commonTextField{
            guard let text = textField.text?.byRemovingLeadingTrailingWhiteSpaces else { return }
            if !text.checkIfValid(.email) && !text.isEmpty{
                self.emailOrPhonefield.errorLabel.text = LocalizedString.pleaseEnterValidEmail.localized
                self.emailOrPhonefield.errorLabel.isHidden = false
            }else {
                self.emailOrPhonefield.errorLabel.isHidden = true
            }
        }
    }
}
