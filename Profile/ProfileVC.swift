//
//  ProfileVC.swift
//  Puur
//
//  Created by Admin on 30/12/20.
//

import UIKit
import Firebase
import FBSDKLoginKit
import GoogleSignIn
import FirebaseAuth
import Photos
import MessageUI

protocol ProfileVCProtocol: NSObject {
    func refreshProfileData(data:UserProfileModel)
    func pushMailVC(mail: MFMailComposeViewController)
}

class ProfileVC: BaseVC {
    
    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var profileTableView: UITableView!
    var image: UIImage?
    var earliestTime=Date()
    var latestTime=Date()
    fileprivate var viewModel: ProfileVCController = ProfileVCController()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        viewModel.delegate = self
        setupTableView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        viewModel.getUserProfile()
    }
    
    
    private func setupTabBar(){
        if #available(iOS 15.0, *) {
#if swift(>=5.5)
            let appearance = UITabBarAppearance()
            appearance.backgroundColor = .white
            self.tabBarController?.tabBar.scrollEdgeAppearance = appearance
            self.tabBarItem.scrollEdgeAppearance = appearance
#endif
        } else {
            // Fallback on earlier versions
        }
    }
    
    private func setupTableView() {
        profileTableView.dataSource = self
        profileTableView.delegate = self
        profileTableView.registerCell(with: ProfileCell.self)
        profileTableView.registerCell(with: ProfileOptionCell.self)
    }
}

extension ProfileVC: UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.cellArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let type = viewModel.cellArray[indexPath.row]
        let title = self.viewModel.getTitleForCell(with: type)
        
        switch type{
        case .userInfo:
            let cell = tableView.dequeueCell(with: ProfileCell.self)
            cell.didTap = { [weak self] in
                guard let _self = self else { return }
                _self.checkGalleryPermissions()
            }
            cell.populateData(selectedImage: image, isUploading: viewModel.isImageUploading)
            return cell
        default:
            let cell = tableView.dequeueCell(with: ProfileOptionCell.self)
            cell.populateData(indexPath: indexPath,isOn: UserModel.main.isAlarmPopUp,title:title)
            return cell
            
        }
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        var destinationVC: UIViewController?
        let type = viewModel.cellArray[indexPath.row]
        switch type{
        case .userInfo:
            break
        case .accountInfo:
            destinationVC = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
            
        case .aboutMe:
            destinationVC = AboutMeVC.instantiate(fromAppStoryboard: .Profile)
            
        case .subscription:
            destinationVC = SubscriptionVC.instantiate(fromAppStoryboard: .Subscription)
            (destinationVC as? SubscriptionVC)?.currentScreen = .myProfile
            
        case .notification:
            destinationVC = NotificationSettingViewController.instantiate(fromAppStoryboard: .ProfileSetting)
            
        case .myPuurHours:
            let vc = MyPuurHoursVC.instantiate(fromAppStoryboard: .Profile)
            vc.puurHoursEarliestTime = earliestTime
            vc.puurHoursLatestTime = latestTime
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
            break
            
        case .blocking:
            let vc = BlockUsersVC.instantiate(fromAppStoryboard: .Profile)
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
            
        case .giveUsFeedBack:
            if MFMailComposeViewController.canSendMail() {
                viewModel.composeMail()
            }else {
                CommonFunctions.showToastWithMessage(LocalizedString.notConfiguredMail.localized)
            }
            break
            
        case .faqs, .termsOfUse,.privacyPolicy:
            destinationVC = WebViewVC.instantiate(fromAppStoryboard: .Profile)
            (destinationVC as? WebViewVC)?.webViewType = type == .faqs ? .faq : type == .termsOfUse ? .terms : .privacyPolicy
            
        case .deleteMyAccount:
            AnalyticsManager.shared.trackEvent(name: "Delete Account", parameters: [
                "Userid": UserModel.main.uid,
                "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
            ])
            viewModel.DeleteAccount()
            
        case .logout:
            AnalyticsManager.shared.trackEvent(name: "Logout Account", parameters: [
                "Userid": UserModel.main.uid,
                "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
            ])
            viewModel.logoutUser()
            return
            
        case .version:
            return
        }
        
        if let destVC = destinationVC {
            destVC.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(destVC, animated: true)
        }
    }
}

//MARK:- ImageUploadProtocol ========================================
extension ProfileVC: ProfileVCProtocol {
    
    
    func pushMailVC(mail: MFMailComposeViewController) {
        mail.mailComposeDelegate = self
        self.present(mail, animated: true, completion: nil)
    }
    
    
    func refreshProfileData(data: UserProfileModel) {
        earliestTime = data.earliestPuurTime1 ?? Date()
        latestTime = data.latestPuurTime1 ??  Date()
        profileTableView.reloadData()
    }
    
}

extension ProfileVC {
    private func checkGalleryPermissions() {
        let imagePickerController = UIImagePickerController()
        imagePickerController.delegate = self as UIImagePickerControllerDelegate & UINavigationControllerDelegate
        imagePickerController.sourceType = .photoLibrary
        self.present(imagePickerController, animated: true, completion: nil)
    }
}

extension ProfileVC: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let selectedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            // Below we are showing cropper ....
            self.image = selectedImage
            //let cropController = CropViewController(croppingStyle: .circular, image: selectedImage)
            let cropController = CropViewController(croppingStyle: .default, image: selectedImage)
            //cropController.modalPresentationStyle = .fullScreen
            cropController.delegate = self
            if picker.sourceType == .camera {
                picker.dismiss(animated: true, completion: {
                    self.present(cropController, animated: true, completion: nil)
                })
            } else {
                picker.pushViewController(cropController, animated: true)
            }
        } else {
            picker.dismiss(animated: true, completion: nil)
        }
    }
    
    private func uploadImage() {
        if let selectedImage = image {
            viewModel.uploadImage(image: selectedImage)
        }
    }
}

//MARK:- CropViewControllerDelegate... Used for cropped image delegates
extension ProfileVC: CropViewControllerDelegate {
    
    public func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        updateImageViewWithImage(image, fromCropViewController: cropViewController)
    }
    
    public func cropViewController(_ cropViewController: CropViewController, didCropToCircularImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        
        updateImageViewWithImage(image, fromCropViewController: cropViewController)
    }
    
    public func updateImageViewWithImage(_ image: UIImage, fromCropViewController cropViewController: CropViewController) {
        self.image = image
        cropViewController.dismiss(animated: true) { [weak self] in
            self?.uploadImage()
        }
    }
    
}

extension ProfileVC: MFMailComposeViewControllerDelegate {
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        switch result {
        case .sent, .saved, .cancelled, .failed:
            controller.dismiss(animated: true, completion: nil)
            break
        default:
            break
        }
        controller.dismiss(animated: true, completion: nil)
    }
}
