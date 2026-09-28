//
//  ProfilePictureVC.swift
//  Puur
//
//  Created by Admin on 11/11/20.
//

import UIKit
import Photos
protocol  ProfileUpdateProtocol: NSObject{
    
}

class ProfilePictureVC: BaseVC {
    
    //MARK:- VARIBLES
    //=================
    let imagePickerVC = UIImagePickerController()
    var isPicked: Bool = !UserModel.main.profilepic.isEmpty
    var viewModel = ProfileSettingVM.shared
    var isSettingStep2Completed = !UserModel.main.profilepic.isEmpty
    var isFromHome = false
    var isEmmaUser: Bool = false
    
    //MARK:- Outlets
    //================
    @IBOutlet weak var profileImage: UIImageView!
    
    @IBOutlet weak var profileLabel: UILabel!
    @IBOutlet weak var profilesubLAbel: UILabel!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var takeaPhoto: UIButton!
    @IBOutlet weak var nextBtnLabel: UIButton!
    @IBOutlet weak var libararyBtn: UIButton!
    
    //MARK:- View Life Cycle Methods
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        profileLabel.text  = "Upload a profile\npicture"
        profileLabel.numberOfLines = 2
        profilesubLAbel.font = AppFonts.SourceSansProSemiBold.withSize(12)
        profileLabel.font =
        AppFonts.PlayfairDisplay_Bold.withSize(30)
        profileImage.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: #imageLiteral(resourceName: "icProfile"))
        
        if UserModel.main.profilepic.isBlank{
            nextBtnLabel.isHidden = true
        }else{
            nextBtnLabel.isHidden = false
        }
        nextBtnLabel.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        takeaPhoto.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        libararyBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    

    
    //MARK:- IBActions
    //===================
    @IBAction func openGallery(_ sender: UIButton) {
        checkAndOpenLibrary(delegate: self)
    }
    
    @IBAction func openCamera(_ sender: Any) {
        checkAndOpenCamera(delegate: self)
    }
    
    
    @IBAction func nextTapped(_ sender: UIButton) {
        if isPicked {
            if isSettingStep2Completed {
                if UserModel.main.email.isEmpty {
                    let vc = ProfileSettingEmailVC.instantiate(fromAppStoryboard: .ProfileSetting)
                    vc.onboardingEmailFlow = false
                    vc.isFromHome = isFromHome
                    vc.isEmmaUser = isEmmaUser
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    if isFromHome{
                        ProfileSettingVM.shared.bookMultiplePUUR(showToast: false) { (status, msg,code) in
                            if status {
                                if UserModel.main.isFirstPuurScheduled{
//                                    let vc = AsapPopupVC.instantiate(fromAppStoryboard: .Community)
//                                    vc.type = .invite
                                    let vc = PuurConciergeVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                                    vc.isEmmaUser = self.isEmmaUser
                                    vc.currentScreenState = .asap
                                    self.navigationController?.pushViewController(vc, animated: true)
                                }else{
                                    UserModel.main.isFirstPuurScheduled = true
//                                    let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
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
                            if code == .noSlotAvailable && !ProfileSettingVM.shared.otherUSerID.isEmpty{
                                let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
                                vc.userId = ProfileSettingVM.shared.otherUSerID
                                vc.isFromError = true
                                vc.ErrorMsg = msg
                                self.navigationController?.pushViewController(vc, animated: true)
                                return
                            }
                            
                            if status {
                                UserModel.main.isFirstPuurScheduled = true
//                                let vc: BaseVC = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                let vc = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                vc.isEmma = self.isEmmaUser
                                self.navigationController?.pushViewController(vc, animated: true)
                            } else {
                                self.manageConflictwhileBooking(msg: msg)
                            }
                        }
                    }
                }
            }else {
                if profileImage.image == nil {
                    CommonFunctions.showToastWithMessage(LocalizedString.uploadPicture.localized)
                }else {
                    CommonFunctions.showToastWithMessage("Please wait profile is updating")
                }
            }
        } else {
            CommonFunctions.showToastWithMessage(LocalizedString.uploadPicture.localized)
        }
        
    }
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
}

//MARK:- Private Functions
//==========================
extension ProfilePictureVC {
    private func initialSetup() {
        profileImage.cornerRadius = profileImage.height / 2
    }
    
    private func checkCameraPermissions() {
        let imagePickerController = UIImagePickerController()
        imagePickerController.delegate = self as UIImagePickerControllerDelegate & UINavigationControllerDelegate
        if UIImagePickerController.isSourceTypeAvailable(.camera){
            imagePickerController.sourceType = .camera
            self.present(imagePickerController, animated: true, completion: nil)
        }
        else{
            let alert = UIAlertController(title: "Alert", message: "Camera not available", preferredStyle: .alert)
            let cancelAction = UIAlertAction(title: "Ok", style: .cancel, handler: nil)
            alert.addAction(cancelAction)
            self.present(alert, animated: true, completion: nil)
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


extension ProfilePictureVC: UIImagePickerControllerDelegate, UINavigationControllerDelegate {
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let selectedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            // Below we are showing cropper ....
            let cropController = CropViewController(croppingStyle: .default, image: selectedImage)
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
    
}

//MARK:- CropViewControllerDelegate... Used for cropped image delegates
extension ProfilePictureVC: CropViewControllerDelegate {
    
    public func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        updateImageViewWithImage(image, fromCropViewController: cropViewController)
    }
    
    public func cropViewController(_ cropViewController: CropViewController, didCropToCircularImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
        updateImageViewWithImage(image, fromCropViewController: cropViewController)
    }
    
    public func updateImageViewWithImage(_ image: UIImage, fromCropViewController cropViewController: CropViewController) {
        isPicked = true
        profileImage.image = image
        cropViewController.dismiss(animated: true) { [weak self] in
            self?.updateProfileData()
        }
    }
    
    private func updateProfileData() {
        if let image = profileImage.image {
            self.viewModel.uploadImage(image: image, completion: { [weak self](isCompleted) in
                self?.isSettingStep2Completed = isCompleted
                self?.nextBtnLabel.isHidden = false
            })
        }else {
            CommonFunctions.showToastWithMessage(LocalizedString.uploadPicture.localized)
        }
    }
}
