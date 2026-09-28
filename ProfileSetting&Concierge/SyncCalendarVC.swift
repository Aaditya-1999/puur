//
//  SyncCalendarVC.swift
//  Puur
//
//  Created by Admin on 10/12/20.
//

import UIKit
import EventKit
import EventKitUI

class SyncCalendarVC: BaseVC {
    
    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var skipButton: UIButton!
    @IBOutlet weak var getStartedBtn: UIButton!
    
    
    //MARK:- View Life Cycle Method
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        setupText()
        setupFont()
        setupColors()
    }
    
    //MARK:- IBAction
    //=================
    @IBAction func backBtn(_ sender: UIButton) {
        self.pop()
    }
    
    @IBAction func skipBtnTapped(_ sender: UIButton) {
        showAlert(title: LocalizedString.synccalendarTitle.localized, msg: LocalizedString.synCalendarMsg.localized, cancelTitle: LocalizedString.cancel.localized, actionTitle: LocalizedString.yes.localized, actioncompletion: {
            SecondProfileSettingVM.shared.setupDateForStep5(isCalendarSynced: false)
            SecondProfileSettingVM.shared.updateUser(success: { [weak self] (json) in
                guard let self = self else { return }
                if self.calPermissionNewCheck(){
                    guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else { return }
                    if UIApplication.shared.canOpenURL(settingsUrl) {
                        UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                            printDebug("Settings opened: \(success)") // Prints true
                        })
                    }
                }else{
                    let user = UserModel(json[ApiKey.data])
                    UserModel.main = user
                    UserModel.main.isProfileSetting2Complete = true
                    AppDelegate.shared.makeRootToTabBarVC()
                }
            }) { (error) in
            }
        }, cancelcompletion: nil)
    }
    
    @IBAction func getStartedTapped(_ sender: UIButton) {
        if calPermissionCheck(){
            SecondProfileSettingVM.shared.setupDateForStep5(isCalendarSynced: true)
            SecondProfileSettingVM.shared.updateUser(success: { (json) in
                //guard let self = self else { return }
                switch EKEventStore.authorizationStatus(for: .event) {
                    
                case .authorized:
                    printDebug("Authorized")
                    DispatchQueue.main.async {
                        UserModel.main.isProfileSetting2Complete = true
                        AppDelegate.shared.makeRootToTabBarVC()
                    }
                    
                case .denied:
                    printDebug("Access denied")
                    
                case .notDetermined:
                    PUURCalendar.instance.requestAccess {
                        DispatchQueue.main.async {
                            UserModel.main.isProfileSetting2Complete = true
                            AppDelegate.shared.makeRootToTabBarVC()
                        }
                    }
                default:
                    printDebug("Case Default")
                }
                
            }) { (error) in
                
            }
        }
    }
    
    func calPermissionCheck()->Bool{
        let permission = EKEventStore.authorizationStatus(for: .event)
        
        switch  permission {
        case .authorized:
            return true
        case .notDetermined:
            self.showPermissionErrorPopup()
            return false
        case .denied:
            self.showPermissionErrorPopup()
            return false
        case .restricted:
            self.showPermissionErrorPopup()
            return false
        @unknown default:
            break
        }
        return true
    }
    
    func calPermissionNewCheck()->Bool{
        let permission = EKEventStore.authorizationStatus(for: .event)
        
        switch  permission {
        case .authorized:
            return true
        case .notDetermined:
            return false
        case .denied:
            return false
        case .restricted:
            return false
        @unknown default:
            break
        }
        return true
    }
    
    private func showPermissionErrorPopup(){
        DispatchQueue.main.async {
            guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                return
            }
            if UIApplication.shared.canOpenURL(settingsUrl) {
                UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                    printDebug("Settings opened: \(success)") // Prints true
                })
            }
        }
    }
    
}

extension SyncCalendarVC {
    private func setupText() {
        skipButton.setTitle(LocalizedString.skip.localized.uppercased(), for: .normal)
        getStartedBtn.setTitle(LocalizedString.syncCalendar.localized, for: .normal)
    }
    
    private func setupFont() {
        skipButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)
        getStartedBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)
    }
    
    private func setupColors() {
        skipButton.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        getStartedBtn.setTitleColor(AppColors.pureWhite, for: .normal)
        getStartedBtn.backgroundColor = AppColors.rgb35_31_32
    }
}
