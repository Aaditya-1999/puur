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
    @IBOutlet weak var loginBtn: UIButton!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var forgetBtn: UIButton!
    @IBOutlet weak var viewBottomConstraint: NSLayoutConstraint!
    @IBOutlet var txtEmail: CustomTextFieldView!
    @IBOutlet var txtPassword: CustomTextFieldView!
    @IBOutlet weak var loginLabel: UILabel!
    @IBOutlet weak var forGotPasswordBtn: UIButton!
    
   
    @IBOutlet weak var eyeBtn: UIButton!
    //MARK:- Variables
    //===============
    var viewModel : LoginViewModel!
    var isShow = true
    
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
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        txtEmail.openTextField()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated) 
        removeKeyboardObserver()
    }
    //MARK: Private Functions
    private func initialSetup() {
        eyeBtn.isHidden = true
//        emailValidationBtn.isHidden = true
        setupTextFields()
//        let attr : [NSAttributedString.Key: Any] = [
//            .font : AppFonts.SourceSansProBold.withSize(15),
//            .foregroundColor: AppColors.rgb35_31_32,
//            .underlineStyle: 1,
//            .underlineColor: AppColors.rgb35_31_32
//        ]
//        passValidationBtn.setAttributedTitle(NSAttributedString(string: LocalizedString.show.localized, attributes: attr), for: .normal)
//        loginBtn.setAttributedTitle(NSAttributedString(string: LocalizedString.next.localized, attributes: attr), for: .normal)
        self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
        
        loginLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
      
        eyeBtn.setImage(UIImage(named: "EyeSl")?.withRenderingMode(.alwaysOriginal), for: .normal)
        eyeBtn.setImage(UIImage(named: "EyeSlash")?.withRenderingMode(.alwaysOriginal), for: .selected)
        eyeBtn.tintColor = .black
        eyeBtn.backgroundColor = .clear
        


    }
    
    @IBAction func eyeBtnAction(_ sender: UIButton) {
//        var isPasswordVisible = false
        sender.isSelected.toggle()
//        isPasswordVisible.toggle()
//        let imageName = isPasswordVisible ? "EyeSlash" : "EyeSl"
//        sender.setImage(UIImage(named: imageName), for: .normal)
        txtPassword.commonTextField.isSecureTextEntry.toggle()
    }
    
    
    private func setupTextFields(){
        self.txtEmail.setupTextField(vc: self, placeholder: LocalizedString.email.localized, textfieldType: .email)
        self.txtEmail.commonTextField.returnKeyType = .done
        self.txtPassword.commonTextField.isSecureTextEntry = true
        self.txtPassword.setupTextField(vc: self, placeholder: LocalizedString.password.localized, textfieldType: .password)
        self.txtPassword.commonTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        txtEmail.commonTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        self.txtPassword.commonTextField.returnKeyType = .next
        forgetBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        loginBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        forGotPasswordBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
    }
    
    // MARK: - IBActions
    //=================================
    @objc func textFieldDidChange(_ sender: UITextField) {
        guard let text = sender.text else { return }
        switch sender {
        case  txtEmail.commonTextField:
            viewModel.strEmailAddress =  txtEmail.commonTextField.text ?? ""
            self.txtEmail.textFieldTop.constant = sender.text?.count == 0 ? -5 : 0
            if text.isEmpty {
                loginBtn.isUserInteractionEnabled = false
                txtEmail.commonTextField.rightViewMode = .never
            } else {
                if viewModel.isEmailValid {
                    txtEmail.commonTextField.setImageToRightView(img: #imageLiteral(resourceName: "icEmailCorrect"), size: CGSize(width: 20, height: 20))
                }else{
                    txtEmail.commonTextField.rightViewMode = .never
                }
                loginBtn.isUserInteractionEnabled = true
            }
        case txtPassword.commonTextField:
            self.txtPassword.textFieldTop.constant = sender.text?.count == 0 ? -2 : 0

        default:
            viewModel.strPassword = txtPassword.commonTextField.text ?? ""
            //self.txtPassword.textFieldTop.constant = sender.text?.count == 0 ? -5 : 0
        }
    }
    
    @IBAction func btnAction(_ sender: UIButton){
        let btn = sender
        if btn == loginBtn {
            viewModel.checkIfDataValid(email: self.txtEmail.commonTextField.text ?? "", password: self.txtPassword.commonTextField.text ?? "")
            
        } else if btn == backBtn {
            self.pop()
        } else if btn == forgetBtn {
        }
    }
    
    @IBAction private func forgotPasswordAction(_ sender: UIButton) {
        self.view.endEditing(true)
        let forgotPasswordVC = ForgotPasswordVC.instantiate(fromAppStoryboard: .ForgotPassword)
        forgotPasswordVC.viewModel = ForgotPasswordViewModel(delegate: forgotPasswordVC)
        self.navigationController?.pushViewController(forgotPasswordVC, animated: true)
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
                return newString.length <= 50//100
            }
        default:
            return true
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == txtPassword{
            //btnAction(loginBtn)
        }
        return false
    }
     func textFieldDidEndEditing(_ textField: UITextField) {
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
extension LoginViewController: LoginViewModelDelegate {
    func push(vc: BaseVC) {
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
