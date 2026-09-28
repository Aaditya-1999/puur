//
//  UIViewControllerExtension.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import UIKit
import PhotosUI
import AVFoundation
import Photos
import FBSDKShareKit
import NVActivityIndicatorView
import UniformTypeIdentifiers

// UIViewController extension
extension UIViewController {

    //UIViewController extension for Image picker
    typealias ImagePickerDelegateController = (UIViewController & UIImagePickerControllerDelegate & UINavigationControllerDelegate)

    func captureImage(delegate controller: ImagePickerDelegateController,
                      photoGallery: Bool = true,
                      camera: Bool = true,
                      removeImage: Bool = false,
                      mediaType: [String] = [UTType.image.identifier], removeImageBlock: (() -> Void)? = nil) {


        if photoGallery {
            self.checkAndOpenLibrary(delegate: controller, mediaType: mediaType)
        }
        if camera {
            self.checkAndOpenCamera(delegate: controller, mediaType: mediaType)
        }
        if removeImage {
            let chooseOptionText =  LocalizedString.chooseOptions.localized
            let alertController = UIAlertController(title: chooseOptionText, message: nil, preferredStyle: .actionSheet)
            let chooseFromGalleryText =  LocalizedString.removePhoto.localized
            let alertActionGallery = UIAlertAction(title: chooseFromGalleryText, style: .default) { _ in

                if let handler = removeImageBlock {
                    handler()
                }
            }
            alertController.addAction(alertActionGallery)
            let cancelText =  LocalizedString.cancel.localized
            let alertActionCancel = UIAlertAction(title: cancelText, style: .cancel) { _ in
            }
            alertController.addAction(alertActionCancel)
            DispatchQueue.main.async {
                controller.present(alertController, animated: true, completion: nil)
            }
            
        }
    }

    func checkAndOpenCamera(delegate controller: ImagePickerDelegateController, mediaType: [String] = [UTType.image.identifier]) {

        let authStatus = AVCaptureDevice.authorizationStatus(for: AVMediaType.video)
        switch authStatus {

        case .authorized:

            let imagePicker = UIImagePickerController()
            imagePicker.delegate = controller
            imagePicker.mediaTypes = mediaType
            imagePicker.videoMaximumDuration = 60
            
            let sourceType = UIImagePickerController.SourceType.camera
            if UIImagePickerController.isSourceTypeAvailable(sourceType) {

                imagePicker.sourceType = sourceType
                imagePicker.allowsEditing = false

                if imagePicker.sourceType == .camera {
                    imagePicker.showsCameraControls = true
                }
                DispatchQueue.main.async {
                    controller.present(imagePicker, animated: true, completion: nil)
                }
            } else {

                let cameraNotAvailableText = LocalizedString.cameraNotAvailable.localized
                self.showAlert(title: "Error", msg: cameraNotAvailableText)
            }

        case .notDetermined:
            let group = DispatchGroup()
            group.enter()
            AVCaptureDevice.requestAccess(for: AVMediaType.video, completionHandler: { granted in

                if granted {

                    DispatchQueue.main.async {
                        let imagePicker = UIImagePickerController()
                        imagePicker.delegate = controller
                        imagePicker.mediaTypes = mediaType
                        imagePicker.videoMaximumDuration = 60

                        let sourceType = UIImagePickerController.SourceType.camera
                        if UIImagePickerController.isSourceTypeAvailable(sourceType) {

                            imagePicker.sourceType = sourceType
                            if imagePicker.sourceType == .camera {
                                imagePicker.allowsEditing = false
                                imagePicker.showsCameraControls = true
                            }
                            DispatchQueue.main.async {
                                controller.present(imagePicker, animated: true, completion: nil)
                            }
                        } else {
                            let cameraNotAvailableText = LocalizedString.cameraNotAvailable.localized
                            self.showAlert(title: "Error", msg: cameraNotAvailableText)
                        }
                    }
                }
                group.leave()
            })
            group.wait()
        case .restricted:
            alertPromptToAllowCameraAccessViaSetting(LocalizedString.restrictedFromUsingCamera.localized)
        case .denied:
            alertPromptToAllowCameraAccessViaSetting(LocalizedString.changePrivacySettingAndAllowAccessToCamera.localized)
        @unknown default:
            fatalError("invalid state")
        }
    }
    private func showImagePicker(delegate controller: ImagePickerDelegateController, mediaType: [String] = [UTType.image.identifier]) {
        DispatchQueue.main.async {
            let imagePicker = UIImagePickerController()
            imagePicker.delegate = controller
            imagePicker.mediaTypes = mediaType
            let sourceType = UIImagePickerController.SourceType.photoLibrary
            imagePicker.sourceType = sourceType
            imagePicker.allowsEditing = false
            imagePicker.videoMaximumDuration = 15
            controller.present(imagePicker, animated: true, completion: nil)
        }
    }
    
    func checkAndOpenLibrary(delegate controller: ImagePickerDelegateController, mediaType: [String] = [UTType.image.identifier]) {

        let authStatus = PHPhotoLibrary.authorizationStatus()
        switch authStatus {

        case .notDetermined:
            PHPhotoLibrary.requestAuthorization { [weak self](status) in
//                if status == .authorized {
//                    self?.showImagePicker(delegate: controller, mediaType: mediaType)
//                }
//                    if #available(iOS 14, *) {
//                        if status == .limited {
//                            self?.showImagePicker(delegate: controller, mediaType: mediaType)
//                        }
//                    }
                self?.showImagePicker(delegate: controller, mediaType: mediaType)
            }
        case .restricted:
            alertPromptToAllowCameraAccessViaSetting(LocalizedString.restrictedFromUsingLibrary.localized)

        case .denied:
            if #available(iOS 10.0, *) {
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!, options: [:], completionHandler: nil)
            } else {
                // Fallback on earlier versions
                UIApplication.shared.openURL(URL(string: UIApplication.openSettingsURLString)!)
            }
           // alertPromptToAllowCameraAccessViaSetting(LocalizedString.changePrivacySettingAndAllowAccessToLibrary.localized)

        case .authorized, .limited:
            showImagePicker(delegate: controller, mediaType: mediaType)
            
         @unknown default:
            fatalError("invalid state")
        }
    }

    func alertPromptToAllowCameraAccessViaSetting(_ message: String) {
        DispatchQueue.main.async {
            let alertText = LocalizedString.alert.localized
            let cancelText = LocalizedString.cancel.localized
            let settingsText = LocalizedString.settings.localized

            let alert = UIAlertController(title: alertText, message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: settingsText, style: .default, handler: { (_) in

                if #available(iOS 10.0, *) {
                    UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!, options: [:], completionHandler: nil)
                } else {
                    // Fallback on earlier versions
                    UIApplication.shared.openURL(URL(string: UIApplication.openSettingsURLString)!)
                }
                alert.dismiss(animated: true, completion: nil)
            }))
            alert.addAction(UIAlertAction(title: cancelText, style: .cancel, handler: nil))
            self.dismiss(animated: true) {
                AppDelegate.shared.window?.rootViewController?.present(alert, animated: true, completion: nil)
            }
        }
    }

    ///Adds Child View Controller to Parent View Controller
    func add(childViewController: UIViewController) {

        self.addChild(childViewController)
        childViewController.view.frame = self.view.bounds
        self.view.addSubview(childViewController.view)
        childViewController.didMove(toParent: self)
    }

    ///Removes Child View Controller From Parent View Controller
    var removeFromParent: Void {

        self.willMove(toParent: nil)
        self.view.removeFromSuperview()
        self.removeFromParent()
    }

    ///Updates navigation bar according to given values
    func updateNavigationBar(withTitle title: String? = nil, leftButton: [UIBarButtonItem]? = nil, rightButtons: [UIBarButtonItem]? = nil, tintColor: UIColor? = nil, barTintColor: UIColor? = nil, titleTextAttributes: [NSAttributedString.Key: Any]? = nil) {
        self.navigationController?.isNavigationBarHidden = false
        if let tColor = barTintColor {
            self.navigationController?.navigationBar.barTintColor = tColor
        }
        if let tColor = tintColor {
            self.navigationController?.navigationBar.tintColor = tColor
        }
        if let button = leftButton {
            self.navigationItem.leftBarButtonItems = button
        }
        if let rightBtns = rightButtons {
            self.navigationItem.rightBarButtonItems = rightBtns
        }
        if let ttle = title {
            self.title = ttle
        }
        if let ttleTextAttributes = titleTextAttributes {
            self.navigationController?.navigationBar.titleTextAttributes =   ttleTextAttributes
        }
    } 
    ///Not using static as it won't be possible to override to provide custom storyboardID then
    class var storyboardID: String {

        return "\(self)"
    }

    //function to pop the target from navigation Stack
    @objc func pop(animated: Bool = true) {//handle crash
        DispatchQueue.main.async {
            if self.navigationController?.popViewController(animated: true) == nil {
                // means current view controller is root view... so popping user to initial VC ...
                AppDelegate.shared.resetRootViewController()
            }
        }
    }

    func popToSpecificViewController(atIndex index: Int, animated: Bool = true) {

        if let navVc = self.navigationController, navVc.viewControllers.count > index {

            _ = self.navigationController?.popToViewController(navVc.viewControllers[index], animated: animated)
        }
    }

    func showAlert( title: String = "", msg: String, _ completion: (() -> Void)? = nil) {

        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
        let okAction = UIAlertAction(title: LocalizedString.ok.localized, style: UIAlertAction.Style.default) { (_: UIAlertAction) -> Void in

            alertViewController.dismiss(animated: true, completion: nil)
            completion?()
        }

        alertViewController.addAction(okAction)

        self.present(alertViewController, animated: true, completion: nil)

    }
    
    func showNameAlert( title: String = "", msg: String,_ completion: (() -> Void)? = nil) {
        let alertViewController = UIAlertController(
            title: title,
            message: msg,
            preferredStyle: .alert
        )

        let okAction = UIAlertAction(
            title: LocalizedString.ok.localized,
            style: .default
        ) { _ in
            alertViewController.dismiss(animated: true) {
                completion?()
            }
        }

        alertViewController.addAction(okAction)
        self.present(alertViewController, animated: true)
    }

    
    func showAlertWithCancel(title: String = "", msg: String, completion: ((_ index: Int) -> Void)? = nil) {
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
        let okAction = UIAlertAction(title: LocalizedString.yes.localized, style: UIAlertAction.Style.default) { (_: UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
            completion?(1)
        }
        let noAction = UIAlertAction(title: LocalizedString.no.localized, style: UIAlertAction.Style.default) { (_: UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
            completion?(0)
        }
        alertViewController.addAction(okAction)
        alertViewController.addAction(noAction)
        self.present(alertViewController, animated: true, completion: nil)

    }
    
    func showDeleteAlertWithCancel(title: String = "", msg: String, completion: ((_ index: Int) -> Void)? = nil) {
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
        let okAction = UIAlertAction(title: "Delete", style: UIAlertAction.Style.destructive) { (_: UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
            completion?(1)
        }
        let noAction = UIAlertAction(title: "Cancel", style: .cancel) { (_: UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
            completion?(0)
        }
        alertViewController.addAction(noAction)
        alertViewController.addAction(okAction)
        self.present(alertViewController, animated: true, completion: nil)

    }

    func showAlertWithBlock(title: String = "", msg: String, completion: ((_ index: Int) -> Void)? = nil) {
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
        let okAction = UIAlertAction(title: "Block", style: UIAlertAction.Style.destructive) { (_: UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
            completion?(1)
        }
        let noAction = UIAlertAction(title: LocalizedString.cancel.localized, style: UIAlertAction.Style.default) { (_: UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
            completion?(0)
        }
        alertViewController.addAction(noAction)
        alertViewController.addAction(okAction)

        self.present(alertViewController, animated: true, completion: nil)

    }
    
    func showAlertWithUnBlock(title: String = "", msg: String, completion: ((_ index: Int) -> Void)? = nil) {
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
      
        let okAction = UIAlertAction(title: "Unblock", style: UIAlertAction.Style.default) { (_: UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
            completion?(1)
        }
        let noAction = UIAlertAction(title: LocalizedString.cancel.localized, style: UIAlertAction.Style.cancel) { (_: UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
            completion?(0)
        }
        alertViewController.addAction(noAction)
        alertViewController.addAction(okAction)
        alertViewController.preferredAction = okAction
        self.present(alertViewController, animated: true, completion: nil)

    }
    
    
    /// Start Loader

    
    
    func showChatAlerts( title : String = "",
                    msg : String,
                    cancelTitle : String = LocalizedString.cancel.localized,
                    actionTitle : String = LocalizedString.ok.localized,
                  
                    rightActionStyle: UIAlertAction.Style = .default,
                    leftActionStyle: UIAlertAction.Style = .cancel,
                    
                    actioncompletion : (() -> Void)?,
                    cancelcompletion : (() -> Void)?) {
        
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
     
        let okAction = UIAlertAction(title: actionTitle, style: rightActionStyle) { (action : UIAlertAction) -> Void in
            actioncompletion?()
            alertViewController.dismiss(animated: true, completion: nil)
        }
        
        let cancelAction = UIAlertAction(title: cancelTitle, style: leftActionStyle) { (action : UIAlertAction) -> Void in
            cancelcompletion?()
            alertViewController.dismiss(animated: true, completion: nil)
        }
        
        
        alertViewController.addAction(okAction)
        alertViewController.addAction(cancelAction)

        
        self.present(alertViewController, animated: true, completion: nil)
        
    }
    
    func showAlert( title : String = "",
                    msg : String,
                    cancelTitle : String = LocalizedString.cancel.localized,
                    actionTitle : String = LocalizedString.ok.localized,
                   
                    rightActionStyle: UIAlertAction.Style = .cancel,
                    leftActionStyle: UIAlertAction.Style = .default,
                    
                    actioncompletion : (() -> Void)?,
                    cancelcompletion : (() -> Void)?) {
        
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)

        let okAction = UIAlertAction(title: actionTitle, style: rightActionStyle) { (action : UIAlertAction) -> Void in
            actioncompletion?()
            alertViewController.dismiss(animated: true, completion: nil)
        }
        
        let cancelAction = UIAlertAction(title: cancelTitle, style: leftActionStyle) { (action : UIAlertAction) -> Void in
            cancelcompletion?()
            alertViewController.dismiss(animated: true, completion: nil)
        }
        
        alertViewController.addAction(okAction)
        alertViewController.addAction(cancelAction)


        
        self.present(alertViewController, animated: true, completion: nil)
        
    }
    
    func showDiscardAlert( title : String = "",
                    msg : String,
                    cancelTitle : String = "Keep Editing",
                    actionTitle : String = "Discard Post",
                    rightActionStyle: UIAlertAction.Style = .destructive,
                    leftActionStyle: UIAlertAction.Style = .cancel,
                    
                    actioncompletion : (() -> Void)?,
                    cancelcompletion : (() -> Void)?) {
        
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
        let okAction = UIAlertAction(title: actionTitle, style: rightActionStyle) { (action : UIAlertAction) -> Void in
            actioncompletion?()
            alertViewController.dismiss(animated: true, completion: nil)
        }
        
        let cancelAction = UIAlertAction(title: cancelTitle, style: leftActionStyle) { (action : UIAlertAction) -> Void in
            cancelcompletion?()
            alertViewController.dismiss(animated: true, completion: nil)
        }
        
        alertViewController.addAction(okAction)
        alertViewController.addAction(cancelAction)


        self.present(alertViewController, animated: true, completion: nil)
        
    }
    
    func shareLink(description: String, stringURL: String, image: UIImage? = nil) {
        // Setting description
        let firstActivityItem = description
        
        // Setting url
        let secondActivityItem: URL = URL(string: stringURL)!
        
        
        var activityItems: [Any] = [firstActivityItem, secondActivityItem]
        
        if image != nil {
            // If want to use an image
            activityItems.append(image!)
        }
        
        let activityViewController : UIActivityViewController = UIActivityViewController(
            activityItems: activityItems, applicationActivities: nil)
        
        // This lines is for the popover you need to show in iPad
//        activityViewController.popoverPresentationController?.sourceView = (sender as! UIButton)
        
        // This line remove the arrow of the popover to show in iPad
//        activityViewController.popoverPresentationController?.permittedArrowDirections = UIPopoverArrowDirection.down
//        activityViewController.popoverPresentationController?.sourceRect = CGRect(x: 150, y: 150, width: 0, height: 0)
        
        // Pre-configuring activity items
        activityViewController.activityItemsConfiguration = [
            UIActivity.ActivityType.message
        ] as? UIActivityItemsConfigurationReading
        
        // Anything you want to exclude
        activityViewController.excludedActivityTypes = [
            UIActivity.ActivityType.postToWeibo,
            UIActivity.ActivityType.print,
            UIActivity.ActivityType.assignToContact,
            UIActivity.ActivityType.saveToCameraRoll,
            UIActivity.ActivityType.addToReadingList,
            UIActivity.ActivityType.postToFlickr,
            UIActivity.ActivityType.postToVimeo,
            UIActivity.ActivityType.postToTencentWeibo,
            UIActivity.ActivityType.postToFacebook
        ]
        
        activityViewController.isModalInPresentation = true
        self.present(activityViewController, animated: true, completion: nil)
    }
    
}

//MARK:- This protocol basically handles FB sharing callbacks
protocol FBSharingCompletionProtocol: NSObject {
    func didCompleteWithResults(result: [String:Any])
    func didFailWithError(error: Error)
}


final class SocialMediaSharingManager: NSObject {
   
   weak var completionHandler: FBSharingCompletionProtocol?
   
   func checkIfFacebookAppInstalled() -> Bool {
      let facebookAppUrl = URL(string: "fb://")!
      return UIApplication.shared.canOpenURL(facebookAppUrl)
   }
   
   private func checkIfFacebookMessengerAppInstalled() -> Bool {
      let facebookMessengerAppUrl = URL(string: "fb-messenger://")!
      return UIApplication.shared.canOpenURL(facebookMessengerAppUrl)
   }
    
    func shareContent(on viewController: UIViewController, type: String, content: Any, url: URL? = nil,description:String="") {
        var shareContent: SharingContent?

        if type == "image" {
            // Share Image
            guard let image = content as? UIImage else { return }
            let photo = SharePhoto(image: image, userGenerated: true)
            let photoContent = SharePhotoContent()
            photoContent.photos = [photo]
            photoContent.hashtag = Hashtag("#PUUR")
            shareContent = photoContent

        } else if type == "video" {
            // Share Video
            guard let videoURL = content as? URL else { return }
            let video = ShareVideo(videoURL: videoURL)
            let videoContent = ShareVideoContent()
            videoContent.video = video
            
            videoContent.hashtag = Hashtag("#PUUR")
            shareContent = videoContent

        } else if type == "link" {
            // Share Link
            guard let linkURL = url else { return }
            let linkContent = ShareLinkContent()
            linkContent.contentURL = linkURL
            linkContent.hashtag = Hashtag("#PUUR")
            linkContent.quote = description
            shareContent = linkContent
        }

        // Show the Share Dialog
        if let contentToShare = shareContent {
            let shareDialog = ShareDialog(fromViewController: viewController, content: contentToShare, delegate: self)
            shareDialog.mode = .automatic
            shareDialog.show()
        }
    }
   
   private func getLinkSharingContent(description: String, objUUID: String, shareType: DeepLinkType) -> SharingContent {
      let shareLinkContent = ShareLinkContent()
      
      var urlComponent = URLComponents(string: shareType.getURLString)
      let queryItem = URLQueryItem(name: ApiKey.postId, value: objUUID)
      urlComponent?.queryItems = [queryItem]
      shareLinkContent.contentURL = URL(string: "https://apps.apple.com/app/id1541202317")!
       //urlComponent?.url ?? URL(string: "https://www.google.com")!
      // Optional:
      shareLinkContent.hashtag = Hashtag("#PUUR")
      shareLinkContent.quote = description
      
      return shareLinkContent
   }
   
   //
   /// Share the content (photo) as a dialog with News Feed / Story
   /// - Parameters:
   ///   - viewController: View in which it is going to present...
   ///   - description: Description of content, post desc can be given here...
   ///   - objUUID: UUID of post can be given here...
   func presentFBShareController(on viewController: UIViewController, description: String, objUUID: String, shareType: DeepLinkType = .postShare) {
       DispatchQueue.main.async {
           let shareDial = ShareDialog()
           shareDial.fromViewController = viewController
           shareDial.shareContent = self.getLinkSharingContent(description: description, objUUID: objUUID, shareType: shareType)
           shareDial.delegate = self
           shareDial.mode = .automatic
           shareDial.show()
           self.completionHandler = viewController as? FBSharingCompletionProtocol
       }
   }
}


//MARK:- SharingDelegate .. gives callback of Facebook share
extension SocialMediaSharingManager: SharingDelegate {
    
    func sharer(_ sharer: Sharing, didCompleteWithResults results: [String : Any]) {
        completionHandler?.didCompleteWithResults(result: results)
    }
    
    func sharer(_ sharer: Sharing, didFailWithError error: Error) {
        completionHandler?.didFailWithError(error: error)
    }
    
    func sharerDidCancel(_ sharer: Sharing) {}
    
}
extension UIViewController: NVActivityIndicatorViewable {
    func startNYLoader(message:String="",backgroundColor:UIColor=UIColor.clear) {
        startAnimating(CGSize(width: 60, height: 35),message: message,
                        type: NVActivityIndicatorType.ballPulseSync,
                       color: AppColors.pureBlack,
                       backgroundColor: UIColor.clear)
    }
    
    func stopAnimating(_ fadeOutAnimation: FadeOutAnimation? = NVActivityIndicatorView.DEFAULT_FADE_OUT_ANIMATION) {
        NVActivityIndicatorPresenter.sharedInstance.stopAnimating(fadeOutAnimation)
    }
}


 class FacebookVideoShare: NSObject {
    
    // Singleton pattern to prevent deallocation
    static let shared = FacebookVideoShare()
    
    private override init() {
        super.init()
    }
    
    // MARK: - Method 1: Share Video with Custom Thumbnail using SharePhotoContent
    func shareVideoWithThumbnail(videoURL: URL, thumbnailImage: UIImage, description: String, viewController: UIViewController) {
        // Create photo content for the thumbnail
        // Add video URL in the description/caption
        let fullDescription = "\(description)\n\nWatch the full video: \(videoURL.absoluteString)"

        let photo = SharePhoto()
        photo.image = thumbnailImage
        photo.isUserGenerated = true
        photo.caption = fullDescription
        
        let photoContent = SharePhotoContent()
        photoContent.photos = [photo]
        photoContent.hashtag = Hashtag("#PUUR")
        
        
        // Note: SharePhotoContent doesn't support contentDescription,
        // the description will need to be added manually by the user
        
        let shareDialog = ShareDialog(fromViewController: viewController, content: photoContent, delegate: self)
        shareDialog.mode = .automatic
        shareDialog.show()
    }
    
    // MARK: - Method 2: Enhanced Link Share with Pre-processing
    func shareVideoLinkWithThumbnail(url: URL?, description: String, thumbnailURL: URL?, viewController: UIViewController) {
        guard let linkURL = url else { return }
        
        let linkContent = ShareLinkContent()
        linkContent.contentURL = linkURL
        linkContent.hashtag = Hashtag("#PUUR")
        linkContent.quote = description
        
        // If you have a thumbnail URL, you can try adding it to quote instead
        if let thumbURL = thumbnailURL {
            let enhancedDescription = "\(description)\n\nThumbnail: \(thumbURL.absoluteString)"
            linkContent.quote = enhancedDescription
        } else {
            linkContent.quote = description
        }
        
        // Force Facebook to scrape the URL first
        self.debugFacebookScraping(url: linkURL) { [weak self] in
            DispatchQueue.main.async {
                let shareDialog = ShareDialog(fromViewController: viewController, content: linkContent, delegate: self)
                shareDialog.mode = .automatic
                shareDialog.show()
            }
        }
    }
    
    // MARK: - Method 3: Share Video File Directly (if you have local video)
    func shareLocalVideo(videoURL: URL, description: String, viewController: UIViewController) {
        let video = ShareVideo()
        video.videoURL = videoURL
        
        let videoContent = ShareVideoContent()
        videoContent.video = video
        videoContent.hashtag = Hashtag("#PUUR")
        // Note: Use quote property instead of contentDescription for ShareVideoContent
        
        let shareDialog = ShareDialog(fromViewController: viewController, content: videoContent, delegate: self)
        shareDialog.mode = .automatic
        shareDialog.show()
    }
    
    // MARK: - Method 4: Create a Landing Page URL with Open Graph Tags
    func shareWithLandingPage(originalVideoURL: URL, thumbnailURL: URL, title: String, description: String, viewController: UIViewController) {
        // You need to create a landing page on your server with these Open Graph tags:
        /*
         <meta property="og:url" content="YOUR_LANDING_PAGE_URL" />
         <meta property="og:type" content="video" />
         <meta property="og:title" content="YOUR_VIDEO_TITLE" />
         <meta property="og:description" content="YOUR_VIDEO_DESCRIPTION" />
         <meta property="og:image" content="YOUR_THUMBNAIL_URL" />
         <meta property="og:video" content="YOUR_ACTUAL_VIDEO_URL" />
         <meta property="og:video:secure_url" content="YOUR_ACTUAL_VIDEO_URL" />
         <meta property="og:video:type" content="video/mp4" />
         <meta property="og:video:width" content="1280" />
         <meta property="og:video:height" content="720" />
         */
        
        // Create your landing page URL with parameters
        var components = URLComponents(string: "https://yourwebsite.com/video-landing")
        components?.queryItems = [
            URLQueryItem(name: "video", value: originalVideoURL.absoluteString),
            URLQueryItem(name: "thumb", value: thumbnailURL.absoluteString),
            URLQueryItem(name: "title", value: title),
            URLQueryItem(name: "desc", value: description)
        ]
        
        guard let landingPageURL = components?.url else { return }
        
        let linkContent = ShareLinkContent()
        linkContent.contentURL = landingPageURL
        linkContent.hashtag = Hashtag("#PUUR")
        linkContent.quote = description
        
        let shareDialog = ShareDialog(fromViewController: viewController, content: linkContent, delegate: self)
        shareDialog.mode = .automatic
        shareDialog.show()
    }
    
    // MARK: - Helper Methods
    
    // Force Facebook to scrape the URL for Open Graph data
    private func debugFacebookScraping(url: URL, completion: @escaping () -> Void) {
        let debugURL = "https://developers.facebook.com/tools/debug/sharing/?q=\(url.absoluteString.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")"
        
        // You can also use Facebook's Graph API to refresh the scrape cache
        let graphURL = URL(string: "https://graph.facebook.com/?id=\(url.absoluteString)&scrape=true")
        
        if let graphURL = graphURL {
            URLSession.shared.dataTask(with: graphURL) { _, _, _ in
                completion()
            }.resume()
        } else {
            completion()
        }
    }
    
    // Generate thumbnail from video URL (Enhanced for cloud videos)
    func generateThumbnail(from videoURL: URL, completion: @escaping (UIImage?) -> Void) {
        print("Attempting to generate thumbnail from: \(videoURL)")
        
        DispatchQueue.global(qos: .background).async {
            let asset = AVAsset(url: videoURL)
            
            // First check if the asset is valid
            asset.loadValuesAsynchronously(forKeys: ["duration", "tracks"]) {
                var error: NSError?
                let status = asset.statusOfValue(forKey: "duration", error: &error)
                
                DispatchQueue.global(qos: .background).async {
                    guard status == .loaded else {
                        print("Failed to load video asset: \(error?.localizedDescription ?? "Unknown error")")
                        DispatchQueue.main.async {
                            completion(nil)
                        }
                        return
                    }
                    
                    let imageGenerator = AVAssetImageGenerator(asset: asset)
                    imageGenerator.appliesPreferredTrackTransform = true
                    imageGenerator.requestedTimeToleranceBefore = CMTime.zero
                    imageGenerator.requestedTimeToleranceAfter = CMTime.zero
                    
                    // Try multiple time points
                    let times = [
                        CMTime(seconds: 1, preferredTimescale: 600),
                        CMTime(seconds: 0.5, preferredTimescale: 600),
                        CMTime(seconds: 2, preferredTimescale: 600)
                    ]
                    
                    for time in times {
                        do {
                            let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                            let thumbnail = UIImage(cgImage: cgImage)
                            print("Successfully generated thumbnail")
                            DispatchQueue.main.async {
                                completion(thumbnail)
                            }
                            return
                        } catch {
                            print("Failed to generate thumbnail at time \(time): \(error.localizedDescription)")
                            continue
                        }
                    }
                    
                    // If all attempts failed
                    print("All thumbnail generation attempts failed")
                    DispatchQueue.main.async {
                        completion(nil)
                    }
                }
            }
        }
    }
    
    // MARK: - Usage Example with fallback options
    func shareVideo(videoURL: URL, viewController: UIViewController, thumbnailImage: UIImage? = nil) {
        
        // If you already have a thumbnail image, use it directly
        if let thumbnail = thumbnailImage {
            self.shareVideoWithThumbnail(
                videoURL: videoURL,
                thumbnailImage: thumbnail,
                description: "Check out this amazing video!",
                viewController: viewController
            )
            return
        }
        
        // Try to generate thumbnail
        generateThumbnail(from: videoURL) { [weak self] thumbnail in
            guard let self = self else { return }
            
            if let thumbnail = thumbnail {
                print("Using generated thumbnail")
                self.shareVideoWithThumbnail(
                    videoURL: videoURL,
                    thumbnailImage: thumbnail,
                    description: "Check out this amazing video!",
                    viewController: viewController
                )
            } else {
                print("Thumbnail generation failed, using link share as fallback")
                // Fallback to link sharing without thumbnail
                self.shareVideoLinkWithThumbnail(
                    url: videoURL,
                    description: "Check out this amazing video!",
                    thumbnailURL: nil,
                    viewController: viewController
                )
            }
        }
    }
    
    // Alternative method: Share with placeholder thumbnail
    func shareVideoWithPlaceholder(videoURL: URL, viewController: UIViewController) {
        // Create a simple placeholder thumbnail
        let placeholderImage = createPlaceholderThumbnail()
        
        shareVideoWithThumbnail(
            videoURL: videoURL,
            thumbnailImage: placeholderImage,
            description: "Check out this amazing video!",
            viewController: viewController
        )
    }
    
    // Create a simple placeholder thumbnail
    private func createPlaceholderThumbnail() -> UIImage {
        let size = CGSize(width: 300, height: 200)
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        
        // Draw background
        UIColor.systemBlue.setFill()
        UIRectFill(CGRect(origin: .zero, size: size))
        
        // Draw play button
        let playButtonSize: CGFloat = 60
        let playButtonRect = CGRect(
            x: (size.width - playButtonSize) / 2,
            y: (size.height - playButtonSize) / 2,
            width: playButtonSize,
            height: playButtonSize
        )
        
        UIColor.white.setFill()
        let playPath = UIBezierPath()
        playPath.move(to: CGPoint(x: playButtonRect.minX + 20, y: playButtonRect.minY + 10))
        playPath.addLine(to: CGPoint(x: playButtonRect.minX + 20, y: playButtonRect.maxY - 10))
        playPath.addLine(to: CGPoint(x: playButtonRect.maxX - 10, y: playButtonRect.midY))
        playPath.close()
        playPath.fill()
        
        let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
        UIGraphicsEndImageContext()
        
        return image
    }
}

// MARK: - ShareDelegate Extension
extension FacebookVideoShare: SharingDelegate {
    func sharer(_ sharer: Sharing, didCompleteWithResults results: [String : Any]) {
        print("Share completed successfully: \(results)")
    }
    
    func sharer(_ sharer: Sharing, didFailWithError error: Error) {
        print("Share failed with error: \(error.localizedDescription)")
    }
    
    func sharerDidCancel(_ sharer: Sharing) {
        print("Share was cancelled")
    }
}


