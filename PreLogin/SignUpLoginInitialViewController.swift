//
//  SignUpLoginInitialViewController.swift
//  Puur
//
//  Created by Aashima Anand on 10/11/20.
//

import UIKit
import IQKeyboardManagerSwift
import AuthenticationServices

//SignUpLoginInitialViewController
class SignUpLoginInitialViewController: BaseVC {
    //MARK: IBOUTLETS
    @IBOutlet weak var buttonStackView: UIStackView!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var phoneBtn: ButtonWithLeftAlignedImaged!
    @IBOutlet weak var fbBtn: ButtonWithLeftAlignedImaged!
    @IBOutlet weak var appleBtn: ButtonWithLeftAlignedImaged!
    @IBOutlet weak var googleBtn: ButtonWithLeftAlignedImaged!
    @IBOutlet weak var termsAndConditionLabel: UILabel!
    @IBOutlet weak var emailBtn: ButtonWithLeftAlignedImaged!
    
    @IBOutlet weak var bottomConstraint: NSLayoutConstraint!
    //MARK: PROPERTIES
    var viewModel: SignUpLoginInitialViewModel!
    var socialModel = SocialLoginModel()
    var fbUser: FacebookLoginModel? = nil
    var googleUser: GoogleLoginModel? = nil
    var appleUser: AppleLoginModel? = nil

    //MARK: LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpColors()
        setUpFonts()
        setTextAndImages()
        setupLoginAttributedText()
        socialModel.delegate = self
        let fontSize =  UIFont.preferredFont(forTextStyle: .body)
        if fontSize.pointSize > 18.0{
            bottomConstraint.constant = self.view.frame.height - (650 + self.view.safeAreaInsets.bottom + self.view.safeAreaInsets.top)
        }else{
            bottomConstraint.constant = self.view.frame.height - (620 + self.view.safeAreaInsets.bottom + self.view.safeAreaInsets.top)
        }
        printDebug(bottomConstraint.constant)
    }
    //MARK: PRIVATE FUNCTIONS
    private func setUpSignInAppleButton() {
        if #available(iOS 13.0, *) {
            appleBtn.addTarget(self, action: #selector(handleAppleIdRequest), for: .touchUpInside) 
        } else {
        }
        
    }
    private func setUpColors() {
        headingLabel.textColor = AppColors.rgb35_31_32
    }
    private func setUpFonts() {
        headingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
    }
    private func setTextAndImages() {
        headingLabel.text = LocalizedString.howWouldYouLikeToContinue.localized
        phoneBtn.setTitle(LocalizedString.phone.localized, for: .normal)
        fbBtn.setTitle(LocalizedString.facebook.localized, for: .normal)
        appleBtn.setTitle("Sign in with Apple", for: .normal)
        googleBtn.setTitle(LocalizedString.google.localized, for: .normal)
        emailBtn.setTitle(LocalizedString.email.localized, for: .normal)
        phoneBtn.setImage(AppImages.icPhone, for: .normal)
        fbBtn.setImage(AppImages.icFacebook, for: .normal)
        appleBtn.setImage(AppImages.icApple, for: .normal)
        googleBtn.setImage(AppImages.icGoogle, for: .normal)
        emailBtn.setImage(AppImages.icMail, for: .normal)
    }
    private func beautifyUI() {
        UIView.animate(withDuration: 0.01,
                       animations: { [weak self] in
                        guard let self = self else { return }
                        self.buttonStackView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                        self.headingLabel.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
                       },
                       completion: { _ in
                        UIView.animate(withDuration: 0.8) { [weak self] in
                            guard let self = self else { return }
                            self.buttonStackView.transform = CGAffineTransform.identity
                            self.headingLabel.transform = CGAffineTransform.identity
                        }
                       })
    }
    //MARK: IBACTIONS
    
    
    @IBAction func phoneTapped(_ sender: ButtonWithLeftAlignedImage) {
        let vc = OnboardUsingPhoneViewController.instantiate(fromAppStoryboard: .PreLogin)
        vc.viewModel = OnboardUsingPhoneViewModel(delegate: vc, interests: viewModel.getSurveyData(), verificationType: viewModel.isThisLogin() ? .login : .signup)
        navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func backtapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func fbTapped(_ sender: ButtonWithLeftAlignedImage) {
        FaceBookLoginViewModel.shared.getFacebookUserInfo(fromViewController: self, success: { [weak self] (user) in
            guard let self = self else { return }
            self.fbUser = user
            self.socialModel.socialLoginType = .fb
            self.socialModel.socialId = user.id
            self.socialModel.email = user.email
            self.socialModel.firstName = user.first_name
            self.socialModel.lastName = user.last_name
            
            if !user.id.isEmpty {
                FacebookController.shared.getProfilePicFromFacebook(userId: user.id) { (image) in
                    if let userImage = image {
                        CommonFunctions.showActivityLoader()
                        userImage.upload(progress: { (progress) in
                            printDebug(progress)
                        }) { [weak self] (url, error) in
                            guard let self = self, let str = url, error == nil else{return}
                            self.socialModel.profilePicture = ""//str
                            self.socialModel.callSocialLoginAPI(surveyData: self.viewModel.getSurveyData())
                        }
                    }
                }
            }
            
        }) { (err) in
            if err != nil {
                CommonFunctions.showToastWithMessage(err?.localizedDescription ?? "")
            }
        }
    }
    
    
    @IBAction func appleTapped(_ sender: ButtonWithLeftAlignedImage) {
        handleAppleIdRequest()
    }
    
    
    @objc func handleAppleIdRequest() {
        AppleLoginViewModel.shared.login(fromView: self.view, success: { [weak self] (user) in
            guard let self = self else { return }
            printDebug(user)
            self.appleUser = user
            self.socialModel.socialLoginType = .apple
            self.socialModel.socialId = user.id
            self.socialModel.email = user.email
            self.socialModel.firstName = user.first_name
            self.socialModel.lastName = user.last_name
            self.socialModel.profilePicture = ""
            DispatchQueue.delay(1.0) { [weak self] in
                guard let self = self else { return }
                self.socialModel.callSocialLoginAPI(surveyData: self.viewModel.getSurveyData())
            }
            
        }) { (err) in
            CommonFunctions.showToastWithMessage(err.localizedDescription)
        }
    }
    
    @IBAction func googleTapped(_ sender: ButtonWithLeftAlignedImage) {
        GoogleLoginViewModel.shared.login(fromViewController: self, success: { [weak self] (user) in
            guard let self = self else { return }
            printDebug(user)
            self.googleUser = user
            self.socialModel.socialLoginType = .google
            self.socialModel.socialId = user.id
            self.socialModel.email = user.email
            self.socialModel.firstName = user.firstName
            self.socialModel.lastName = user.lastName
            self.socialModel.profilePicture = ""//user.image
            self.socialModel.callSocialLoginAPI(surveyData: self.viewModel.getSurveyData())
            
        }) { (err) in
            // CommonFunctions.showToastWithMessage(err.localizedDescription)
        }
    }
    
    
    
    @IBAction func emailTapped(_ sender: ButtonWithLeftAlignedImage) {
        if viewModel.isThisLogin() {
            let vc = LoginViewController.instantiate(fromAppStoryboard: .Login)
            vc.viewModel = LoginViewModel(delegate: vc)
            navigationController?.pushViewController(vc, animated: true)
        }
        else {
            let vc = OnboardUsingEmailViewController.instantiate(fromAppStoryboard: .ProfileSetting)
            vc.viewModel = OnboardUsingEmailViewModel(delegate: vc, interests: viewModel.getSurveyData(), isLoginSession: viewModel.isThisLogin())
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    
    private func setupLoginAttributedText() {

        termsAndConditionLabel.textColor = .black
//        termsAndConditionLabel.textAlignment = .left
        
        let regularAttr = [ NSAttributedString.Key.font: AppFonts.SourceSansProRegular.withSize(15) ]
        let boldUnderlineAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.font: AppFonts.SourceSansProSemiBold.withSize(15),
            NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue,
            NSAttributedString.Key.foregroundColor: AppColors.blackThree
        ]
        
        let attributtedTermsString = NSMutableAttributedString(string: LocalizedString.TermsAndCondionAndPrivacyPolicy.localized, attributes: regularAttr)
        
        let range1 = (LocalizedString.TermsAndCondionAndPrivacyPolicy.localized as NSString).range(of: LocalizedString.privacypolicy.localized)
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range1)
        
        let range2 = NSRange(location: "By continuing, I agree to PUUR’s ".count, length: "Terms and Conditions".count)
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range2)

        termsAndConditionLabel.attributedText = attributtedTermsString
        termsAndConditionLabel.isUserInteractionEnabled = true
        termsAndConditionLabel.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel(gesture:))))
        
    }

    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        
        let termsAndConditionsRange = NSRange(location: "By continuing, I agree to PUUR’s ".count, length: "Terms and Conditions".count)
        
        let privacyPolicyRange = NSRange(location: "By continuing, I agree to PUUR’s Terms and Conditions and ".count, length: "Privacy Policy".count)
        
        if gesture.didTapAttributedTextInLabel(label: termsAndConditionLabel, inRange: termsAndConditionsRange) {
            let vc = WebViewVC.instantiate(fromAppStoryboard: .Profile)
            vc.webViewType = .terms
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
        if gesture.didTapAttributedTextInLabel(label: termsAndConditionLabel, inRange: privacyPolicyRange) {
            let vc = WebViewVC.instantiate(fromAppStoryboard: .Profile)
            vc.webViewType = .privacyPolicy
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
//MARK: EXTENSIONS

extension SignUpLoginInitialViewController: SocialLoginModelDelegate {
    func getResult(responseModel: Any) {
        CommonFunctions.hideActivityLoader()
        if UserModel.main.isWelcomed {
            FlowManager.makeMainTabRoot(with: nil)
        } else {
            let vc = WelcomeVC.instantiate(fromAppStoryboard: .ProfileSetting)
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func didReceiveError(errMessage: String, errorCode: Int) {
        
    }
    
    
}

extension SignUpLoginInitialViewController: SignUpLoginInitialViewModelDelegate {
    
    
}

