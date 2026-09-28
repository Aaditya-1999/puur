//
//  ShareVC.swift
//  Puur
//
//  Created by Admin on 11/12/20.
//

import UIKit
import MessageUI

class ShareVC: BaseVC{
    
    //MARK:- IBOutlets
    //=================
    @IBOutlet weak var messageBtn: UIButton!
    @IBOutlet weak var shareButton: UIButton!
    @IBOutlet weak var purrTitleLabel: UILabel!
    @IBOutlet weak var purrSubtitleLabel: UILabel!
    @IBOutlet weak var giftPUURLabel: UILabel!
    @IBOutlet weak var line1Label: UILabel!
    @IBOutlet weak var line2Label: UILabel!
    @IBOutlet weak var line3Label: UILabel!
    @IBOutlet weak var line4Label: UILabel!
    
    var currentScreenState : ScreenType = .concierge
    var timer: Timer?
    
    enum ScreenType {
        case gift
        case concierge
    }
    //MARK:- View Life Cycle Methods
    //================================
    override func viewDidLoad() {
        super.viewDidLoad()
        setupColorsAndBorder()
        setupFonts()
        setupText()
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
        startTimer()
        let titlee = currentScreenState == .gift ? "Gift" : "share"
        AnalyticsManager.shared.trackEvent(name: titlee, parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        if currentScreenState != .gift {
            timer?.invalidate()
        }
    }
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let _ = super.gestureRecognizerShouldBegin(gestureRecognizer)
        return false
    }
    //MARK:- IBactions
    //====================
    @IBAction func messageTapped(_ sender: UIButton) {
        if MFMessageComposeViewController.canSendText() {
            let composeVC = MFMessageComposeViewController()
            composeVC.messageComposeDelegate = self
            composeVC.body = LocalizedString.defaultMessage.localized + "https://apple.co/3YTBXoz"
            //"https://apps.apple.com/us/app/puur-10-min-talk-meditation/id1541202317"
            if MFMessageComposeViewController.canSendText() {
                self.present(composeVC, animated: true, completion: nil)
            }
        }else {
            CommonFunctions.showToastWithMessage(LocalizedString.notConfiguredMessage.localized)
        }
    }
    
    @IBAction func shareTapped(_ sender: UIButton) {
        if MFMailComposeViewController.canSendMail() {
            let mail = MFMailComposeViewController()
            mail.mailComposeDelegate = self
            mail.setMessageBody(LocalizedString.defaultMessage.localized + "https://apple.co/3YTBXoz",
                                isHTML: false)
            //"https://apps.apple.com/us/app/puur-10-min-talk-meditation/id1541202317"
            mail.setSubject("Join me on PUUR")
            present(mail, animated: true)
        }else {
            CommonFunctions.showToastWithMessage(LocalizedString.notConfiguredMail.localized)
        }
    }
    
    @IBAction func crossBtntap(_ sender: UIButton) {
        if currentScreenState == .gift {
            self.pop()
        } else {
            //remove all vcs
            let tabBarVC = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
            AppDelegate.shared.window?.rootViewController = tabBarVC
            //            PostListController.instantiate(fromAppStoryboard: .FeedPost) /
        }
    }
    
    func startTimer(){
        if currentScreenState != .gift {
            timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { timer in
                timer.invalidate()
                let tabBarVC = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
                AppDelegate.shared.window?.rootViewController = tabBarVC
            }
        }
    }
}

//MARK:- Private Functions
//=========================
extension ShareVC {
    private func setupColorsAndBorder() {
        messageBtn.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
        shareButton.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
        messageBtn.borderColor = AppColors.whiteLoaderBkgroundColor
        shareButton.borderColor = AppColors.whiteLoaderBkgroundColor
        shareButton.borderWidth = 1
        messageBtn.borderWidth = 1
    }
    
    private func setupFonts() {
        messageBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        shareButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        giftPUURLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        purrTitleLabel.font = AppFonts.PlayfairDisplay_SemiBold.withSize(36)
        purrSubtitleLabel.font = AppFonts.SourceSansProSemiBold.withSize(18)
        line1Label.font = AppFonts.SourceSansProRegular.withSize(17)
        line2Label.font = AppFonts.SourceSansProRegular.withSize(17)
        line3Label.font = AppFonts.SourceSansProRegular.withSize(17)
        line4Label.font = AppFonts.SourceSansProRegular.withSize(17)
        
        
    }
    
    private func addShadowToTitleLabel()
    {
        purrTitleLabel.layer.shadowColor = UIColor.black.withAlphaComponent(0.25).cgColor
        purrTitleLabel.layer.shadowRadius = 6.0
        purrTitleLabel.layer.shadowOpacity = 1.0
        purrTitleLabel.layer.shadowOffset = CGSize(width: 0, height: 3)
        purrTitleLabel.layer.masksToBounds = false
    }
    
    private func addShadowToSubTitleLabel()
    {
        purrSubtitleLabel.layer.shadowColor = UIColor.white.withAlphaComponent(0.3).cgColor
        purrSubtitleLabel.layer.shadowRadius = 3.0
        purrSubtitleLabel.layer.shadowOpacity = 1.0
        purrSubtitleLabel.layer.shadowOffset = CGSize(width: 0, height: -3)
        purrSubtitleLabel.layer.masksToBounds = false
    }
    
    private func setupText() {
        messageBtn.setTitle(LocalizedString.message.localized, for: .normal)
        shareButton.setTitle(LocalizedString.share.localized.uppercased(), for: .normal)
        addShadowToTitleLabel()
        addShadowToSubTitleLabel()
    }
}

//MARK:- MFMessageComposeViewControllerDelegate, MFMailComposeViewControllerDelegate
//======================================================================================
extension ShareVC : MFMessageComposeViewControllerDelegate, MFMailComposeViewControllerDelegate {
    func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
        switch result {
        case .sent, .failed, .cancelled:
            if currentScreenState == .gift {
                self.pop()
            } else {
                let tabBarVC = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
                AppDelegate.shared.window?.rootViewController = tabBarVC
            }
            break
            
        @unknown default:
            break
        }
        controller.dismiss(animated: true, completion: nil)
    }
    
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        switch result {
        case .sent, .saved, .cancelled, .failed:
            if currentScreenState == .gift {
                self.pop()
            }else {
                let tabBarVC = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
                AppDelegate.shared.window?.rootViewController = tabBarVC
            }
            break
        default:
            break
        }
        controller.dismiss(animated: true, completion: nil)
    }
}
