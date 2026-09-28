//
//  OTPViewController.swift
//  Puur
//
//  Created by Appinventiv on 13/11/20.
//

import UIKit

enum OTPVerificationType: String {
    case signup = "SIGNUP"
    case verification = "Verification"
}

class OTPViewController: BaseVC {
    
    //MARK:- PROPERTIES
    //=================
    var viewModel: OTPVM!
    var user = UserInputModel()
    var oTPVerificationType : OTPVerificationType = .signup
    var countryCode : String = ""
    var mobileNo : Int = 0
    var countdown: Timer!
    var totalTimeInSec = 29
    var code: String?
    var otpString : String?

    
    private var timer: Timer?
    private var counter: Int = 30
    private var timerStartTime: TimeInterval?

    //MARK:- IBOUTLETS
    //================
    @IBOutlet private weak var verificationLabel: UILabel!
    @IBOutlet private weak var pleaseProvideMessageLabel: UILabel!
    @IBOutlet private weak var otpView: VPMOTPView!
    @IBOutlet private weak var resendOtpButton: UIButton!
    @IBOutlet private weak var didntgetOTPLabel: UILabel!
    @IBOutlet private weak var callMeBtn: UIButton!
    @IBOutlet private weak var insteadLabel: UILabel!

    //MARK:- IBACTIONS
    //================
    @IBAction func verifyButtonTapped(_ sender: UIButton) {
        if let pin = Int(self.otpString ?? "1234") {
            verifyOtp(otp: self.otpString ?? "1234")
        } else {
            self.view.endEditing(true)
            CommonFunctions.showToastWithMessage(LocalizedString.validOTP.localized)
        }
    }
    
    @IBAction func backButtonTapped(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func editNumberBtnTapped(_ sender: UIButton) {

    }
    
    @IBAction func resendButtonTapped(_ sender: UIButton) {
        self.view.endEditing(true)
        switch viewModel.getOTPVerificationType(){
        case .signup:
            viewModel.resendOtp(isSMS: sender == resendOtpButton, isTokenRequired: false)
        case .verification:
            viewModel.resendOTPForSettingAPI(isSMS: sender == resendOtpButton)
        }
        
    }
    
    
    @IBAction func callMeBtnTap(_ sender: UIButton) {
        CommonFunctions.showToastWithMessage("Under Development")
    }
    
}

//MARK:- VIEW LIFE CYCLE
//======================
extension OTPViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
}

//MARK:- PRIVATE FUNCTIONS
//========================
extension OTPViewController {
    private func initialSetup(){
        setDefaultText()
        setColor()
        setFont()
        setupOtpView()
        enableTimerHit()
    }
    
    
    func setupOtpView(){
        self.otpView.otpFieldsCount = 4
        self.otpView.otpFieldDisplayType = .square
        self.otpView.otpFieldDefaultBorderColor = AppColors.textfieldText
        self.otpView.otpFieldDefaultBackgroundColor = AppColors.white
        self.otpView.otpFieldEnteredBackgroundColor = AppColors.white
        self.otpView.otpFieldBorderWidths = 0.5
        self.otpView.otpFieldFont = AppFonts.SourceSansProRegular.withSize(30)
        self.otpView.cursorColor = .black
        self.otpView.otpFieldEntrySecureType = false
        self.otpView.otpFieldEnteredBorderColor = AppColors.textfieldText
        self.otpView.delegate = self
        self.otpView.semanticContentAttribute = .forceLeftToRight
        self.otpView.initializeUI()
    }
    
    func startTimer() {
        //countdown = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(updateTime), userInfo: nil, repeats: true)
    }
    
    @objc func updateTime() {
        if totalTimeInSec != 0 {
            totalTimeInSec -= 1
        } else {
            stopTimer()
        }
    }
    
    func stopTimer() {
        guard let timer = countdown else { return }
        timer.invalidate()
        self.resendOtpButton.isEnabled = true
        resendOtpButton.alpha = 1
        self.callMeBtn.isEnabled = true
        callMeBtn.alpha = 1
    }
    
    func timeFormatted(_ totalSeconds: Int) -> String {
        let sec: Int = totalSeconds % 60
        let min: Int = (totalSeconds / 60) % 60
        return String(format: "%02d:%02d", min, sec)
    }
    
    func verifyOtp(otp : String){
        var param : JSONDictionary = [:]
        param[ApiKey.mobileNumber] = viewModel.fetchMobileNumber().replace(string: "(", withString: "").replace(string: ")", withString: "")
        param["otp"] = otp
        switch viewModel.getOTPVerificationType() {
        case .signup:
            param[ApiKey.deviceId] = DeviceDetail.deviceId
            param[ApiKey.deviceToken]=DeviceDetail.deviceToken
            param[ApiKey.voipToken]=DeviceDetail.voipToken
            self.viewModel.verifyOtp(param, isTokenRequired: false)
        case .verification:
            self.viewModel.verifyOTPForSetting(param)
        }
    }
    
    private func setFont() {
        verificationLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        pleaseProvideMessageLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        insteadLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        didntgetOTPLabel.font = AppFonts.SourceSansProRegular.withSize(16)
    }
    
    //set color
    private func setColor() {
        verificationLabel.textColor = AppColors.rgb35_31_32
        didntgetOTPLabel.textColor = AppColors.pureBlack //rgb109_114_120_opacity_9
        insteadLabel.textColor = .black
        //AppColors.rgb109_114_120_opacity_9
        pleaseProvideMessageLabel.textColor = .black
        resendOtpButton.setTitleColor(AppColors.pureBlack, for: .normal)
        // #colorLiteral(red: 0.4274509804, green: 0.4470588235, blue: 0.4705882353, alpha: 1)
//        resendOtpButton.setTitleColor(AppColors.textfieldText, for: .normal)
    }
    
    //set text
    private func setDefaultText() {
        verificationLabel.text = LocalizedString.verificationCode.localized
        pleaseProvideMessageLabel.text = LocalizedString.enterTheCodeWeSentTo.localized + "\(viewModel.fetchMobileNumber())"
        didntgetOTPLabel.text = "Resend OTP in"
        //LocalizedString.didntGetAnSMS.localized
        let attr : [NSAttributedString.Key: Any] = [
            .font : AppFonts.SourceSansProBold.withSize(17),
            .foregroundColor: AppColors.rgb35_31_32,
        ]
     //   resendOtpButton.setAttributedTitle(NSAttributedString(string: LocalizedString.sendAgain.localized, attributes: attr), for: .normal)
        callMeBtn.setAttributedTitle(NSAttributedString(string: LocalizedString.callMe.localized, attributes: attr), for: .normal)
        insteadLabel.text = LocalizedString.instead.localized
    }
    
    private func setUpNextButton(enable : Bool) {

    }
    
    private func enableTimerHit() {
        let attr : [NSAttributedString.Key: Any] = [
            .font : AppFonts.SourceSansProBold.withSize(17),
            .foregroundColor: AppColors.rgb35_31_32,
        ]
        if self.timer.isNil {
            didntgetOTPLabel.text = "Resend OTP in"
            let hourminsec = CommonFunctions.secondsToHoursMinutesSeconds(seconds: Int(29))
            let time1 = String(format: "%02d:%02d", hourminsec.1, hourminsec.2)
            self.resendOtpButton.setAttributedTitle(NSAttributedString(string: time1, attributes: attr), for: .normal)
            self.timerStartTime = Date().timeIntervalSince1970
            self.timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                guard let strongSelf = self else {return}
                strongSelf.calculate()
            }
            self.resendBtnUnSelected()
        }
    }
    
    @objc private func calculate() {
        let attr : [NSAttributedString.Key: Any] = [
            .font : AppFonts.SourceSansProBold.withSize(17),
            .foregroundColor: AppColors.rgb35_31_32,
        ]
        DispatchQueue.mainQueueAsync {
            if let startTime = self.timerStartTime {
                let timeDifference = Date().timeIntervalSince1970 - startTime
                let visibleDifference = 29.0 - timeDifference
                if Int64(visibleDifference) <= 0 {
                    self.disableTimerHit()
                } else {
                    if visibleDifference < 10.0 {
                        let hourminsec = CommonFunctions.secondsToHoursMinutesSeconds(seconds: Int(visibleDifference))
                        let time1 = String(format: "%02d:%02d", hourminsec.1, hourminsec.2)
                       
                        self.resendOtpButton.setAttributedTitle(NSAttributedString(string: time1, attributes: attr), for: .normal)
                    } else {
                        let hourminsec = CommonFunctions.secondsToHoursMinutesSeconds(seconds: Int(visibleDifference))
                        let time1 = String(format: "%02d:%02d", hourminsec.1, hourminsec.2)
                        self.resendOtpButton.setAttributedTitle(NSAttributedString(string: time1, attributes: attr), for: .normal)
                    }
                }
            } else {
                self.disableTimerHit()
            }
        }
    }
    
    private func disableTimerHit() {
        self.resendBtnSelected()
        self.timer?.invalidate()
        self.timer = nil
        self.counter = 60
    }
    
    private func resendBtnUnSelected() {
        self.resendOtpButton.isEnabled = false
    }
    
    private func resendBtnSelected() {
        let attr : [NSAttributedString.Key: Any] = [
            .font : AppFonts.SourceSansProBold.withSize(17),
            .foregroundColor: AppColors.rgb35_31_32,
        ]
        self.resendOtpButton.isEnabled = true
        self.resendOtpButton.setAttributedTitle(NSAttributedString(string: "Resend", attributes: attr), for: .normal)
        didntgetOTPLabel.text = "Didn’t receive code?"
    }
}

//MARK:- OTPVMDeleagte
//=========================
extension OTPViewController : OTPVMDelegate {
    func willResendOtp() {
        
    }
    
    func willVerifyOTP() {
        
    }
    
    func oTPVerificationSuccess(_ setting : SettingModel) {
        switch viewModel.getOTPVerificationType() {
        case .signup:
            AnalyticsManager.shared.addUserProperty(userID: UserModel.main.uid)
            AnalyticsManager.shared.trackEvent(name: "SignUp", parameters: [
                "Userid": UserModel.main.uid,
            ])
            if UserModel.main.isWelcomed {
                FlowManager.makeMainTabRoot(with: nil)
            } else {
                let vc = WelcomeVC.instantiate(fromAppStoryboard: .ProfileSetting)
                self.navigationController?.pushViewController(vc, animated: true)
            }
        case .verification:
            
            if let vc = self.navigationController?.viewControllers.first(where: {$0 is EditAccountInfoVC}) {
                CommonFunctions.showToastWithMessage(LocalizedString.numberVerified.localized)
                if let viewController = (vc) as? EditAccountInfoVC {
                    printDebug(setting)
                    viewController.settingModel = setting
                    viewController.settingModel?.mobileNumberSetting = self.viewModel.fetchMobileNumber()
                    viewController.settingModel?.isMobileNumberVerifiedSetting = true
                    
                }
            self.navigationController?.popToViewController(vc, animated: true)
            } else {
            self.pop()
            }
        }
    }
    
    func oTPVerificationFailed(message: String) {
        CommonFunctions.showToastWithMessage(message)
    }
    
    func resendOtpSuccess(isSMS: Bool) {
        enableTimerHit()
        otpView.initializeUI()
        totalTimeInSec = 29
        //resendOtpButton.setTitleColor(AppColors.textfieldText, for: .normal)
        resendOtpButton.isEnabled = false
        callMeBtn.isEnabled = false
       // resendOtpButton.alpha = 0.5
       // callMeBtn.alpha = 0.5
       // startTimer()
        if isSMS {
            CommonFunctions.showToastWithMessage(LocalizedString.otp_has_been_resend_to_your_number.localized)
        } else {
            CommonFunctions.showToastWithMessage(LocalizedString.youShallReceiveACallSoon.localized)
        }
    }
    
    func resendOtpFailed(message: String) {
        CommonFunctions.showToastWithMessage(message)
    }
}

//MARK:- VPMOTPView Delegate Methods
extension OTPViewController: VPMOTPViewDelegate {
    func hasEnteredAllOTP(hasEntered: Bool) -> Bool {
        printDebug("Has entered all OTP? \(hasEntered)")
        
        
        if hasEntered{
            setUpNextButton(enable: hasEntered)
        }
        return true
    }
    
    func shouldBecomeFirstResponderForOTP(otpFieldIndex index: Int) -> Bool {
        return true
    }
    
    func enteredOTP(otpString: String) {
        self.otpString = otpString
        verifyOtp(otp:otpString)
    }
}
extension Optional: AnyOptional {
    var isNil: Bool { self == nil }
    var isNotNil: Bool { self != nil }
}
private protocol AnyOptional {
    var isNil: Bool { get }
    var isNotNil: Bool { get }
}
