//
//  EmailVerificationOTPVC.swift
//  Puur
//
//  Created by Aashima Anand on 20/11/20.
//

import UIKit

//EmailVerificationOTPVC
class EmailVerificationOTPVC: BaseVC {
    //MARK: IBOUTLETS
    
    @IBOutlet weak var headingLabe: UILabel!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var resendBtn: UIButton!
    @IBOutlet weak var otpView: VPMOTPView!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var didntGetcodeBtn: UIButton!
    //MARK: PROPERTIES
    var email: String = ""
    var isOnboardEmail: Bool = false
    var isAccountInfoEmail: Bool = false
    var isFromHome = false
    private var countdown: Timer!
    private var totalTimeInSec = 29
    var isEmmaUser: Bool = false
    private var timer: Timer?
    private var counter: Int = 30
    private var timerStartTime: TimeInterval?
    
    
    //MARK: LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    //MARK: PRIVATE FUNCTIONS
    private func initialSetup(){
        setupOtpView()
        subTitleLabel.text = LocalizedString.weHavesentAVerificationCode.localized + "\n\(email)"
        enableTimerHit()
    }
    
    
    func setupOtpView(){
        self.otpView.otpFieldsCount = 4
        self.otpView.otpFieldDisplayType = .square
        self.otpView.otpFieldDefaultBorderColor = AppColors.textfieldText
        self.otpView.otpFieldDefaultBackgroundColor = AppColors.white
        self.otpView.otpFieldEnteredBackgroundColor = AppColors.white
        self.otpView.otpFieldBorderWidths = 0.1
        self.otpView.otpFieldFont = AppFonts.SourceSansProRegular.withSize(30)
        self.otpView.cursorColor = .black
        self.otpView.otpFieldEntrySecureType = false
        self.otpView.otpFieldEnteredBorderColor = AppColors.textfieldText
        self.otpView.delegate = self
        self.otpView.semanticContentAttribute = .forceLeftToRight
        self.otpView.initializeUI()
        resendBtn.titleLabel?.font = AppFonts.SourceSansProBold.withSize(16)
        didntGetcodeBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)
        
        headingLabe.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        subTitleLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        subTitleLabel.textColor = .black
        didntGetcodeBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        resendBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(18)
    }
    
    func startTimer() {
        countdown = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(updateTime), userInfo: nil, repeats: true)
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
        self.resendBtn.isEnabled = true
        resendBtn.alpha = 1
    }
    
    private func enableTimerHit() {
//        .foregroundColor: AppColors.rgb35_31_32,

        let attr : [NSAttributedString.Key: Any] = [
            .font : AppFonts.SourceSansProBold.withSize(17),
            .foregroundColor: AppColors.pureBlack,
        ]
        if self.timer.isNil {
            
            didntGetcodeBtn.setTitle("Resend OTP in?", for: .normal)
            let hourminsec = CommonFunctions.secondsToHoursMinutesSeconds(seconds: Int(29))
            let time1 = String(format: "%02d:%02d", hourminsec.1, hourminsec.2)
            self.resendBtn.titleLabel?.textColor = .black
            self.resendBtn.setAttributedTitle(NSAttributedString(string: time1, attributes: attr), for: .normal)
            self.timerStartTime = Date().timeIntervalSince1970
            self.timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                guard let strongSelf = self else {return}
                strongSelf.calculate()
            }
            self.resendBtnUnSelected()
        }
        
    }
    
    private func resendBtnSelected() {
        let attr : [NSAttributedString.Key: Any] = [
            .font : AppFonts.SourceSansProBold.withSize(17),
            .foregroundColor: AppColors.pureBlack,
        ]
        self.resendBtn.isEnabled = true
        self.resendBtn.setAttributedTitle(NSAttributedString(string: "Resend", attributes: attr), for: .normal)
        didntGetcodeBtn.setTitle("Didn’t receive code?", for: .normal)
    }
    
    
    private func resendBtnUnSelected() {
        self.resendBtn.isEnabled = false
    }
    
    private func disableTimerHit() {
        self.resendBtnSelected()
        self.timer?.invalidate()
        self.timer = nil
        self.counter = 30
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
                       
                        self.resendBtn.setAttributedTitle(NSAttributedString(string: time1, attributes: attr), for: .normal)
                    } else {
                        let hourminsec = CommonFunctions.secondsToHoursMinutesSeconds(seconds: Int(visibleDifference))
                        let time1 = String(format: "%02d:%02d", hourminsec.1, hourminsec.2)
                        self.resendBtn.setAttributedTitle(NSAttributedString(string: time1, attributes: attr), for: .normal)
                    }
                }
            } else {
                self.disableTimerHit()
            }
        }
    }
    
    //MARK: IBACTIONS
    
    @IBAction func resendTapped(_ sender: UIButton) {
        ProfileSettingVM.shared.setDataforSettingStep4(email: email)
        if self.isAccountInfoEmail{
            ProfileSettingVM.shared.sendOTPForSettingEmail(success: { [weak self] (json) in
                guard let self = self else { return }
                self.enableTimerHit()
                self.otpView.initializeUI()
                self.totalTimeInSec = 29
                self.resendBtn.isEnabled = false
                self.resendBtn.alpha = 0.5
                self.startTimer()
                CommonFunctions.showToastWithMessage(LocalizedString.otpSentToMail.localized, icon: AppImages.icMailSent, completion: nil)
            }) { (error) in
                
            }
        }else {
            
            ProfileSettingVM.shared.sendOTPEmail(userEmail:email,istokenRequired: false, success: { [weak self] (json) in
                guard let self = self else { return }
                self.enableTimerHit()
                self.otpView.initializeUI()
                self.totalTimeInSec = 29
                self.resendBtn.isEnabled = false
                self.resendBtn.alpha = 0.5
                self.startTimer()
                CommonFunctions.showToastWithMessage(LocalizedString.otpSentToMail.localized, icon: AppImages.icMailSent, completion: nil)
            }) { (error) in
                
            }
            
        }
    }
    
    @IBAction func backTapped(_ sender: UIButton) {
        if isOnboardEmail {
            // means user is verifying OTP after signup, and on back user will be redirected to Login screen so, cleaning user Data here...
            showAlert(msg: "Skip verification ?", rightActionStyle: .destructive, actioncompletion: { [weak self] in
                guard let _self = self else {
                    AppDelegate.shared.logoutUser()
                    return
                }
                UserModel.main = UserModel()
                AppUserDefaults.removeAllValues()
                _self.pop()
            }, cancelcompletion: nil)
            
        } else {
            pop()
        }
    }
    
    private func manageConflictwhileBooking(msg: String) {
        showAlert(msg: msg) {[weak self] in
            guard let _self = self else {return}
            if let viewController = _self.navigationController?.viewControllers.first(where: {$0.isKind(of: OnboardConciergeSelectSlotVC.self)}) {
                if let conciergeVc = viewController as? OnboardConciergeSelectSlotVC {
                    conciergeVc.isSlotUnavailable = true
                    conciergeVc.refreshSlotData()
                    self?.navigationController?.popToViewController(conciergeVc, animated: true)
                }
            }
        }
    }
    
}
//MARK: EXTENSIONS
//MARK:- VPMOTPView Delegate Methods
extension EmailVerificationOTPVC: VPMOTPViewDelegate {
    func hasEnteredAllOTP(hasEntered: Bool) -> Bool {
        printDebug("Has entered all OTP? \(hasEntered)")
        return true
    }
    
    func shouldBecomeFirstResponderForOTP(otpFieldIndex index: Int) -> Bool {
        return true
    }
    
    func enteredOTP(otpString: String) {
        let otpInt = Int(otpString) ?? 0
        verifyOtp(otp:otpInt)
    }
    
    func verifyOtp(otp : Int){
        var param : JSONDictionary = [:]
        param[ApiKey.email] = email
        //param["isEmailUpdate"] = true
        //param[ApiKey.emailVerificationCode] = otp
        param["otp"] = "\(otp)"
        if self.isAccountInfoEmail{
            ProfileSettingVM.shared.verifyEmailOTPForSetting(param: param, success: { [weak self] (json) in
                guard let self = self else { return }
                if let vc = self.navigationController?.viewControllers.first(where: {$0 is EditAccountInfoVC}) {
                    if let viewController = vc as? EditAccountInfoVC {
                        viewController.newEmail = self.email
                        viewController.settingModel = SettingModel(json[ApiKey.data])
                        viewController.settingModel?.emailSetting = self.email
                        viewController.settingModel?.isEmailVerifiedSetting = true
                    }
                    CommonFunctions.showToastWithMessage(LocalizedString.emailVerified.localized)
                    self.navigationController?.popToViewController(vc, animated: true)
                } else {
                    self.pop()
                }
            }) { (error) in
                
            }
        }else {
            if isOnboardEmail{
                param[ApiKey.deviceId] = DeviceDetail.deviceId
                param[ApiKey.deviceToken]=DeviceDetail.deviceToken
                ProfileSettingVM.shared.verifyEmailOTP(param: param, istokenRequired: false, success: { [weak self] (json) in
                    guard let self = self else { return }
                    if !self.isOnboardEmail {
                        if self.isFromHome{
                            ProfileSettingVM.shared.bookMultiplePUUR(showToast: false) { (status, msg,code) in
                                if status {
                                    if UserModel.main.isFirstPuurScheduled {
                                        UserModel.main.isFirstPuurScheduled = true
//                                        let vc = AsapPopupVC.instantiate(fromAppStoryboard: .Community)
//                                        vc.type = .invite
//                                        vc.isPuurIInvite = self.isEmmaUser
                                        let vc = PuurConciergeVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                                        vc.isEmmaUser = self.isEmmaUser
                                        vc.currentScreenState = .asap
                                        self.navigationController?.pushViewController(vc, animated: true)
                                    }else{
                                        UserModel.main.isFirstPuurScheduled = true
//                                        let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                        let vc = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                        vc.isEmma = self.isEmmaUser
                                        self.navigationController?.pushViewController(vc, animated: true)
                                    }
                                } else {
                                    self.manageConflictwhileBooking(msg: msg)
                                }
                            }
                        }else{
                            ProfileSettingVM.shared.bookPUUR(showToast: false) { (status, msg,code) in
                                if status {
                                    UserModel.main.isFirstPuurScheduled = true
//                                    let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                    let vc = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                    vc.isEmma = self.isEmmaUser
                                    self.navigationController?.pushViewController(vc, animated: true)
                                } else {
                                    self.manageConflictwhileBooking(msg: msg)
                                }
                            }
                        }
                    } else {
                        let vc = WelcomeVC.instantiate(fromAppStoryboard: .ProfileSetting) //chnages on 5Jan22
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }) { (error) in
                }
            }else{
                // if !isAccountInfoEmail{
                param["isEmailUpdate"] = true
                //                }
                ProfileSettingVM.shared.verifyEmailOTPForSetting(param: param, success: { [weak self] (json) in
                    //            ProfileSettingVM.shared.verifyEmailOTP(param: param, istokenRequired: false, success: { [weak self] (json) in
                    guard let self = self else { return }
                    if !self.isOnboardEmail {
                        if self.isFromHome{
                            ProfileSettingVM.shared.bookMultiplePUUR(showToast: false) { (status, msg,code) in
                                WebServices.updateUser(parameters: [ApiKey.email:self.email], loader: false, success: { (json) in
                                    let user = UserModel(json[ApiKey.data])
                                    UserModel.main = user
                                }) { (error, code) in
                                }
                                if status {
                                    if UserModel.main.isFirstPuurScheduled {
                                        UserModel.main.isFirstPuurScheduled = true
                                        let vc = AsapPopupVC.instantiate(fromAppStoryboard: .Community)
                                        vc.type = .invite
                                        vc.isPuurIInvite = self.isEmmaUser
                                        self.navigationController?.pushViewController(vc, animated: true)
                                    }else{
                                        UserModel.main.isFirstPuurScheduled = true
//                                        let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                        let vc = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                        vc.isEmma = self.isEmmaUser
                                        self.navigationController?.pushViewController(vc, animated: true)
                                    }
                                } else {
                                    self.manageConflictwhileBooking(msg: msg)
                                }
                            }
                        }else{
                            ProfileSettingVM.shared.bookPUUR(showToast: false) { (status, msg,code) in
                                WebServices.updateUser(parameters: [ApiKey.email:self.email], loader: false, success: { (json) in
                                    let user = UserModel(json[ApiKey.data])
                                    UserModel.main = user }) { (error, code) in }
                                if code == .noSlotAvailable && !ProfileSettingVM.shared.otherUSerID.isEmpty{
                                    CommonFunctions.showToastWithMessage(msg)
                                    let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
                                    vc.userId = ProfileSettingVM.shared.otherUSerID
                                    vc.isFromError = true
                                    vc.ErrorMsg = msg
                                    self.navigationController?.pushViewController(vc, animated: true)
                                    return
                                }
                                if status {
                                    UserModel.main.isFirstPuurScheduled = true
//                                    let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                    let vc = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                    vc.isEmma = self.isEmmaUser
                                    self.navigationController?.pushViewController(vc, animated: true)
                                } else {
                                    self.manageConflictwhileBooking(msg: msg)
                                }
                            }
                        }
                    } else {
                        let vc = WelcomeVC.instantiate(fromAppStoryboard: .ProfileSetting) //chnages on 5Jan22
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }) { (error) in
                }
            }
        }
    }
}
