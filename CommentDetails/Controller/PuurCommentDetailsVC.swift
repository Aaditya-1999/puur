//
//  ViewController.swift
//  CommentingDemo
//
//  Created by Bikramjeet Singh  on 31/05/23.
//


import UIKit
import AVKit
import Photos
import PhotosUI
import Mentions
import GiphyUISDK
import BSImagePicker
import MobileCoreServices
import IQKeyboardManagerSwift

enum CommentLevel: Int {
    case none = 0
    case first = 1
    case second = 2
    case third = 3
    
    var value: Int {
        return self.rawValue
    }
}

class PuurCommentDetailsVC: BaseVC {
    
    //MARK:- IBOutlets
    
    @IBOutlet private weak var userImageView: UIImageView!
    @IBOutlet private weak var userNameLabel: UILabel!
    @IBOutlet private weak var postTimeLabel: UILabel!
    @IBOutlet private weak var commentDetailsTableView: UITableView!
    @IBOutlet private weak var commentInputTextView: MentionTextView!
    @IBOutlet private weak var sendButton: UIButton!
    @IBOutlet private weak var sendButtonWidthConstraints: NSLayoutConstraint!
    @IBOutlet private weak var userProfilePicImageView: UIImageView!
    @IBOutlet private weak var commentContainerView: UIView!
    @IBOutlet private weak var commentInputTextViewBottomConstraints: NSLayoutConstraint!
    @IBOutlet private weak var commentInputTextViewTrailingConstraints: NSLayoutConstraint!
    @IBOutlet private weak var commentInputTextViewHeightConstraints: NSLayoutConstraint!
    @IBOutlet private weak var sendButtonImageView: UIImageView!
    @IBOutlet private weak var commentAttachedFileImageView: UIImageView!
    @IBOutlet private weak var commentAttachedFileHeightConstraints: NSLayoutConstraint!
    @IBOutlet private weak var crossButton: UIButton!
    @IBOutlet private weak var autoCompleteV: UIView!
    @IBOutlet private weak var autoCompleteViewHightConstraints: NSLayoutConstraint!
    @IBOutlet private weak var bottomCommentPostViewConstraints: NSLayoutConstraint!
    @IBOutlet weak private var headerView: UIView!
    @IBOutlet weak private var bottomCommentView: UIView!
    @IBOutlet weak private var threeDotsBtn: UIButton!
    @IBOutlet weak private var attachmentHeaderTop: NSLayoutConstraint!
    @IBOutlet weak private var messgeClearButton: UIButton!
    
    
    //MARK:- Private Variables
    
    private var formattedText = ""
    private var data: CommentCellViewModel!
    private var indexPath = IndexPath(row: 0, section: 0)
    private var reloadTableOnTop: Bool = false
    private var playerController:AVPlayerViewController?
    private var isSelectedMediaFile: Bool = false
    private var selctedAssetsToLoad: [(asset: PHAsset, image: UIImage, mediaType: Int , mediaUrl: String)] = []
    private  let settingsViewController = GIFSettingsViewController()
    private lazy var commentDetailsVMObj: PuurCommentDetailsViewModel = {
        return PuurCommentDetailsViewModel()
    }()
    private var userID: String {
        return postListModel?.uid ?? ""
    }
    private lazy var model: SocialMediaSharingManager = {
        SocialMediaSharingManager()
    }()
    private var isSelectedGIFURL: String = ""
    private var isSelectForEdit: Bool = false
    private var isReply: Bool = false
    private var isPostReport: Bool = false
    private let autoCompleteMgr = MJAutoCompleteManager()
    private var type : SceneType = .Default
    private var mentionIds: [CommentMentionModel] = []
    private var tagPersons=[String]()
    private var inputText : String = ""
    private var placeHolder: String = "Write a message..."
    private var keyboardHeight: CGFloat = 0.0
    private var postListModel: PostListModel? = nil
    private var tagListOpened: Bool = false
    var commentTexxt:String=""
    var taggedIds=[String]()
    let myGroup = DispatchGroup()
    var deleteModel:PostListModel?
    private var searchText = ""
    var apiCalled = false
    var isEditMediaEmpty = false
    var isFromNotification = false
    
    
    //MARK:- Public Variables
    
    //    var isFromNotificationView: Bool = false
    var postID: String = ""
    var updateAndDeletePostCompletionBlock: ((_ data: PostListModel, _ isPostDelete: Bool)-> Void?)? = nil
    
    var replaceValues: (oldText: String?, range: NSRange?, replacementText: String?) = (nil, nil, nil)
    var mentionManager: MentionManager!
    var deleteType: MentionDeleteType = .delete
    var placeholderLabel : UILabel!
    
    // Computed properties for backward compatibility
    var highlightUserss: [(String, NSRange)] {
        get { mentionManager?.highlights ?? [] }
        set { mentionManager?.highlights = newValue }
    }
    var highlightColor: UIColor {
        get { mentionManager?.highlightColor ?? .link }
        set { mentionManager?.highlightColor = newValue }
    }
    var skipCleanupOnNextChange: Bool {
        get { mentionManager?.skipCleanupOnNextChange ?? false }
        set { mentionManager?.skipCleanupOnNextChange = newValue }
    }
    
    
    //MARK:- View LifeCycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        headerView.isHidden = true
        bottomCommentView.isHidden = true
        messgeClearButton.isHidden = true
        Giphy.configure(apiKey: AppConstants.GifyURL)
        self.intialUISetup()
        self.configureTableView()
        self.setupAutoCompleteManager()
        self.commentInputTextView.deleteType = .delete
        
        // Initialize MentionManager
        mentionManager = MentionManager(textView: commentInputTextView)
        mentionManager.highlightColor = .link
        mentionManager.font = AppFonts.SourceSansProRegular.withSize(17)

        // Store mention context (name + userId) when user copies or cuts so paste can restore userIds.
        // Cut must be stored here (before super.cut) because handleTextDeletion may not run for system cut.
        (commentInputTextView as? CommentMentionTextView)?.onCopyOrCutSelection = { [weak self] _, range in
            self?.mentionManager.storeMentionContextForSelection(range: range)
        }

        let fontSize =  UIFont.preferredFont(forTextStyle: .body)
        if fontSize.pointSize > 18.0{
            commentInputTextViewBottomConstraints.constant = 10
        }else{
            commentInputTextViewBottomConstraints.constant = 5
        }
        commentInputTextView.autocorrectionType = .no
        let inputModes = UITextInputMode.activeInputModes
        for inputMode in inputModes {
            if let primaryLanguage = inputMode.primaryLanguage {
                if primaryLanguage.hasPrefix("en") {
                    commentInputTextView.smartQuotesType = .no
                    commentInputTextView.smartDashesType = .no
                    break
                }
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !apiCalled{
            self.getPostDetailsData()
        }
        self.tabBarController?.tabBar.isHidden = true
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.tabBarController?.tabBar.isHidden = false
        mentionManager.clearCopiedOrCutContext()
        // Restore so tapping outside dismisses keyboard on other screens
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow(notification:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        // Clear clipboard when entering comment screen to prevent cross-contamination of mention data
        // This ensures that mentions copied from post screen don't affect comment screen and vice versa
        UIPasteboard.general.string = ""
    }
    
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
    
    //MARK:- Private Methods
    
    @objc func keyboardWillHide(notification: Notification) {
        if tagListOpened{
            self.bottomCommentPostViewConstraints.constant = 15.0
            return
        }
        printDebug("Notification: Keyboard will hide")
        self.bottomCommentPostViewConstraints.constant = 15.0
        //self.commentDetailsTableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        self.view.layoutIfNeeded()
    }
    
    
    @objc func keyboardWillShow(notification: Notification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            UIView.animate(withDuration: 0.33) {
                self.bottomCommentPostViewConstraints.constant = keyboardSize.height
                //self.commentDetailsTableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardSize.height, right: 0)
                self.view.layoutIfNeeded()
            }
        }
    }
    
    @IBAction func messageClearTap(_ sender: UIButton) {
        self.crossButton.isHidden = true
        self.attachmentHeaderTop.constant = 0
        self.commentAttachedFileHeightConstraints.constant = 0.0
        
        commentInputTextView.text = ""
        handleConstraintsIfTextEmpty(inputText: "")
        commentInputTextView.resignFirstResponder()
        isSelectForEdit = false
        isEditMediaEmpty = true
        messgeClearButton.isHidden = true
    }
    
    fileprivate func didTapOnThreeDotsFunctionality() {
        var optionsArray: [String] = []
        
        if self.postListModel?.uid == UserModel.main.uid {
            optionsArray = ["Edit","Delete"]//["Share","Edit","Delete"]
        }else {
            //optionsArray = ["Report"]//["Share","Report"]
            self.isPostReport = true
            self.showActionSheetForPost(postId: self.postListModel?._id ?? "",
                                        reportUserID: self.postListModel?.uid ?? "",
                                        name: self.postListModel?.firstName ?? "")
            return
        }
        
        UIAlertController.presentActionSheet(title: "", options: optionsArray, callBack: {[weak self] actionValue in
            guard let `self` = self else { return }
            if let index = actionValue {
                if optionsArray[index] == "Share" {
                    self.model.presentFBShareController(on: self, description: self.postListModel?.description ?? "", objUUID: self.postListModel?._id ?? "")
                }else if optionsArray[index] == "Edit" {
                    let createPostVc = CreatePostViewController.instantiate(fromAppStoryboard: .FeedPost)
                    createPostVc.viewModel.delegate = self
                    if let postListModel = self.postListModel {
                        createPostVc.viewModel.createdPostData = postListModel
                    }
                    createPostVc.viewModel.currentScreenType = .edit
                    createPostVc.hidesBottomBarWhenPushed = true
                    createPostVc.isFromCommentDetails = true
                    self.navigationController?.pushViewController(createPostVc, animated: true)
                }else if optionsArray[index] == "Report" {
                    self.isPostReport = true
                    self.showActionSheet(commentId : self.postListModel?._id ?? "",reportUserID: self.postListModel?.uid ?? "", userName: self.postListModel?.firstName ?? "")
                }else {
                    self.showAlert(title: LocalizedString.deletePost.localized,
                                   msg: LocalizedString.RemovePost.localized,
                                   cancelTitle: LocalizedString.no.localized,
                                   actionTitle: LocalizedString.DeletePostt.localized,
                                   rightActionStyle: .destructive,
                                   actioncompletion: { [weak self] in
                        guard let `self` = self else { return }
                        // Call delete post api here...
                        if let postID = self.postListModel?._id {
                            self.commentDetailsVMObj.deletePostCompletionBlock = {[weak self] in
                                guard let `self` = self else { return }
                                if let postListModel = self.postListModel {
                                    self.updateAndDeletePostCompletionBlock?(postListModel, true)
                                }
                                
                                self.navigationController?.popViewController(animated: true)
                            }
                            self.commentDetailsVMObj.deletePost(postId: postID)
                        }
                    }, cancelcompletion: nil)
                }
            }
        })
    }
    
    private func intialUISetup() {
        self.attachmentHeaderTop.constant = 0
        self.commentInputTextView.delegate = self
        self.crossButton.isHidden = true
        self.userImageView.roundCorners(userImageView.frame.width/2.0)
        self.commentAttachedFileHeightConstraints.constant = 0.0
        self.commentInputTextView.returnKeyType = .continue
        // self.commentInputTextView.text = placeHolder
        self.commentInputTextView.textColor = UIColor.lightGray
        self.commentInputTextView.font = AppFonts.SourceSansProRegular.withSize(16.0)
        self.userProfilePicImageView.roundCorners(userProfilePicImageView.frame.width/2.0)
        self.commentContainerView.borderWidth(borderWidth: 1.0, color: .lightGray)
        self.commentContainerView.roundCorners(commentContainerView.frame.height/2.0)
        self.userNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
        self.userNameLabel.textColor = AppColors.rgb35_31_32
        self.postTimeLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
        self.postTimeLabel.textColor = AppColors.rgb101_98_98
        self.bottomCommentPostViewConstraints.constant = 15.0
        self.commentInputTextView.textContainerInset = UIEdgeInsets(top: 5, left: 10, bottom: 0, right: 10)
        self.sendButtonWidthConstraints.constant = 0
        
        
        placeholderLabel = UILabel()
        placeholderLabel.text = placeHolder
        placeholderLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
        placeholderLabel.sizeToFit()
        commentInputTextView.addSubview(placeholderLabel)
        placeholderLabel.frame.origin = CGPoint(x: 16, y: 6)
        placeholderLabel.textColor = UIColor.lightGray
        placeholderLabel.isHidden = !commentInputTextView.text.isEmpty
        
    }
    
    private func configureTableView() {
        commentDetailsTableView.register(UINib(nibName: CommentDetailsHeaderCell.identifier, bundle: nil), forCellReuseIdentifier: CommentDetailsHeaderCell.identifier)
        
        commentDetailsTableView.registerCell(with: AdminPuurDetailHeaderCell.self)
        
        
        commentDetailsTableView.register(UINib(nibName: FirstLevelCommentCell.identifier, bundle: nil), forCellReuseIdentifier: FirstLevelCommentCell.identifier)
        commentDetailsTableView.dataSource = self
        commentDetailsTableView.delegate = self
        commentDetailsTableView.keyboardDismissMode = .onDrag
        
        // Pull To Refresh
        let control = UIRefreshControl()
        control.addTarget(self, action: #selector(getData(loader:)), for: .valueChanged)
        commentDetailsTableView.refreshControl = control
    }
    
    private func intialDataSetup() {
        let fullName = "\(UserModel.main.firstName) \(UserModel.main.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        
        userProfilePicImageView.setImage_kf(imageString: UserModel.main.profilepic , placeHolderImage: placeholderImage)
        
        postTimeLabel.text = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: postListModel?.createdAt))"
        if postListModel?.isAdminPost ?? false || postListModel?.isAdminPuurPost ?? false {
            userNameLabel.text = "PUUR" //"Admin Post"
            userImageView.setImage_kf(imageString: "https://s3.us-east-1.amazonaws.com/puur-prod/1678799755__500.0_500.0.jpeg",
                                      placeHolderImage: AppImages.defaultUserImage)
            
        }else{
            userNameLabel.text = ((postListModel?.firstName ?? "") + " " + (postListModel?.lastName ?? "")).capitalized
            let fullName = "\(postListModel?.firstName ?? "") \(postListModel?.lastName ?? "")"
            let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
            userImageView.setImage_kf(imageString: postListModel?.profilePicture ?? "",
                                      placeHolderImage: placeholderImage)
            
        }
        self.userImageView.addTapGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            if !(postListModel?.isAdminPost ?? false){
                self.pushToUserProfileVC(userID: self.userID)
            }
        })
        
        self.userProfilePicImageView.addTapGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            if !(postListModel?.isAdminPost ?? false){
                self.pushToUserProfileVC(userID: self.userID)
            }
        })
        
    }
    
    private func setupAutoCompleteManager(){
        self.autoCompleteMgr.delegate = self
        self.autoCompleteMgr.dataSource = self
        let atTrigger = MJAutoCompleteTrigger(delimiter: "@")!
        atTrigger.cell = "MentionTVCell"
        self.autoCompleteMgr.add(atTrigger)
        self.autoCompleteMgr.container = self.autoCompleteV
        self.autoCompleteV.isHidden = true
    }
    
    private func reloadTableView(isFromComment:Bool=false) {
        self.data = nil
        let isAdmin = false//self.postListModel?.isAdminPost ?? false
        let isAdminPuur = false//self.postListModel?.isAdminPuurPost ?? false
    
        DispatchQueue.main.async {
            if isFromComment && !self.isFromNotification && (!isAdmin && !isAdminPuur){
                self.commentInputTextView.becomeFirstResponder()
            }else{
                self.commentInputTextView.resignFirstResponder()
            }
            self.commentDetailsTableView.reloadData()
            if !self.commentDetailsVMObj.commentsListViewModel.isEmpty && (!isAdmin && !isAdminPuur){
                self.commentDetailsTableView.scrollToBottomm()
            }
        }
    }
    
    private func reloadParticularTableViewRow() {
        self.data = nil
        DispatchQueue.main.async {
            self.commentInputTextView.resignFirstResponder()
            self.commentDetailsTableView.reloadData()
            self.scrollToRowInSection()
        }
    }
    
    private func getPostDetailsData(loader:Bool=true) {
        commentDetailsVMObj.delegate = self
        commentDetailsVMObj.fetchPostDetailsData(postId: self.postID,loader:loader)
        commentDetailsVMObj.postDetailsCompletionBlock = {[weak self] responseData in
            guard let self else { return }
            self.getCommentLists(postId: self.postID, loader: loader)
            self.postListModel = responseData
            DispatchQueue.main.async {
                self.intialDataSetup()
                if (self.postListModel?.isAdminPost ?? false) || (self.postListModel?.isAdminPuurPost ?? false){
                    self.threeDotsBtn.isHidden = true
                }else{
                    self.threeDotsBtn.isHidden = false
                }
                self.headerView.isHidden = false
                self.bottomCommentView.isHidden = false
                self.commentDetailsTableView.reloadData()
            }
        }
    }
    
    private func getPostDetailsDataForRefresh(loader:Bool=true) {
        commentDetailsVMObj.fetchPostDetailsData(postId: self.postID,loader:loader)
        commentDetailsVMObj.postDetailsCompletionBlock = {[weak self] responseData in
            guard let self else { return }
            self.postListModel = responseData
            if let data = self.postListModel{
                self.updateAndDeletePostCompletionBlock?(data,false)
            }
        }
    }
    
    
    @objc func getData(loader: Bool = false){
        commentDetailsTableView.refreshControl?.endRefreshing()
        self.getPostDetailsData(loader: false)
        self.getCommentLists(postId: self.postID, loader: false)
    }
    
    private func getCommentLists(postId: String, loader: Bool) {
        
        commentDetailsVMObj.fetchCommentsListData(postId: postId, page: 1, shouldAppend: true, loader: loader)
        commentDetailsVMObj.responseCompletionBlock = {[weak self] in
            guard let self else { return }
            self.commentDetailsTableView.showPaginationLoader(false)
            self.getPostDetailsDataForRefresh(loader: false)
//            self.reloadTableView(isFromComment: true) // For keeping the keyboard hidden after commenting but this also keeps keyboard hidden when user lands on commentDetailVC
            self.reloadTableView()
        }
        commentDetailsVMObj.reloadParticularRowCompletionBlock = {[weak self] in
            guard let `self` = self else { return }
            self.reloadParticularTableViewRow()
        }
        commentDetailsVMObj.reloadTableViewCompletionBlock = {[weak self] in
            guard let `self` = self else { return }
            DispatchQueue.main.async {
                self.commentDetailsTableView.showPaginationLoader(false)
                self.commentDetailsTableView.reloadData()
            }
        }
        
    }
    
    func scrollToRowInSection() {
        commentDetailsTableView.scrollToRow(at: self.indexPath, at: .bottom, animated: true)
    }
    
    private func showImagePicker(){
        let evenAssets = [PHAsset]()
        let imagePicker = ImagePickerController(selectedAssets: evenAssets)
        imagePicker.settings.selection.max = 1
        imagePicker.settings.theme.selectionStyle = .checked
        imagePicker.settings.fetch.assets.supportedMediaTypes = [.image, .video]
        imagePicker.settings.selection.unselectOnReachingMax = true
        
        let start = Date()
        
        // This is used to present image picker
        self.presentImagePicker(imagePicker, select: { [weak self] (asset) in
            guard let _self = self else { return }
            printDebug("Selected: \(asset)")
            _self.commentDetailsVMObj.assetsToLoad.append(asset)
        }, deselect: { [weak self] (asset) in
            // This is called when user deselect any image selected
            guard let _self = self else { return }
            printDebug("Deselected: \(asset)")
            if let index = _self.commentDetailsVMObj.selectedAssetArray.firstIndex(where: { $0.asset === asset }){
                _self.commentDetailsVMObj.selectedAssetArray.remove(at: index)
            }
            //            _self.viewModel.assetsToLoad.removeObject(asset)
        }, cancel: { (assets) in
            // This is called when cancel is tapped on picker image selection
            self.commentDetailsVMObj.assetsToLoad.removeAll()
            printDebug("Canceled with selections: \(assets)")
        }, finish: { [weak self] (assets) in
            // This is called when picker image selection is done and done button is pressed
            guard let _self = self else { return }
            printDebug("Finished with selections: \(assets)")
            
            if !_self.commentDetailsVMObj.assetsToLoad.isEmpty {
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
        self.commentDetailsVMObj.assetsToLoad.forEach { (asset) in
            groupItem.enter()
            CommonFunctions.convertAssetToImage(asset: asset) { [weak self] (image) in
                guard let `self` = self else { return }
                self.commentAttachedFileImageView.image = image
                self.attachmentHeaderTop.constant = 10
                self.commentAttachedFileHeightConstraints.constant = 75.0
                self.commentInputTextView.becomeFirstResponder()
                self.crossButton.isHidden = false
                self.selctedAssetsToLoad.removeAll()
                self.commentDetailsVMObj.selectedAssetArray.removeAll()
                self.selctedAssetsToLoad.append((asset,image,asset.mediaType.rawValue,""))
                self.commentDetailsVMObj.selectedAssetArray.append((asset,image,asset.mediaType.rawValue,""))
                groupItem.leave()
            }
        }
        
        
        groupItem.notify(queue: .main) { [weak self] in
            guard let _self = self else { return }
            _self.commentDetailsVMObj.assetsToLoad.removeAll()
            CommonFunctions.hideActivityLoader()
            _self.finishAssets()
        }
    }
    
    private func finishAssets(){
        //        self.createPostTblView.reloadData()
        
        self.isSelectedMediaFile = true
        self.sendButton.isHidden = false
        self.sendButtonImageView.isHidden = false
        self.sendButtonWidthConstraints.constant = 30.0
        
        // Below we are checking media type and importing video
        for i in 0..<commentDetailsVMObj.selectedAssetArray.count {
            if !commentDetailsVMObj.selectedAssetArray[i].mediaUrl.isEmpty || commentDetailsVMObj.selectedAssetArray[i].mediaType == 1 {
                // This is image type
                continue
            }
            //            areVideoImporting = true
            CommonFunctions.importVideo(asset: commentDetailsVMObj.selectedAssetArray[i].asset) {[weak self] (url) in
                printDebug(url)
                guard let _self = self else { return  }
                _self.commentDetailsVMObj.selectedAssetArray[i].mediaUrl = url.absoluteString
                
                //                DispatchQueue.main.async {
                //                    //                    _self.createPostTblView.reloadRows(at: [IndexPath(row: 1, section: 0)], with: .fade)
                //                    //                    _self.checkProcessingState()
                //                }
            }
        }
    }
    
    
    private func gifButtonTapped() {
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
    
    private func pushToUserProfileVC(userID: String) {
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = userID
        vc.userName = "\(postListModel?.firstName ?? "" ) \(postListModel?.lastName ?? "")"
        vc.isFromChat = true
        //        vc.homePostUpdateDelegate = self
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        vc.updateUserFeedOnList = {  [weak self] (updatedPost) in
            guard let self else { return }
            //            _self.viewModel.postListData!.list[indexPath.row].totalLike = updatedPost.totalLike
            //            _self.viewModel.postListData!.list[indexPath.row].totalThumpsUp = updatedPost.totalThumpsUp
            //            _self.viewModel.postListData!.list[indexPath.row].isLiked = updatedPost.isLiked
            //            cell.postDetail = post
        }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func pushToPostReactionListVC() {
        let reactionListVC = PostReactionListVC.instantiate(fromAppStoryboard: .FeedPost)
        reactionListVC.modalPresentationStyle = .overCurrentContext
        reactionListVC.model = postListModel
        reactionListVC.delegate = self
        self.present(reactionListVC, animated: true)
    }
    
    //MARK: - Comment Methods
    
    private func uploadMediaFileOnAWS(isEdit: Bool, isPostComment: Bool, mediaName: String, currentCommentData: CommentCellViewModel? = nil, commentID: String) {
        let currentCommentData = currentCommentData
        self.commentDetailsVMObj.recursiveUpload(desciption: mediaName)
        
        commentDetailsVMObj.awsImageUploadedCompletionBlock = {[weak self] (mediaURL, mediaType, thumbImageURL) in
            guard let `self` = self else { return }
            
            let postCommentAPIModel = PostCommentAPIModel(isPostComment: isPostComment, mainParentId: "", parentId: commentID, description: self.formattedText, mediaType: mediaType, mediaURL: mediaURL, thumbURL: thumbImageURL, isEdit: isEdit, mention: self.mentionIds)
            
            self.commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: currentCommentData)
        }
    }
    
    private func sendComment(isEdit: Bool) {
        
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        // Keep mention metadata synchronized with current text before payload creation.
        mentionManager.rebuildMentionsFromText(allowFindUnknownMentions: true)
        mentionIds = mentionManager.mentionIds
        tagPersons = mentionManager.tagPersons
        taggedIds = mentionManager.taggedIds
        
        messgeClearButton.isHidden = true
        let finalcomment = addSymbolToString(originalString: commentInputTextView.text ?? "", namesArray: tagPersons)
        let originalText = finalcomment
        //commentInputTextView.text ?? ""//.replacingOccurrences(of: "@", with: "") ?? ""
        let trimmedText = originalText.trimmingCharacters(in: .whitespacesAndNewlines)
        let lines = trimmedText.split(separator: "\n", omittingEmptySubsequences: false)
        let formattedLines = lines.filter { !$0.isEmpty }
        commentInputTextViewHeightConstraints.constant = 33.0
        if trimmedText.contains("\n\n") == true {
            //formattedText = formattedLines.joined(separator: "\n\n")
        }
        else {
            //formattedText = formattedLines.joined(separator: "\n")
        }
       // formattedText = formattedLines.joined(separator: "\n")
        formattedText = trimmedText
        if formattedText == placeHolder {
            formattedText = ""
        }
        if formattedText.isBlank && !isSelectedMediaFile {
            return
        }
        
        if data == nil {
            
            self.reloadTableOnTop = true
            
            if isSelectedMediaFile {
                
                let firstComment = CommentDataModel(id: "1", userId: UserModel.main.uid, firstName: UserModel.main.firstName, lastName: UserModel.main.lastName, profilePicture: UserModel.main.profilepic, description:  self.formattedText, media: [CommentMediaModel(url: isSelectedGIFURL, mediaType: isSelectedGIFURL.isEmpty ? "GIF" : "image", thumb: "")], replies: [], isCommentPosting: false, selctedAssetsToLoad: selctedAssetsToLoad, mention: self.mentionIds, updated: "", commentLavel: .first)
                
                commentDetailsVMObj.commentsListViewModel.append(CommentCellViewModel(model: firstComment))
                
                
                if let postId = self.postListModel?._id {
                    
                    if !self.isSelectedGIFURL.isEmpty {
                        let postCommentAPIModel = PostCommentAPIModel(isPostComment: true, mainParentId: "", parentId: postId, description: self.formattedText, mediaType: .image, mediaURL: self.isSelectedGIFURL, thumbURL: "", isEdit: isEdit, mention: self.mentionIds)
                        
                        commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: nil)
                        if let postListModel = self.postListModel {
                            postListModel.commentCount! += 1
                            self.updateAndDeletePostCompletionBlock?(postListModel, false)
                        }
                    }else {
                        self.uploadMediaFileOnAWS(isEdit: isEdit, isPostComment: true, mediaName: self.formattedText, commentID: postId)
                    }
                }
            }else {
                
                let firstComment = CommentDataModel(id: "1", userId: UserModel.main.uid, firstName: UserModel.main.firstName, lastName: UserModel.main.lastName, profilePicture: UserModel.main.profilepic, description:  formattedText, media: [], replies: [], isCommentPosting: false, selctedAssetsToLoad: [], mention: self.mentionIds, updated: "", commentLavel: .first)
                
                commentDetailsVMObj.commentsListViewModel.append(CommentCellViewModel(model: firstComment))//, at: 0)
                
                if let postId = self.postListModel?._id {
                    let postCommentAPIModel = PostCommentAPIModel(isPostComment: true, mainParentId: "", parentId: postId, description: self.formattedText, mediaType: .none, mediaURL: "", thumbURL: "", isEdit: isEdit, mention: self.mentionIds)
                    commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: nil)
                    
                    if let postListModel = self.postListModel {
                        postListModel.commentCount! += 1
                        self.updateAndDeletePostCompletionBlock?(postListModel, false)
                    }
                }
            }
            
        }else {
            if self.isReply {
                
                if isSelectedMediaFile {
                    var parentID = ""
                    var mainParentID = ""
                    
                    if data.commentLavel == .first {
                        parentID = data.id
                        mainParentID = data.id
                        
                        let filterComment = commentDetailsVMObj.commentsListViewModel.filter{$0.id == data.id}
                        filterComment.first?.localCommentCount += 1
                        filterComment.first?.replies.append(CommentCellViewModel(model: CommentDataModel(id: "1", userId: UserModel.main.uid, firstName: UserModel.main.firstName, lastName: UserModel.main.lastName, profilePicture: UserModel.main.profilepic, description:  self.formattedText, media: [CommentMediaModel(url: isSelectedGIFURL, mediaType: isSelectedGIFURL.isEmpty ? "GIF" : "image", thumb: "")], replies: [], isCommentPosting: false, selctedAssetsToLoad: selctedAssetsToLoad, mention: self.mentionIds, updated: "", commentLavel: .second)))//, at: 0)
                        
                        if !self.isSelectedGIFURL.isEmpty {
                            
                            let postCommentAPIModel = PostCommentAPIModel(isPostComment: false, mainParentId: mainParentID, parentId: self.data.id, description: self.formattedText, mediaType: .image, mediaURL: self.isSelectedGIFURL, thumbURL: "", isEdit: isEdit, mention: self.mentionIds)
                            
                            commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: self.data)
                            
                            if let postListModel = self.postListModel {
                                postListModel.commentCount! += 1
                                self.updateAndDeletePostCompletionBlock?(postListModel, false)
                            }
                            
                        }else {
                            self.uploadMediaFileOnAWS(isEdit: isEdit, isPostComment: false, mediaName: self.formattedText, currentCommentData:  self.data, commentID: data.id)
                        }
                    }else if data.commentLavel == .second  {
                        parentID = data.id
                        mainParentID = data.id
                        
                        let filterComment = commentDetailsVMObj.commentsListViewModel.flatMap{$0.replies.filter{$0.id == data.id}}
                        filterComment.first?.localCommentCount += 1
                        filterComment.first?.replies.append(CommentCellViewModel(model: CommentDataModel(id: "1", userId: UserModel.main.uid, firstName: UserModel.main.firstName, lastName: UserModel.main.lastName, profilePicture: UserModel.main.profilepic, description:  self.formattedText, media: [CommentMediaModel(url: isSelectedGIFURL, mediaType: isSelectedGIFURL.isEmpty ? "GIF" : "image", thumb: "")], replies: [], isCommentPosting: false, selctedAssetsToLoad: selctedAssetsToLoad, mention: self.mentionIds, updated: "", commentLavel: .second)))//, at: 0)
                        
                        filterComment.first?.replies.forEach{$0.isExpand = true}
                        
                        if !self.isSelectedGIFURL.isEmpty {
                            
                            let postCommentAPIModel = PostCommentAPIModel(isPostComment: false, mainParentId: mainParentID, parentId: parentID, description: self.formattedText, mediaType: .image, mediaURL: self.isSelectedGIFURL, thumbURL: "", isEdit: isEdit, mention: self.mentionIds)
                            
                            commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: self.data)
                            
                            if let postListModel = self.postListModel {
                                postListModel.commentCount! += 1
                                self.updateAndDeletePostCompletionBlock?(postListModel, false)
                            }
                            
                        }else {
                            self.uploadMediaFileOnAWS(isEdit: isEdit, isPostComment: false, mediaName: self.formattedText, currentCommentData:  self.data, commentID: data.id)
                        }
                    } else {
                        parentID = data.parentID
                        mainParentID = data.id
                        
                        let filterComment = commentDetailsVMObj.commentsListViewModel.flatMap { comment in
                            comment.replies.filter { $0.replies.contains { $0.id == data.id } }
                        }
                        
                        filterComment.first?.localCommentCount += 1
                        filterComment.first?.replies.append(CommentCellViewModel(model: CommentDataModel(id: "1", userId: UserModel.main.uid, firstName: UserModel.main.firstName, lastName: UserModel.main.lastName, profilePicture: UserModel.main.profilepic, description:  self.formattedText, media: [CommentMediaModel(url: isSelectedGIFURL, mediaType: isSelectedGIFURL.isEmpty ? "GIF" : "image", thumb: "")], replies: [], isCommentPosting: false, selctedAssetsToLoad: selctedAssetsToLoad, mention: self.mentionIds, updated: "", commentLavel: .second)))//, at: 0)
                        
                        filterComment.first?.replies.forEach{$0.isExpand = true}
                        
                        if !self.isSelectedGIFURL.isEmpty {
                            
                            let postCommentAPIModel = PostCommentAPIModel(isPostComment: false, mainParentId: mainParentID, parentId: parentID, description: self.formattedText, mediaType: .image, mediaURL: self.isSelectedGIFURL, thumbURL: "", isEdit: isEdit, mention: self.mentionIds)
                            
                            commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: self.data)
                            
                            if let postListModel = self.postListModel {
                                postListModel.commentCount! += 1
                                self.updateAndDeletePostCompletionBlock?(postListModel, false)
                            }
                            
                        }else {
                            self.uploadMediaFileOnAWS(isEdit: isEdit, isPostComment: false, mediaName: self.formattedText, currentCommentData:  self.data, commentID: data.id)
                            
                        }
                    }
                }else {
                    var parentID = ""
                    var mainParentID = ""
                    if data.commentLavel == .first {
                        parentID = data.id
                        mainParentID = data.id
                        let filterComment = commentDetailsVMObj.commentsListViewModel.filter{$0.id == data.id}
                        filterComment.first?.localCommentCount += 1
                        filterComment.first?.replies.append(CommentCellViewModel(model: CommentDataModel(id: data.id, userId: UserModel.main.uid, firstName: UserModel.main.firstName, lastName: UserModel.main.lastName, profilePicture: UserModel.main.profilepic, description:  formattedText, media: [], replies: [], isCommentPosting: false, selctedAssetsToLoad: [], mention: self.mentionIds, updated: data.model.updated ?? "", commentLavel: .second)))//, at: 0)
                        
                    }else if data.commentLavel == .second{
                        parentID = data.id
                        mainParentID = data.id
                        let filterComment = commentDetailsVMObj.commentsListViewModel.flatMap{$0.replies.filter{$0.id == data.id}}
                        filterComment.first?.localCommentCount += 1
                        filterComment.first?.replies.append(CommentCellViewModel(model: CommentDataModel(id: data.id, userId: UserModel.main.uid, firstName: UserModel.main.firstName, lastName: UserModel.main.lastName, profilePicture: UserModel.main.profilepic, description:  formattedText, media: [], replies: [], isCommentPosting: false, selctedAssetsToLoad: [], mention: self.mentionIds, updated: data.model.updated ?? "", commentLavel: .second)))//, at: 0)
                        
                        filterComment.first?.replies.forEach{$0.isExpand = true}
                        
                    }else {
                        parentID = data.parentID
                        mainParentID = data.id
                        // let filterComment = commentDetailsVMObj.commentsListViewModel.flatMap{$0.replies.filter{$0.id == data.id}}
                        let filterComment = commentDetailsVMObj.commentsListViewModel.flatMap { comment in
                            comment.replies.filter { $0.replies.contains { $0.id == data.id } }
                        }
                        filterComment.first?.localCommentCount += 1
                        filterComment.first?.replies.append(CommentCellViewModel(model: CommentDataModel(id: data.id, userId: UserModel.main.uid, firstName: UserModel.main.firstName, lastName: UserModel.main.lastName, profilePicture: UserModel.main.profilepic, description:  formattedText, media: [], replies: [], isCommentPosting: false, selctedAssetsToLoad: [], mention: self.mentionIds, updated: data.model.updated ?? "", commentLavel: .second)))//, at: 0)
                        
                        filterComment.first?.replies.forEach{$0.isExpand = true}
                        
                    }
                    
                    let postCommentAPIModel = PostCommentAPIModel(isPostComment: false, mainParentId: mainParentID, parentId: parentID, description: self.formattedText, mediaType: .none, mediaURL: "", thumbURL: "", isEdit: isEdit, mention: self.mentionIds)
                    
                    commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: self.data)
                    if let postListModel = self.postListModel {
                        postListModel.commentCount! += 1
                        self.updateAndDeletePostCompletionBlock?(postListModel, false)
                    }
                }
            }else { //Edit Comment
                switch data.commentLavel {
                case .none:
                    break
                case .first:
                    let filterComment = self.commentDetailsVMObj.commentsListViewModel.filter{$0.id == data.id}
                    let filterIndex = self.commentDetailsVMObj.commentsListViewModel.firstIndex{$0 === filterComment.first} ?? 0
                    self.commentDetailsVMObj.commentsListViewModel[filterIndex].description = formattedText
                    self.commentDetailsVMObj.commentsListViewModel[filterIndex].isPostingComment = false
                case .second:
                    let filterComment = self.commentDetailsVMObj.commentsListViewModel.flatMap{$0.replies.filter{$0.id == data.id}}
                    filterComment.first?.description = formattedText
                    filterComment.first?.isPostingComment = false
                case .third:
                    let filterComment = self.commentDetailsVMObj.commentsListViewModel.flatMap{$0.replies.flatMap{$0.replies .filter{$0.id == data.id}}}
                    filterComment.first?.description = formattedText
                    filterComment.first?.isPostingComment = false
                }
                
                if isSelectedMediaFile {
                    if !self.isSelectedGIFURL.isEmpty {
                        let postCommentAPIModel = PostCommentAPIModel(isPostComment: true, mainParentId: "", parentId: self.data.id, description: self.formattedText, mediaType: .image, mediaURL: self.isSelectedGIFURL, thumbURL: "", isEdit: isEdit, mention: self.mentionIds)
                        
                        commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: self.data)
                    }else {
                        self.uploadMediaFileOnAWS(isEdit: isEdit, isPostComment: true, mediaName: self.formattedText, currentCommentData: self.data, commentID: self.data.id)
                    }
                    
                }else{
                    let postCommentAPIModel = PostCommentAPIModel(isPostComment: false, mainParentId: "", parentId: self.data.id, description: self.formattedText, mediaType: .none, mediaURL: "", thumbURL: "", isEdit: isEdit, mention: self.mentionIds)
                    commentDetailsVMObj.postComment(apiModel: postCommentAPIModel, viewModel: self.data,isMediaEmpty:isEditMediaEmpty)
                }
                
                
            }
            
        }
        self.isSelectForEdit = false
        self.isSelectedMediaFile = false
        self.commentInputTextView.text = ""
//        self.commentInputTextView.setMentionText("",font:AppFonts.SourceSansProRegular.withSize(17), color:AppColors.mentionColor)
        self.handleConstraintsIfTextEmpty(inputText: "")
        self.sendButtonImageView.isHidden = true
        self.sendButtonWidthConstraints.constant = 0.0
        self.commentInputTextView.isScrollEnabled = false
        self.commentInputTextViewBottomConstraints.constant = 5.0
        self.commentInputTextViewTrailingConstraints.constant = 100.0
        self.commentAttachedFileImageView.image = nil
        self.attachmentHeaderTop.constant = 0
        self.crossButton.isHidden = true
        self.commentAttachedFileHeightConstraints.constant = 0.0
        self.isSelectedGIFURL = ""
        if isEdit || isReply {
            self.reloadParticularTableViewRow()
        }else {
            self.reloadTableView()
            if !commentDetailsVMObj.commentsListViewModel.isEmpty{
                self.commentDetailsTableView.scrollToBottomm()
            }
        }
        self.isReply = false
        
        AnalyticsManager.shared.trackEvent(name: "Add_Comment", parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
    }
    
    private func editComment(viewModel: CommentCellViewModel) {
        placeholderLabel.isHidden = true
        self.data = viewModel
        let mediaCount = data.model.media?.count ?? 0
        if mediaCount != 0 && self.data.isMediaAvailable{
            if data.mediaType == .video {
                self.commentAttachedFileImageView.setImage_kf_loader(imageString: data.model.media?.first?.thumb ?? "" , placeHolderImage: nil)
            }else{
                self.commentAttachedFileImageView.setImage_kf_loader(imageString: data.mediaURL , placeHolderImage: nil)
            }
            self.commentAttachedFileHeightConstraints.constant = 75.0
            self.crossButton.isHidden = false
            self.attachmentHeaderTop.constant = 10
        }
        
        let pastedText = self.data.description ?? ""
        self.isSelectForEdit = true
        self.commentInputTextView.textColor = AppColors.rgb35_31_32
        self.mentionIds = viewModel.mention
        
        // CRITICAL FIX: Use regex to find and replace mentions, even when followed by letters/numbers
        // Simple string replacement fails when mentions are followed by letters/numbers
        var newTextt: String = pastedText
        let users = viewModel.mention.compactMap {$0.name}
        tagPersons.removeAll()
        
        // Build an array of mention names for replacement
        var mentionNames: [String] = []
        for word in users {
            let cc = word.replace(string: "@", withString:"")
            tagPersons.append(cc)
            mentionNames.append(cc)
        }
        
        // Sort by length (longest first) to handle multi-word mentions correctly
        mentionNames.sort { $0.count > $1.count }
        
        // Use regex to find and replace each mention, handling cases where mention is followed by letters/numbers
        for nameWithoutAt in mentionNames {
            // Escape the mention name for regex
            let escapedName = NSRegularExpression.escapedPattern(for: nameWithoutAt)
            // Pattern: @name (match the mention name exactly, regardless of what follows)
            // Use negative lookbehind to ensure @ is not part of a word character before it
            let pattern = "(?<!\\w)@\(escapedName)"
            
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) {
                let nsString = newTextt as NSString
                let matches = regex.matches(in: newTextt, options: [], range: NSRange(location: 0, length: nsString.length))
                
                // Replace matches in reverse order to preserve indices
                for match in matches.reversed() {
                    let matchRange = match.range(at: 0)
                    // Replace "@name" with "[name]" - only replace the mention part, not what follows
                    newTextt = (newTextt as NSString).replacingCharacters(in: matchRange, with: "[\(nameWithoutAt)]")
                }
            }
        }
        
        commentInputTextView.setMentionText(newTextt,
                                             pattern: .mention,
                                             prefixMention: "")
        
        // Sync with mentionManager
        mentionManager.highlights = commentInputTextView.highlightUsers
        mentionManager.mentionIds = mentionIds
        mentionManager.tagPersons = tagPersons
        mentionManager.taggedIds = taggedIds
        
        // CRITICAL FIX: Rebuild mentions from the actual text to ensure mentions followed by letters/numbers are found
        mentionManager.rebuildMentionsFromText(allowFindUnknownMentions: true)
        
        // Sync arrays after rebuild
        mentionIds = mentionManager.mentionIds
        tagPersons = mentionManager.tagPersons
        taggedIds = mentionManager.taggedIds
        
        mentionManager.refresh()
        
        self.commentTexxt = pastedText
        self.sendButtonWidthConstraints.constant = pastedText == "" ? 0.0 : 30.0
        self.sendButtonImageView.isHidden = pastedText == "" ? true : false
        self.messgeClearButton.isHidden = pastedText == "" ? true : false
        
        self.commentInputTextView.becomeFirstResponder()
        self.commentInputTextView.sizeToFit()
        
        let expectedHeight = self.commentInputTextView.sizeThatFits(CGSize(width: self.commentInputTextView.frame.size.width, height: CGFloat.greatestFiniteMagnitude)).height
        if  self.commentInputTextView.numberOfLines > 6 {
            self.commentInputTextView.isScrollEnabled = true
            commentInputTextViewHeightConstraints.constant = 165.0
        }else {
            self.commentInputTextView.isScrollEnabled = false
            commentInputTextViewHeightConstraints.constant = expectedHeight > 32 ? expectedHeight : 33
        }
        
        self.commentInputTextViewBottomConstraints.constant = self.commentInputTextView.text.count > 20 ? 35.0 : 5.0
        self.commentInputTextViewTrailingConstraints.constant = 5.0
        self.handleConstraintsIfTextEmpty(inputText: pastedText)
        
    }
    
    private func deleteComment(commentID: String, viewModel: CommentCellViewModel) {
        self.commentDetailsVMObj.deleteComment(commentId: commentID, viewModel: viewModel)
    }
    
    private func hideUnhideComment(viewModel: CommentCellViewModel, indexPath: IndexPath) {
        self.reloadParticularTableViewRow()
        self.commentDetailsVMObj.hideComment(commentId: viewModel.id, isHide: viewModel.isHidden)
    }
    
    func showActionSheetForPost(postId : String,reportUserID:String, name:String="") {
        let alert = UIAlertController(title: "\(LocalizedString.reportPost.localized)\nWe won’t let \(name) know who reported this.", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: LocalizedString.itsASpam.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 0,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.itsInAppropriate.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 1,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.hateSpeech.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 2,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.defamation.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 3,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.incitement.localized, style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 4,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.scam.localized, style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 5,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: "Something Else", style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 6,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler:nil))
        self.present(alert, animated: true, completion: nil)
    }
    
    private func showActionSheet(commentId : String, reportUserID:String,userName:String) {
        let name = userName
        let alert = UIAlertController(title: "Report comment\nWe won’t let \(name) know who reported this.", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: LocalizedString.itsASpam.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlertForComment(postId: commentId, parentReason: 0,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.itsInAppropriate.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlertForComment(postId: commentId, parentReason: 1,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.hateSpeech.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlertForComment(postId: commentId, parentReason: 2,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.defamation.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlertForComment(postId: commentId, parentReason: 3,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.incitement.localized, style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlertForComment(postId: commentId, parentReason: 4,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.scam.localized, style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlertForComment(postId: commentId, parentReason: 5,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: "Something Else", style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlertForComment(postId: commentId, parentReason: 6,reportUserID:reportUserID)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler:nil))
        self.present(alert, animated: true, completion: nil)
    }
    
    private func showAlert(postId : String, parentReason: Int, reportUserID: String) {
        showAlert(title: LocalizedString.reportPostTitle.localized,
                  msg: LocalizedString.reportPostMsg.localized,
                  cancelTitle: LocalizedString.cancel.localized,
                  actionTitle: LocalizedString.report.localized,
                  actioncompletion: {
            self.commentDetailsVMObj.reportComment(commentId: postId, parentReason: parentReason, to: reportUserID, isPostReport: self.isPostReport)
        }, cancelcompletion: nil)
    }
    
    private func showAlertForComment(postId : String, parentReason: Int, reportUserID: String) {
        showAlert(title: "Are you sure you want to report this comment?",
                  msg: "We will reach out to this user to keep our community safe?",
                  cancelTitle: LocalizedString.cancel.localized,
                  actionTitle: LocalizedString.report.localized,
                  actioncompletion: {
            self.commentDetailsVMObj.reportComment(commentId: postId, parentReason: parentReason, to: reportUserID, isPostReport: self.isPostReport)
        }, cancelcompletion: nil)
    }
    
    
    /// Restores mention highlighting for pasted text by parsing and highlighting ALL mentions found
    private func restoreMentionsInPastedText(pastedText: String, insertLocation: Int, textLength: Int) {
        // Use regex to find all mentions in pasted text (format: @Name)
        // Pattern matches @ followed by characters (including spaces) until another @, end of string, or newline
        // Removed \\s from lookahead so it doesn't stop at spaces within the mention
        let mentionPattern = "@([\\w\\d\\sㄱ-ㅎㅏ-ㅣ가-힣.]+?)(?=@|$|\\n)"
        guard let regex = try? NSRegularExpression(pattern: mentionPattern, options: []) else {
            return
        }
        
        let nsString = pastedText as NSString
        let matches = regex.matches(in: pastedText, options: [], range: NSRange(location: 0, length: nsString.length))
        
        // Get current text after paste
        let currentText = commentInputTextView.text ?? ""
        let currentNsString = currentText as NSString
        
        // Process each mention found in pasted text - highlight ALL mentions, not just ones in mentionIds
        for match in matches {
            if match.numberOfRanges > 1 {
                let mentionNameRange = match.range(at: 1) // Get the name without "@"
                let fullMentionRange = match.range(at: 0) // Full mention with "@"
                
                if mentionNameRange.location != NSNotFound {
                    let mentionName = nsString.substring(with: mentionNameRange).trimmingCharacters(in: .whitespaces)
                    
                    // Calculate the range in the current text
                    // The mention was at fullMentionRange.location in pastedText
                    // After insertion/replacement, it's at insertLocation + fullMentionRange.location
                    let mentionText = "@\(mentionName)"
                    let adjustedLocation = insertLocation + fullMentionRange.location
                    let adjustedRange = NSRange(location: max(0, adjustedLocation), length: mentionText.utf16.count)
                    
                    // Verify the range is valid and matches the expected text
                    if adjustedRange.location + adjustedRange.length <= currentNsString.length {
                        let rangeText = currentNsString.substring(with: adjustedRange)
                        if rangeText.lowercased() == mentionText.lowercased() {
                            // Check if this range doesn't already exist or overlap with existing highlights
                            let hasOverlap = highlightUserss.contains { existingRange in
                                let existing = existingRange.1
                                return (adjustedRange.location >= existing.location && adjustedRange.location < existing.location + existing.length) ||
                                       (existing.location >= adjustedRange.location && existing.location < adjustedRange.location + adjustedRange.length)
                            }
                            
                            if !hasOverlap {
                                // Add to highlightUserss to show visual highlighting
                                highlightUserss.append((mentionName, adjustedRange))
                                
                                // Try to find matching mention in existing mentionIds by comparing names (case-insensitive)
                                if let existingMention = mentionIds.first(where: { mention in
                                    let storedName = (mention.name ?? "").replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
                                    return storedName.lowercased() == mentionName.lowercased()
                                }) {
                                    // Found existing mention - add to tracking arrays if not already there
                                    if !tagPersons.contains(where: { $0.lowercased() == mentionName.lowercased() }) {
                                        tagPersons.append(mentionName)
                                        if let userId = existingMention.userId {
                                            taggedIds.append(userId)
                                        }
                                        // Don't duplicate mentionIds - it might already exist
                                        if !mentionIds.contains(where: { $0.userId == existingMention.userId && $0.name == existingMention.name }) {
                                            mentionIds.append(existingMention)
                                        }
                                    }
                                } else {
                                    // Mention not found in existing list - still highlight it visually
                                    // Add to tagPersons for tracking, but without userId (will need to be resolved later if needed)
                                    if !tagPersons.contains(where: { $0.lowercased() == mentionName.lowercased() }) {
                                        tagPersons.append(mentionName)
                                        // Note: We don't add to mentionIds/taggedIds here as we don't have userId
                                        // The mention will be visually highlighted but won't be submitted unless resolved
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        
        // Sort highlightUserss by location
        highlightUserss.sort(by: { $0.1.location < $1.1.location })
        
        // Refresh to apply highlighting
        refresh()
    }
    
    private func handleConstraintsIfTextEmpty(inputText: String) {
        if inputText.isEmpty{
            self.commentInputTextView.textColor = AppColors.rgb35_31_32
            autoCompleteV.isHidden = true
            IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        }
        
        let expectedHeight = self.commentInputTextView.sizeThatFits(CGSize(width: self.commentInputTextView.frame.size.width, height: CGFloat.greatestFiniteMagnitude)).height
        
        if expectedHeight > 165.0 {
            self.commentInputTextView.isScrollEnabled = true
            self.commentInputTextViewHeightConstraints.constant = 165.0
        }else {
            self.commentInputTextView.isScrollEnabled = true
            let numberOfChars = inputText.count
            if self.commentInputTextView.text == placeHolder || inputText == "\n" {
                //self.commentInputTextView.text = placeHolder
                self.commentInputTextViewHeightConstraints.constant = 33.0
                self.commentInputTextView.textColor = UIColor.lightGray
                self.commentInputTextView.resignFirstResponder()
                self.messgeClearButton.isHidden = true
                
            }else {
                if inputText.isEmpty {
//                    self.mentionIds.removeAll()
//                    self.tagPersons.removeAll()
//                    self.taggedIds.removeAll()
                    self.commentInputTextViewHeightConstraints.constant = 33.0
                }else{
                    self.commentInputTextViewHeightConstraints.constant = expectedHeight > 32 ? expectedHeight : 45.5
                }
            }
            let fontSize =  UIFont.preferredFont(forTextStyle: .body)
            if fontSize.pointSize > 18.0{
                self.commentInputTextViewBottomConstraints.constant = numberOfChars > 20 ? 40.0 : 10.0
            }else{
                self.commentInputTextViewBottomConstraints.constant = numberOfChars > 20 ? 40.0 : 5.0
            }
            self.commentInputTextViewTrailingConstraints.constant = numberOfChars > 20 ? 5.0 : 75.0
        }
    }
    
    
}

//MARK:- IBActions

extension PuurCommentDetailsVC {
    
    @IBAction func didTapOnCrossButtonAction(_ sender: UIButton) {
        self.commentAttachedFileImageView.image = nil
        self.crossButton.isHidden = true
        self.attachmentHeaderTop.constant = 0
        self.commentAttachedFileHeightConstraints.constant = 0.0
        isSelectedGIFURL = ""
        isSelectedMediaFile = false
        isEditMediaEmpty = true
    }
    
    @IBAction func didTapOnCameraButtonAction(_ sender: UIButton) {
//        if UserModel.main.firstName.isBlank{
//            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
//                           msg: LocalizedString.nameEmailRequiredForComment.localized){
//                self.dismiss(animated: true)
//                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
//                self.navigationController?.pushViewController(nextVc, animated: true)
//            }
//        }
        self.alertForAttachment()
    }
    
    @IBAction func didTapOnGIFButtonAction(_ sender: UIButton) {
//        if UserModel.main.firstName.isBlank{
//            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
//                           msg: LocalizedString.nameEmailRequiredForComment.localized){
//                self.dismiss(animated: true)
//                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
//                self.navigationController?.pushViewController(nextVc, animated: true)
//            }
//        }
        self.gifButtonTapped()
    }
    
    @IBAction func didTapOnSendButtonAction(_ sender: UIButton) {
//        if UserModel.main.firstName.isBlank{
//            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
//                           msg: LocalizedString.nameEmailRequiredForComment.localized){
//                self.dismiss(animated: true)
//                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
//                self.navigationController?.pushViewController(nextVc, animated: true)
//            }
//        }
        
        if commentInputTextView.text.isBlank && !isSelectedMediaFile{
            return
        }
        self.sendComment(isEdit: isSelectForEdit)
    }
    
    @IBAction func didTapOnBackButtonAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func didTapOnThreeDotsButtonAction(_ sender: UIButton) {
        self.didTapOnThreeDotsFunctionality()
    }
    
    @IBAction func openProfileBtn(_ sender: UIButton) {
        if !(postListModel?.isAdminPost ?? false){
            self.pushToUserProfileVC(userID: self.userID)
        }
        
    }
}

//MARK:- UITableViewDataSource Methods

extension PuurCommentDetailsVC: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if postListModel != nil {
            return commentDetailsVMObj.commentsListCount + 1
        }
        return 0
    }
    
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.row == 0 {
            if postListModel != nil {
                var cell: UITableViewCell
                if postListModel?.isAdminPuurPost ?? false {
                    cell = commentDetailsTableView.dequeueCell(with: AdminPuurDetailHeaderCell.self, indexPath: indexPath)
                } else {
                    cell = commentDetailsTableView.dequeueCell(with: CommentDetailsHeaderCell.self, indexPath: indexPath)
                }
                
                if let adminCell = cell as? AdminPuurDetailHeaderCell {
                    printDebug("line 840\(postListModel?.likeType ?? "")")
                    adminCell.isAdminPosts = true
                    adminCell.setCellData(model: postListModel)
                    adminCell.setCellDataFirst(model: postListModel)
                    adminCell.attachmentCollView.reloadData()
                    adminCell.didTapOnWriteComment = { [weak self] model in
                        guard let self = self else { return }
                        if !taggedIds.isEmpty {
                            self.mentionIds.removeAll()
                            self.tagPersons.removeAll()
                            self.taggedIds.removeAll()
                        }
                        self.commentInputTextView.text = ""
                        self.isReply = false
                        self.isSelectForEdit = false
                        self.data = nil
                        self.handleConstraintsIfTextEmpty(inputText: "")
                        self.commentInputTextView.becomeFirstResponder()
                    }
                    
                    adminCell.didTapOnShareComment = { [weak self] in
                        guard let self = self else { return }
                        self.commentInputTextView.resignFirstResponder()
                        self.model.presentFBShareController(on: self, description: self.postListModel?.description ?? "", objUUID: self.postListModel?._id ?? "")
                    }
                    
                    adminCell.tapOnVideoPost = { [weak self] videoURL in
                        guard let self = self else { return }
                        self.playPostVideo(videoPostUrl: videoURL)
                    }
                    
                    adminCell.allReactionsTapHandler = { [weak self] in
                        guard let self = self else { return }
                        self.pushToPostReactionListVC()
                    }
                    
                    adminCell.didTapOnLikeComment = { [weak self] model in
                        guard let self = self else { return }
                        if let data = self.postListModel {
                            printDebug("line 869\(model.likeType)")
                            self.postListModel = model
                            self.updateAndDeletePostCompletionBlock?(model, false)
                        }
                        self.commentDetailsTableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
                    }
                    
                    return adminCell
                } else if let commentCell = cell as? CommentDetailsHeaderCell {
                    printDebug("line 840\(postListModel?.likeType ?? "")")
                    commentCell.setCellData(model: postListModel)
                    commentCell.setCellDataFirst(model: postListModel)
                    commentCell.attachmentCollView.reloadData()
                    commentCell.didTapOnWriteComment = { [weak self] model in
                        guard let self = self else { return }
                        if !taggedIds.isEmpty {
                            self.mentionIds.removeAll()
                            self.tagPersons.removeAll()
                            self.taggedIds.removeAll()
                        }
                        self.commentInputTextView.text = ""
                        self.isReply = false
                        self.isSelectForEdit = false
                        self.data = nil
                        self.handleConstraintsIfTextEmpty(inputText: "")
                        self.commentInputTextView.becomeFirstResponder()
                    }
                    
                    commentCell.didTapOnShareComment = { [weak self] in
                        guard let self = self else { return }
                        self.commentInputTextView.resignFirstResponder()
                        self.model.presentFBShareController(on: self, description: self.postListModel?.description ?? "", objUUID: self.postListModel?._id ?? "")
                    }
                    
                    commentCell.tapOnVideoPost = { [weak self] videoURL in
                        guard let self = self else { return }
                        self.playPostVideo(videoPostUrl: videoURL)
                    }
                    
                    commentCell.allReactionsTapHandler = { [weak self] in
                        guard let self = self else { return }
                        self.pushToPostReactionListVC()
                    }
                    
                    commentCell.didTapOnLikeComment = { [weak self] model in
                        guard let self = self else { return }
                        if let data = self.postListModel {
                            printDebug("line 869\(model.likeType)")
                            self.postListModel = model
                            self.updateAndDeletePostCompletionBlock?(model, false)
                        }
                        self.commentDetailsTableView.reloadRows(at: [IndexPath(row: 0, section: 0)], with: .none)
                    }
                    
                    return commentCell
                }
            }
            
            return UITableViewCell()
        }
        
        
        guard let cell: FirstLevelCommentCell = tableView.dequeueReusableCell(withIdentifier: FirstLevelCommentCell.identifier) as? FirstLevelCommentCell else {
            
            return UITableViewCell()
        }
        cell.tableVieww = self.commentDetailsTableView
        cell.postDetailModel = postListModel
        cell.setCellData(commentCellVM: commentDetailsVMObj.getModel(index: indexPath.row - 1))
        
        cell.didTapOnReplyComment = {[weak self] model in
            guard let `self` = self else { return  }
            self.placeholderLabel.isHidden = true
            self.indexPath = indexPath
            self.isReply = true
            self.data = model
            self.isSelectForEdit = false
            if model.commentLavel == .first || model.commentLavel == .second || model.commentLavel == .third{
                if UserModel.main.uid == model.userID{
                    self.commentInputTextView.text = ""
                    self.commentInputTextView.becomeFirstResponder()
                    return
                }
                if let userName = model.userName {
                    self.commentInputTextView.textColor = AppColors.rgb35_31_32
                    self.commentInputTextView.text = ""
                    self.commentInputTextView.insert(to:"\(userName)", prefixMention: "")
                    mentionManager.highlights = commentInputTextView.highlightUsers
                    mentionManager.mentionIds = mentionIds
                    mentionManager.tagPersons = tagPersons
                    mentionManager.taggedIds = taggedIds
                    commentTexxt = userName
                    self.mentionIds.append(CommentMentionModel(userId: model.userID, name: "@\(userName)"))
                    self.tagPersons.append(userName)
                    self.taggedIds.append(model.userID)
                    mentionManager.mentionIds = self.mentionIds
                    mentionManager.tagPersons = self.tagPersons
                    mentionManager.taggedIds = self.taggedIds
                    mentionManager.refresh()
                    printDebug("==>>\(self.tagPersons)")
                }else{
                    self.commentInputTextView.becomeFirstResponder()
                }
            }
            self.commentInputTextView.becomeFirstResponder()
        }
        
        cell.reloadMoreComment = {[weak self] in
            guard let `self` = self else { return }
            self.indexPath = indexPath
            self.reloadTableView()
        }
        
        cell.tapOnVideoPost = { [weak self] videoURL in
            guard let `self` = self else { return }
            self.playPostVideo(videoPostUrl: videoURL)
        }
        
        cell.tapOnReactionImage = {[weak self] modelData in
            let reactionListVC = PostReactionListVC.instantiate(fromAppStoryboard: .FeedPost)
            reactionListVC.modalPresentationStyle = .overCurrentContext
            //                reactionListVC.model = modelData
            reactionListVC.model._id = modelData.id
            reactionListVC.isForPost = false
            reactionListVC.isFromCommentDetails = true
            self?.navigationController?.pushViewController(reactionListVC, animated: true)
        }
        
        cell.tapOnProfileImage = {[weak self] modelData in
            guard let `self` = self else { return }
            self.pushToUserProfileVC(userID: modelData.userID)
        }
        
        cell.didTapOnCommentActions = {[weak self] (parentViewModel, data, commentAction) in
            guard let self = self else { return  }
            switch commentAction {
            case .reply:
                placeholderLabel.isHidden = true
                self.indexPath = indexPath
                self.data = data
                self.isReply = true
                self.isSelectForEdit = false
                if let userName = data.userName {
                    self.commentInputTextView.textColor = AppColors.rgb35_31_32
                    if UserModel.main.firstName == data.firstName || data.firstName.isEmpty{
                        
                    }else{
                        
                        self.commentInputTextView.text = ""
                        self.commentInputTextView.insert(to:"\(userName)", prefixMention: "")
                        mentionManager.highlights = commentInputTextView.highlightUsers
                        mentionManager.mentionIds = mentionIds
                        mentionManager.tagPersons = tagPersons
                        mentionManager.taggedIds = taggedIds
                        commentTexxt = userName
                        self.mentionIds.append(CommentMentionModel(userId: data.userID, name: "@\(userName)"))
                        self.tagPersons.append(userName)
                        self.taggedIds.append(data.userID)
                        mentionManager.mentionIds = self.mentionIds
                        mentionManager.tagPersons = self.tagPersons
                        mentionManager.taggedIds = self.taggedIds
                        mentionManager.refresh()
                        printDebug("==>>\(self.tagPersons)")
                        
                    }
                }
                self.commentInputTextView.becomeFirstResponder()
            case .copy:
                let text = data.description ?? ""
                UIPasteboard.general.string = text.replacingOccurrences(of: "@", with: "")
            case .reportcomment:
                self.showActionSheet(commentId: data.id, reportUserID: data.userID,userName:data.userName ?? "")
            case .hide, .unhide:
                self.indexPath = indexPath
                data.isHidden = !data.isHidden
                self.hideUnhideComment(viewModel: data, indexPath: indexPath)
            case .edit:
                self.indexPath = indexPath
                self.editComment(viewModel: data)
            case .delete:
                self.showDeleteAlertWithCancel(title:"Delete Comment",msg: "Are you sure you want to permanently remove this comment?",
                                               completion: {[weak self] index in
                    guard let `self` = self else { return }
                    if index == 1 {
                        self.deleteComment(commentID: data.id, viewModel: data)
                        let subcount = data.commentCount
                        if var postListModel = self.postListModel {
                            if  postListModel.commentCount! != 0{
                                postListModel.commentCount!  -= (1 + subcount)
                            }
                            self.updateAndDeletePostCompletionBlock?(postListModel, false)
                        }
                    }
                })
            case .none:
                break
            }
            
        }
        
        cell.fetchSubCommentsListData = {[weak self] data in
            guard let `self` = self else { return  }
            self.indexPath = indexPath
            printDebug(data.commentCount)
            printDebug(data.commentCount / self.commentDetailsVMObj.limit)
            if (data.commentCount / self.commentDetailsVMObj.limit) == 1 {
                self.commentDetailsVMObj.subCommentNextHit = 1
            }
            
            if self.commentDetailsVMObj.subCommentNextHit == 0 {
                self.commentDetailsVMObj.subCommentNextHit = 1
            }
            
            self.commentDetailsVMObj.fetchSubCommentsListData(commentId: data.id, page: self.commentDetailsVMObj.subCommentNextHit, shouldAppend: true)
        }
        
        return cell
    }
    
}

//MARK:- UITableViewDelegate Methods

extension PuurCommentDetailsVC: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}


//MARK:- UITextViewDelegate Methods

extension PuurCommentDetailsVC: UITextViewDelegate {
//    func textViewShouldBeginEditing(_ textView: UITextView) -> Bool {
//        if UserModel.main.firstName.isBlank{
//            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
//                           msg: LocalizedString.nameEmailRequiredForComment.localized){
//                self.dismiss(animated: true)
//                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
//                self.navigationController?.pushViewController(nextVc, animated: true)
//            }
//            return false
//        }
//        return true
//    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        // For range deletions (e.g., Select All + backspace), preserve native delete behavior
        // so the full selected content is removed instead of just one overlapped mention.
        if text.isEmpty && range.length > 0 {
            replaceValues = (textView.text, range, text)
            return true
        }
        
        // CRITICAL FIX: Handle selection-based editing of mentions
        // When user selects part of a mention, we need to expand the range to include the entire mention
        var finalRange = range
        var finalReplacementText = text
        
        // Check if the selection overlaps with any mention
        for (mentionName, mentionRange) in mentionManager.highlights {
            let mentionStart = mentionRange.location
            let mentionEnd = mentionRange.location + mentionRange.length
            let selectionStart = range.location
            let selectionEnd = range.location + range.length
            
            // Check if selection overlaps with mention
            let overlaps = selectionStart < mentionEnd && selectionEnd > mentionStart
            
            if overlaps {
                // User has selected part of a mention - expand range to include entire mention
                finalRange = mentionRange
                
                // Handle different cases:
                // 1. User types whitespace -> remove entire mention
                // 2. User types character -> replace entire mention with that character
                // 3. User hits backspace -> remove entire mention
                if text.isEmpty || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    // Backspace or whitespace only -> remove entire mention
                    finalReplacementText = ""
                } else {
                    // User is typing -> replace entire mention with typed text
                    finalReplacementText = text
                }
                
                // Apply the replacement programmatically
                let currentText = textView.text ?? ""
                let nsString = currentText as NSString
                let newText = nsString.replacingCharacters(in: finalRange, with: finalReplacementText)
                
                // CRITICAL FIX: Remove the mention from highlights BEFORE replacing text
                // This prevents other mentions from being affected
                if let index = mentionManager.highlights.firstIndex(where: { $0.1 == mentionRange }) {
                    let (mentionName, _) = mentionManager.highlights[index]
                    mentionManager.highlights.remove(at: index)
                    
                    // Remove metadata only if no same-name mention remains highlighted.
                    // This preserves duplicate mentions when only one occurrence is edited/removed.
                    mentionManager.removeMentionMetadataIfUnused(mentionName: mentionName)
                }
                
                // Adjust ranges of other mentions that come after the replaced mention
                let lengthDiff = finalReplacementText.utf16.count - finalRange.length
                if lengthDiff != 0 {
                    mentionManager.highlights = mentionManager.highlights.map { (name, range) in
                        if range.location > finalRange.location {
                            // Mention comes after - shift its location
                            return (name, NSRange(location: max(0, range.location + lengthDiff), length: range.length))
                        }
                        return (name, range)
                    }
                }
                
                // Update text view
                textView.text = newText
                
                // Update text view
                textView.text = newText
                
                // Update cursor position
                let newCursorPosition = finalRange.location + finalReplacementText.utf16.count
                textView.selectedRange = NSRange(location: newCursorPosition, length: 0)
                
                // Store the modified range for handleTextChange
                replaceValues = (currentText, finalRange, finalReplacementText)
                
                // CRITICAL FIX: Sync arrays after removing mention
                tagPersons = mentionManager.tagPersons
                mentionIds = mentionManager.mentionIds
                taggedIds = mentionManager.taggedIds
                
                // Update UI
                let updatedText = newText
                sendButtonWidthConstraints.constant = updatedText == "" ? 0.0 : 30.0
                sendButtonImageView.isHidden = updatedText == "" ? true : false
                messgeClearButton.isHidden = updatedText == "" ? true : false
                
                let finalText = commentTexxt.count >= 1 ? updatedText : finalReplacementText
                commentTexxt = finalText
                self.handleConstraintsIfTextEmpty(inputText: finalText)
                
                if finalReplacementText.isBlank {
                    self.autoCompleteV.isHidden = true
                    IQKeyboardManager.shared.shouldResignOnTouchOutside = true
                }
                
                if finalText.isBlank {
                    mentionManager.clear()
                    tagPersons = mentionManager.tagPersons
                    mentionIds = mentionManager.mentionIds
                    taggedIds = mentionManager.taggedIds
                }
                
                // CRITICAL FIX: Refresh mention highlighting after text change
                // This ensures colors are properly applied and other mentions are correctly highlighted
                mentionManager.refresh()
                
                // textViewDidChange will be called automatically when we set textView.text above
                // Return false to prevent default text change behavior
                return false
            }
        }
        
        // No overlap with mentions - proceed with normal behavior
        replaceValues = (textView.text, range, text)
        let newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
        sendButtonWidthConstraints.constant = newText == "" ? 0.0 : 30.0
        sendButtonImageView.isHidden = newText == "" ? true : false
        messgeClearButton.isHidden = newText == "" ? true : false
        
        let finalText = commentTexxt.count >= 1 ? newText : text
        commentTexxt = finalText
        self.handleConstraintsIfTextEmpty(inputText: finalText)
        if text.isBlank{
            self.autoCompleteV.isHidden = true
            IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        }
        
        if finalText.isBlank{
            mentionManager.clear()
            // Sync arrays for backward compatibility
            tagPersons = mentionManager.tagPersons
            mentionIds = mentionManager.mentionIds
            taggedIds = mentionManager.taggedIds
        }
        
        return true
    }
    
    func textViewDidChange(_ textView: UITextView) {
        placeholderLabel?.isHidden = !textView.text.isEmpty
        
        // Handle mention changes
        if let range = replaceValues.range, let replacementText = replaceValues.replacementText {
            mentionManager.handleTextChange(
                range: range,
                replacementText: replacementText,
                oldText: replaceValues.oldText
            )
        }
        
        defer {
            replaceValues = (nil, nil, nil)
        }
        
        let textMsg = textView.text ?? ""
        if textMsg.isEmpty{
            messgeClearButton.isHidden = true
        }else{
            messgeClearButton.isHidden = false
        }
        backgroundViewShadows(sView: autoCompleteV)
        self.autoCompleteV.isHidden = (self.type == .Default)
        self.autoCompleteMgr.processString(textView.text, withSelectedRange: textView.selectedRange)
        if let pastedText = UIPasteboard.general.string, textView.text.contains(pastedText) {
            let totalLength = (textView.text).count
            if totalLength > 20{
                self.handleConstraintsIfTextEmpty(inputText: textView.text)
            }else{
                self.handleConstraintsIfTextEmpty(inputText: pastedText)
            }
        }else {
            self.handleConstraintsIfTextEmpty(inputText: textView.text)
        }
        
        // Sync arrays for backward compatibility after MentionManager processes changes
        tagPersons = mentionManager.tagPersons
        mentionIds = mentionManager.mentionIds
        taggedIds = mentionManager.taggedIds
    }
    
    
    private func backgroundViewShadows(sView:UIView) {
        sView.layer.cornerRadius = 3.0;
        sView.layer.masksToBounds = false
        sView.layer.shadowOffset = .zero
        sView.layer.shadowColor = UIColor.lightGray.cgColor
        sView.layer.shadowRadius = 8
        sView.layer.shadowOpacity = 0.4
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        //        if textView.text == placeHolder || textView.text == ""{
        //            messgeClearButton.isHidden = true
        //            textView.text = ""
        //            textView.textColor = AppColors.rgb35_31_32
        //  placeholderLabel?.isHidden = true
        self.autoCompleteV.isHidden = true
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        //        }
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        commentTexxt = textView.text
        //        if textView.text == "" {
        //            textView.text = placeHolder
        //            textView.textColor = UIColor.lightGray
        //        }
        placeholderLabel?.isHidden = !textView.text.isEmpty
        self.autoCompleteV.isHidden = true
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
    }
}


extension PuurCommentDetailsVC: UIScrollViewDelegate {
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView == commentDetailsTableView, !commentDetailsVMObj.isFetching, commentDetailsVMObj.nextHit  > 1 else { return }
        let contentSize = scrollView.contentSize.height
        let offSet = scrollView.contentOffset.y
        if contentSize - (scrollView.bounds.height + offSet) < 20{
            if let postId = postListModel?._id {
                commentDetailsTableView.showPaginationLoader(true)
                commentDetailsVMObj.fetchCommentsListData(postId: postId, page: commentDetailsVMObj.nextHit, shouldAppend: true, loader: false)
            }
        }
    }
    
}

class CommonClass {
    
    static func createCustom(firstText: String, secondText: String, third: String) -> NSMutableAttributedString {
        let firstAttributes: [NSAttributedString.Key: Any] = [.foregroundColor: UIColor.black, NSAttributedString.Key.font: UIFont.systemFont(ofSize: 15.0, weight: .bold)]
        let secondAttributes = [NSAttributedString.Key.foregroundColor: UIColor.black, NSAttributedString.Key.font: UIFont.systemFont(ofSize: 14.0, weight: .regular)]
        
        let thirdAttributes = [NSAttributedString.Key.foregroundColor: UIColor.darkGray, NSAttributedString.Key.font: UIFont.systemFont(ofSize: 14.0, weight: .regular)]
        
        let firstString = NSMutableAttributedString(string: "\(firstText) ", attributes: firstAttributes)
        let secondString = NSAttributedString(string: "\(secondText) ", attributes: secondAttributes)
        let thirdString = NSAttributedString(string: third, attributes: thirdAttributes)
        
        firstString.append(secondString)
        firstString.append(thirdString)
        
        return firstString
    }
    
}

extension PuurCommentDetailsVC {
    
    func addSymbolToString(originalString: String, namesArray: [String]) -> String {
        var modifiedString = originalString
        
        for name in namesArray {
            // Remove any existing "@" from the name to normalize it
            let normalizedName = name.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
            guard !normalizedName.isEmpty else { continue }
            
            let symbol = "@\(normalizedName)"
            let nameWithAt = "@\(normalizedName)"
            
            // Check if the name already appears with "@" prefix in the text
            // Use case-insensitive search to be safe
            if modifiedString.range(of: nameWithAt, options: [.caseInsensitive]) != nil {
                // Name already has "@" prefix, skip adding it
                continue
            }
            
            // Use regex with negative lookbehind to only replace names that don't already have "@" before them
            let escapedName = NSRegularExpression.escapedPattern(for: normalizedName)
            let pattern = "(?<!@)\(escapedName)"
            
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) {
                let nsString = modifiedString as NSString
                let range = NSRange(location: 0, length: nsString.length)
                modifiedString = regex.stringByReplacingMatches(in: modifiedString, options: [], range: range, withTemplate: symbol)
            } else {
                // Fallback: simple replacement (shouldn't happen, but just in case)
                modifiedString = modifiedString.replacingOccurrences(of: normalizedName, with: symbol)
            }
        }
        
        return modifiedString
    }
    
    
    func alertForAttachment(){
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        let cameraAction = UIAlertAction(title: "Camera", style: .default) { (action) in
            self.apiCalled = true
            self.captureImage(delegate: self, photoGallery: false, camera: true, removeImage: false, mediaType: [kUTTypeMovie as String, kUTTypeImage as String])
            //            if self.viewModel.selectedAssetArray.count == 10{
            //                CommonFunctions.showToastWithMessage("Maximum limit reached")
            //            }else{
            //                self.captureImage(delegate: self, photoGallery: false, camera: true, removeImage: false, mediaType: isOnlyVideo ? [kUTTypeMovie as String] : [kUTTypeImage as String])
            //            }
        }
        let galleryAction = UIAlertAction(title: "Gallery", style: .default) { (action) in
            self.checkAndOpenLibrary()
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        alert.addAction(cameraAction)
        alert.addAction(galleryAction)
        alert.addAction(cancelAction)
        DispatchQueue.main.async {
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    func checkAndOpenLibrary() {
        
        let authStatus = PHPhotoLibrary.authorizationStatus()
        switch authStatus {
        case .restricted:
            alertPromptToAllowCameraAccessViaSetting(LocalizedString.restrictedFromUsingLibrary.localized)
        case .denied:
            alertPromptToAllowCameraAccessViaSetting(LocalizedString.changePrivacySettingAndAllowAccessToLibrary.localized)
        case .authorized:
            self.showImagePicker()
        case .notDetermined:
            self.showImagePicker()
        case .limited:
            self.showImagePicker()
        @unknown default:
            break
        }
    }
}


extension PuurCommentDetailsVC :AVPlayerViewControllerDelegate {
    
    func playerViewControllerWillDismiss(_ playerViewController: AVPlayerViewController) {
        printDebug("Player view controller dismissed → cleaning up")
        playerViewController.player?.pause()
        playerViewController.player = nil
    }
    
    @objc func didfinishplaying(note : NSNotification){
        playerController?.dismiss(animated: true,completion: nil)
        playerController?.player?.pause()
        playerController?.player = nil

    }
    
    
    func playerViewController(_ playerViewController: AVPlayerViewController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        let currentviewController =  navigationController?.visibleViewController
        
        if currentviewController != playerViewController
        {
            currentviewController?.present(playerViewController,animated: true,completion:nil)
        }
    }
    
    func playPostVideo(videoPostUrl: String) {
        // Ensure previous player is cleaned up
        if let existingPlayer = playerController?.player {
            existingPlayer.pause()
            playerController?.player = nil
        }
        
        // Ensure playerController is created or reused correctly
        if playerController == nil {
            playerController = AVPlayerViewController()
        }
        
        // Set up the AVAudioSession
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
        } catch {
            printDebug("Failed to set AVAudioSessionCategoryPlayback.")
        }
        
        guard let videoURL = URL(string: videoPostUrl) else { return }
        let player = AVPlayer(url: videoURL)
        
        // Assign the new player to the playerController
        playerController?.player = player
        playerController?.allowsPictureInPicturePlayback = true
        playerController?.delegate = self
        playerController?.exitsFullScreenWhenPlaybackEnds = true
        
        // Start playback
        player.play()
        
        // Ensure audio session is using speaker
        try? AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
        
        // Present playerController
        if let playerController = playerController {
            self.present(playerController, animated: true, completion: nil)
        }
    }
    
}

extension PuurCommentDetailsVC: GiphyDelegate {
    func didSelectMedia(giphyViewController: GiphyViewController, media: GPHMedia, contentType: GPHContentType) {
        if let url = media.url(rendition: .fixedWidth, fileType: .gif) {
            self.selctedAssetsToLoad.removeAll()
            self.isSelectedGIFURL = url
            self.dismiss(animated: true)
            self.commentAttachedFileImageView.setImage_kf_loader(imageString: url , placeHolderImage: nil)
            self.commentAttachedFileHeightConstraints.constant = 75.0
            self.attachmentHeaderTop.constant = 10
            self.commentInputTextView.becomeFirstResponder()
            self.crossButton.isHidden = false
            self.isSelectedMediaFile = true
            self.sendButton.isHidden = false
            self.sendButtonImageView.isHidden = false
            self.sendButtonWidthConstraints.constant = 30.0
        }
    }
    
    func didSearch(for term: String) {
        //printDebug("your user made a search! ", term)
    }
    
    func didSelectMedia(giphyViewController: GiphyViewController, media: GPHMedia) {
        printDebug(media.url)
        GPHCache.shared.clear()
    }
    
    func didDismiss(controller: GiphyViewController?) {
        GPHCache.shared.clear()
    }
}

extension PuurCommentDetailsVC : UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    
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
                UIImageWriteToSavedPhotosAlbum(image, self, nil, nil)
                self.commentDetailsVMObj.selectedAssetArray.removeAll()
                self.selctedAssetsToLoad.removeAll()
                self.selctedAssetsToLoad.append((PHAsset(), image, 1, ""))
                self.commentDetailsVMObj.selectedAssetArray.append((PHAsset(),image,1,""))
                self.commentAttachedFileImageView.image = image
                self.attachmentHeaderTop.constant = 10
                self.commentAttachedFileHeightConstraints.constant = 75.0
                self.commentInputTextView.becomeFirstResponder()
                self.crossButton.isHidden = false
                self.isSelectedMediaFile = true
                self.finishAssets()
            }
        }
    }
    
    @objc func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer) {
        if let _ = error {
        } else {
            self.commentDetailsVMObj.selectedAssetArray.append((PHAsset(),image,1,""))
            self.selctedAssetsToLoad.append((PHAsset(), image, 1, ""))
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
                self.commentDetailsVMObj.selectedAssetArray.removeAll()
                self.selctedAssetsToLoad.removeAll()
                self.commentDetailsVMObj.selectedAssetArray.append((PHAsset(),image,2,(videoPath.description)))
                self.selctedAssetsToLoad.append((PHAsset(), image, 1, ""))
                self.commentAttachedFileImageView.image = image
                self.commentAttachedFileHeightConstraints.constant = 75.0
                self.commentInputTextView.becomeFirstResponder()
                self.crossButton.isHidden = false
                self.isSelectedMediaFile = true
                self.finishAssets()
            }
        }
    }
}

extension PuurCommentDetailsVC : CreatePostViewModelDelegate {
    
    func postCreatedSuccessfully() {}
    
    func postEditedSuccessfully(data: PostListModel) {
        commentInputTextView.resignFirstResponder()
        self.bottomCommentPostViewConstraints.constant = 15.0
        self.postListModel? = data
        self.updateAndDeletePostCompletionBlock?(data, false)
        DispatchQueue.main.async {
            self.commentDetailsTableView.reloadData()
        }
    }
    
}

extension PuurCommentDetailsVC: MJAutoCompleteManagerDelegate, MJAutoCompleteManagerDataSource {
    func autoCompleteManager(_ acManager: MJAutoCompleteManager!, itemListFor trigger: MJAutoCompleteTrigger!, with string: String!, callback: MJAutoCompleteListCallback!) {
        if trigger.delimiter == "@"{
            NSObject.cancelPreviousPerformRequests(withTarget: self)
            self.type = .mentiontag
            let spaceCount = string.reduce(0) { $1.isWhitespace && !$1.isNewline ? $0 + 1 : $0 }
            searchText = string
            if spaceCount <= 1 {
                self.autoCompleteV.isHidden = false
                // Prevent IQKeyboardManager from dismissing keyboard when user taps the mention list
                IQKeyboardManager.shared.shouldResignOnTouchOutside = false
                self.getData(taggedPersonId: taggedIds ,string, callback: callback, itemListFor: trigger)
            }else{
                self.autoCompleteV.isHidden = true
                IQKeyboardManager.shared.shouldResignOnTouchOutside = true
            }
        }
    }
    
    func autoCompleteManagerViewWillDisappear(_ acManager: MJAutoCompleteManager!) {
        self.type = .Default
        self.autoCompleteV.isHidden = true
        self.tagListOpened = false
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
    }
    
    func autoCompleteManager(_ acManager: MJAutoCompleteManager!, shouldUpdateToText newText: String!, selectedItem: MJAutoCompleteItem!) {
        // Restore keyboard immediately: tap on table dismisses it, so become first responder before and after text update
        commentInputTextView.becomeFirstResponder()
        if self.type == .mentiontag{
            if let mention = selectedItem.context as? [String: String] {
                
                // Remove duplicate mention if it already exists (fix: iterate backwards to avoid index issues)
                if let existingIndex = tagPersons.firstIndex(of: "\(mention["fullName"] ?? "")") {
                    // Remove from all arrays at the same index
                    if existingIndex < mentionIds.count {
                        mentionIds.remove(at: existingIndex)
                    }
                    if existingIndex < tagPersons.count {
                        tagPersons.remove(at: existingIndex)
                    }
                    if existingIndex < taggedIds.count {
                        taggedIds.remove(at: existingIndex)
                    }
                }
                self.mentionIds.append(CommentMentionModel(userId: mention["_id"] ?? "", name: "@\(mention["fullName"] ?? "")"))
                tagPersons.append("\(mention["fullName"] ?? "")")
                taggedIds.append(mention["_id"] ?? "")
                
                // Find the range from the last "@" to include any matching text after cursor
                let currentText = commentInputTextView.text ?? ""
                let currentNsString = currentText as NSString
                let cursorPosition = commentInputTextView.selectedRange.location
                
                // Find the last "@" before the cursor using NSString
                let textBeforeCursor = (currentText as NSString).substring(to: cursorPosition)
                let lastAtRange = (textBeforeCursor as NSString).range(of: "@", options: .backwards)
                
                if lastAtRange.location != NSNotFound {
                    mentionManager.insertMention(
                        mentionName: mention["fullName"] ?? "",
                        atLocation: lastAtRange.location,
                        cursorPosition: cursorPosition,
                        userId: mention["_id"]
                    )
                } else {
                    // Fallback to original behavior if "@" not found
                    self.commentInputTextView.insert(to:"\(mention["fullName"] ?? "")", prefixMention: "@")
                    mentionManager.highlights = commentInputTextView.highlightUsers
                }
                
                // Sync arrays for backward compatibility
                tagPersons = mentionManager.tagPersons
                mentionIds = mentionManager.mentionIds
                taggedIds = mentionManager.taggedIds
            }
        }
        
        for trigger in self.autoCompleteMgr.triggers{
            if let trig = trigger as? MJAutoCompleteTrigger{
                trig.autoCompleteItemList = []
            }
        }
        
        var newTextt: String = newText
        
        for word in tagPersons {
            newTextt = newTextt.replace(string: word, withString:"[\(word)]")
            newTextt = newTextt.replace(string: "@", withString:"")
        }
        
        printDebug(newTextt)
        handleConstraintsIfTextEmpty(inputText: newTextt)
        self.autoCompleteV.isHidden = true
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        self.commentInputTextView.becomeFirstResponder()
    }
    
    
    func getData(taggedPersonId:[String],_ searchString: String, callback: MJAutoCompleteListCallback!, itemListFor trigger: MJAutoCompleteTrigger!) {
        switch self.type {
        case .mentiontag:
            self.tagListOpened = true
            let param: JSONDictionary = [
                ApiKey.mentionSearch: searchString,
                ApiKey.pageNo: 1,
                ApiKey.limit: 80
            ]
            WebServices.commonGetAPI(parameters: param, endPoint: .mentionUser) { [weak self] json in
                guard let `self` = self else { return }
                if commentTexxt.isEmpty{
                    self.autoCompleteV.isHidden = true
                    IQKeyboardManager.shared.shouldResignOnTouchOutside = true
                    return
                }
                let list = json[ApiKey.data]["list"].arrayValue//.filter { !taggedPersonId.contains(($0["_id"] ).rawValue as! String) }
                
                if list.isEmpty{
                    self.autoCompleteV.isHidden = true
                    IQKeyboardManager.shared.shouldResignOnTouchOutside = true
                    return
                }else{
                    // printDebug("==>>\(commentTexxt)")
                    self.autoCompleteV.isHidden = commentTexxt.isBlank
                    if commentTexxt.isBlank {
                        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
                    }
                }
                
                var filterData: [String] = []
                
                for word in list {
                    filterData.append(word["fullName"].stringValue)
                }
                
                // self.filteredArray(searchString: searchString, filterData: filterData)
                
                var mentionItems = [MJAutoCompleteItem]()
                for tag in list{
                    let item = MJAutoCompleteItem()
                    item.autoCompleteString = tag["fullName"].stringValue
                    if let tagDict = tag.dictionaryObject{
                        item.context = tagDict
                    }
                    mentionItems.append(item)
                }
                
                DispatchQueue.main.async {
                    printDebug(mentionItems.first)
                    trigger.autoCompleteItemList = mentionItems
                    callback(mentionItems)
                }
            } failure: { error in
                self.autoCompleteV.isHidden = true
                IQKeyboardManager.shared.shouldResignOnTouchOutside = true
                printDebug(error.localizedDescription)
            }
        default:
            return
        }
    }
    
    func filteredArray(searchString: String, filterData: [String]) {
        
        let filteredNames = filterData.filter { name -> Bool in
            guard !searchString.isEmpty else {
                return false
            }
            
            let searchRange = name.range(of: searchString, options: .caseInsensitive)
            if searchRange?.lowerBound == name.startIndex {
                return true
            }
            
            return false
        }
        
        autoCompleteV.isHidden = filteredNames.count == 0 ? true : false
        
    }
    
    func apply(string: NSMutableAttributedString, word: String) -> NSMutableAttributedString {
        let range = (string.string as NSString).range(of: word)
        return apply(string: string, word: word, range: range, last: range)
    }
    
    func apply(string: NSMutableAttributedString, word: String, range: NSRange, last: NSRange) -> NSMutableAttributedString {
        let paragraphStyle1 = NSMutableParagraphStyle()
        paragraphStyle1.alignment = .center
        paragraphStyle1.lineSpacing = 6.0
        let attributes : [ NSAttributedString.Key : Any ] = [.font : AppFonts.SourceSansProRegular.withSize(17),
                                                             .foregroundColor : UIColor.black,
                                                             .backgroundColor : AppColors.tagbackGround]
        if range.location != NSNotFound {
            string.addAttributes(attributes, range: range)
            let start = last.location + last.length
            let end = string.string.count - start
            let stringRange = NSRange(location: start, length: end)
            let newRange = (string.string as NSString).range(of: word, options: [], range: stringRange)
        }
        return string
    }
    
    func refresh() {
        mentionManager.refresh()
    }
}

extension PuurCommentDetailsVC: commentDetialsDelegate{
    func postError(msg:String){
        
        if msg == "POST_NOT_FOUND" || msg ==  "This post has been deleted" {
            self.tabBarController?.hidesBottomBarWhenPushed = true
            self.navigationController?.popViewController(animated: true)
        }else if msg == "User blocked" {
            let seconds = 0.9
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
                self.pop()
            }
            CommonFunctions.showToastWithMessage("This post is no longer available")
        }else{
            printDebug(self.navigationController?.viewControllers)
            printDebug("==>")
            if let postListModel = self.postListModel {
                self.updateAndDeletePostCompletionBlock?(postListModel, true)
            }else{
                self.updateAndDeletePostCompletionBlock?(deleteModel!,true)
            }
            self.pop()
        }
        printDebug(self.navigationController?.viewControllers)
        
    }
    
    func commentError(){
        if let postListModel = self.postListModel {
            self.updateAndDeletePostCompletionBlock?(postListModel, true)
        }else{
            self.updateAndDeletePostCompletionBlock?(deleteModel!,true)
        }
        self.pop()
    }
}


extension PuurCommentDetailsVC: FBSharingCompletionProtocol {
    
    func didCompleteWithResults(result: [String:Any]) {
        CommonFunctions.showToastWithMessage(LocalizedString.postSharedSuccessfully.localized)
    }
    
    func didFailWithError(error: Error) {
        printDebug(error.localizedDescription)
        CommonFunctions.showToastWithMessage(LocalizedString.somethingWentWrong.localized)
    }
    
}


extension PuurCommentDetailsVC: ShowReactionView {
    func isDismissView(){
        //self.tabBarController?.tabBar.isHidden = false
    }
    
    func pushNewVC(id: String) {
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = id
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
}

extension String {
    
    func replacingg(_ withString: String, range: NSRange) -> String {
        if let textRange = self.rangeFromNSRangee(range) {
            return self.replacingCharacters(in: textRange, with: withString)
        }
        
        return self
    }
    
    func rangeFromNSRangee(_ nsRange : NSRange) -> Range<String.Index>? {
        guard
            let from16 = utf16.index(utf16.startIndex, offsetBy: nsRange.location, limitedBy: utf16.endIndex),
            let to16 = utf16.index(utf16.startIndex, offsetBy: nsRange.location + nsRange.length, limitedBy: utf16.endIndex),
            let from = from16.samePosition(in: self),
            let to = to16.samePosition(in: self)
        else { return nil }
        return from ..< to
    }
}
