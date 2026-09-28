//
//  OnboardUsingPhoneViewController.swift
//  Puur
//
//  Created by Aashima Anand on 13/11/20.
//

import UIKit
import IQKeyboardManagerSwift

//OnboardUsingPhoneViewController
class OnboardUsingPhoneViewController: BaseVC {
    //MARK: IBOUTLETS
    
    @IBOutlet weak var flagImgView: UIImageView!
    @IBOutlet weak var countrycodeLabel: UILabel!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var phoneNumberTxtField: UITextField!
    @IBOutlet weak var countryDropButton: UIButton!
    @IBOutlet weak var verifyImage: UIImageView!
    @IBOutlet weak var verifiedLabel: UILabel!
    @IBOutlet weak var loginLabel: UILabel!
    @IBOutlet weak var viewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var nextBtn: UIButton!
    
    //MARK: PROPERTIES
    var viewModel: OnboardUsingPhoneViewModel!
    let optionsText = LocalizedString.haveAnAccountLogin.localized
    
    //MARK: LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpColors()
        setUpFonts()
        setTextAndImages()
        beautifyUI()
        self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
        flagImgView.image = AppImages.icUS
        phoneNumberTxtField.delegate = self
        setupLoginAttributedText()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        addKeyBoardObserver()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.phoneNumberTxtField.becomeFirstResponder()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeKeyboardObserver()
    }
    //MARK: PRIVATE FUNCTIONS
    private func setUpColors() {
        subtitleLabel.textColor = AppColors.rgb35_31_32
        headingLabel.textColor = AppColors.rgb35_31_32
        phoneNumberTxtField.textColor = AppColors.rgb35_31_32
        countrycodeLabel.textColor = AppColors.rgb35_31_32
    }
    private func setUpFonts() {
        subtitleLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        headingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        phoneNumberTxtField.font = AppFonts.SourceSansProRegular.withSize(16)
        countrycodeLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        
        nextBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        loginLabel.font = AppFonts.PlayfairDisplay_Medium.withSize(15)
    }
    
    private func setupKeyboardView() {
        let config = IQBarButtonItemConfiguration(title: "Next", action: #selector(keyboardRightViewTap))
        phoneNumberTxtField.addKeyboardToolbarWithTarget(target: self, titleText: nil, rightBarButtonConfiguration: config)
        phoneNumberTxtField.keyboardToolbar.doneBarButton.setTitleTextAttributes([NSAttributedString.Key.foregroundColor: AppColors.rgb35_31_32], for: UIControl.State.normal)
    }
    
    @objc private func keyboardRightViewTap() {
        if let text = phoneNumberTxtField.text, !text.isEmpty {
            viewModel.checkIfValid(number: text)
        }
    }
    
    private func setTextAndImages() {
        switch viewModel.getVerificationType() {
        case .signup:
            headingLabel.text = LocalizedString.yourNumber.localized
            subtitleLabel.text = LocalizedString.weWillTextACodeToConfirmYourNumber.localized
            verifyImage.isHidden = true
            verifiedLabel.isHidden = true
            loginLabel.isHidden = false
            
        case .updateNumber:
            headingLabel.text = LocalizedString.phoneNumber.localized
            subtitleLabel.text = LocalizedString.phoneNumberSubHeading.localized
            verifyImage.isHidden = UserModel.main.isMobileNumberVerified
            verifiedLabel.isHidden = UserModel.main.isMobileNumberVerified
            loginLabel.isHidden = true
            
        default:
            headingLabel.text = LocalizedString.yourNumber.localized
            subtitleLabel.text = LocalizedString.weWillTextACodeToConfirmYourNumber.localized
            verifyImage.isHidden = true
            verifiedLabel.isHidden = true
            loginLabel.isHidden = true
        }
        
    }
    private func beautifyUI() {
        countryDropButton.setUnderline(border: .bottom, weight: 1.0, color: AppColors.rgb35_31_32)
        countryDropButton.setUnderline(border: .top, weight: 1.0, color: AppColors.rgb35_31_32)
        countryDropButton.setUnderline(border: .left, weight: 1.0, color: AppColors.rgb35_31_32)
    }
    
    private func setupLoginAttributedText() {
        loginLabel.text = optionsText
        self.loginLabel.textColor =  UIColor.black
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
        let termsRange = (optionsText as NSString).range(of: LocalizedString.logIn.localized)
        if gesture.didTapAttributedTextInLabel(label: loginLabel, inRange: termsRange) {
            let vc = OnboardUsingPhoneViewController.instantiate(fromAppStoryboard: .PreLogin)
            vc.viewModel = OnboardUsingPhoneViewModel(delegate: vc, verificationType: .login )
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    //MARK: IBACTIONS
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    
    @IBAction func countryDropTapped(_ sender: UIButton) {
        let nextvc = CountryCodeVC.instantiate(fromAppStoryboard: .PreLogin)
        nextvc.delegate = self
        nextvc.modalPresentationStyle = .overFullScreen
        present(nextvc, animated: true, completion: nil)
        
    }
    
    @IBAction func nextBtnTapped(_ sender: UIButton) {
        if let text = phoneNumberTxtField.text, !text.isEmpty {
            viewModel.checkIfValid(number: text)
        }
    }
}

//MARK:- EXTENSIONS =======================================================
extension OnboardUsingPhoneViewController : UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if (string == " ") {
            return false
        }
        
        //for disable emoji
        if !string.canBeConverted(to: String.Encoding.ascii){
            return false
        }
        
        let  char = string.cString(using: String.Encoding.utf8)!
        let isBackSpace = strcmp(char, "\\b")
        if isBackSpace == -92 {
            printDebug("Backspace was pressed")
            return true
        }
        
        guard let userEnteredString = textField.text else { return false }
        let newString = (userEnteredString as NSString).replacingCharacters(in: range, with: string) as String
        return newString.count < 15
    }
    
}

extension OnboardUsingPhoneViewController: OnboardUsingPhoneViewModelDelegate {
    func push(vc: BaseVC) {
        self.navigationController?.pushViewController(vc, animated: true)
    }
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension OnboardUsingPhoneViewController {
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

extension OnboardUsingPhoneViewController: SetCountryCodeDelegate {

    func setCountryCode(country_info: JSONDictionary) {
        if let countryCode = country_info["dial_code"] as? String {
            printDebug(countryCode)
            self.countrycodeLabel.text = countryCode
            self.viewModel.countryCode = "\(countryCode)"
        }
        if let code = country_info["code"] as? String {
            let img = "flag_\(code.lowercased())"
            flagImgView.image = UIImage(named: img)
        }
    }
}
