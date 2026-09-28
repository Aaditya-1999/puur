//
//  EditAccountInfoVC.swift
//  Puur
//
//  Created by Admin on 30/12/20.
//

import UIKit

class EditAccountInfoVC: BaseVC, OnboardUsingPhoneViewModelDelegate {
    func push(vc: BaseVC) {
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    //MARK:- IBOutlets
    //===================
    @IBOutlet weak var firstNameField: UITextField!
    @IBOutlet weak var lastNameField: UITextField!
    @IBOutlet weak var emailField: UITextField!
    @IBOutlet weak var numberField: UITextField!
    @IBOutlet weak var emailVerificationBtn: UIButton!
    @IBOutlet weak var numberVerficationBtn: UIButton!
    @IBOutlet weak var genderLabel: UILabel!
    @IBOutlet weak var genderTextfield: UITextField!
    
    
    @IBOutlet weak var svBtn: UIButton!
    @IBOutlet weak var fLabel: UILabel!
    @IBOutlet weak var lastLabel: UILabel!
    @IBOutlet weak var genderLAbel: UILabel!
    @IBOutlet weak var emailLabel: UILabel!
    @IBOutlet weak var phoneLabel: UILabel!
    
   
    
    //MARK:- Varibles
    //==================
    var isShowToast : Bool = false
    var toastMsg = ""
    var dict : [String : Any] = [:]
    var settingModel : SettingModel?
    var viewModel = EditAccountInfoVM()
    var phoneNumberViewModel: OnboardUsingPhoneViewModel!
    var isPopVc: Bool = true
    var gender = 0
    var newEmail = ""
    var newNm = ""
    
   
    //MARK:- View Life Cycle methods
    //================================
    override func viewDidLoad() {
        super.viewDidLoad()
        genderTextfield.delegate = self
        firstNameField.keyboardType = .alphabet
        lastNameField.keyboardType = .alphabet
        firstNameField.delegate = self
        lastNameField.delegate = self
        showData()
        setupColors()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        showEmailAndNumber()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    //MARK:- IBActions
    //===================
    @IBAction func emailVerficationTapped(_ sender: UIButton) {
        if emailVerificationBtn.currentTitle == LocalizedString.unverified.localized {
            let vc = VerifyEmailVC.instantiate(fromAppStoryboard: .Profile)
            //            vc.emailUpdationType = .verifyEmail
            ProfileSettingVM.shared.setEmailUpdationType(emailUpdationType: .verifyEmail)
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func numberVerficationTapped(_ sender: UIButton) {
        if numberVerficationBtn.currentTitle == LocalizedString.add.localized {
            let vc = OnboardUsingPhoneViewController.instantiate(fromAppStoryboard: .PreLogin)
            vc.viewModel = OnboardUsingPhoneViewModel(delegate: vc, verificationType: .addNumber)
            self.navigationController?.pushViewController(vc, animated: true)
        }else if numberVerficationBtn.currentTitle == LocalizedString.verifyNow.localized {
            phoneNumberViewModel = OnboardUsingPhoneViewModel(delegate: self, verificationType: .updateNumber)
            phoneNumberViewModel.hitVerifyNumberAPI(number: UserModel.main.mobileNumber)
        }
    }
    
    @IBAction func updateEmailAction(_ sender: UIButton) {
        if emailVerificationBtn.currentTitle == LocalizedString.unverified.localized {
            let vc = VerifyEmailVC.instantiate(fromAppStoryboard: .Profile)
            //            vc.emailUpdationType = .verifyEmail
            ProfileSettingVM.shared.setEmailUpdationType(emailUpdationType: .verifyEmail)
            self.navigationController?.pushViewController(vc, animated: true)
        } else{
            let vc = VerifyEmailVC.instantiate(fromAppStoryboard: .Profile)
            ProfileSettingVM.shared.setEmailUpdationType(emailUpdationType: .updateEmail)
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func updateNumberAction(_ sender: UIButton) {
        if numberVerficationBtn.currentTitle == LocalizedString.add.localized {
            let vc = OnboardUsingPhoneViewController.instantiate(fromAppStoryboard: .PreLogin)
            vc.viewModel = OnboardUsingPhoneViewModel(delegate: vc, verificationType: .addNumber)
            self.navigationController?.pushViewController(vc, animated: true)
        }else if numberVerficationBtn.currentTitle == LocalizedString.verifyNow.localized {
            phoneNumberViewModel = OnboardUsingPhoneViewModel(delegate: self, verificationType: .updateNumber)
            phoneNumberViewModel.hitVerifyNumberAPI(number: UserModel.main.mobileNumber)
        }else {
            let vc = OnboardUsingPhoneViewController.instantiate(fromAppStoryboard: .PreLogin)
            vc.viewModel = OnboardUsingPhoneViewModel(delegate: vc, verificationType: .updateNumber)
            self.navigationController?.pushViewController(vc, animated: true)

        }
        
        
    }
    
    @IBAction func backTapped(_ sender: UIButton) {
        if let vc = self.navigationController?.viewControllers.first(where: {$0 is MainTabBarController}) {
            self.navigationController?.popToViewController(vc, animated: true)
        } else {
            self.pop()
        }
    }
    
    
    @IBAction func openGenderSheet(_ sender: UIButton) {
        selectGender()

    }
    
    @IBAction func saveTapped(_ sender: UIButton) {
        guard let genderType = genderTextfield.text else { return  }
        guard let firstName = firstNameField.text else { return  }
        guard let lastName = lastNameField.text else { return  }
        guard let EmailText = emailField.text else { return  }
        guard let mobileNumber = numberField.text else { return  }
        
        if firstName.isEmpty {
            CommonFunctions.showToastWithMessage("Please enter your first name")
            return
        }
        if lastName.isEmpty {
            CommonFunctions.showToastWithMessage("Please enter your last name")
            return
        }
        

        if genderType.uppercased() == "MALE"{
            gender = 1
        }else if genderType.uppercased() == "FEMALE"{
            gender = 2
        }else{
            gender = 0
        }
        var params = JSONDictionary()
        if !firstName.isBlank {
            params[ApiKey.firstName] = firstName.capitalized//.removeSpaces
        }
        if !lastName.isBlank{
            params[ApiKey.lastName] = lastName.capitalized//.removeSpaces
        }
        if !EmailText.isBlank {
            params[ApiKey.email] = EmailText
        }
        if !mobileNumber.isBlank && mobileNumber != "For login or account recovery" {
            params[ApiKey.mobileNumber] = mobileNumber.replace(string: "(", withString: "").replace(string: ")", withString: "")
        }
        params[ApiKey.gender] = gender
        viewModel.editAccount(params: params, complition: {(success) in
            if (success){
                ChatHelper.updateUserDetails()
                AnalyticsManager.shared.trackEvent(name: "Profile Updated", parameters: [
                    "Userid": UserModel.main.uid,
                    "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
                ])
                if let vc = self.navigationController?.viewControllers.first(where: {$0 is MainTabBarController}) {
                    self.navigationController?.popToViewController(vc, animated: true)
                }else {
                    if self.isPopVc {
                        self.pop()
                        self.isPopVc = !self.isPopVc
                    }
                }
            }
        })
    }
    
    //MARK:- Private Functions
    //==========================
    private func showData() {
        svBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(18)
        fLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        firstNameField.font = AppFonts.SourceSansProRegular.withSize(16)
        
        lastLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        lastNameField.font = AppFonts.SourceSansProRegular.withSize(16)
        
        genderLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        genderTextfield.font = AppFonts.SourceSansProRegular.withSize(16)
        
        emailLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        emailField.font = AppFonts.SourceSansProRegular.withSize(16)
        
        phoneLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        numberField.font = AppFonts.SourceSansProRegular.withSize(16)
                
        if isShowToast{
            CommonFunctions.showToastWithMessage(toastMsg)
        }
        firstNameField.text = UserModel.main.firstName
        lastNameField.text = UserModel.main.lastName
        if UserModel.main.gender == 0{
            genderTextfield.text = "N/A"
        }else if UserModel.main.gender == 1{
            genderTextfield.text = "Male"
        }else{
            genderTextfield.text = "Female"
        }
        emailField.text = UserModel.main.email
        numberField.text = UserModel.main.mobileNumber.isEmpty ? "For login or account recovery" : UserModel.main.mobileNumber
        numberVerficationBtn.setTitle(UserModel.main.mobileNumber.isEmpty ? LocalizedString.add.localized : UserModel.main.isMobileNumberVerified ? LocalizedString.verified.localized : LocalizedString.verifyNow.localized , for: .normal)
        emailVerificationBtn.setTitle(UserModel.main.isEmailVerified ? LocalizedString.verified.localized : LocalizedString.unverified.localized, for: .normal)
    }
    
    private func showEmailAndNumber() {
        if let emailVerify = settingModel?.isEmailVerifiedSetting, emailVerify{
            emailField.text = settingModel?.emailSetting
            let verify = settingModel?.isEmailVerifiedSetting ?? false
            emailVerificationBtn.setTitle(verify ? LocalizedString.verified.localized : LocalizedString.unverified.localized, for: .normal)
            emailVerificationBtn.tintColor = verify ? AppColors.validationColor : AppColors.coralPink
        }else {
            emailField.text = UserModel.main.email
            emailVerificationBtn.setTitle(UserModel.main.isEmailVerified ? LocalizedString.verified.localized : LocalizedString.unverified.localized, for: .normal)
        }
        if let mobileVerify = settingModel?.isMobileNumberVerifiedSetting, mobileVerify{
            numberField.text = settingModel?.mobileNumberSetting
            let verify = settingModel?.isMobileNumberVerifiedSetting ?? false
            numberVerficationBtn.setTitle(verify ? LocalizedString.verified.localized : LocalizedString.verifyNow.localized , for: .normal)
            numberVerficationBtn.tintColor = verify ? AppColors.validationColor : AppColors.coralPink
        }else {
            numberField.text = UserModel.main.mobileNumber.isEmpty ? "For login or account recovery" : UserModel.main.mobileNumber
            numberVerficationBtn.setTitle(UserModel.main.mobileNumber.isEmpty ? LocalizedString.add.localized : UserModel.main.isMobileNumberVerified ? LocalizedString.verified.localized : LocalizedString.verifyNow.localized , for: .normal)
        }
        
    }
    
    private func setupColors() {
        emailVerificationBtn.tintColor = UserModel.main.isEmailVerified ? AppColors.validationColor : AppColors.coralPink
        numberVerficationBtn.tintColor = UserModel.main.mobileNumber.isEmpty ? AppColors.validationColor :
            UserModel.main.isMobileNumberVerified ? AppColors.validationColor : AppColors.coralPink
    }
}

extension EditAccountInfoVC : UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let allowedCharacters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz "
        let allowedCharacterSet = CharacterSet(charactersIn: allowedCharacters)
        let characterSet = CharacterSet(charactersIn: string)
        
        // Check if the input string contains only allowed characters
        if !allowedCharacterSet.isSuperset(of: characterSet) {
            return false
        }
        
        // Calculate the new length of the text
        let currentText = textField.text ?? ""
        let newLength = currentText.utf16.count + string.utf16.count - range.length
        
        // Check if the new length is within the limit
        return newLength <= 20
    }

    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == genderTextfield {
            return false; //do not show keyboard nor cursor
        }
        return true
    }
}
//MARK:- OPEN ACTION SHEET
//=======================
extension EditAccountInfoVC{
    func selectGender(){
        // create an actionSheet
        let actionSheetController: UIAlertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)

        let firstAction: UIAlertAction = UIAlertAction(title: "Female", style: .default) { action -> Void in
            self.gender = 1
            self.genderTextfield.text = "Female"
        }

        let secondAction: UIAlertAction = UIAlertAction(title: "Male", style: .default) { action -> Void in
            self.gender = 0
            self.genderTextfield.text = "Male"
        }
        
//        let thirdAction: UIAlertAction = UIAlertAction(title: "Other", style: .default) { action -> Void in
//            self.gender = 2
//            self.genderTextfield.text = "Other"
//        }

        let cancelAction: UIAlertAction = UIAlertAction(title: "Cancel", style: .cancel) { action -> Void in }

        // add actions
        actionSheetController.addAction(firstAction)
        actionSheetController.addAction(secondAction)
     //   actionSheetController.addAction(thirdAction)
        actionSheetController.addAction(cancelAction)
        self.present(actionSheetController, animated: true, completion: nil)
    }
}
