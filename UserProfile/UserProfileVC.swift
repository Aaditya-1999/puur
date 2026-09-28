//
//  UserProfileVC.swift
//  Puur
//
//  Created by Admin on 11/12/20.
//

import UIKit
import AVKit
import AVFoundation

class UserProfileVC: BaseVC {
    
    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var userProfileTableView: UITableView!
    @IBOutlet weak var inviteButton: UIButton!
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var reportProfileBtn: UIButton!
    @IBOutlet weak var puurNowButton: UIButton!
    
    
    //MARK:- Varibles
    //================
    var wasAnyPostEdited = false{
        didSet{
            if wasAnyPostEdited{
                homePostUpdateDelegate?.postCreatedSuccessfully()
            }
        }
    }
    var isFromError:Bool = false
    var ErrorMsg=""
    var userId : String?
    var userName:String?
    var isFromChat = false
    var viewModel = UserProfileViewModel()
    weak var homePostUpdateDelegate: CreatePostViewModelDelegate?
    let fbShareManager = SocialMediaSharingManager()
    var model = PUURPalModel()
    var isShowInviteButton = false
    var updateUserFeedOnList: ((_ postData: PostListModel) -> Void)?
    var isForEdit = false
    var startDate = Date()
    var enDate = Date()
    var selectedDate = Date()
    var message:ChatMessage!
    var isPostSelection = true
    var isFromVideoChat:Bool = false
    var playerController = AVPlayerViewController()
    var updateLikeAndDeletePostCompletionBlock: ((_ data: PostListModel, _ isPostDelete: Bool)-> Void?)? = nil
    
    
    //MARK:- View Life Cycle Methods
    //=================================
    override func viewDidLoad() {
        super.viewDidLoad()
        puurNowButton.isHidden = true
        setupTabelView()
        setupButton()
        viewModel.delegate = self
        viewModel.getUserProfile(userId: self.userId ?? "")
        ProfileSettingVM.shared.otherUSerID = self.userId ?? ""
        if isFromError{
            DispatchQueue.delay(2.0) {[weak self] in
                guard let self else { return }
                CommonFunctions.showToastWithMessage(self.ErrorMsg)
            }
        }
        
    }
    
   
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        inviteButton.isHidden = true
        reportProfileBtn.isHidden = userId == UserModel.main.uid
        self.tabBarController?.tabBar.isHidden = true
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
    }
    
    @IBAction func inviteTapped(_ sender: UIButton) {
        ProfileSettingVM.shared.bookPUUR { (status, msg,code) in
            if status {
                printDebug("object")
                printDebug(ProfileSettingVM.shared.bookPuurData)
                if ProfileSettingVM.shared.bookPuurData.repeatPuurId.count > 0 {
                    let params : JSONDictionary = [ApiKey.pageNo: 1, ApiKey.limit: 500, ApiKey.repeatPuurId: ProfileSettingVM.shared.bookPuurData.repeatPuurId]
                    CalendarInvitationVM.shared.fetchParentChildList(params: params) { (json) in
                        let list = json[ApiKey.data][ApiKey.requestList].arrayValue.filter({$0["status"] != "Conflict"})
                        let fs = list.first
                        let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                                       format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                        for value in list {
                            
                            let status = value["status"].stringValue
                            var statusValue = ""
                            if status == "Accepted" || status == "Initiated"{
                                statusValue = "✅"
                            }else if status == "Invited" {
                                statusValue = "❓"
                            }else if status == "Declined" || status == "Expired"{
                                statusValue = "✖️"
                            }else{
                                statusValue = ""
                            }
                            CalendarInvitationVM.shared.createEventWithPuurId(status: statusValue, startDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), endDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), puurId: value[ApiKey.underScoreId].stringValue, name: self.model.firstName + self.model.lastName, firstDate: firstSlot, completion: nil)
                        }
                    }
                }else if ProfileSettingVM.shared.bookPuurData.repeatPuur > 0 {
                    let params : JSONDictionary = [ApiKey.pageNo: 1, ApiKey.limit: 500, ApiKey.repeatPuurId: ProfileSettingVM.shared.bookPuurData.puurId]
                    CalendarInvitationVM.shared.fetchParentChildList(params: params) { (json) in
                        let list = json[ApiKey.data][ApiKey.requestList].arrayValue.filter({$0["status"] != "Conflict"})
                        let fs = list.first
                        let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                                       format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                        for value in list {
                            let status = value["status"].stringValue
                            var statusValue = ""
                            if status == "Accepted" || status == "Initiated"{
                                statusValue = "✅"
                            }else if status == "Invited" {
                                statusValue = "❓"
                            }else if status == "Declined" || status == "Expired"{
                                statusValue = "✖️"
                            }else{
                                statusValue = ""
                            }
                            CalendarInvitationVM.shared.createEventWithPuurId(status: statusValue, startDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), endDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), puurId: value[ApiKey.underScoreId].stringValue, name: self.model.firstName + self.model.lastName,firstDate:firstSlot ,completion: nil)
                        }
                    }
                }else {
                    let status = ProfileSettingVM.shared.bookPuurData.status
                    var statusValue = ""
                    if status == .accepted || status == .initiated{
                        statusValue = "✅"
                    }else if status == .invited {
                        statusValue = "❓"
                    }else if status == .declined || status == .expired{
                        statusValue = "✖️"
                    }else{
                        statusValue = ""
                    }
                    CalendarInvitationVM.shared.createEventWithPuurId(status: statusValue, startDate: ProfileSettingVM.shared.bookPuurData.startTime ?? Date(), endDate: ProfileSettingVM.shared.bookPuurData.endTime ?? Date(), puurId: ProfileSettingVM.shared.bookPuurData.puurId, name: self.model.firstName + self.model.lastName, firstDate: ProfileSettingVM.shared.bookPuurData.startTime ?? Date(), completion: nil)
                }
                
//                let vc = AsapPopupVC.instantiate(fromAppStoryboard: .Community)
//                vc.type = .invite
            
                let vc = PuurConciergeVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                vc.isEmmaUser = self.viewModel.isAI
                vc.currentScreenState = .asap
                self.sendMessage()
                self.navigationController?.pushViewController(vc, animated: true)
           
            } else {
                CommonFunctions.showToastWithMessage(msg)
            }
        }
    }
    private func sendMessage() {
        
        let rcvId = self.userId ?? ""
        let myId = UserModel.main.uid
        
        ChatHelper.checkifNewSingleChat(forUserId: "\(rcvId)", curUserId: myId) { (roomId) in
            if let roomId = roomId {
                ChatHelper.getChatRoomDetails(roomId: roomId, completion: { (room) in
                    if let room = room{
                        printDebug("Room exists")
                        self.startChat(userId: "\(rcvId)", chatType: .old, room: room)
                    }else{
                        CommonFunctions.showToastWithMessage("Cannot have chat room details")
                    }
                })
            } else {
                printDebug("New chat")
                self.startChat(userId: "\(rcvId)", chatType: .new, room: nil)
            }
        }
    }
    
    private func showOptions(){
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Report", style: .default , handler:{ (UIAlertAction)in
            self.showActionSheet(postId: self.userId ?? "",to:self.model.id)
        }))
        
        alert.addAction(UIAlertAction(title: "Block", style: .default , handler:{ (UIAlertAction)in
            self.blockUser()
        }))
        
        alert.addAction(UIAlertAction(title: "Dismiss", style: .cancel, handler:{ (UIAlertAction)in
            printDebug("User click Dismiss button")
        }))
        
        self.present(alert, animated: true, completion: {
            printDebug("completion block")
        })
    }
    
    private func blockUser(){
        
        AnalyticsManager.shared.trackEvent(name: "UserBlocked", parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
        let fullName = "\(model.firstName) \(model.lastName)"
        let name = model.firstName
        self.showAlertWithBlock(title:"Block \(fullName)?\n",
                                msg: "\(name) will no longer be able to:\n\n• See your posts\n• Tag you\n• Invite you to PUUR \n• Start a conversation with you\n\nIf you have an existing booking, it will also be cancelled.",
                                completion: {[weak self] index in
            guard let `self` = self else { return }
            if index == 1 {
                ChatHelper.block(userId: self.model.id, curUserId: UserModel.main.uid)
                let params : JSONDictionary = [ApiKey.userId :self.model.id, "isBlock":true ]
                WebServices.blockUnblock(parameters: params, requireAccesstoken: true, success: { (json) in
                    self.pop()
                    CommonFunctions.showToastWithMessage("\(name) blocked successfully.")
                    SocketIOManager.shared.emitBlockUser(params: ["opponentId" :self.model.id,
                                                                  "blockedUser": true]) {status in}

                }) { (error) -> (Void) in
                    printDebug(error.localizedDescription)
                }
            }
        })
    }
    
    @IBAction func reportBtnTapped(_ sender: UIButton) {
        if userId != UserModel.main.uid {
            //            showActionSheet(postId: self.userId ?? "",to:model.id)
            showOptions()
        }
    }
    
    @IBAction func puurNowTap(_ sender: UIButton) {
        if !AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: Date()){
            FlowManager.pushSubscriptionController()
            return
        }
        if !AppUserDefaults.value(forKey: .newCallreceived).boolValue{
            let vc = PuurICallingVC.instantiate(fromAppStoryboard: .PuurI)
            vc.isFromNowButtonTapped = true
            AppUserDefaults.save(value: true, forKey: .ongoingCall)
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func backBtnTapped(_ sender: UIButton) {
        if isFromError{
            FlowManager.makeMainTabRoot(with: nil)
        }else if isFromVideoChat{
            FlowManager.makeMainTabRoot(with: nil)
        }else{
            self.pop()
        }
    }
    
    func startChat(userId: String ,chatType: ChatType, room: ChatRoom?){
        
        ChatHelper.getUserDetails(userId: "\(userId)") { [weak self] (member) in
            guard self != nil else { return }
            if let member = member {
                let chatVc = ChatMsgVC.instantiate(fromAppStoryboard: .PuurChat)
                chatVc.chatController.chatMember = member
                switch chatType{
                case .new:
                    chatVc.chatController.chatType = .new
                case .old:
                    chatVc.chatController.chatType = .old
                    chatVc.chatController.chatRoom = room!
                case .none:
                    CommonFunctions.showToastWithMessage("Cannot be none")
                case .sharer:
                    break
                case .listener:
                    break
                }
                let dateDict = ProfileSettingVM.shared.puurBookingDetails["selectedTimeSlot"] as? [String:Double] ?? ["":0.0]
                let repeatType = self!.getRepeatType(type: ProfileSettingVM.shared.puurBookingDetails[ApiKey.repeatPuur] as? Int ?? 0)
                chatVc.chatController.sendInviteMessage(text:"Invite Sent",date: "\(dateDict["startTime"] ?? 0.0)",time: "\(dateDict["endTime"] ?? 0.0)",repeatType: repeatType,puurId: ProfileSettingVM.shared.puurBookingDetails["puurId"] as? String ?? "",puurStatus:PUURStatus.invited.rawValue)
            } else {
                CommonFunctions.showToastWithMessage("Cannot fetch user details")
            }
        }
    }
    func getRepeatType(type:Int)->String {
        switch type {
        case 0: return "None"
        case 1: return "Daily"
        case 2: return "Weekly"
        case 3: return "Monthly"
        case 4: return "Bi-Weekly"
        default:
            return "None"
        }
    }
    
    func getRepeat(type: Int) -> Repeat {
        switch type {
        case 0: return .na
        case 1: return .daily
        case 2: return .weekly
        case 3: return .monthly
        case 4: return .biweekly
        default:
            return .na
        }
    }
}

//MARK:- CreatePostViewModelDelegate
//================================================================
extension UserProfileVC: CreatePostViewModelDelegate {
    
    
    func postEditedSuccessfully(data: PostListModel) {
        wasAnyPostEdited = true
        //        if let postIndex = viewModel.postListData?.list.firstIndex(where: { $0._id == data._id }) {
        //            viewModel.postListData?.list[postIndex] = data
        //            UIView.performWithoutAnimation { [weak self] in
        //                self?.userProfileTableView.reloadRows(at: [IndexPath(row: postIndex, section: SectionType.Posts.rawValue)], with: .fade)
        //            }
        //        }
        if let postIndex = viewModel.getPostMentionList()?.firstIndex(where: { $0._id == data._id }) {
            self.viewModel.setPostMentionModel(data: data, at: postIndex)
            UIView.performWithoutAnimation { [weak self] in
                self?.userProfileTableView.reloadRows(at: [IndexPath(row: postIndex, section: SectionType.Posts.rawValue)], with: .fade)
            }
        }
        
    }
    
}

//MARK:- Private function
//=========================
extension UserProfileVC {
    
    private func setupTabelView() {
        userProfileTableView.delegate = self
        userProfileTableView.dataSource = self
        userProfileTableView.registerCell(with: UserProfileCell.self)
        userProfileTableView.registerCell(with: UserPostCell.self)
        userProfileTableView.registerCell(with: UserProfile.self)
        userProfileTableView.registerCell(with: SlotCell.self)
        userProfileTableView.registerCell(with: PostMentionTVCell.self)
        userProfileTableView.registerCell(with: EmptyTableCell.self)
        userProfileTableView.registerCell(with: AdminPUURCell.self)
        
        let control = UIRefreshControl()
        control.addTarget(self, action: #selector(getData(loader:)), for: .valueChanged)
        userProfileTableView.refreshControl = control

    }
    
    private func setupButton(){
        inviteButton.cornerRadius = inviteButton.height / 2
        inviteButton.setTitle(LocalizedString.invite.localized, for: .normal)
        inviteButton.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
        inviteButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
    }
    
    @objc func getData(loader: Bool = false){
        if isPostSelection {
            viewModel.slotsShift = .Flexible
            viewModel.getUserProfile(userId: self.userId ?? "",loader:false)
        } else{
            viewModel.getMentions()
        }
        userProfileTableView.refreshControl?.endRefreshing()
    }
    
}

//MARK:- TableView Delegate and Datasource methods
//==================================================
extension UserProfileVC : UITableViewDelegate, UITableViewDataSource, UserPostCellDelegate,SlotCellProtocol {
    
    func setSelection(isPostSelected: Bool) {
        //        TODO: - Set selction so that the user scroll the table will not override its selection.
        //        self.viewModel.setSelected(post: isPostSelected)
    }
    
    func slotBook(slot: TimeSlotsModel) {
        if viewModel.isAI || UserModel.main.isCommunityCompleted {
            CommonFunctions.bookSlotConfirmation(viewController: self, slot: slot, isForEdit: isForEdit, message: message, startTime: startDate, endTime: enDate, pal: model,isOtherSubscribed: viewModel.isSubscribedUSer)
        } else if !UserModel.main.isMasterClassCompleted {
            let alert = UIAlertController(title: "Alert", message: "Please complete How to PUUR demo to unlock your first PUUR session", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: { _ in
                self.dismiss(animated: true)
                let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                self.navigationController?.pushViewController(vc, animated: true)
                printDebug("OK button tapped")
            }))
            self.present(alert, animated: true, completion: nil)
        }else{
            
            CommonFunctions.showToastWithMessage("Please unlock your community first")
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return viewModel.sections.count
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.sections[section].cellsRequired
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch viewModel.sections[indexPath.section].sectionType {
        case .userInfo:
            let cell = tableView.dequeueCell(with: UserProfile.self)
            cell.configureData(userData: model,isSlotvisible: viewModel.validateToShowSlots())
            return cell
            
        case .Slots:
            let cell = tableView.dequeueCell(with: SlotCell.self)
            cell.allAvailableSlots = viewModel.timeSlots
            cell.dateLabel.text = viewModel.fetchSlotDate()
            cell.showChangeDate = viewModel.showChangeDate
            cell.date = viewModel.date
            cell.delegate = self
            cell.didTap = { [weak self] in
                self?.viewModel.isChnageDateATapped = true
                self?.showDatePicker()
            }
            return cell
            
        case .postAndMention:
            let cell = tableView.dequeueCell(with: PostMentionTVCell.self)
            cell.prepareCell(isPostsSelected: self.viewModel.isPostSelected)
            cell.setSelectionType = { [weak self] isPostSelections in
                guard let `self` = self else { return }
                isPostSelection = isPostSelections
                self.viewModel.setPostMentionSelection(isPostSelected: isPostSelections)
            }
            return cell
            
        case .Posts:
            let postCount =  self.viewModel.postListData?.list.count ?? 0
            let MentionCount =  self.viewModel.mentionListData?.list.count ?? 0
            if postCount == 0 && isPostSelection {
                let cell = tableView.dequeueCell(with: EmptyTableCell.self, indexPath: indexPath)
                cell.emptyLabel.text = "No Post Available"
                return cell
            }else if MentionCount == 0 && !isPostSelection{
                let cell = tableView.dequeueCell(with: EmptyTableCell.self, indexPath: indexPath)
                cell.emptyLabel.text = "No Mentions Available"
                return cell
            }else{
                guard let post = self.viewModel.getPostMentionModel(at: indexPath.row) else { return UITableViewCell() }
                let cell = tableView.dequeueCell(with: UserPostCell.self, indexPath: indexPath)
                cell.indexPath = indexPath
                cell.postDetail = post
                cell.delegate = self
                
                let isShow = self.viewModel.getPostMentionModel(at: indexPath.row)?.isSelected
                cell.popOverView.isHidden = isShow ?? true
                if (cell.popOverView != nil) {
                    if post.uid == UserModel.main.uid {
                        // means logged user is viewing his profile....
                        // So we are showing edit and delete button
                        cell.reportBtn.setTitle("Edit", for: .normal)
                        cell.deleteButton.isHidden = false
                        //                    self.viewModel.postListData?.list[indexPath.row].isSelected = true
                        self.viewModel.setPostMentionSelected(at: indexPath.row)
                        cell.deleteTapHandler = { [weak self] in
                            guard let _self = self else { return }
                            cell.popOverView.isHidden = true
                            _self.showAlert(title: LocalizedString.deletePost.localized, msg: "Are you sure you want to delete this post ?", cancelTitle: LocalizedString.no.localized, actionTitle: LocalizedString.yes.localized, rightActionStyle: .destructive, actioncompletion: { [weak self] in
                                guard let _self = self else { return }
                                // Call delete post api here...
                                let postId = self?.viewModel.getPostMentionModel(at: indexPath.row)?._id ?? ""
                                //                            _self.viewModel.deletePost(_self.viewModel.postListData!.list[indexPath.row]._id ?? "")
                                _self.viewModel.deletePost(postId)
                                if let data = _self.viewModel.getPostMentionModel(at: indexPath.row){
                                    _self.updateLikeAndDeletePostCompletionBlock?(data,true)
                                }
                                
                                
                            }, cancelcompletion: nil)
                            CommonFunctions.showToastWithMessage("Post deleted successfully ")
                        }
                    }
                } else {
                    cell.deleteTapHandler = nil
                }
                
                cell.nameTap = { [weak self] in
                    guard let self  else { return }
                    let id = viewModel.getPostMentionModel(at: indexPath.row)?.uid ?? ""
                    if self.userId != id && !(post.isAdminPost ?? false) {
                        self.pushNewVC(id: id) //idd
                    }
                    
                }
                
                cell.taponvideoPost = {  [weak self]  (url) in
                    guard let _self = self else { return }
                    printDebug(_self.viewModel.getPostMentionModel(at: indexPath.row))
                    _self.playPostVideo(videoPostUrl: url)
                }
                
                cell.shareTapHandler = { [weak self] in
                    guard let self else {return}
                    if UserModel.main.firstName.isBlank{
                        self.showAlert(title: "Name & Email Required",
                                       msg: "Please go to 👤 PROFILE to fill out your info before sharing post."){
                            self.dismiss(animated: true)
                            let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                            self.navigationController?.pushViewController(nextVc, animated: true)
                        }
                        return
                    }
                    if let postData = viewModel.getPostMentionModel(at: indexPath.row) {
                        self.fbShareManager.presentFBShareController(on: self, description: postData.description ?? "", objUUID: postData._id ?? "")
                    }
                }
                cell.allReactionsTapHandler = { [weak self] in
                    
                    guard let self else { return }
                    if UserModel.main.firstName.isBlank{
                        self.showNameAlert(title: "Name & Email Required",
                                       msg: "Please go to 👤 PROFILE to fill out your info before giving the reaction in the post."){
                            self.dismiss(animated: true)
                            let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                            self.navigationController?.pushViewController(nextVc, animated: true)
                        }
                        return
                    }
                    let vc = PostReactionListVC.instantiate(fromAppStoryboard: .FeedPost)
                    if let postData = viewModel.getPostMentionModel(at: indexPath.row) {
                        vc.model = postData
                    }
                    vc.modalPresentationStyle = .overCurrentContext
                    vc.delegate = self
                    self.present(vc, animated: true)
                    self.tabBarController?.tabBar.isHidden = true
                }
                
                
                
                cell.attachmentCollView.reloadData()
                cell.attachmentCollView.layoutIfNeeded()
                cell.reportTap = { [weak self] (button) in
                    guard let self = self else {
                        return
                    }
                    
                    if UserModel.main.firstName.isBlank{
                        AppDelegate.shared.window?.rootViewController?.showAlert(title: "Name & Email Required",
                                                                                 msg: "Please go to 👤 PROFILE to fill out your info before reporting the post"){
                            self.dismiss(animated: true)
                            let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                            self.navigationController?.pushViewController(nextVc, animated: true)
                        }
                        return
                    }
                    
                    if post.uid != UserModel.main.uid {
                        self.showActionSheetForPost(postId : post._id ?? "", to: post.uid ?? "")
                        return
                    }
                    
                    switch button{
                    case cell.threeDotBtn:
                        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
                        let share = UIAlertAction(title: LocalizedString.share.localized, style: .default) { (action) in
                            if let postData = self.viewModel.getPostMentionModel(at: indexPath.row) { //- 1] {
                                self.fbShareManager.presentFBShareController(on: self, description: postData.description ?? "", objUUID: postData._id ?? "")
                            }
                        }
                        let name = model.firstName
                        let report = UIAlertAction(title: post.uid == UserModel.main.uid ? "Edit" : "\(LocalizedString.report.localized)\nWe won’t let \(name) know who reported this.", style: .default) { (action) in
                            self.viewModel.setPostMentionSelected(at: indexPath.row)
                            if post.uid == UserModel.main.uid {
                                // here user is editing his post//......
                                let createPostVc = CreatePostViewController.instantiate(fromAppStoryboard: .FeedPost)
                                createPostVc.viewModel.delegate = self
                                if let postData = self.viewModel.getPostMentionModel(at: indexPath.row) {
                                    
                                    createPostVc.viewModel.createdPostData = postData
                                }
                                createPostVc.viewModel.currentScreenType = .edit
                                createPostVc.hidesBottomBarWhenPushed = true
                                self.navigationController?.pushViewController(createPostVc, animated: true)
                            } else {
                                self.showActionSheetForPost(postId : post._id ?? "", to: post.uid ?? "")
                            }
                        }
                        
                        let delete = UIAlertAction(title: "Delete", style: .default) { (action) in
                            self.viewModel.setPostMentionSelected(at: indexPath.row)
                            self.showAlert(title: LocalizedString.deletePost.localized, msg: "Are you sure you want to delete this post ?", cancelTitle: LocalizedString.no.localized, actionTitle: LocalizedString.yes.localized, rightActionStyle: .destructive, actioncompletion: { [weak self] in
                                guard let _self = self else { return }
                                // Call delete post api here...
                                _self.viewModel.deletePost(_self.viewModel.getPostMentionModel(at: indexPath.row)?._id ?? "")
                                
                            }, cancelcompletion: nil)
                            CommonFunctions.showToastWithMessage("Post deleted successfully ")
                        }
                        let cancel = UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler: nil)
                        //                    alert.addAction(share)
                        if post.uid == UserModel.main.uid {
                            alert.addAction(delete)
                        }
                        alert.addAction(report)
                        alert.addAction(cancel)
                        self.present(alert, animated: true, completion: nil)
                        tableView.reloadData()
                        break
                        
                    default:
                        break
                    }
                }
                
                cell.emotionPress = {[weak self] (emo,index) in
                    //            emoPress = {[weak self] (emo,index) in
                    guard let self else {
                        return
                    }
                    if UserModel.main.firstName.isBlank{
                        self.showAlert(title: "Name & Email Required",
                                       msg: "Please go to 👤 PROFILE to fill out your info before giving the reaction in the post."){
                            self.dismiss(animated: true)
                            let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                            self.navigationController?.pushViewController(nextVc, animated: true)
                        }
                        return
                    }
                    
                    if let cellOnIndex = self.userProfileTableView.cellForRow(at:indexPath) as? UserPostCell {
                        let indexPathh = IndexPath(item: index, section: indexPath.section)
                        var like = true
                        let totalEmotions = self.viewModel.mentionListData?.list[indexPath.row].totalReaction ?? 0
                        guard let data = self.viewModel.postListData else{return}
                        if !isPostSelection {
                            guard let mentionData = self.viewModel.mentionListData else{return}
                            if mentionData.list[index].isLiked ?? false {
                                if mentionData.list[index].likeType == emo{
                                    like = false
                                    self.viewModel.mentionListData?.list[index].isLiked = false
                                    self.viewModel.mentionListData?.list[index].totalReaction  = totalEmotions == 0 ? 0 : (totalEmotions - 1)
                                }else{
                                    like = true
                                    self.viewModel.mentionListData?.list[index].isLiked = true
                                }
                            }else{
                                like = true
                                self.viewModel.mentionListData?.list[index].isLiked = true
                                self.viewModel.mentionListData?.list[index].totalReaction  = totalEmotions + 1
                            }
                            self.viewModel.mentionListData?.list[index].likeType = emo
                            self.userProfileTableView.reloadRows(at: [indexPathh], with: .none)
                            self.viewModel.likeFavUpdatedd(indexPath: indexPathh, value: like, type: .like,emotionType: emo)
                            
                            
                        }else{
                            let totalEmotion = self.viewModel.postListData?.list[indexPath.row].totalReaction ?? 0
                            if data.list[index].isLiked ?? false {
                                if data.list[index].likeType == emo{
                                    like = false
                                    self.viewModel.postListData?.list[index].isLiked = false
                                    self.viewModel.postListData?.list[index].totalReaction  = totalEmotion == 0 ? 0 : (totalEmotion - 1)
                                }else{
                                    like = true
                                    self.viewModel.postListData?.list[index].isLiked = true
                                }
                            }else{
                                like = true
                                self.viewModel.postListData?.list[index].isLiked = true
                                self.viewModel.postListData?.list[index].totalReaction  = totalEmotion + 1
                            }
                            self.viewModel.postListData?.list[index].likeType = emo
                            self.userProfileTableView.reloadRows(at: [indexPathh], with: .none)
                            self.viewModel.likeFavUpdatedd(indexPath: indexPathh, value: like, type: .like,emotionType: emo)
                            if let data = self.viewModel.postListData?.list[index]{
                                self.updateLikeAndDeletePostCompletionBlock?(data,false)
                            }
                        }
                    }
                }
                
                cell.commentTapHandler = {[weak self] model,isComment in
                    guard let self else { return }
                    if UserModel.main.firstName.isBlank{
                        self.showAlert(title: "Name & Email Required",
                                       msg: "Please go to 👤 PROFILE to fill out your info before commenting in the post."){
                            self.dismiss(animated: true)
                            let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                            self.navigationController?.pushViewController(nextVc, animated: true)
                        }
                        return
                        
                    }
                    self.pushCommentDetailsVC(model: model,isShowKeyboard: isComment)
                }
                
                return cell
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        self.viewModel.setAllPostMentionSelected()
        tableView.reloadData()
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        guard scrollView == userProfileTableView, !viewModel.isFetching, (viewModel.getPostMentionData()?.nextHit ?? 1) > 1 else { return }
        let contentSize = scrollView.contentSize.height
        let offSet = scrollView.contentOffset.y
        if contentSize - (scrollView.bounds.height + offSet) < 20{
            userProfileTableView.showPaginationLoader(true)
            if isPostSelection{
                viewModel.fetchData(page: viewModel.postListData?.nextHit ?? 1, shouldAppend: true, loader: false, userId: self.userId ?? "")
            }else{
                viewModel.getMentions()
            }
        }
    }
    
    func likeFavUpdated(indexPath:IndexPath,value:Bool,type:PostLikeType){
        if UserModel.main.firstName.isBlank{
            self.showAlert(title: "Name & Email Required",
                           msg: "Please go to 👤 PROFILE to fill out your info before like the post."){
                self.dismiss(animated: true)
                let nextVc = EditAccountInfoVC.instantiate(fromAppStoryboard: .Profile)
                self.navigationController?.pushViewController(nextVc, animated: true)
            }
            return
        }
        var like = true
        var emotionName = ""
        if isPostSelection{
            guard let data = self.viewModel.postListData else{return}
            let totalEmotion = self.viewModel.postListData?.list[indexPath.row].totalReaction ?? 0
            if data.list[indexPath.row].isLiked ?? false {
                emotionName = data.list[indexPath.row].likeType
                like = false
                self.viewModel.postListData?.list[indexPath.row].isLiked = false
                self.viewModel.postListData?.list[indexPath.row].totalReaction  = totalEmotion == 0 ? 0 : (totalEmotion - 1)
            }else{
                like = true
                emotionName = "thumpsup"
                self.viewModel.postListData?.list[indexPath.row].isLiked = true
                self.viewModel.postListData?.list[indexPath.row].totalReaction  = totalEmotion + 1
            }
            self.viewModel.postListData?.list[indexPath.row].likeType = "thumpsup"
            self.userProfileTableView.reloadRows(at: [indexPath], with: .none)
            viewModel.likeFavUpdatedd(indexPath: indexPath, value: like, type: type,emotionType:emotionName)
            if let data = self.viewModel.postListData?.list[indexPath.row]{
                self.updateLikeAndDeletePostCompletionBlock?(data,false)
            }
            
        }else{
            let totalEmotion = self.viewModel.mentionListData?.list[indexPath.row].totalReaction ?? 0
            guard let data = self.viewModel.mentionListData else{return}
            if data.list[indexPath.row].isLiked ?? false {
                emotionName = data.list[indexPath.row].likeType
                like = false
                self.viewModel.mentionListData?.list[indexPath.row].isLiked = false
                self.viewModel.mentionListData?.list[indexPath.row].totalReaction  = totalEmotion == 0 ? 0 : (totalEmotion - 1)
            }else{
                like = true
                emotionName = "thumpsup"
                self.viewModel.mentionListData?.list[indexPath.row].isLiked = true
                self.viewModel.mentionListData?.list[indexPath.row].totalReaction  = totalEmotion + 1
            }
            self.viewModel.mentionListData?.list[indexPath.row].likeType = "thumpsup"
            self.userProfileTableView.reloadRows(at: [indexPath], with: .none)
            viewModel.likeFavUpdatedd(indexPath: indexPath, value: like, type: type,emotionType:emotionName)
        }
    }
    
    
    
    
    func refreshCellHeight() {
        userProfileTableView.beginUpdates()
        userProfileTableView.endUpdates()
    }
    
    func pushCommentDetailsVC(model: PostListModel,isShowKeyboard:Bool) {
        let postDetailsVC = PuurCommentDetailsVC.instantiate(fromAppStoryboard: .CommentDetails)
        postDetailsVC.postID = model._id ?? ""
        postDetailsVC.isFromNotification = isShowKeyboard
        postDetailsVC.updateAndDeletePostCompletionBlock = {[weak self] (model, isPostDelete) in
            guard let `self` = self else { return }
            if isPostDelete {
                if isPostSelection{
                    if let postIndex = self.viewModel.postListData!.list.firstIndex(where: { $0._id == model._id }) {
                        self.viewModel.postListData!.list.remove(at: postIndex)
                        self.userProfileTableView.beginUpdates()
                        self.userProfileTableView.deleteRows(at: [IndexPath(row: postIndex, section: 0)], with: .none)
                        self.userProfileTableView.endUpdates()
                    }
                }else{
                    if let postIndex = self.viewModel.mentionListData!.list.firstIndex(where: { $0._id == model._id }) {
                        self.viewModel.mentionListData!.list.remove(at: postIndex)
                        self.userProfileTableView.beginUpdates()
                        self.userProfileTableView.deleteRows(at: [IndexPath(row: postIndex, section: 0)], with: .none)
                        self.userProfileTableView.endUpdates()
                    }
                }
            }else {
                if isPostSelection{
                    if let postIndex = self.viewModel.postListData?.list.firstIndex(where: { $0._id == model._id}) {
                        self.viewModel.postListData?.list[postIndex] = model
                        UIView.performWithoutAnimation { [weak self] in
                            self?.userProfileTableView.reloadRows(at: [IndexPath(row: postIndex, section: 0)], with: .fade)
                        }
                    }
                }else{
                    if let postIndex = self.viewModel.mentionListData?.list.firstIndex(where: { $0._id == model._id}) {
                        self.viewModel.mentionListData?.list[postIndex] = model
                        UIView.performWithoutAnimation { [weak self] in
                            self?.userProfileTableView.reloadRows(at: [IndexPath(row: postIndex, section: 0)], with: .fade)
                        }
                    }}
            }
        }
        postDetailsVC.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(postDetailsVC, animated: true)
    }
    
}

extension UserProfileVC : UserProfileViewModelDelegate {
    func reloadInternalCollectionView() {
        if let cell = userProfileTableView.cellForRow(at: IndexPath(row: 0, section: 1)) as? SlotCell {
            cell.allAvailableSlots = viewModel.timeSlots
            cell.dateLabel.text = viewModel.fetchSlotDate()
            cell.date = viewModel.date
            cell.collapseView = viewModel.timeSlots.count > 8
        }else {
            userProfileTableView.reloadData()
            DispatchQueue.main.async {
                self.userProfileTableView.reloadData()
            }
        }
    }
    
    func userFailed(code:StatusCode,message:String){
        if code == .unregisteredUser{
            self.pop()
            CommonFunctions.showToastWithMessage("User deleted")
        }else if code == .blockedByOther{
            let seconds = 0.9
            DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
                self.pop()
            }
            CommonFunctions.showToastWithMessage("Profile not found.")
        }else if code == .blockedd{
            if !isFromChat{
                let seconds = 0.9
                DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
                    self.pop()
                }
                CommonFunctions.showToastWithMessage("Profile not found.")
            }else{
                let blockTitle = "Cannot View Profile"
                let name =  userName ?? ""
                let msg = "You have blocked \(name). To view this profile, please unblock this user first."
                let alert = UIAlertController(title: blockTitle, message: msg, preferredStyle: .alert)
                let unblock = UIAlertAction(title: "Unblock", style: .default) { [weak self] action in
                    guard let self else {return}
       
                    ChatHelper.unBlock(userId: self.userId ?? "", curUserId: UserModel.main.uid)
                    let params : JSONDictionary = [ApiKey.userId : self.userId ?? "", "isBlock":false ]
                    WebServices.blockUnblock(parameters: params, requireAccesstoken: true, success: { (json) in
                        CommonFunctions.showToastWithMessage("\(name) unblocked successfully.")
                       
                        SocketIOManager.shared.emitBlockUser(params: ["opponentId" :self.userId ?? "","blockedUser":false]) {status in}

                        self.viewModel.getUserProfile(userId: self.userId ?? "")
                    }) { (error) -> (Void) in
                        printDebug(error.localizedDescription)
                    }
                }
                
                let cancel = UIAlertAction(title: "Cancel", style: .cancel) { action in
                    self.pop()
                }
                
                alert.addAction(cancel)
                alert.addAction(unblock)
                alert.preferredAction = unblock
                self.dismiss(animated: false)
                present(alert, animated: true, completion: nil)
            }
        }
    }
    
    func postDeleted(postID: String) {
        wasAnyPostEdited = true
        //        if let postIndex = viewModel.postListData!.list.firstIndex(where: { $0._id == postID }) {
        if let postIndex = viewModel.getPostMentionList()?.firstIndex(where: { $0._id == postID }) {
            //            self.viewModel.postListData!.list.remove(at: postIndex)
            self.viewModel.removePost(at: postIndex)
            //            self.viewModel.sections[SectionType.Posts.rawValue].cellsRequired = self.viewModel.postListData?.list.count ?? 0
            self.viewModel.sections[SectionType.Posts.rawValue].cellsRequired = self.viewModel.getPostMentionList()?.count ?? 0
            self.userProfileTableView.deleteRows(at: [IndexPath(row: postIndex, section: SectionType.Posts.rawValue)], with: .left)
        }
    }
    
    func reloadData() {
        userProfileTableView.showPaginationLoader(false)
        //        userProfileTableView.reloadData()
        DispatchQueue.main.async {
            self.userProfileTableView.reloadData()
        }
    }
    
    func showUserProfile(data: PUURPalModel) {
        model = data
//        if model.isSubscription ?? false{
//            viewModel.viewType = .CompleteProfile
//        }else{
//            viewModel.viewType = .OnlySlots
//            
//        }
        if viewModel.isAI {
            puurNowButton.isHidden = false
            reportProfileBtn.isHidden = true
        }else {
            puurNowButton.isHidden = true
            reportProfileBtn.isHidden = false

        }
        userProfileTableView.reloadData()
        DispatchQueue.main.async {
            self.userProfileTableView.reloadData()
        }
    }
}

extension UserProfileVC {
    func showActionSheet(postId : String,to:String) {
        let name = model.firstName
        let alert = UIAlertController(title: "\(LocalizedString.reportProfile.localized)\nWe won’t let \(name) know who reported this.", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: LocalizedString.inappropriatePhoto.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 0,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.inappropriateLanguage.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 1,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.solicitation.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 2,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.scam.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 3,to: to)
        }))
        alert.addAction(UIAlertAction(title: "Something Else", style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 4,to:to)
        }))
        alert.addAction(UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler:nil))
        self.present(alert, animated: true, completion: nil)
    }
    
    func showAlert(postId : String, parentReason: Int,to:String) {
        showAlert(title: LocalizedString.reportUserProfileTitle.localized, msg: LocalizedString.reportPostMsg.localized, cancelTitle: LocalizedString.cancel.localized, actionTitle: LocalizedString.report.localized, actioncompletion: {
            AnalyticsManager.shared.trackEvent(name: "User Reported", parameters: [
                "Userid": UserModel.main.uid,
                "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
            ])
            //
            self.viewModel.reportUser(params: ["userId" : postId, ApiKey.parentReason : parentReason,"to":to])
            //            self.viewModel.reportUser(params: [ApiKey.to : postId, ApiKey.parentReason : parentReason])
        }, cancelcompletion: nil)
    }
    
    
    func showActionSheetForPost(postId : String,to:String) {
        let name = model.firstName
        let alert = UIAlertController(title: "\(LocalizedString.reportPost.localized)\nWe won’t let \(name) know who reported this.", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: LocalizedString.itsASpam.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlertForPost(postId: postId, parentReason: 0,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.itsInAppropriate.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlertForPost(postId: postId, parentReason: 1,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.hateSpeech.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlertForPost(postId: postId, parentReason: 2,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.defamation.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlertForPost(postId: postId, parentReason: 3,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.incitement.localized, style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlertForPost(postId: postId, parentReason: 4,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.scam.localized, style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlertForPost(postId: postId, parentReason: 5,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: "Something Else", style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlertForPost(postId: postId, parentReason: 6,to: to)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler:nil))
        self.present(alert, animated: true, completion: nil)
    }
    
    
    func showAlertForPost(postId : String, parentReason: Int,to:String) {
        
        showAlert(title: LocalizedString.reportPostTitle.localized, msg: LocalizedString.reportPostMsg.localized, cancelTitle: LocalizedString.cancel.localized, actionTitle: LocalizedString.report.localized) { [weak self] in
            guard let _self = self else { return }
            _self.viewModel.reportPost(params: [ApiKey.postId : postId, ApiKey.parentReason : parentReason,"to":to])
        } cancelcompletion: { }
    }
    
    func showDatePicker(){
        let vc = DatePickerViewController.instantiate(fromAppStoryboard: .Congratulation)
        vc.selectedDate = viewModel.date
        vc.modalPresentationStyle = .overCurrentContext
        vc.onDoneTap = { [weak self] (date) in
            guard let self = self else { return }
            if CommonFunctions.compareDate(date1: date, date2: Date()){
                self.viewModel.date = date
                self.viewModel.getSlots(date: date, dateChanged: true)
            }else{
                let newDate = AppDateFormatter.instance.setHoursMinSecToDatecurrent(hour: 0, min: 0, sec: 0, toDate: date)
                self.viewModel.date = newDate ?? Date()
                self.viewModel.getSlots(date: self.viewModel.date, dateChanged: true)
            }
            printDebug(date)
        }
        self.navigationController?.present(vc, animated: true, completion: nil)
    }
}

//MARK:- Receive callbacks after FB sharing here....
extension UserProfileVC: FBSharingCompletionProtocol {
    
    func didCompleteWithResults(result: [String:Any]) {
        CommonFunctions.showToastWithMessage(LocalizedString.postSharedSuccessfully.localized)
    }
    
    func didFailWithError(error: Error) {
        printDebug(error.localizedDescription)
        CommonFunctions.showToastWithMessage(LocalizedString.somethingWentWrong.localized)
    }
    
}

/*extension UserProfileVC {
 
 //    weak var completionHandler: FBSharingCompletionProtocol?
 
 func checkIfFacebookAppInstalled() -> Bool {
 let facebookAppUrl = URL(string: "fb://")!
 return UIApplication.shared.canOpenURL(facebookAppUrl)
 }
 
 private func checkIfFacebookMessengerAppInstalled() -> Bool {
 let facebookMessengerAppUrl = URL(string: "fb-messenger://")!
 return UIApplication.shared.canOpenURL(facebookMessengerAppUrl)
 }
 
 private func getLinkSharingContent(description: String, objUUID: String, sharingType: DeepLinkType) -> SharingContent {
 let shareLinkContent = ShareLinkContent()
 
 var components = URLComponents(string: sharingType.getURLString)!
 components.queryItems = [URLQueryItem(name: ApiKey.postId, value: objUUID)]
 //        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
 
 shareLinkContent.contentURL = components.url ?? URL(string: "https://www.facebook.com")!
 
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
 func presentFBShareController(description: String, objUUID: String) {
 
 let shareDial = ShareDialog()
 shareDial.fromViewController = self
 shareDial.shareContent = getLinkSharingContent(description: description, objUUID: objUUID, sharingType: .postShare)
 shareDial.delegate = nil
 shareDial.mode = .automatic
 shareDial.show()
 
 }
 
 
 }
 */
extension UserProfileVC : AVPlayerViewControllerDelegate{
    @objc func didfinishplaying(note : NSNotification)
    {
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
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
        }
        catch {
            printDebug("Setting category to AVAudioSessionCategoryPlayback failed.")
        }
        
        let videoURL = URL(string: videoPostUrl)
        let player = AVPlayer(url: videoURL!)
        NotificationCenter.default.addObserver(self, selector: #selector(UserProfileVC.didfinishplaying(note:)),name:NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: player.currentItem)
        playerController.player = player
        playerController.allowsPictureInPicturePlayback = true
        playerController.exitsFullScreenWhenPlaybackEnds = true
        playerController.delegate = self
        try? AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
        playerController.player?.play()
        self.present(playerController,animated:true,completion:nil)
    }
}

extension UserProfileVC: ShowReactionView {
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
