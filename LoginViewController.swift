//
//  LoginController.swift
//  Puur
//
//  Created by Appinventiv on 11/11/20.
//

import UIKit

class LoginViewController: BaseVC {
    
    //MARK:- IBOutlet
    //===============
    @IBOutlet private weak var txtEmail: UITextField!
    @IBOutlet private weak var txtPassword: UITextField!
    @IBOutlet private weak var loginBtn: UIButton!
    @IBOutlet private weak var backBtn: UIButton!
    @IBOutlet private weak var forgetBtn: UIButton!
    @IBOutlet private weak var emailValidationBtn: UIButton!
    @IBOutlet private weak var passValidationBtn: UIButton!
    @IBOutlet private weak var viewBottomConstraint: NSLayoutConstraint!
    @IBOutlet private weak var headingLabel: UILabel!
    
    //MARK:- Variables
    //===============
    var viewModel = LoginViewModel()
    
    //MARK:- View Life Cycle
    //===============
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
        txtEmail.becomeFirstResponder()
    }
    //MARK: Private Functions
    private func initialSetup() {
        setColors()
        setFonts()
        setTexts()
        self.viewModel.delegate = self
        emailValidationBtn.isHidden = true
       // passValidationBtn.isHidden = true
        txtEmail.keyboardType = .emailAddress
        txtEmail.delegate = self
        txtPassword.delegate = self
    }
    
    private func setColors() {
        txtEmail.textColor = AppColors.rgb35_31_32
        txtPassword.textColor = AppColors.rgb35_31_32
        loginBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        forgetBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        headingLabel.textColor = AppColors.rgb35_31_32
    }
    private func setFonts() {
        txtEmail.font = AppFonts.BrandonText_Regular.withSize(16)
        txtPassword.font = AppFonts.BrandonText_Regular.withSize(16)
        loginBtn.titleLabel?.font = AppFonts.BrandonText_Bold.withSize(15)
        forgetBtn.titleLabel?.font = AppFonts.BrandonText_Medium.withSize(17)
        headingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
    }
    private func setTexts() {
        txtEmail.placeholder = LocalizedString.enterEmailAddress.localized
        txtPassword.placeholder = LocalizedString.enterPassword.localized
        loginBtn.setTitle(LocalizedString.next.localized, for: .normal)
        forgetBtn.setTitle(LocalizedString.Forgotpassword.localized, for: .normal)
        headingLabel.text = LocalizedString.logIn.localized
        setUpShowPasswordBtn()
    }
    private func setUpShowPasswordBtn(){
        let show = NSMutableAttributedString(string: LocalizedString.show.localized, attributes: [
            NSAttributedString.Key.font: AppFonts.BrandonText_Bold.withSize(15),
            NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue,
            NSAttributedString.Key.underlineColor: AppColors.rgb35_31_32,
            NSAttributedString.Key.foregroundColor: AppColors.rgb35_31_32
        ])
        let hide = NSMutableAttributedString(string: LocalizedString.hide.localized, attributes: [
            NSAttributedString.Key.font: AppFonts.BrandonText_Bold.withSize(15),
            NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue,
            NSAttributedString.Key.underlineColor: AppColors.rgb35_31_32,
            NSAttributedString.Key.foregroundColor: AppColors.rgb35_31_32
        ])

        passValidationBtn.setAttributedTitle(show, for: .normal)
        passValidationBtn.setAttributedTitle(hide, for: .selected)
    }
    // MARK: - IBActions
    //=================================
    @IBAction func textFieldDidChange(_ sender: UITextField) {
        guard let _ = sender.text else { return }
        emailValidationBtn.isHidden = true
        switch sender {
        case  txtEmail:
            viewModel.strEmailAddress =  txtEmail.text ?? ""
            if viewModel.isEmailValid {
                emailValidationBtn.isHidden = false
                emailValidationBtn.setImage(#imageLiteral(resourceName: "icBlueCheck"), for: .normal)
            }
            `self`.txtEmail.keyboardType = .emailAddress
        default:
            viewModel.strPassword = txtPassword.text ?? ""
        }
    }
    @IBAction func btnAction(_ sender: UIButton){
        let btn = sender
        if btn == loginBtn {
            viewModel.checkIfDataValid(email: self.txtEmail.text ?? "", password: self.txtPassword.text ?? "")
            
        } else if btn == backBtn {
            self.pop()
        } else if btn == forgetBtn {
            let vc = ForgotPasswordVC.instantiate(fromAppStoryboard: .ForgotPassword)
            vc.viewModel = ForgotPasswordViewModel(delegate: vc)
            navigationController?.pushViewController(vc, animated: true)
        }
        
    }
    
    
    @IBAction func showHidePass(_ sender: UIButton) {
        txtPassword.isSecureText = passValidationBtn.isSelected
        passValidationBtn.isSelected = !passValidationBtn.isSelected
    }
}

extension LoginViewController: UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if (string == " ") {
            return false
        }
        //for disable emoji
        if !string.canBeConverted(to: String.Encoding.ascii){
            return false
        }
        
        guard let userEnteredString = textField.text else { return false }
        let newString = (userEnteredString as NSString).replacingCharacters(in: range, with: string) as NSString
        
        if range.location == 0 {
            if newString.rangeOfCharacter(from: CharacterSet.whitespacesAndNewlines).location == 0 {
                return false
            }
        }
        switch textField {
        case txtEmail:
            let string = String(newString)
            if string.isNumberString {
                return newString.length <= 14
            } else {
                return newString.length <= 100
            }
        default:
            return true
        }
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        switch textField {
        case txtEmail:
            if viewModel.isEmailValid {
                emailValidationBtn.isHidden = false
                emailValidationBtn.setImage(#imageLiteral(resourceName: "icBlueCheck"), for: .normal)
            } else {
                if (txtEmail.text ?? "").isEmpty {
                    emailValidationBtn.isHidden = true
                } else {
                    emailValidationBtn.isHidden = false
                    emailValidationBtn.setImage(#imageLiteral(resourceName: "icRedCaution"), for: .normal)
                }
            }
        default:
            break
        }
    }
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension LoginViewController {
    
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
            self.viewBottomConstraint.constant = 0
            self.view.layoutIfNeeded()
        },completion: { (true) in
        })
    }
}
extension LoginViewController: LoginViewModelDelegate {
    func push(vc: BaseVC) {
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
    
}
