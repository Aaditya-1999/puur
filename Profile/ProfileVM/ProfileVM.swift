//
//  ProfileVM.swift
//  Puur
//
//  Created by ADMIN  on 29/11/23.
//

import Foundation
import MessageUI

// ProfileVC View Model controller
class ProfileVCController {

    enum CellType: String{
        case userInfo
        case accountInfo
        case aboutMe
        case subscription
        case notification
        case myPuurHours
        case blocking
        case giveUsFeedBack
        case faqs
        case termsOfUse
        case privacyPolicy
        case deleteMyAccount
        case logout
        case version
    }
    
    private(set) var  cellArray: [CellType] = [.userInfo,.accountInfo,.aboutMe,.subscription,.notification,.blocking,.giveUsFeedBack,.faqs,.termsOfUse,.privacyPolicy,.deleteMyAccount,.logout,.version]
    //[.userInfo,.accountInfo,.aboutMe,.subscription,.notification,.myPuurHours,.blocking,.giveUsFeedBack,.faqs,.termsOfUse,.privacyPolicy,.deleteMyAccount,.logout,.version]

    //    private(set) var  cellArray: [CellType] = [.userInfo,.accountInfo,.aboutMe,.subscription,.notification,.myPuurHours,.giveUsFeedBack,.faqs,.termsOfUse,.privacyPolicy,.deleteMyAccount,.logout]
    
    weak var delegate: ProfileVCProtocol?
    
    var isImageUploading: Bool = false {
        didSet {
            delegate?.refreshProfileData(data: UserProfileModel())
        }
    }

    func getTitleForCell(with cellType: CellType) -> String{
        switch cellType{
        case .userInfo:
            return ""
        case .accountInfo:
            return LocalizedString.accountInfo.localized
        case .aboutMe:
            return LocalizedString.aboutMe.localized
        case .subscription:
            return LocalizedString.subscription.localized
        case .notification:
            return "Notifications"
        case .myPuurHours:
            return "My PUUR Hours"
        case .blocking:
            return "Blocking"
        case .giveUsFeedBack:
            return "Give Us Feedback"
        case .faqs:
            return "FAQ"
        case .termsOfUse:
            return "Terms of Service"
        case .privacyPolicy:
            return "Privacy Policy"
        case .deleteMyAccount:
            return "Delete My Account"
        case .logout:
            return "Log Out"
        case .version:
            return "\nVersion \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")"
        }
    }
    
    
    
    /// Log-out the user ......
    func logoutUser() {
        let noAction = UIAlertAction(title: LocalizedString.no.localized, style: .default, handler: nil)
        
        let yesAction = UIAlertAction(title: LocalizedString.yes.localized, style: .default) { (action) in
            WebServices.logoutUser(header: [:], parameters: [:], success: { (json) in
                URLSession.shared.invalidateAndCancel()
                ChatHelper.updateUserDetails(isLogout: true)
                AppDelegate.shared.logoutUser()
                Task {
                    await PUURCalendar.instance.deleteAllEventsFromCalendar()
                }
            }) { (error, code) in
                WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
            }
        }
        CommonFunctions.showActionSheetWithActionArray(LocalizedString.logoutTitle.localized, message: LocalizedString.logoutMessage.localized, viewController: nil, alertActionArray: [yesAction, noAction], preferredStyle: .alert)
    }
    
    func DeleteAccount() {
        let noAction = UIAlertAction(title: "No", style: .default, handler: nil)
        
        let yesAction = UIAlertAction(title: "Delete Account Now", style: .destructive) { (action) in
            self.showFinalAlertForDeleteAccount()
        }
        var message = ""
        if UserModel.main.hasPurchasedSubscription{
            message = LocalizedString.deleteMessage.localized
        }else{
            message = "\nAll your personal data including EIRSA score, rating, posts, and bookings will be deleted permanently and cannot be recovered. "
        }
        CommonFunctions.showActionSheetWithActionArray("Are you sure you want to delete your account?", message: message, viewController: nil, alertActionArray: [yesAction, noAction], preferredStyle: .alert)
    }
    
    
    func showFinalAlertForDeleteAccount() {
        let noAction = UIAlertAction(title: "Go Back", style: .default, handler: nil)
        
        let yesAction = UIAlertAction(title: "Yes, Delete Everything", style: .destructive) { (action) in
            WebServices.deleteAccount( params: [:], completion: { (json) in
                AppDelegate.shared.logoutUser()
                CommonFunctions.showToastWithMessageWithFourSec("Your account has been deleted successfully")
            }) { (error) in
                CommonFunctions.showToastWithMessage(error.localizedDescription)
            }
        }
        CommonFunctions.showActionSheetWithActionArray("Permanently Delete Account?",
                                                       message: "This cannot be undone. All your data will be erased.",
                                                       viewController: nil, alertActionArray: [yesAction, noAction],
                                                       preferredStyle: .alert)
    }
    
    // uplaod profile image to backend
    func uploadImage(image: UIImage) {
        isImageUploading = true
        image.upload(progress: { (progress) in
            printDebug(progress)
        }, completion: { [weak self] (urlString, err) in
            guard let _self = self else { return }
            DispatchQueue.main.async {
                _self.isImageUploading = false
            }
            guard let url = urlString , err == nil else { return }
            ProfileSettingVM.shared.setDataforSettingStep2(image: url)
            DispatchQueue.main.async {
                ProfileSettingVM.shared.updateUserData(loader: false, success: { (json) in
                    printDebug(json)
                    ChatHelper.updateUserDetails()
                }) { (error) in
                    CommonFunctions.showToastWithMessage(error.localizedDescription)
                }
            }
        })
    }
    
    func getUserProfile() {
        let params : JSONDictionary = [ApiKey.userId : UserModel.main.uid ]
        WebServices.getUserDetails(params: params, loader: false, success: { [weak self] (json) in
            guard let _self = self else { return }
            let userProfileData = UserProfileModel(json[ApiKey.data])
            var currentUserData = UserModel.main
            currentUserData.eircaPoints = userProfileData.eircaPoints
            currentUserData.averageRating = userProfileData.averageRating
            currentUserData.yourPuurPals = userProfileData.yourPuurPals
            currentUserData.profilepic = userProfileData.profilePicture
            UserModel.main = currentUserData
            UserModel.main.earliestTime = json[ApiKey.data][ApiKey.earliestPuurTime].stringValue
            UserModel.main.latestTime = json[ApiKey.data][ApiKey.latestPuurTime].stringValue
            
            _self.delegate?.refreshProfileData(data: userProfileData)
        }) { (error, stat) in
            printDebug(error)
        }
    }
    
    func composeMail() {
        let mail = MFMailComposeViewController()
        printDebug(Bundle.main.infoDictionary!["CFBundleShortVersionString"] ?? "")
        mail.setToRecipients(["hello@puur.com"])
        let msg = "------------------\n" + "User: \(UserModel.main.firstName)" + " " + "\(UserModel.main.lastName)\n" + "Email: \(UserModel.main.email)\n" + "App Version: \(Bundle.main.infoDictionary!["CFBundleShortVersionString"] ?? "")\n" + "OS Version: \(DeviceDetail.osVersion)\n" + "Device Model: \(DeviceDetail.deviceModel)\n \(DeviceDetail.country)"
        mail.setMessageBody(msg, isHTML: false)
        mail.setSubject("PUUR App Feedback")
        delegate?.pushMailVC(mail: mail)
    }
}
