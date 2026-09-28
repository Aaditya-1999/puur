//
//  PushNotificationPermissionVC.swift
//  Puur
//
//  Created by Admin on 17/11/20.
//

import UIKit
import UserNotifications
class PushNotificationPermissionVC: BaseVC {
    
    //MARK:- Outlets
    //===============
    @IBOutlet weak var notifyButton: UIButton!
    @IBOutlet weak var skipButton: UIButton!
    @IBOutlet weak var subtitleLabel: UILabel!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var puurInsiderLabel: UILabel!
    
    
    //MARK:- Properties
    var isEmma: Bool = false
    
    //MARK:- View Life Cycle Method
    //==========================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    private func registerForPushNotifications() {
        //UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current()
            .requestAuthorization(options: [.alert, .sound, .badge]) {
                [weak self] granted, error in
                guard let self = self else { return }
                printDebug("Permission granted: \(granted)")
                
                guard granted else {
                    self.pushVC()
                    return
                }
                self.getNotificationSettings()
        }
    }
    private func pushVC() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
//            let vc = SubscriptionController.instantiate(fromAppStoryboard: .Login)
//            vc.isCameFromPushVC = true
//            self.navigationController?.pushViewController(vc, animated: true)
           // FlowManager.makeMainTabRoot(with: nil)
        
//            let vc = AsapPopupVC.instantiate(fromAppStoryboard: .Community)
//            vc.type = .invite
            let vc = PuurConciergeVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
            vc.isEmmaUser = isEmma
            vc.currentScreenState = .asap
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    private func getNotificationSettings() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            printDebug("Notification settings: \(settings)")
            guard settings.authorizationStatus == .authorized else { return }
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                UIApplication.shared.registerForRemoteNotifications()
                self.pushVC()
            }
        }
    }
    //MARK:- IBAction
    //================
    @IBAction func notifyAction(_ sender: UIButton) {
        
        registerForPushNotifications()
    }
    
    @IBAction func skipAction(_ sender: UIButton) {
//        CommonFunctions.showAlert("ALERT", "Are you sure you want to skip allowing push notification service? ", onVC: self) { [weak self] in
//            guard let self = self else { return }
//            self.pushVC()
//        }
//        showNotificationAlert(title: LocalizedString.attention.localized, msg: LocalizedString.pushNotificationMsg.localized,
//                              actionTitle: "Turn On",
//                              cancelTitle: LocalizedString.no.localized,
//                              actioncompletion: { [weak self] in
//            guard let self = self else { return }
//            self.registerForPushNotifications()
//        }, cancelcompletion: { [weak self] in
//            guard let self = self else { return }
//            self.pushVC()
//        })
                let alert = UIAlertController(title: LocalizedString.attention.localized,
                                              message: LocalizedString.pushNotificationMsg.localized,
                                              preferredStyle: UIAlertController.Style.alert)
                let cancelAction = UIAlertAction(title: "No", style: .cancel) { action in
                    self.pushVC()
                }
                let OKAction = UIAlertAction(title: "Turn On", style: .default) { action in
                    self.registerForPushNotifications()
                }
                alert.addAction(cancelAction)
                alert.addAction(OKAction)
                alert.preferredAction = OKAction
                self.present(alert, animated: true, completion: nil)
            }
}

//MARK:- Private Functions
//===========================
extension PushNotificationPermissionVC {
    
    private func initialSetup() {
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
        setColors()
        setFonts()
        setTexts()
    }
    
    private func setColors() {
        notifyButton.setTitleColor(AppColors.pureWhite, for: .normal)
        skipButton.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        skipButton.backgroundColor = AppColors.appBasicBG
        notifyButton.backgroundColor = AppColors.rgb35_31_32
        skipButton.borderColor = AppColors.rgb35_31_32
        subtitleLabel.textColor = AppColors.rgb49_50_53
        headingLabel.textColor = AppColors.rgb35_31_32
        puurInsiderLabel.textColor = AppColors.rgb35_31_32
        view.backgroundColor = AppColors.appBasicBG
    }
    private func setFonts() {
        notifyButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        skipButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        subtitleLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        headingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        puurInsiderLabel.font = AppFonts.SourceSansProSemiBold.withSize(12)
    }
    private func setTexts() {
        notifyButton.setTitle(LocalizedString.yesNotifyMe.localized.uppercased(), for: .normal)
        skipButton.setTitle(LocalizedString.skip.localized.uppercased(), for: .normal)
        subtitleLabel.text = LocalizedString.weCanLetYouKnowWhenSomeoneMessagesYouOrNotifyYouAboutOtherImportantActivity.localized
        headingLabel.text = LocalizedString.turnOnPushNotifications.localized
        puurInsiderLabel.text = LocalizedString.PUURInsider.localized.uppercased()
    }
}
