//
//  PostListController.swift
//  Puur
//
//  Created by Admin on 19/11/20.
//

import UIKit
import SwiftyJSON
import AVKit
import AVFoundation
import EventKit
import CallKit
import Branch
import FBSDKShareKit
import os

protocol  AdminPostCellDelegate:AnyObject {
    func playVideo(url:URL)
}

enum SnackViewType {
    case puurAboutToStart
    case puurASAPInQueue
}

class PostListController: BaseVC {
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var appNameLbl: UILabel!
    @IBOutlet weak var userImageView: UIImageView!
    @IBOutlet weak var createPostBtn: UIButton!
    @IBOutlet weak var rewardBtn: UIButton!
    @IBOutlet weak var notificationBtn: UIButton!
    @IBOutlet weak var postTableView: UITableView!
    @IBOutlet weak var bottomSnackView: UIView!
    @IBOutlet weak var snackTitleLabel: UILabel!
    @IBOutlet weak var snackActionBtn: UIButton!
    @IBOutlet weak var puurButton: UIButton!
    @IBOutlet weak var snackBarCallButton: UIButton!
    
    @IBOutlet weak var buttonOverlappingView: UIView!
    @IBOutlet private weak var unseenNotOuterView: UIView!
    @IBOutlet private weak var unseenNotificationCountLabel: UILabel!
    
    @IBOutlet private weak var headerPersonView: UIView!
    
    @IBOutlet var headerGroupImageViewCollection: [UIImageView]!
    @IBOutlet weak var headerviewHeight: NSLayoutConstraint!
    @IBOutlet weak var puurLogoBottom: NSLayoutConstraint!
    
    //MARK:- PROPERTIES
    //================
    var timer: Timer?
    var viewModel: PostListControllerViewModel!
    var snackViewType: SnackViewType = .puurAboutToStart
    var noShowViewModel = NoShowViewModel()
    var didTap: IndexPath?
    let model = SocialMediaSharingManager()
    var playerController = AVPlayerViewController()
    var isBalckBanner = false
    private let callObserver = CXCallObserver()
    private var isVideoPlayed = false
    /// Resized call icon for snack bar; created once per timer lifecycle to avoid UIGraphics every second.
    private var snackBarCallButtonImage: UIImage?
    private var player: AVPlayer?

    
    // MARK: - Instruments (OSLog / Signposts for Time Profiler, Points of Interest, Hangs, Thermal)
    private static let instrumentsLog = OSLog(subsystem: "com.puur.com", category: "PostList")
    
    //MARK:- VIEW CYCLE
    //=================
    override func viewDidLoad() {
        super.viewDidLoad()
        let setupSignpostID = OSSignpostID(log: Self.instrumentsLog)
        os_signpost(.begin, log: Self.instrumentsLog, name: "Setup", signpostID: setupSignpostID)
        viewModel = PostListControllerViewModel(delegate: self)
        self.initialSetup()
        setupSocketMessageListener()
        os_signpost(.end, log: Self.instrumentsLog, name: "Setup", signpostID: setupSignpostID)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        os_signpost(.event, log: Self.instrumentsLog, name: "viewWillAppear")
        let test = NetworkSpeedTest()
        test.networkSpeedTestStop()
        let fullName = "\(UserModel.main.firstName) \(UserModel.main.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        if fullName.isBlank{
            self.userImageView.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: AppImages.profilePlaceholder)
        }else{
            self.userImageView.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: placeholderImage)
        }
        DispatchQueue.global(qos: .userInitiated).async {
            PUURCalendar.instance.requestAccess { [weak self] in
                guard let self else {return}
                self.getAllSlots()
            }
        }
//        getData(loader: false)
         self.tabBarController?.tabBar.isHidden = false
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        os_signpost(.event, log: Self.instrumentsLog, name: "viewDidAppear")
        ChatHelper.updateUserDetails()
        DispatchQueue.delay(1) { [weak self] in
            guard let self else {return}
            let signpostID = OSSignpostID(log: Self.instrumentsLog)
            os_signpost(.begin, log: Self.instrumentsLog, name: "viewDidAppear.delayedWork", signpostID: signpostID)
            self.viewModel.getUnseenNotificationCount()
            self.viewModel.fetchNearestPUUR(loader: false)
            AnalyticsManager.shared.trackEvent(name: "Home", parameters: [
                "UserName": UserModel.main.firstName,
            ])
            AnalyticsManager.shared.addUserProperty(userID: UserModel.main.uid)
            os_signpost(.end, log: Self.instrumentsLog, name: "viewDidAppear.delayedWork", signpostID: signpostID)
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        os_signpost(.event, log: Self.instrumentsLog, name: "viewDidLayoutSubviews")
        unseenNotOuterView.round()
        self.createPostBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        printDebug("bb")
        self.isVideoPlayed = false
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        if let index = didTap {
            guard let cell = self.postTableView.cellForRow(at: index) as? UserPostCell else {return}
            cell.popOverView.isHidden = true
        }
    }
    
    func stopCurrentVideo() {
        player?.pause()
        player?.replaceCurrentItem(with: nil)
        player = nil
    }
    
    //MARK:- IBACTIONS
    //===============
    @objc func getData(loader: Bool = false){
        os_signpost(.event, log: Self.instrumentsLog, name: "getData")
        postTableView.refreshControl?.endRefreshing()
        viewModel.getUnseenNotificationCount()
        viewModel.refreshData(loader: loader)
        viewModel.fetchNearestPUUR(loader: false)
    }
    
    func getDatatop(loader: Bool = false){
        postTableView.refreshControl?.endRefreshing()
        viewModel.getUnseenNotificationCount()
        viewModel.refreshData(loader: loader)
        viewModel.fetchNearestPUUR(loader: false)
        postTableView.scrollToTopp()
    }
    
    private func setHeaderPersonIntialUI() {
        self.headerGroupImageViewCollection.forEach{$0.isHidden = true}
        for i in 0..<self.headerGroupImageViewCollection.count {
            let image = self.headerGroupImageViewCollection[i]
            image.tag = i
            image.contentMode = .scaleAspectFill
            image.layer.cornerRadius = image.frame.width / 2.0
            image.clipsToBounds = true
        }
    }
}

//=================
//MARK:- IBACTIONS
//=================
extension PostListController{
    @IBAction func createPostBtntap(_ sender: UIButton) {
        if UserModel.main.firstName.isBlank{
            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
                           msg: LocalizedString.nameEmailRequiredMsg.localized){
                self.dismiss(animated: true)
                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                self.navigationController?.pushViewController(nextVc, animated: true)
            }
        }
        let createPostVc = CreatePostViewController.instantiate(fromAppStoryboard: .FeedPost)
        createPostVc.viewModel.delegate = self
        createPostVc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(createPostVc, animated: true)
    }
    
    @IBAction func notificationIconTap(_ sender: UIButton) {
        // let notificationListVC = CheersVC.instantiate(fromAppStoryboard: .Calendar)
        let notificationListVC = NotificationListVC.instantiate(fromAppStoryboard: .HomePage)
        //        notificationListVC.ericaCount = 1036
        notificationListVC.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(notificationListVC, animated: true)
    }
    
    @IBAction func puurTapped(_ sender: UIButton) {
        if !isBalckBanner{
            PuurbuttonTaps()
        }
    }
    
    @IBAction func rewardBtnTapped(_ sender: Any) {
        let vc = ShareVC.instantiate(fromAppStoryboard: .Share)
        vc.currentScreenState = .gift
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func snackBarCallAction(_ sender: UIButton) {
        if AppUserDefaults.value(forKey: .isFirstPUUR).boolValue {
            let vc = CommunityGuidelinesVC.instantiate(fromAppStoryboard: .Call)
            vc.puurData = self.viewModel.fetchPUURDetails()
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            let vc = GetReadyToCallVC.instantiate(fromAppStoryboard: .Community)
            vc.puurData = self.viewModel.fetchPUURDetails()
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func snackActionTapped(_ sender: UIButton) {
        let data = self.viewModel.fetchPUURDetails()
        if snackActionBtn.currentTitle == LocalizedString.cancel.localized{
            noShowViewModel.scheduleAsap(isScheduleAsap: false) { (json) in
                self.bottomSnackView.isHidden = true
                self.puurButton.isHidden = false
            }
        }else{
            if snackViewType == .puurAboutToStart  {
                if !viewModel.isItValidToPlaceCall() {
                    return
                }
                if AppUserDefaults.value(forKey: .isFirstPUUR).boolValue {
                    let vc = CommunityGuidelinesVC.instantiate(fromAppStoryboard: .Call)
                    // if it is first puur
                    vc.puurData = self.viewModel.fetchPUURDetails()
                    vc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    if data.isPuurISession {
                        
                    }else{
                        let vc = GetReadyToCallVC.instantiate(fromAppStoryboard: .Community)
                        vc.puurData = self.viewModel.fetchPUURDetails()
                        vc.hidesBottomBarWhenPushed = true
                        self.navigationController?.pushViewController(vc, animated: true)
                    }
                }
                
            }
        }
    }
}
//=================

//MARK:- PUUR BUTTON VALIDATION
//=============================
extension PostListController{
    func PuurbuttonTaps(){
        if UserModel.main.is14DayTrialCompleted {
            //check for MasterCalss
            if UserModel.main.isMasterClassCompleted{
                if UserModel.main.isSubscription {
                    if UserModel.main.isProfileSetting2Complete {
                        // book puur
                        let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                        vc.hidesBottomBarWhenPushed = true
                        navigationController?.pushViewController(vc, animated: true)
                        return
                    } else {
                        // show profile setting
                        pushPUURPerDayVC()
                    }
                } else {
                    if UserModel.main.isProfileSetting2Complete {
                        let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                        vc.hidesBottomBarWhenPushed = true
                        navigationController?.pushViewController(vc, animated: true)
                        return
                    }else{
                        pushPUURPerDayVC()
                    }
                }
            }else{
                pushMasterClassVC()
            }
        } else {
            if UserModel.main.isFirstPuurScheduled {
                if UserModel.main.isProfileSetting2Complete {
                    let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                    vc.hidesBottomBarWhenPushed = true
                    navigationController?.pushViewController(vc, animated: true)
                    //        }
                    return
                } else {
                    // show profile setting 2
                    pushPUURPerDayVC()
                }
            } else {
                if UserModel.main.isMasterClassCompleted {
                    if UserModel.main.isProfileSetting2Complete {
                        let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                        vc.hidesBottomBarWhenPushed = true
                        navigationController?.pushViewController(vc, animated: true)
                    }else{
                        pushPUURPerDayVC()
                    }
                    return
                } else {
                    pushMasterClassVC()
                }
            }
        }
    }
}

//MARK:- EXTENSIONS
extension PostListController {
    
    private func initialSetup(){
        self.createPostBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        self.puurButton.titleLabel?.font = AppFonts.SourceSansProBold.withSize(17)
        self.snackTitleLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        self.setHeaderPersonIntialUI()
        self.showingHeaderPersonData()
        self.callSocketForHeaderPersonAPIData()
      
        getData(loader: false)
        
        self.userImageView.round()
        self.notificationBtn.round()
        self.rewardBtn.round()
        buttonOverlappingView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(puurTapped(_:)))
        tap.numberOfTapsRequired = 1
        buttonOverlappingView.addGestureRecognizer(tap)
        
        puurButton.backgroundColor = AppColors.rgb35_31_32
        puurButton.setTitleColor(AppColors.pureWhite, for: .normal)
        puurButton.setTitle(LocalizedString.puur.localized.uppercased(), for: .normal)
        
        self.userImageView.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: AppImages.defaultUserImage)
        
        self.notificationBtn.setImage(#imageLiteral(resourceName: "bell"), for: .normal)
        self.rewardBtn.setImage(AppImages.giftIcon, for: .normal)
        headerView.drawShadow(ofColor: .darkGray, radius: 5, offset: CGSize(width: 0, height: 5), opacity: 0.10, cornerRadius: nil)
        unseenNotOuterView.isHidden = true
        CommonFunctions.checkMicPermission(vc: self)
        setupTableView()
        callObserver.setDelegate(self, queue: nil)
      
//        if UserModel.main.uid == "63289a077ca86f83b87d0d6d"{
//            CommonFunctions.getReceipt()
//        }
        
//        let params : JSONDictionary = [ApiKey.pageNo:1,ApiKey.limit:20]
//        WebServices.getAIUsers(params: params,loader: false, success: { [weak self] (json) in
//            
//            guard let self else {return}
//            printDebug(json)
//        }) { (error, stat) in
//            printDebug(error)
//        }
    }
    
    /// Register Socket listenMsg once so badge updates work without adding a new listener on every layout.
    private func setupSocketMessageListener() {
        SocketIOManager.shared.listenMsg { [weak self] isMsg in
            guard let self else { return }
            DispatchQueue.main.async {
                if isMsg {
                    self.tabBarController?.tabBar.addItemBadge(atIndex: 1)
                } else {
                    self.tabBarController?.tabBar.removeItemBadge(atIndex: 1)
                }
            }
        }
    }
    
    private func setupTableView() {
        postTableView.registerHeaderFooter(with: HomeInfoHeaderView.self)
        postTableView.registerCell(with: UserPostCell.self)
        postTableView.registerCell(with: AdminPUURCell.self)
        
        postTableView.estimatedSectionHeaderHeight = 30
        
        postTableView.sectionFooterHeight = .leastNonzeroMagnitude
        
        // Pull To Refresh
        let control = UIRefreshControl()
        control.addTarget(self, action: #selector(getData(loader:)), for: .valueChanged)
        postTableView.refreshControl = control
    }
    
    private func setUnseenNotificationCount(count: Int) {
        unseenNotOuterView.isHidden = count == 0
        unseenNotificationCountLabel.text = count > 99 ? "99+" : "\(count)"
        unseenNotOuterView.layoutIfNeeded()
    }
    
}
//MARK:- UITable View delegates and Datasource
//============================================
extension PostListController : UITableViewDelegate , UITableViewDataSource,AdminPostCellDelegate,UserPostCellDelegate{
    
    func numberOfSections(in tableView: UITableView) -> Int {
        if viewModel == nil { return 0 }
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.postListData?.list.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let signpostID = OSSignpostID(log: Self.instrumentsLog)
        os_signpost(.begin, log: Self.instrumentsLog, name: "cellForRow", signpostID: signpostID, "row %{public}d", indexPath.row)
        defer { os_signpost(.end, log: Self.instrumentsLog, name: "cellForRow", signpostID: signpostID) }
        // Ensure there is data available for the current index path
        guard let post = viewModel.postListData?.list[indexPath.row] else {
            return UITableViewCell()
        }
        
        // Check if it's an Admin PUUR post
        if post.isAdminPost ?? false && (post.isAdminPuurPost ?? false) {
            let cell = tableView.dequeueCell(with: AdminPUURCell.self, indexPath: indexPath)
            configureAdminPUURCell(cell, post: post, indexPath: indexPath)
            return cell
        }
        // Check if it's an Admin post
        else if post.isAdminPost ?? false && !(post.isAdminPuurPost ?? false) {
            let cell = tableView.dequeueCell(with: AdminPostCell.self, indexPath: indexPath)
            configureAdminPostCell(cell, post: post, indexPath: indexPath)
            return cell
        }
        // If neither Admin PUUR nor Admin post, it's a User post
        else {
            let cell = tableView.dequeueCell(with: UserPostCell.self, indexPath: indexPath)
            configureUserPostCell(cell, post: post, indexPath: indexPath)
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 0, let state = viewModel.headerViewState {
            let headerView = tableView.dequeueHeaderFooter(with: HomeInfoHeaderView.self)
            headerView.headerState = state
            if UserModel.main.remainToCompletePuurCounter != 0{
                headerView.headerTapHandler = viewModel.infoHeaderTapped
            }
            return headerView
        } else {
            return nil
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return viewModel.headerViewState == nil ? .leastNonzeroMagnitude : UITableView.automaticDimension
        }
        return .leastNonzeroMagnitude
    }
    
    // Helper functions to configure cell for each type
    // Admin PUUR VIDEO CELL
    private func configureAdminPUURCell(_ cell: AdminPUURCell, post: PostListModel, indexPath: IndexPath) {
        // Configure the cell based on Admin PUUR post
        cell.indexPath = indexPath
        cell.delegate = self
        cell.delegatee = self
        cell.postDetail = post
        
        //Comment tap handler
        cell.commentTapHandler = {[weak self] model,isComment in
            guard let self else { return }
            self.pushCommentDetailsVC(model: model,isShowKeyboard: isComment)
        }
        
        //Video handler
        cell.taponvideoPost = {  [weak self]  (url) in
            guard let _self = self else { return }
            if !_self.isVideoPlayed{
                _self.isVideoPlayed = true
                _self.playPostVideo(videoPostUrl: url)
            }
        }
        
        cell.shareTapHandler = { [weak self] in
            guard let self else { return }

            if UserModel.main.firstName.isBlank {
                self.showAlert(title: LocalizedString.nameEmailRequired.localized,
                               msg: LocalizedString.nameEmailRequiredForSharing.localized) {
                    self.dismiss(animated: true)
                    let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                    self.navigationController?.pushViewController(nextVc, animated: true)
                }
            }

            guard let postData = self.viewModel.postListData?.list[indexPath.row],
                  let selectedMedia = postData.media.first else {
                return
            }

            let mediaType = selectedMedia.mediaType ?? ""
            let videoURL = selectedMedia.url ?? ""
            let thumbnailURL = selectedMedia.thumb ?? ""
            let description = "\(postData.title ?? "")\n \(postData.description ?? "")"


            switch mediaType {
            case "video":
                if !videoURL.isEmpty, !thumbnailURL.isEmpty,
                   let encodedVideoURL = videoURL.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                   let encodedThumbnailURL = thumbnailURL.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
                    
                    
                    let fullURLString = "https://puurapidev.appskeeper.in/api/v1/play-video?url=\(encodedVideoURL)?type=POST&post=\(postData._id ?? "")&thumbnail=\(encodedThumbnailURL)"

                    if let url = URL(string: fullURLString) {
                        self.model.shareContent(on: self, type: "link", content: NSNull(), url: url, description: description)
                    } else {
                        printDebug("Invalid final URL")
                    }

                } else if let url = URL(string: videoURL) {
                    self.model.shareContent(on: self, type: "link", content: NSNull(), url: url, description: description)
                } else {
                    self.model.presentFBShareController(on: self, description: description, objUUID: postData._id ?? "")
                }

            case "image":
                // Handle image sharing here
                if let url = URL(string: videoURL) {  // Note: `videoURL` here is actually image URL
                    self.model.shareContent(on: self, type: "link", content: NSNull(), url: url, description: description)
                } else {
                    self.model.presentFBShareController(on: self, description: description, objUUID: postData._id ?? "")
                }

            default:
                // Handle unknown or other media types
                self.model.presentFBShareController(on: self, description: description, objUUID: postData._id ?? "")
            }
        }

        
        cell.allReactionsTapHandler = { [weak self] in
            
            guard let self else { return }
            self.openReactionList(post: post)
        }
        
        cell.emotionPress = {[weak self] (emo,index) in
            guard let self else {return }
            self.handleEmotionPress(for: post, emotion: emo, index: index,indexPath: indexPath)
        }
        
    }
    // Admin POST CELL
    private func configureAdminPostCell(_ cell: AdminPostCell, post: PostListModel, indexPath: IndexPath) {
        // Configure the cell based on Admin post
        cell.indexPath = indexPath
        cell.delegate = self
        cell.delegatee = self
        cell.postDetail = post
        
        //Comment tap handler
        cell.commentTapHandler = {[weak self] model,isComment in
            guard let self else { return }
            self.pushCommentDetailsVC(model: model,isShowKeyboard: isComment)
        }
        
        //Video handler
        cell.taponvideoPost = {  [weak self]  (url) in
            guard let _self = self else { return }
            if !_self.isVideoPlayed{
                _self.isVideoPlayed = true
                _self.playPostVideo(videoPostUrl: url)
            }
        }
        
        cell.shareTapHandler = { [weak self] in
            guard let self else { return }

            if UserModel.main.firstName.isBlank {
                self.showAlert(title: LocalizedString.nameEmailRequired.localized,
                               msg: LocalizedString.nameEmailRequiredForSharing.localized) {
                    self.dismiss(animated: true)
                    let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                    self.navigationController?.pushViewController(nextVc, animated: true)
                }
            }

            guard let postData = self.viewModel.postListData?.list[indexPath.row],
                  let selectedMedia = postData.media.first else {
                return
            }

            let mediaType = selectedMedia.mediaType ?? ""
            let videoURL = selectedMedia.url ?? ""
            let thumbnailURL = selectedMedia.thumb ?? ""
            let description = "\(postData.title ?? "")\n \(postData.description ?? "")"

            switch mediaType {
            case "video":
                if !videoURL.isEmpty, !thumbnailURL.isEmpty,
                   let encodedVideoURL = videoURL.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                   let encodedThumbnailURL = thumbnailURL.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {

//                    let fullURLString = "https://puurapidev.appskeeper.in/api/v1/play-video?url=\(encodedVideoURL)&thumbnail=\(encodedThumbnailURL)"
                    let fullURLString = "https://puurapidev.appskeeper.in/api/v1/play-video?url=\(encodedVideoURL)?type=POST&post=\(postData._id ?? "")&thumbnail=\(encodedThumbnailURL)"

                    if let url = URL(string: fullURLString) {
                        self.model.shareContent(on: self, type: "link", content: NSNull(), url: url, description: description)
                    } else {
                        printDebug("Invalid final URL")
                    }

                } else if let url = URL(string: videoURL) {
                    self.model.shareContent(on: self, type: "link", content: NSNull(), url: url, description: description)
                } else {
                    self.model.presentFBShareController(on: self, description: description, objUUID: postData._id ?? "")
                }

            case "image":
                // Handle image sharing here
                if let url = URL(string: videoURL) {  // Note: `videoURL` here is actually image URL
                    self.model.shareContent(on: self, type: "link", content: NSNull(), url: url, description: description)
                } else {
                    self.model.presentFBShareController(on: self, description: description, objUUID: postData._id ?? "")
                }

            default:
                // Handle unknown or other media types
                self.model.presentFBShareController(on: self, description: postData.description ?? "", objUUID: postData._id ?? "")
            }
        }
        
        cell.allReactionsTapHandler = { [weak self] in
            
            guard let self else { return }
            self.openReactionList(post: post)
        }
        
        cell.emotionPress = {[weak self] (emo,index) in
            guard let self else {return }
            self.handleEmotionPress(for: post, emotion: emo, index: index,indexPath: indexPath)
            
        }
        
    }
    
    // NORMAL USER POST CELL
    private func configureUserPostCell(_ cell: UserPostCell, post: PostListModel, indexPath: IndexPath) {
        // Configure the cell based on User post
        cell.indexPath = indexPath
        cell.delegate = self
        let isShow = self.viewModel.postListData?.list[indexPath.row].isSelected
        cell.popOverView.isHidden = isShow ?? true
        
        if (cell.popOverView != nil) {
            cell.reportBtn.isHidden = post.uid == UserModel.main.uid
        }
        
        cell.postDetail = post
        // attachmentCollView.reloadData() is done inside UserPostCell.populateCell() only when media identity changes
        
        //Comment tap handler
        cell.commentTapHandler = {[weak self] model,isComment in
            guard let self else { return }
            self.pushCommentDetailsVC(model: model,isShowKeyboard: isComment)
        }
        
        cell.taponvideoPost = {  [weak self]  (url) in
            guard let _self = self else { return }
            if !_self.isVideoPlayed{
                _self.isVideoPlayed = true
                _self.playPostVideo(videoPostUrl: url)
            }
        }
        
        cell.shareTapHandler = { [weak self] in
            guard let self else { return }

            // Check for missing name/email
            if UserModel.main.firstName.isBlank {
                self.showAlert(
                    title: LocalizedString.nameEmailRequired.localized,
                    msg: LocalizedString.nameEmailRequiredForSharing.localized
                ) {
                    return
                }
                return
            }

            // Get the post
            guard let postData = self.viewModel.postListData?.list[indexPath.row] else {
                return
            }
          //  self.getDeeplinkURL(postID: postData._id ?? "", thumbnail: "https://video.puur.com/1758562173__480.0_360.0.jpeg", videoURL: "https://video.puur.com/1758562173__480.0_360.0.jpeg")


            var shared = false

            // Check for media
            if let selectedMediaIndex = cell.getCurrentVisibleMediaIndex(),
               selectedMediaIndex < postData.media.count {

                let selectedMedia = postData.media[selectedMediaIndex]

                switch selectedMedia.mediaType?.lowercased() {
                case "video":
                    if let videoURL = selectedMedia.url, !videoURL.isEmpty,
                       let thumbnailURL = selectedMedia.thumb, !thumbnailURL.isEmpty,
                       let encodedVideoURL = videoURL.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
                       let encodedThumbnailURL = thumbnailURL.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {

                        let fullURLString = "https://puurapidev.appskeeper.in/api/v1/play-video?url=\(encodedVideoURL)&thumbnail=\(encodedThumbnailURL)"

                        if let url = URL(string: fullURLString) {
                            self.model.shareContent(
                                on: self,
                                type: "link",
                                content: NSNull(),
                                url: url,
                                description: postData.description ?? ""
                            )
                            shared = true
                        }
                    }

                case "image":
                    if let urlString = selectedMedia.url, !urlString.isEmpty,
                       let url = URL(string: urlString) {
                        self.model.shareContent(
                            on: self,
                            type: "link",
                            content: NSNull(),
                            url: url,
                            description: postData.description ?? ""
                        )
                        shared = true
                    }

                default:
                    break // unsupported media type
                }
            }

            // If media wasn't shared or media is missing, fallback to sharing just the post text
            if !shared {
                self.model.presentFBShareController(
                    on: self,
                    description: postData.description ?? "",
                    objUUID: postData._id ?? ""
                )
            }
 
        }


        
        cell.allReactionsTapHandler = { [weak self] in
            
            guard let self else { return }
            self.openReactionList(post: post)
        }
        
        cell.emotionPress = {[weak self] (emo,index) in
            guard let self else {return }
            self.handleEmotionPress(for: post, emotion: emo, index: index,indexPath: indexPath)
        }
        
        cell.nameTap = { [weak self] in
            guard let self  else { return }
            self.openUserProfile(post: post,
                                 userId: self.viewModel.postListData?.list[indexPath.row].uid ?? "",
                                 indexpath: indexPath,
                                 cell: cell)
        }
        cell.reportTap = { [weak self] (button) in
            guard let self = self else { return }
            self.reportPost(post: post, indexPath: indexPath,cell:cell,button:button)
        }
    }
    
    //MARK:- Report USER PROFILE WHEN TAP
    //=========================================
    private func reportPost(post:PostListModel,indexPath:IndexPath,cell:UserPostCell,button:UIButton){
        if UserModel.main.firstName.isBlank{
            AppDelegate.shared.window?.rootViewController?.showAlert(title: LocalizedString.nameEmailRequired.localized,
                                                                     msg: LocalizedString.nameEmailRequiredForReport.localized){
                self.dismiss(animated: true)
                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                self.navigationController?.pushViewController(nextVc, animated: true)
            }
            return
        }
        if post.uid != UserModel.main.uid {
            let name = self.viewModel.postListData?.list[indexPath.row].firstName ?? ""
            self.showActionSheet(postId : post._id ?? "",reportUserID:post.uid ?? "",name: name)
            return
        }
        
        AnalyticsManager.shared.trackEvent(name: "Post Reported", parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
        
        switch button{
        case cell.threeDotBtn:
            var name=""
            let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
            let share = UIAlertAction(title: LocalizedString.share.localized, style: .default) { (action) in
                if let postData = self.viewModel.postListData?.list[indexPath.row] {
                    self.model.presentFBShareController(on: self, description: postData.description ?? "", objUUID: postData._id ?? "")
                }
                self.viewModel.postListData?.list[indexPath.row].isSelected = true
            }
            let report = UIAlertAction(title: LocalizedString.report.localized, style: .default) { (action) in
                name = self.viewModel.postListData?.list[indexPath.row].firstName ?? ""
                self.showActionSheet(postId : post._id ?? "",reportUserID:post.uid ?? "",name: name)
            }
            
            let editPost = UIAlertAction(title: post.uid == UserModel.main.uid ? LocalizedString.EditPostt.localized : LocalizedString.report.localized, style: .default) { (action) in
                self.viewModel.postListData?.list[indexPath.row].isSelected = true
                if post.uid == UserModel.main.uid {
                    // here user is editing his post//......
                    let createPostVc = CreatePostViewController.instantiate(fromAppStoryboard: .FeedPost)
                    createPostVc.viewModel.delegate = self
                    createPostVc.hidesBottomBarWhenPushed = true
                    if let postData = self.viewModel.postListData?.list[indexPath.row] {
                        createPostVc.viewModel.createdPostData = postData
                    }
                    createPostVc.viewModel.currentScreenType = .edit
                    self.navigationController?.pushViewController(createPostVc, animated: true)
                } else {
                }
            }
            
            let delete = UIAlertAction(title: LocalizedString.DeletePostt.localized, style: .destructive) { (action) in
                self.viewModel.postListData?.list[indexPath.row].isSelected = true
                self.showAlert(title: LocalizedString.deletePost.localized,
                               msg: LocalizedString.RemovePost.localized,
                               
                               cancelTitle: LocalizedString.no.localized,
                               actionTitle: LocalizedString.DeletePostt.localized,
                               rightActionStyle: .destructive,
                               
                               actioncompletion: { [weak self] in
                    guard let _self = self else { return }
                    // Call delete post api here...
                    let dta = self?.viewModel.postListData?.list[indexPath.row]
                    printDebug(dta)
                    printDebug("\(String(describing: self?.viewModel.postListData?.list[indexPath.row]._id))")
                    printDebug("\(String(describing: self?.viewModel.postListData?.list[indexPath.row].firstName))")
                    _self.viewModel.deletePost(_self.viewModel.postListData?.list[indexPath.row]._id ?? "", index: indexPath.row)
                }, cancelcompletion: nil)
                CommonFunctions.showToastWithMessage(LocalizedString.PostDeletedSuccessfully.localized)
            }
            let cancel = UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler: nil)
            //alert.addAction(share)
            if post.uid == UserModel.main.uid{
                alert.addAction(editPost)
            }
            alert.addAction(post.uid == UserModel.main.uid ? delete : report)
            alert.addAction(cancel)
            self.present(alert, animated: true, completion: nil)
            break
            
        default:
            break
        }
    }
    
    //MARK:- OPEN USER PROFILE WHEN TAP ON NAME
    //=========================================
    private func openUserProfile(post:PostListModel,userId:String,indexpath:IndexPath,cell:UserPostCell){
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = userId
       // vc.userName = (post.firstName) + ( post.lastName)
        vc.homePostUpdateDelegate = self
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        vc.updateUserFeedOnList = {  [weak self] (updatedPost) in
            guard let self = self else { return }
            self.viewModel.postListData!.list[indexpath.row].totalLike = updatedPost.totalLike
            self.viewModel.postListData!.list[indexpath.row].totalThumpsUp = updatedPost.totalThumpsUp
            self.viewModel.postListData!.list[indexpath.row].isLiked = updatedPost.isLiked
            cell.postDetail = post
        }
        vc.updateLikeAndDeletePostCompletionBlock = {[weak self] (model, isPostDelete) in
            guard let self else { return }
            if isPostDelete {
                if let postIndex = self.viewModel.postListData!.list.firstIndex(where: { $0._id == model._id }) {
                    self.viewModel.postListData!.list.remove(at: postIndex)
                    self.postTableView.beginUpdates()
                    self.postTableView.deleteRows(at: [IndexPath(row: postIndex, section: 0)], with: .none)
                    self.postTableView.endUpdates()
                }
            }else {
                if let postIndex = self.viewModel.postListData?.list.firstIndex(where: { $0._id == model._id}) {
                    self.viewModel.postListData?.list[postIndex] = model
                    UIView.performWithoutAnimation { [weak self] in
                        self?.postTableView.reloadRows(at: [IndexPath(row: postIndex, section: 0)], with: .fade)
                    }
                }
            }
        }
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    //MARK:- OPEN REACTION LIST
    //=========================
    private func openReactionList(post:PostListModel){
        if UserModel.main.firstName.isBlank{
            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
                           msg: LocalizedString.nameEmailRequiredForReaction.localized){
                self.dismiss(animated: true)
                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                self.navigationController?.pushViewController(nextVc, animated: true)
            }
            return
        }
        let vc = PostReactionListVC.instantiate(fromAppStoryboard: .FeedPost)
        vc.model = post
        vc.modalPresentationStyle = .overCurrentContext
        vc.delegate = self
        self.present(vc, animated: true)
        self.tabBarController?.tabBar.isHidden = true
    }
    
    // Function to handle emotion press for all cell types
    private func handleEmotionPress(for post: PostListModel, emotion: String, index: Int,indexPath:IndexPath) {
        // Common logic for handling emotion press...
        // Additional logic specific to the post type...
        if UserModel.main.firstName.isBlank{
            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
                           msg: LocalizedString.nameEmailRequiredForReaction.localized){
                self.dismiss(animated: true)
                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                self.navigationController?.pushViewController(nextVc, animated: true)
            }
            return
        }
        
        let indexPathh = IndexPath(item: index, section: 0)
        var like = true
        let totalEmotion = self.viewModel.postListData?.list[indexPath.row].totalReaction ?? 0
        guard let data = self.viewModel.postListData else{return}
        if data.list[index].isLiked ?? false {
            if data.list[index].likeType == emotion{
                like = false
                self.viewModel.postListData?.list[index].isLiked = false
                self.viewModel.postListData?.list[index].totalReaction  = totalEmotion == 0 ? 0 : (totalEmotion - 1)
                self.viewModel.increaseDescreEmotions(emotionName: emotion, count: -1, index: index)
            }else{
                like = true
                self.viewModel.postListData?.list[index].isLiked = true
            }
        }else{
            like = true
            self.viewModel.postListData?.list[index].isLiked = true
            self.viewModel.postListData?.list[index].totalReaction  = totalEmotion + 1
            self.viewModel.increaseDescreEmotions(emotionName: emotion, count: 1, index: index)
        }
        self.viewModel.postListData?.list[index].likeType = emotion
        self.postTableView.reloadRows(at: [indexPathh], with: .none)
        self.viewModel.likeFavUpdated(indexPath: index, value: like, type: .like,emotionType: emotion)
        
        AnalyticsManager.shared.trackEvent(name: "Add_Reaction", parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        
        guard let postData = viewModel.postListData?.list[indexPath.row] else {return}
        if indexPath.section == 0 && (postData.isAdminPost ?? false) || (postData.isAdminPuurPost ?? false) {
            if let isSeen: Bool = postData.isSeen {
                if isSeen {
                    return
                }
            }
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView == postTableView, !viewModel.isFetching, (viewModel.postListData?.nextHit ?? 1) > 1 else { return }
        let contentSize = scrollView.contentSize.height
        let offSet = scrollView.contentOffset.y
        if contentSize - (scrollView.bounds.height + offSet) < 20{
            let page = viewModel.postListData?.nextHit ?? 1
            os_signpost(.event, log: Self.instrumentsLog, name: "paginationTriggered", "page %{public}d", page)
            postTableView.showPaginationLoader(true)
            viewModel.fetchData(page: page, shouldAppend: true,loader: false)
        }
    }
    
    func playVideo(url: URL) {
        CommonFunctions.playVideo(url: url)
        guard let post = viewModel.adminPost.first else{return}
        viewModel.videoWatched(post: post)
    }
    
    func likeFavUpdated(indexPath:IndexPath,value:Bool,type:PostLikeType){
        if UserModel.main.firstName.isBlank{
            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
                           msg: LocalizedString.nameEmailRequiredForLikePost.localized){
                self.dismiss(animated: true)
                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                self.navigationController?.pushViewController(nextVc, animated: true)
            }
        }
        var like = true
        var emotionName = ""
        let totalEmotion = self.viewModel.postListData?.list[indexPath.row].totalReaction ?? 0
        guard let data = self.viewModel.postListData else{return}
        if data.list[indexPath.row].isLiked ?? false {
            emotionName = data.list[indexPath.row].likeType
            like = false
            self.viewModel.postListData?.list[indexPath.row].isLiked = false
            self.viewModel.postListData?.list[indexPath.row].totalReaction  = totalEmotion == 0 ? 0 : (totalEmotion - 1)
            self.viewModel.increaseDescreEmotions(emotionName: emotionName, count: -1, index: indexPath.row)
        }else{
            like = true
            emotionName = "thumpsup"
            self.viewModel.postListData?.list[indexPath.row].isLiked = true
            self.viewModel.postListData?.list[indexPath.row].totalReaction  = totalEmotion + 1
            self.viewModel.increaseDescreEmotions(emotionName: emotionName, count: 1, index: indexPath.row)
        }
        
        self.viewModel.postListData?.list[indexPath.row].likeType = "thumpsup"
        self.postTableView.reloadRows(at: [indexPath], with: .fade)
        viewModel.likeFavUpdated(indexPath: indexPath.row, value: like, type: type,emotionType:emotionName)
        self.viewModel.responsePostDeletionBlock = {[weak self] in
            guard let self else {return}
            self.viewModel.postListData?.list.remove(at: indexPath.row)
            self.postTableView.beginUpdates()
            self.postTableView.deleteRows(at: [IndexPath(row: indexPath.row, section: 0)], with: .none)
            self.postTableView.endUpdates()
        }
        
    }
    
    func showActionSheet(postId : String,reportUserID:String, name:String="") {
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
    
    func showAlert(postId : String, parentReason: Int, reportUserID: String) {
        showAlert(title: LocalizedString.reportPostTitle.localized, msg: LocalizedString.reportPostMsg.localized, cancelTitle: LocalizedString.cancel.localized, actionTitle: LocalizedString.report.localized, actioncompletion: {
            self.viewModel.reportPost(params: [ApiKey.postId : postId, ApiKey.parentReason : parentReason, "to":reportUserID])
        }, cancelcompletion: nil)
    }
    
    func pushCommentDetailsVC(model: PostListModel,isShowKeyboard:Bool) {
//        if UserModel.main.firstName.isBlank && !isShowKeyboard{
        if UserModel.main.firstName.isBlank{
            self.showAlert(title: LocalizedString.nameEmailRequired.localized,
                           msg: LocalizedString.nameEmailRequiredForComment.localized){
                self.dismiss(animated: true)
                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                self.navigationController?.pushViewController(nextVc, animated: true)
            }
        }
        
        let postDetailsVC = PuurCommentDetailsVC.instantiate(fromAppStoryboard: .CommentDetails)
        postDetailsVC.postID = model._id ?? ""
        postDetailsVC.deleteModel = model
        postDetailsVC.isFromNotification = isShowKeyboard
        postDetailsVC.updateAndDeletePostCompletionBlock = {[weak self] (model, isPostDelete) in
            guard let `self` = self else { return }
            if isPostDelete {
                if let postIndex = self.viewModel.postListData!.list.firstIndex(where: { $0._id == model._id }) {
                    self.viewModel.postListData!.list.remove(at: postIndex)
                    self.postTableView.beginUpdates()
                    self.postTableView.deleteRows(at: [IndexPath(row: postIndex, section: 0)], with: .none)
                    self.postTableView.endUpdates()
                }
            }else {
                if let postIndex = self.viewModel.postListData?.list.firstIndex(where: { $0._id == model._id}) {
                    self.viewModel.postListData?.list[postIndex] = model
                    UIView.performWithoutAnimation { [weak self] in
                        self?.postTableView.reloadRows(at: [IndexPath(row: postIndex, section: 0)], with: .fade)
                    }
                }
            }
        }
        postDetailsVC.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(postDetailsVC, animated: true)
    }
    
}

extension PostListController : CreatePostViewModelDelegate {
    
    func postCreatedSuccessfully() {
        AnalyticsManager.shared.trackEvent(name: "Post_Created_iOS", parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
        viewModel.fetchData(page: 1, shouldAppend: false, loader: false)
        postTableView.setContentOffset(.zero, animated: true)
    }
    
    func postEditedSuccessfully(data: PostListModel) {
        if let postIndex = viewModel.postListData?.list.firstIndex(where: { $0._id == data._id }) {
            viewModel.postListData?.list[postIndex] = data
            UIView.performWithoutAnimation { [weak self] in
                self?.postTableView.reloadRows(at: [IndexPath(row: postIndex, section: 0)], with: .fade)
            }
        }
    }
}


// MARK: EXTENSIONS
extension PostListController: PostListControllerViewModelDelegate {
    func postDeleted(postID: String,index:Int) {
        printDebug(self.viewModel.postListData!.list)
        if let postIndex = viewModel.postListData!.list.firstIndex(where: { $0._id == postID }) {
            printDebug("\(postIndex)postindex\(index)")
            self.viewModel.postListData!.list.remove(at: index)
            self.postTableView.beginUpdates()
            self.postTableView.deleteRows(at: [IndexPath(row: postIndex, section: 0)], with: .left)
            self.postTableView.endUpdates()
            UIView.performWithoutAnimation {
                self.postTableView.reloadData()
            }
        }
    }
    
    
    func pushMasterClassVC() {
        //        let vc = MasterClassVC.instantiate(fromAppStoryboard: .HomePage)
        let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    func pushPUURPerDayVC() {
        let vc = PuurPerDayVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
        vc.hidesBottomBarWhenPushed = true
        navigationController?.pushViewController(vc, animated: true)
    }
    
    
    func pushMatchesVC(matchingData: MatchesPalModel) {
        //        if matchingData.pals.isEmpty {
        //            let vc = PuurConciergeVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
        //            vc.currentScreenState = .homeScreen
        //            vc.hidesBottomBarWhenPushed = true
        //            self.navigationController?.pushViewController(vc, animated: true)
        //        }else {
        //            let vc = ViewAndManageMatchesVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
        //            vc.matchesList = matchingData
        //            vc.hidesBottomBarWhenPushed = true
        //            self.navigationController?.pushViewController(vc, animated: true)
        //        }
        
        //        let vc = ChoosePersonaVC.instantiate(fromAppStoryboard: .PuurI)
        //        vc.hidesBottomBarWhenPushed = true
        //        vc.isNeedToshowChnageDate = true
        //        vc.selectedShift = .Puuri
        //        self.navigationController?.pushViewController(vc, animated: true)
        
        
        
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        if environment == .dev{
          vc.userId = "68676b5f75ec77079e945016" //DEV
        }else if environment == .staging{
            vc.userId = "6891d5c01220c0706e177dcf" //QA
        }else{
            vc.userId = "6883cad38683dd6d047a85bb" //Prod
        }
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .OnlySlots
        vc.viewModel.isAI = true
        vc.viewModel.showChangeDate = true
        vc.viewModel.slotsShift = .Flexible
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    func handleInfoView() {
        postTableView.reloadData()
    }
    
    func handleUnseenNotificationCount(count: Int) {
        let communityCheck = UserModel.main.isCommunityCompleted ? "Unlocked Community" : "Community Locked"
        AnalyticsManager.shared.trackEvent(name: "Post Reported", parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
        setUnseenNotificationCount(count: count)
        if UserModel.main.isUnreadMessage{
            self.tabBarController?.tabBar.addItemBadge(atIndex: 1)
        }else{
            self.tabBarController?.tabBar.removeItemBadge(atIndex: 1)
        }
    }
    
    func reloadData(isForPost:Bool) {
        postTableView.showPaginationLoader(false)
        if isForPost{
            let signpostID = OSSignpostID(log: Self.instrumentsLog)
            os_signpost(.begin, log: Self.instrumentsLog, name: "reloadData", signpostID: signpostID)
            postTableView.reloadData()
            os_signpost(.end, log: Self.instrumentsLog, name: "reloadData", signpostID: signpostID)
        }
    }
    func updateSnackBar(puur: CalendarListModel,isASAP:Bool) {
        self.timer?.invalidate()
        self.timer = nil
        let puurData = puur.posts
        if !puurData.isEmpty{
            isBalckBanner = true
            if let starttime = puurData[0].startTime {
                os_signpost(.event, log: Self.instrumentsLog, name: "updateSnackBar.timerStart")
                // Create resized call button image once so the timer block only updates the label, not UIGraphics.
                if snackBarCallButtonImage == nil, let image = UIImage(named: "ic_call_gr") {
                    let size = CGSize(width: 35, height: 35)
                    UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
                    image.draw(in: CGRect(origin: .zero, size: size))
                    snackBarCallButtonImage = UIGraphicsGetImageFromCurrentImageContext()
                    UIGraphicsEndImageContext()
                }
                self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
                    let difference = starttime.timeIntervalSince1970 - Date().timeIntervalSince1970
                    if difference <= 60 {
                        os_signpost(.event, log: Self.instrumentsLog, name: "snackBarTimer.imageResize")
                        timer.invalidate()
                        self.snackTitleLabel.text = "Start your PUUR now"
                        self.snackActionBtn.isHidden = true
                        self.snackBarCallButton.isHidden = false
                        self.snackActionBtn.setTitle("", for: .normal) //Start PUUR
                        if let img = self.snackBarCallButtonImage {
                            self.snackBarCallButton.imageView?.contentMode = .center
                            self.snackBarCallButton.setImage(img.withRenderingMode(.alwaysOriginal), for: .normal)
                        }
                        self.bottomSnackView.isHidden = false
                        self.puurButton.isHidden = true
                        self.puurButton.isEnabled = false
                        return
                    }
                    let hourminsec = CommonFunctions.secondsToHoursMinutesSeconds(seconds: Int(difference))
                    if hourminsec.1 <= 9{
                        if AppDelegate.shared.isBlackBannerHandled{
                            timer.invalidate()
                            self.bottomSnackView.isHidden = true
                            self.puurButton.isHidden = false
                            self.puurButton.isEnabled = true
                            self.isBalckBanner = false
                        }else{
                            let time = String(format: "%02d:%02d", hourminsec.1, hourminsec.2)
                            self.snackTitleLabel.text =  "PUUR starts in \(time)"
                            self.bottomSnackView.isHidden = false
                            self.puurButton.isHidden = true
                            self.puurButton.isEnabled = false
                        }
                    }else{
                        self.bottomSnackView.isHidden = true
                        self.puurButton.isHidden = false
                        self.puurButton.isEnabled = true
                        self.isBalckBanner = false
                    }
                }
                printDebug("ttttt===>>>")
            } else {
                bottomSnackView.isHidden = true
                puurButton.isHidden = false
                self.puurButton.isEnabled = true
                self.isBalckBanner = false
            }
        }else{
            if puur.isAsapSchedule{
                self.snackTitleLabel.text = "You have a PUUR ASAP in queue"
                self.snackActionBtn.isHidden = false
                self.snackBarCallButton.isHidden = true
                self.snackActionBtn.setTitle(LocalizedString.cancel.localized, for: .normal)
                self.snackActionBtn.titleLabel?.font = AppFonts.SourceSansProBold.withSize(16)
                self.bottomSnackView.isHidden = false
                self.puurButton.isHidden = true
                self.puurButton.isEnabled = false
            } else {
                self.timer?.invalidate()
                self.timer = nil
                bottomSnackView.isHidden = true
                puurButton.isHidden = false
                self.puurButton.isEnabled = true
                self.isBalckBanner = false
            }
        }
        DispatchQueue.main.async {
            //self.postTableView.reloadData()
        }
        
    }
}


//MARK:- Receive callbacks after FB sharing here....
extension PostListController: FBSharingCompletionProtocol {
    
    func didCompleteWithResults(result: [String:Any]) {
        CommonFunctions.showToastWithMessage(LocalizedString.postSharedSuccessfully.localized)
    }
    
    func didFailWithError(error: Error) {
        printDebug(error.localizedDescription)
        CommonFunctions.showToastWithMessage(LocalizedString.somethingWentWrong.localized)
    }
    
}

extension PostListController : AVPlayerViewControllerDelegate{
    @objc func didfinishplaying(note : NSNotification){
        playerController.player?.pause()
        playerController.dismiss(animated: true,completion: nil)
    }
    
    
    func playerViewController(_ playerViewController: AVPlayerViewController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        let currentviewController =  navigationController?.visibleViewController
        
        if currentviewController != playerViewController
        {
            currentviewController?.present(playerViewController,animated: true,completion:nil)
        }
    }
    
    
    func playPostVideo(videoPostUrl:String){
        if let oldPlayer = playerController.player {
            oldPlayer.pause()
            oldPlayer.replaceCurrentItem(with: nil)
            playerController.player = nil
            playerController.dismiss(animated: false)
        }
        
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
        }
        catch {
            printDebug("Setting category to AVAudioSessionCategoryPlayback failed.")
        }
        let videoURL = URL(string: videoPostUrl)
        let player = AVPlayer(url: videoURL!)
        
        playerController.player = player
        playerController.allowsPictureInPicturePlayback = true
        playerController.delegate = self
        playerController.exitsFullScreenWhenPlaybackEnds = true
        playerController.player?.play()
        try? AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
        self.present(playerController,animated:true,completion:nil)
    }
    
    
}

extension PostListController{
    
    func getAllSlots(){
        WebServices.getAllCalendarSlots(params: [:], loader: false,success: { (json) in
            printDebug("allEventsReceived")
            DispatchQueue.backgroundQueueSync {
                self.savePuurEventsFromJson(json: json[ApiKey.data].arrayValue, isRepeatPuurSaving: true)
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    //self.getPrevSlots(pastDate: Date().currentTimeMillis())
                }
            }
        }) { (error, code) in
            printDebug("error is\(error.localizedDescription)")
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
    
    
    func getPrevSlots(pastDate:Int64){
        WebServices.getPrevSlots(params: [:], loader: false,success: { (json) in
            let currentData = Date().currentTimeMillis()
            AppUserDefaults.save(value: true, forKey: .pastDataSync)
            AppUserDefaults.save(value: currentData, forKey: .pastDataSyncDate)
            DispatchQueue.backgroundQueueSync {
                self.savePuurPastEventsFromJson(json: json[ApiKey.data].arrayValue, isRepeatPuurSaving: true)
            }
        }) { (error, code) in
            printDebug("error is\(error.localizedDescription)")
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
}

extension PostListController{
    
    func savePuurEventsFromJson(json: [JSON], isRepeatPuurSaving: Bool = false) {
        // Create a copy of the JSON data and remove conflicts
        var copy = json
        copy.removeAll(where: { $0[ApiKey.status].stringValue == "Conflict" })
        
        if !isRepeatPuurSaving {
            copy.removeAll(where: { $0[ApiKey.repeatPuurId].stringValue.isEmpty })
        }
        
        // Create a DispatchGroup to track completion of background tasks
        let group = DispatchGroup()
        
        // Get the first event for the "firstSlot" date calculation
        guard let fs = copy.first else { return }
        let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date()
        
        // Perform the event processing on a background thread
        DispatchQueue.global(qos: .userInitiated).async {
            for each in copy {
                // Skip repeat events if not saving
                if each[ApiKey.repeatPuur].intValue == 2 && !isRepeatPuurSaving {
                    continue
                }
                
                group.enter() // Enter the DispatchGroup
                
                // Get event status and determine the corresponding status value
                let status = each["status"].stringValue
                let statusValue: String
                switch status {
                case "Accepted", "Initiated":
                    statusValue = "✅"
                case "Invited":
                    statusValue = "❓"
                case "Declined", "Expired":
                    statusValue = "✖️"
                default:
                    statusValue = ""
                }
                
                // Determine the pal name based on the current user
                let palName = each["from"].stringValue == UserModel.main.uid ? each["palName"].stringValue : each["userName"].stringValue
                
                // Update the local calendar with the event details
                PUURCalendar.instance.updateLocalCalendar(
                    status: statusValue,
                    startDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                    endDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                    notes: each[ApiKey.underScoreId].stringValue,
                    title: palName,
                    puurID: each[ApiKey.underScoreId].stringValue,
                    reocurenceRule: nil,
                    firstDate: firstSlot
                ) {
                    group.leave() // Leave the DispatchGroup when the task is done
                }
            }
            
            // After all tasks complete, notify the main thread
            group.notify(queue: .main) {
                self.removeCancelledEvents(json: json, month: AppDateFormatter.instance.getMonth(date: json.first?[ApiKey.startTime].stringValue ?? ""))
                printDebug("success_upcoming_saved")
                
                // Optionally remove duplicates after the events are saved
                // PUURCalendar.instance.removeDuplicateEventsFromCalendar() // Uncomment if necessary
            }
        }
    }

    
    
    func savePuurPastEventsFromJson(json:[JSON], isRepeatPuurSaving: Bool = false) {
        var copy = json
        copy.removeAll(where: { ($0[ApiKey.status].stringValue == "Conflict") })
        
        if !isRepeatPuurSaving {
            copy.removeAll(where: { !($0[ApiKey.repeatPuurId].stringValue.isEmpty) })
        }
        
        let group = DispatchGroup()
        let fs = copy.first
        let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                       format: .yyyyMMddTHHmmssSSSZ) ?? Date()
        
        // Move the loop and calendar updates to a background queue to offload the work
        DispatchQueue.global(qos: .userInitiated).async {
            for each in copy {
                if each[ApiKey.repeatPuur].intValue == 2 && !isRepeatPuurSaving {
                    // Skip repeat Puur if not saving
                    continue
                }
                
                group.enter()
                let status = each["status"].stringValue
                var statusValue = ""
                
                if status == "Accepted" || status == "Initiated" {
                    statusValue = "✅"
                } else if status == "Invited" {
                    statusValue = "❓"
                } else if status == "Declined" || status == "Expired" {
                    statusValue = "✖️"
                } else {
                    statusValue = ""
                }
                
                let palName = each["from"].stringValue == UserModel.main.uid ? each["palName"].stringValue : each["userName"].stringValue
                
                // Perform the calendar update in the background thread
                PUURCalendar.instance.updateLocalCalendar(status: statusValue,
                                                          startDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.startTime].stringValue,
                                                                                                     format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                          endDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.endTime].stringValue,
                                                                                                   format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                          notes: each[ApiKey.underScoreId].stringValue,
                                                          title: palName,
                                                          puurID: each[ApiKey.underScoreId].stringValue,
                                                          reocurenceRule: nil, firstDate: firstSlot) {
                    group.leave()
                }
            }
            
            printDebug("sucess_savedd")
            
            // Wait for all tasks to finish and perform UI updates on the main thread
            group.notify(queue: .main) {
                self.removeCancelledEvents(json: json, month: AppDateFormatter.instance.getMonth(date: json.first?[ApiKey.startTime].stringValue ?? ""))
                DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                    PUURCalendar.instance.removeDuplicateEventsFromCalendar()
                }
            }
        }
    }

    
    func removeCancelledEvents(json:[JSON],month:Int){
        let currentDate = Date()
        let currentMonth = Calendar.current.component(.month, from: currentDate)
        PUURCalendar.instance.deleteCancelledEvents(json: json, month: currentMonth)
    }
}

extension PostListController: ShowReactionView {
    func isDismissView(){
        self.tabBarController?.tabBar.isHidden = false
    }
    
    func pushNewVC(id: String) {
        self.tabBarController?.tabBar.isHidden = false
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = id
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        vc.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
}

//MARK:- HeaderImages HAndlling
//============================
extension PostListController{
    private func callSocketForHeaderPersonAPIData() {
        self.viewModel.fetchHeaderPersonData(loader: true)
        self.viewModel.responseCompletionBlock = {[weak self] in
            guard let `self` = self else { return }
            self.showingHeaderPersonData()
        }
    }
    
    private func showingHeaderPersonData() {
        
        self.headerPersonView.isHidden = self.viewModel.headerPersonVMs.count == 0 ? true : false
        if self.viewModel.headerPersonVMs.count == 0{
            headerviewHeight.constant = 120
            puurLogoBottom.constant = 10
            self.headerPersonView.isHidden = true
        }else{
            headerviewHeight.constant = 170
            puurLogoBottom.constant = 65
        }
        for i in 0..<self.viewModel.headerPersonVMs.count {
            if i < 10 {
                let headerData = self.viewModel.headerPersonVMs[i]
                self.headerGroupImageViewCollection[i].isHidden = false
                if headerData.userImage == "" {
                    if headerData.model.firstName?.isEmpty ?? false && headerData.model.lastName?.isEmpty ?? false {
                        self.headerGroupImageViewCollection[i].image = AppImages.defaultUserImage
                    }else {
                        let placeholder = UIImage.getCharImage(with: headerData.userName.capitalized)
                        self.headerGroupImageViewCollection[i].image = placeholder
                    }
                }else {
                    self.headerGroupImageViewCollection[i].setImage_kf_loader(imageString: headerData.userImage , placeHolderImage: AppImages.defaultUserImage)
                }
            }
        }
    }
}

extension PostListController{
    @objc func voipCallReceived() {
        // VoIP call connected, dismiss AVPlayerViewController if it's presented
        playerController.dismiss(animated: true, completion: nil)
    }
}

extension PostListController: CXCallObserverDelegate {
    func callObserver(_ callObserver: CXCallObserver, callChanged call: CXCall) {
        if call.hasConnected {
            // VoIP call connected, dismiss AVPlayerViewController if it's presented
            if AppUserDefaults.value(forKey: .ongoingCall).boolValue{
                playerController.dismiss(animated: true, completion: nil)
            }
        }
    }
    
    
    func getRealmFilePath() {
        do {
            // Get the documents directory of the app
            let documentsDirectory = try FileManager.default.url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: false)
            
            // Append the Realm file name to the documents directory
            let realmFilePath = documentsDirectory.appendingPathComponent("my_realm.realm")
            printDebug("RwalmFile\(realmFilePath)")
        
        } catch {
            printDebug("Error getting Realm file path: \(error)")
            
        }
    }
}

extension PostListController{
    func shareToFacebook(branchLink: String) {
        guard let url = URL(string: branchLink) else { return }

        let content = ShareLinkContent()
        content.contentURL = url
        content.quote = "Check out this awesome content!" // Optional: Add a quote

        let dialog = ShareDialog(fromViewController: self, content: content, delegate: nil)
        dialog.mode = .automatic // or .native, .browser, .web
        dialog.show()
    }

    
    func getDeeplinkURL(postID: String, thumbnail: String, videoURL: String) {
        // Generate Branch link
        let branchUniversalObject = BranchUniversalObject(canonicalIdentifier: "post/\(postID)")
        branchUniversalObject.title = "Check out this amazing post!"
        branchUniversalObject.contentDescription = "This is a great article about..."
        branchUniversalObject.imageUrl = thumbnail
        
        let linkProperties = BranchLinkProperties()
        linkProperties.channel = "facebook"
        linkProperties.feature = "share"

        branchUniversalObject.getShortUrl(with: linkProperties) { (url, error) in
            if let url = url {
                // Share image + link together
                self.shareImageAndLink(imageURL: thumbnail, branchLink: url)
            }
        }
    }

    func shareImageAndLink(imageURL: String, branchLink: String) {
        // Download image
        URLSession.shared.dataTask(with: URL(string: imageURL)!) { data, _, _ in
            DispatchQueue.main.async {
                guard let data = data, let image = UIImage(data: data) else {
                    // Fallback to link-only
                    self.shareToFacebook(branchLink: branchLink)
                    return
                }
                
                // Share using native iOS share sheet (most reliable)
                let text = "Check out this awesome content!\n\(branchLink)"
                let activityVC = UIActivityViewController(
                    activityItems: [text, image],
                    applicationActivities: nil
                )
                
                self.present(activityVC, animated: true)
            }
        }.resume()
    }

}
