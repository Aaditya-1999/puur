//
//  ProfileSettingNameVC.swift
//  Puur
//
//  Created by Admin on 11/11/20.
//

import UIKit

class ProfileSettingNameVC: BaseVC, UITextFieldDelegate {
    
    //MARK:- Varibles
    //================
    var viewModel = ProfileSettingVM.shared
    var isFromHome = false
    var isEmmaUser: Bool = false

    //MARK:- Outlets
    //===============
    @IBOutlet weak var firstNameTextField: CustomTextFieldView!
    @IBOutlet weak var lastNameTextField: CustomTextFieldView!
    @IBOutlet weak var viewTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var viewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var shouldShwLastNameSwitch: UISwitch!
    @IBOutlet weak var nextBtn: UIButton!
    
    @IBOutlet weak var subheadingLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    //MARK:- View Life Cycle Methods
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        firstNameTextField.commonTextField.delegate = self
        lastNameTextField.commonTextField.delegate = self
        if !UserModel.main.firstName.isEmpty {
            firstNameTextField.commonTextField.text = UserModel.main.firstName
        }
        if !UserModel.main.lastName.isEmpty {
            lastNameTextField.commonTextField.text = UserModel.main.lastName
        }
        nextBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        nameLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        subheadingLabel.font = AppFonts.SourceSansProRegular.withSize(16)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        addKeyBoardObserver()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeKeyboardObserver()
    }
    
    @IBAction func backBtn(_ sender: UIButton) {
        self.pop()
    }
    
    
    @IBAction func nextTapped(_ sender: Any) {
        if firstNameTextField.commonTextField.text?.isEmpty ?? true , lastNameTextField.commonTextField.text?.isEmpty ?? true{
            CommonFunctions.showToastWithMessage(LocalizedString.enterFirstNameAndLastName.localized)
            return
        }
        guard let firstName = firstNameTextField.commonTextField.text, !firstName.isEmpty  else {
            CommonFunctions.showToastWithMessage(LocalizedString.enterFirstName.localized)
            return
        }
        guard let lastName = lastNameTextField.commonTextField.text, !lastName.isEmpty else {
            CommonFunctions.showToastWithMessage(LocalizedString.enterLastName.localized)
            return
        }
        viewModel.setDataforSettingStep1(firstName: firstName.removeSpaces, lastName: lastName.removeSpaces, shouldShowLastName: shouldShwLastNameSwitch.isOn)
        let vc = ProfilePictureVC.instantiate(fromAppStoryboard: .ProfileSetting)
        vc.isFromHome = isFromHome
        vc.isEmmaUser = isEmmaUser
        self.navigationController?.pushViewController(vc, animated: true)
    }
    

    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    
}

//MARK:- Private Functions
//===========================
extension ProfileSettingNameVC {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.endEditing(true)
        return true
    }


    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let ACCEPTABLE_CHARACTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz "
        let cs = NSCharacterSet(charactersIn: ACCEPTABLE_CHARACTERS).inverted
        let filtered = string.components(separatedBy: cs).joined(separator: "")
        return (string == filtered)
    }
}
extension ProfileSettingNameVC {
    
    private func initialSetup() {
        self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
        setupTextField()
    }
    
    private func setupTextField() {
        self.firstNameTextField.setupTextField(vc: self , placeholder: LocalizedString.firstName.localized, textfieldType: .name)
        self.lastNameTextField.setupTextField(vc: self, placeholder: LocalizedString.lastName.localized, textfieldType: .name)
        self.firstNameTextField.commonTextField.returnKeyType = .next
        self.lastNameTextField.commonTextField.returnKeyType = .done
        self.firstNameTextField.commonTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
        self.lastNameTextField.commonTextField.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
    }
    
    @objc func textFieldDidChange(_ textField: UITextField) {
        if textField === firstNameTextField.commonTextField {
            firstNameTextField.textFieldTop.constant = textField.text?.count == 0 ? -5 : 0
        }else{
            lastNameTextField.textFieldTop.constant = textField.text?.count == 0 ? -5 : 0
        }
    }
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension ProfileSettingNameVC {
    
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
                    self.viewTopConstraint.constant = -50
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
                self.viewTopConstraint.constant = 25
            }
            self.view.layoutIfNeeded()
        },completion: { (true) in
        })
    }
}
