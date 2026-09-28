//
//  CreatePostViewController.swift
//  Puur
//
//  Created by Admin on 19/11/20.
//

import UIKit
import BSImagePicker
import Photos
import AVFoundation
import AVKit
import PhotosUI
import MobileCoreServices
import FBSDKShareKit
import GiphyUISDK

class CreatePostViewController: BaseVC {
    
    @IBOutlet weak var videoUploadProgressView: UIProgressView!
    @IBOutlet weak var photoAttachmentbutton: UIButton!
    @IBOutlet weak var videoAttachmentButton: UIButton!
    @IBOutlet weak var GifAttachmentButton: UIButton!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var headerView: UILabel!
    @IBOutlet weak var postBtn: UIButton!
    @IBOutlet weak var createPostTblView: UITableView!
    @IBOutlet weak var viewBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var tablelbottom: NSLayoutConstraint!
    @IBOutlet weak var loadingView: UIView!
    @IBOutlet weak var loaderOverlay: UIView!
    
   
    private var areVideoImporting = false
    private let maxImageCount = 10
    let viewModel = CreatePostViewModel()
    private  let settingsViewController = GIFSettingsViewController()
    var isFromCommentDetails = false
    private var GifCounts = 0
    private let gradient = CAGradientLayer()

    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetups()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        addKeyBoardObserver()
        if isFromCommentDetails{
            self.tabBarController?.tabBar.isHidden = true
        }
        
        // Clear clipboard when entering post screen to prevent cross-contamination of mention data
        // This ensures that mentions copied from comment screen don't affect post screen and vice versa
        UIPasteboard.general.string = ""
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeKeyboardObserver()
//        // Restore so tapping outside dismisses keyboard on other screens
//        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        if isFromCommentDetails{
            //self.tabBarController?.tabBar.isHidden = false
        }
    }
    
    @IBAction func postBtnTap(_ sender: UIButton) {
        savePostAction()
    }
    
    @IBAction func backbtnTap(_ sender: UIButton) {
        if let cell = createPostTblView.cellForRow(at: IndexPath(row: 0, section: 0)) as? PostTextCell {
            if !cell.userPosttext.text.isEmpty || !viewModel.selectedAssetArray.isEmpty {
                showConfirmAlert()
            } else {
                self.pop()
            }
        }else{
            showConfirmAlert()
        }
    }
    
    private func initialSetups() {
        headerView.font = AppFonts.PlayfairDisplay_Regular.withSize(20)
        postBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)
        loaderOverlay.isHidden = true
        videoUploadProgressView.isHidden = true
        loadingView.isHidden = true
        Giphy.configure(apiKey: "zYYDVcI09hMXYBgsZVvym92gkyaqTrKU")
        videoAttachmentButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(18)
        photoAttachmentbutton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(18)
        GifAttachmentButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(18)
        if viewModel.currentScreenType == .edit {
            headerView.text = LocalizedString.editPost.localized
            postBtn.setTitle(LocalizedString.update.localized, for: .normal)
        }
        viewModel.postVCDelegate = self
        let currentTimeStmap = CommonFunctions.currentTimestampString()
        viewModel.randomCodeForHLS = "\(CommonFunctions.randomizeCode(tileArraySize: 10) + currentTimeStmap)"
        self.viewBottomConstraint.constant = 0
        createPostTblView.keyboardDismissMode = .onDrag
    }
    
    @objc private func savePostAction() {
        self.view.endEditing(true)
        viewModel.checkValidation(areVideoImporting: areVideoImporting)
    }
    
    func showConfirmAlert() {
        
        showDiscardAlert(title: "Discard Post", msg: LocalizedString.areYouSureWantToGoBack.localized, actioncompletion: { [weak self] in
            guard let self = self else { return }
            self.pop()
        }, cancelcompletion: nil)
        
    }
    
    @IBAction func attachBtntap(_ sender: UIButton) {
        
        if !viewModel.assetsToLoad.isEmpty {
            CommonFunctions.showToastWithMessage("Please wait importing videos")
        } else {
            self.alertForAttachment(isOnlyVideo : sender === videoAttachmentButton)
        }
    }
}


extension CreatePostViewController {
    
    func alertForAttachment(isOnlyVideo : Bool){
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        let cameraAction = UIAlertAction(title: "Camera", style: .default) { (action) in
            if self.viewModel.selectedAssetArray.count == 10{
                CommonFunctions.showToastWithMessage("Maximum limit reached")
            }else{
                self.captureImage(delegate: self, photoGallery: false, camera: true, removeImage: false, mediaType: isOnlyVideo ? [kUTTypeMovie as String] : [kUTTypeImage as String])
            }
        }
        let galleryAction = UIAlertAction(title: "Gallery", style: .default) { (action) in
            self.checkAndOpenLibrary(isOnlyVideo: isOnlyVideo)
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        alert.addAction(cameraAction)
        alert.addAction(galleryAction)
        alert.addAction(cancelAction)
        DispatchQueue.main.async {
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    func checkAndOpenLibrary(isOnlyVideo: Bool) {

        let authStatus = PHPhotoLibrary.authorizationStatus()
        switch authStatus {
        case .restricted:
            alertPromptToAllowCameraAccessViaSetting(LocalizedString.restrictedFromUsingLibrary.localized)
        case .denied:
            alertPromptToAllowCameraAccessViaSetting(LocalizedString.changePrivacySettingAndAllowAccessToLibrary.localized)
        case .authorized:
            self.showImagePicker(isImage: !isOnlyVideo)
        case .notDetermined:
            self.showImagePicker(isImage: !isOnlyVideo)
        case .limited:
            self.showImagePicker(isImage: !isOnlyVideo)
        @unknown default:
            break
        }
    }

    
}


extension CreatePostViewController : UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        
        guard let type = info[ UIImagePickerController.InfoKey.mediaType] as? String else{return}
        self.dismiss(animated: true) {
            if type == "public.movie"{
                let mediaurl = info[ UIImagePickerController.InfoKey.mediaURL] as? NSURL
                if (UIVideoAtPathIsCompatibleWithSavedPhotosAlbum((mediaurl?.path)!))
                {
                    UISaveVideoAtPathToSavedPhotosAlbum((mediaurl?.path)!, self, #selector(self.video(videoPath:didFinishSavingWithError:contextInfo:)), nil)
                }
            }else{
                guard let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else{return}
                let fixedImage = image.fixImageOrientation()
                UIImageWriteToSavedPhotosAlbum(fixedImage, self, nil, nil)
                self.viewModel.selectedAssetArray.append((PHAsset(),fixedImage,1,""))
                self.finishAssets()

            }
            
        }
    }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let _ = error {
        } else {
            self.viewModel.selectedAssetArray.append((PHAsset(),image,1,""))
            self.finishAssets()
        }
    }
    
    @objc func video(videoPath: NSString, didFinishSavingWithError error: NSError?, contextInfo info: AnyObject)
     {
        if let _ = error {
            printDebug("Error,Video failed to save")
        }else{
           printDebug("Successfully,Video was saved")
            CommonFunctions.createThumbnailOfVideoFromRemoteUrl(url: ("file:///" + videoPath.description)) { (image) in
                self.viewModel.selectedAssetArray.append((PHAsset(),image,2,(videoPath.description)))
                self.finishAssets()
            }
        }
    }
    
    @IBAction func selectGifTap(_ sender: UIButton) {
        guard maxImageCount - (viewModel.selectedAssetArray.count + viewModel.createdPostData.media.count) > 0 else{
            self.showAlert(msg: LocalizedString.maxImageSelected.localized)
            return}
        let giphy = GiphyViewController()
        giphy.theme = GPHTheme(type: settingsViewController.theme)
        giphy.mediaTypeConfig = settingsViewController.mediaTypeConfig
        GiphyViewController.trayHeightMultiplier = 0.7
        giphy.showConfirmationScreen = settingsViewController.confirmationScreen == .on
        giphy.shouldLocalizeSearch = true
        giphy.delegate = self
        giphy.dimBackground = true
        giphy.enableDynamicText = settingsViewController.dynamicResultsInTextSearch == .on
        giphy.modalPresentationStyle = .overCurrentContext
        present(giphy, animated: true, completion: nil)
    }
}

extension CreatePostViewController : UITableViewDataSource , UITableViewDelegate,ExpandingCellDelegate,MediaCellDelegate{//},CreatePostViewDelegate{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if viewModel.selectedAssetArray.isEmpty, viewModel.createdPostData.media.isEmpty {
            return 1
        } else {
            return 2
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: "PostTextCell") as? PostTextCell else {
                return UITableViewCell()
            }
            //cell.userPosttext.text = viewModel.createdPostData.description
            let isEdit = viewModel.currentScreenType == .edit ? true : false
            cell.delegate = self
            cell.populateData(text: viewModel.createdPostData.description ?? "",
                              isForEdit: isEdit,
                              tagPersonss: viewModel.createdPostData.mention.compactMap { $0.name },
                              mentions: viewModel.createdPostData.mention
            )
            if viewModel.currentScreenType == .edit {
                viewModel.mentionsName = viewModel.createdPostData.mention.compactMap { $0.name }
                let endPosition = cell.userPosttext.endOfDocument
                cell.userPosttext.selectedTextRange = cell.userPosttext.textRange(from: endPosition, to: endPosition)
                cell.userPosttext.becomeFirstResponder()
            }

            cell.isMediaAdded = !(viewModel.createdPostData.media.isEmpty && viewModel.selectedAssetArray.isEmpty)
            return cell
        }else{
            guard let cell = tableView.dequeueReusableCell(withIdentifier: "AttachmentCell") as? AttachmentCell else {
                return UITableViewCell()
            }
            cell.delegate = self
            cell.uploadedImage = viewModel.createdPostData.media
            cell.imageArray = viewModel.selectedAssetArray
            cell.gifCount = GifCounts
            cell.attachmentCollView.reloadData()
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row == 0{
            return UITableView.automaticDimension
        }else{
            return 200
        }
    }
    
    func showImagePicker(isImage: Bool){
        guard maxImageCount - (viewModel.selectedAssetArray.count + viewModel.createdPostData.media.count) > 0 else{
            self.showAlert(msg: LocalizedString.maxImageSelected.localized)
            return}
        let evenAssets = [PHAsset]()
        let imagePicker = ImagePickerController(selectedAssets: evenAssets)
        imagePicker.settings.selection.max = maxImageCount - viewModel.selectedAssetArray.count
        imagePicker.settings.theme.selectionStyle = .checked
        imagePicker.settings.fetch.assets.supportedMediaTypes = isImage ?  [.image] : [.video]
        imagePicker.settings.selection.unselectOnReachingMax = false
                
        let start = Date()
        
        // This is used to present image picker
        self.presentImagePicker(imagePicker, select: { [weak self] (asset) in
            guard let _self = self else { return }
            printDebug("Selected: \(asset)")
            _self.viewModel.assetsToLoad.append(asset)
        }, deselect: { [weak self] (asset) in
            // This is called when user deselect any image selected
            guard let _self = self else { return }
            printDebug("Deselected: \(asset)")
            if let index = _self.viewModel.selectedAssetArray.firstIndex(where: { $0.asset === asset }){
                _self.viewModel.selectedAssetArray.remove(at: index)
            }
            _self.viewModel.assetsToLoad.removeObject(asset)
        }, cancel: { (assets) in
            // This is called when cancel is tapped on picker image selection
            self.viewModel.assetsToLoad.removeAll()
            printDebug("Canceled with selections: \(assets)")
        }, finish: { [weak self] (assets) in
            // This is called when picker image selection is done and done button is pressed
            guard let _self = self else { return }
            printDebug("Finished with selections: \(assets)")
            
            if !_self.viewModel.assetsToLoad.isEmpty {
                _self.convertAssetToRequiredMedia()
            }
        }, completion: {
            // This is called when picker presentation is completed
            let finish = Date()
            printDebug(finish.timeIntervalSince(start))
        })
        
    }
    
    
    /// This function converts all the selected asset to required media type
    private func convertAssetToRequiredMedia() {
        let groupItem = DispatchGroup()
//        CommonFunctions.showActivityLoader()
        self.viewModel.assetsToLoad.forEach { (asset) in
            groupItem.enter()
            CommonFunctions.convertAssetToImage(asset: asset) { [weak self] (image) in
                guard let _self = self else { return }
                _self.viewModel.selectedAssetArray.append((asset,image,asset.mediaType.rawValue,""))
                groupItem.leave()
            }
        }
        
        groupItem.notify(queue: .main) { [weak self] in
            guard let _self = self else { return }
            _self.viewModel.assetsToLoad.removeAll()
            CommonFunctions.hideActivityLoader()
            _self.finishAssets()
        }
        
    }
    
    
    func finishAssets(){
        self.createPostTblView.reloadData()
        
        // Below we are checking media type and importing video
        for i in 0..<viewModel.selectedAssetArray.count {
            if !viewModel.selectedAssetArray[i].mediaUrl.isEmpty || viewModel.selectedAssetArray[i].mediaType == 1 {
                // This is image type
                continue
            }
            areVideoImporting = true
            CommonFunctions.importVideo(asset: viewModel.selectedAssetArray[i].asset) {[weak self] (url) in
                guard let _self = self else { return  }
                _self.viewModel.selectedAssetArray[i].mediaUrl = url.absoluteString
                DispatchQueue.main.async {
                    _self.createPostTblView.reloadRows(at: [IndexPath(row: 1, section: 0)], with: .fade)
                    _self.checkProcessingState()
                }
            }
        }
    }
    
    func checkProcessingState(){
        areVideoImporting = viewModel.selectedAssetArray.filter({$0.mediaType == 2 && $0.mediaUrl.isEmpty}).isEmpty ? false : true
    }
    
    func playTapped(index: IndexPath) {
        
        if !self.viewModel.selectedAssetArray[index.item].mediaUrl.isEmpty{
            DispatchQueue.main.async {
                let player = AVPlayer(url: URL(string: self.viewModel.selectedAssetArray[index.item].mediaUrl)!)
                let playerViewController = AVPlayerViewController()
                playerViewController.player = player
                DispatchQueue.main.async {
                    self.present(playerViewController, animated: true) {
                        playerViewController.player!.play()
                    }
                }
            }
        }else{
            let asset = self.viewModel.selectedAssetArray[index.item].asset
            PHCachingImageManager().requestAVAsset(forVideo: asset, options: nil) { (asset, audioMix, args) in
                let asset = asset as! AVURLAsset

                DispatchQueue.main.async {
                    let player = AVPlayer(url: asset.url)
                    let playerViewController = AVPlayerViewController()
                    playerViewController.player = player
                    self.present(playerViewController, animated: true) {
                        playerViewController.player!.play()
                    }
                }
            }
        }
    }
    
    func deleteTapped(index: IndexPath) {
        if viewModel.currentScreenType == .create && !viewModel.selectedAssetArray.isEmpty{
            let gifMedia = viewModel.createdPostData.media.count
            switch gifMedia {
            case 0:
                // If there are no media items
                    viewModel.selectedAssetArray.remove(at: index.item)
            default:
                // If there are media items
                if gifMedia > index.row {
                    viewModel.createdPostData.media.remove(at: index.row)
                    GifCounts += 1
                    
                }else{
                    viewModel.selectedAssetArray.remove(at: index.item - gifMedia)
                }
            }
        } else if index.item < viewModel.createdPostData.media.count {
            // means user is deletin the added media...
            viewModel.createdPostData.media.remove(at: index.item)
        } else {
            // user is deleting the newly added media...
            viewModel.selectedAssetArray.remove(at: index.item - viewModel.createdPostData.media.count)
        }
        createPostTblView.reloadData()
    }
    

    
    func updateCellHeight(indexPath: IndexPath, comment: String) {
            viewModel.createdPostData.description = comment
           // createPostTblView.beginUpdates()
           // createPostTblView.endUpdates()
        }

    
    func updatetags(mentionIds:[[String:String]],mentionName:[String]){
        printDebug(mentionIds)
        viewModel.mentionId = mentionIds
        viewModel.mentionsName = mentionName
        viewModel.createdPostData.mention = viewModel.mentionsd(from: mentionIds)
    }
    
    func updateEdittags(mentionIds:[[String:String]]){
        viewModel.mentionId = mentionIds
        viewModel.createdPostData.mention = viewModel.mentionsd(from: mentionIds)
    }
    
    func postCreatingStartingg(){
        self.addloaderAnimation()
    }
    
}

//MARK:- PostViewUpdateProtocol
extension CreatePostViewController: PostViewUpdateProtocol {
    
    func invalidRequest() {
        
    }
    
    func popVC() {
        navigationController?.popViewController(animated: true)
    }
    
    func uploadProgress(value:Double){
        DispatchQueue.main.async {
           // self.videoUploadProgressView.isHidden = false
           // self.videoUploadProgressView.progress = Float(value - 0.05)
        }
    }
    
    func uploadfinish(){
        DispatchQueue.main.async {
           // self.videoUploadProgressView.isHidden = true
        }
    }
    
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension CreatePostViewController {
    func addKeyBoardObserver(){
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillShow(_:)),
                                               name: UIResponder.keyboardWillShowNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillHide(_:)),
                                               name:  UIResponder.keyboardWillHideNotification,
                                               object: nil)
    }
    
    func removeKeyboardObserver(){
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillHideNotification,
                                                  object: nil)
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillShowNotification,
                                                  object: nil)
        
    }
    
    @objc func keyboardWillShow(_ sender: Notification) {
        if let keyboardSize = (sender.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            
            UIView.animate(withDuration: 0.33, animations: { [weak self] in
                guard let self = self else { return }
                self.viewBottomConstraint.constant = keyboardSize.height - 30
                self.tablelbottom.constant =   0
                self.view.layoutIfNeeded()
            }, completion: { (true) in
            })
        }
    }
    
    @objc func keyboardWillHide(_ sender: Notification) {
        
        UIView.animate(withDuration: 0.0, animations: { [weak self] in
            guard let self = self else { return }
            self.viewBottomConstraint.constant = UIDevice.height <= 667 ? 0 : 30
            self.tablelbottom.constant =  0
            self.view.layoutIfNeeded()
        },completion: { (true) in
        })
    }
    
    
}

extension PHAsset {

    func getURL(completionHandler : @escaping ((_ responseURL : URL?) -> Void)){
        if self.mediaType == .image {
            let options: PHContentEditingInputRequestOptions = PHContentEditingInputRequestOptions()
            options.canHandleAdjustmentData = {(adjustmeta: PHAdjustmentData) -> Bool in
                return true
            }
            self.requestContentEditingInput(with: options, completionHandler: {(contentEditingInput: PHContentEditingInput?, info: [AnyHashable : Any]) -> Void in
                completionHandler(contentEditingInput!.fullSizeImageURL as URL?)
            })
        } else if self.mediaType == .video {
            let options: PHVideoRequestOptions = PHVideoRequestOptions()
            options.version = .original
            PHImageManager.default().requestAVAsset(forVideo: self, options: options, resultHandler: {(asset: AVAsset?, audioMix: AVAudioMix?, info: [AnyHashable : Any]?) -> Void in
                if let urlAsset = asset as? AVURLAsset {
                    let localVideoUrl: URL = urlAsset.url as URL
                    completionHandler(localVideoUrl)
                } else {
                    completionHandler(nil)
                }
            })
        }
    }
}


extension CreatePostViewController: GiphyDelegate {
    func didSelectMedia(giphyViewController: GiphyViewController, media: GPHMedia, contentType: GPHContentType) {
        if let url = media.url(rendition: .fixedWidth, fileType: .gif) {
            self.dismiss(animated: true)
            var mediaUploaded: [PostMedia] = viewModel.createdPostData.media
            let object = PostMedia(thumb: url, url: url, mediaType: ApiKey.image)
            mediaUploaded.append(object)
            viewModel.createdPostData.media = mediaUploaded
            GifCounts += 1
            createPostTblView.reloadData()
        }
    }
    
    func didSearch(for term: String) {
        //print("your user made a search! ", term)
    }
    
    func didSelectMedia(giphyViewController: GiphyViewController, media: GPHMedia) {
        printDebug(media.url)
        GPHCache.shared.clear()
    }
    
    func didDismiss(controller: GiphyViewController?) {
        GPHCache.shared.clear()
    }
}

extension CreatePostViewController{
  
    func addloaderAnimation(){
        loaderOverlay.isHidden = false
        gradient.frame = loadingView.bounds
        gradient.colors = [
            UIColor.white.withAlphaComponent(0).cgColor,
            UIColor.white.cgColor,
            UIColor.white.withAlphaComponent(0).cgColor
        ]
        gradient.locations = [0.0, 0.5, 1.0]
        gradient.startPoint = CGPoint(x: 0, y: 0)
        gradient.endPoint = CGPoint(x: 1.0, y: 0)

        let animation = CABasicAnimation(keyPath: "transform.translation.x")
        animation.fromValue = -loadingView.bounds.width
        animation.toValue = loadingView.bounds.width
        animation.duration = 1.5
        animation.repeatCount = .infinity

        gradient.add(animation, forKey: "loadingAnimation")

        loadingView.layer.addSublayer(gradient)
        self.loadingView.isHidden = false

    }
}
