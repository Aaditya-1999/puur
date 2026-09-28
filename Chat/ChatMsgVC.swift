//
//  ChatMsgVC.swift
//  Puur
//
//  Created by Appinventiv on 05/01/21.
//

import UIKit
import IQKeyboardManagerSwift
import MobileCoreServices
import RealmSwift
import SwiftyJSON
import Firebase

class ChatMsgVC: BaseVC {
    
    
    //MARK:- IBOUTLETS
    //================
    
    @IBOutlet weak var bottomTextfieldConstraint: NSLayoutConstraint!
    @IBOutlet weak var optionViewHeight:NSLayoutConstraint!
    @IBOutlet weak var msgTable: UITableView!
    @IBOutlet weak var messageBox: IQTextView!
    @IBOutlet weak var textviewHeightConstraint: NSLayoutConstraint!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var userName: UILabel!
    @IBOutlet weak var sendButton: UIButton!
    @IBOutlet weak var inputContainerView: UIView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var callButton: UIButton!
    @IBOutlet weak var profileButton: UIButton!
    @IBOutlet weak var moreButton: UIButton!
    @IBOutlet weak var callLbl: UILabel!
    @IBOutlet weak var profileLbl: UILabel!
    @IBOutlet weak var moreLbl: UILabel!
    @IBOutlet weak var arrowBtn: UIButton!
    @IBOutlet weak var BottomViewheight: NSLayoutConstraint!
    @IBOutlet weak var tableTopConstraint: NSLayoutConstraint!
    
    
    //MARK:- PROPERTIES
    //=================
    let chatController = SingleChatController()
    private let inboxController = InboxController()
    private(set) var messages:[ChatMessage] = []
    private var callBtnTapped = false
    private var blockedMsg = ""
    var senderID = String()
    var screenTypeCheck: screenType = .normalChat
    var otherUserId = String()
    var notificationID = ""
    var asapPopUp = false
    var asapPuurID=""
    var isMsgUpdated = false
    var unreadCount = 0
    var isBlockedbyMe = false
    var isKeyboardVisible = false
    var isKeyboardMenuItem = false
    var newEmotions = [""]
    /// Last keyboard height; used when handling frame changes (e.g. switching to emoji keyboard).
    private var lastKeyboardHeight: CGFloat = 0

    
    fileprivate lazy var dateFormatter2: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    var notificationType: NotificationType = .other
    var repeatTimer: Timer?
    var headerText = "✨ If the invitation time doesn't work for you,\n        chat to find a new time."
    var observeHandle: DatabaseHandle? // Variable to store the observer handle
    
    
    //MARK:- VIEW LIFE CYCLE
    //=======================
    override func viewDidLoad() {
        super.viewDidLoad()
        let emtion = CommonFunctions.shuffleAndAddElements()
        //insertSurprise(in: AppConstants.pickerData)
        initialSetUp()
        fetchDataLastBlockedMsg()
        AnalyticsManager.shared.trackEvent(name: "ChatScreenOpened", parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
        NotificationCenter.default.addObserver(self, selector: #selector(willEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(inputModeChanged),
            name: UITextInputMode.currentInputModeDidChangeNotification,
            object: nil
        )

        //newEmotions = reshuffleArray(emtion)
        newEmotions = emtion
        setupMenuControllerObservers()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        inboxController.observeInbox()
        inboxController.delegate = self
        CommonFunctions.showActivityLoader()
        addKeyBoardObserver()
        chatController.addObservers()
        callApiForCheck()
        SocketIOManager.shared.listenUnBlocked{ [weak self] oppentID,blockStatus in
            guard let self else {return}
            printDebug(oppentID)
            if oppentID == self.chatController.chatMember.userId{
                self.isBlockedbyMe = blockStatus
                DispatchQueue.main.async {
                    self.msgTable.reloadData()
                }
            }
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        removeObserver()
        chatController.removeObservers()
        inboxController.removeFirebaseObservers()
        removeKeyboardObserver()
        AppDelegate.shared.currentRoomId = ""
        isBlockedbyMe = false
        NotificationCenter.default.removeObserver(self)
    }
    
    
    private func setupMenuControllerObservers() {
        
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(menuWillShow),
                                               name: UIMenuController.willShowMenuNotification,
                                               object: nil)
        
        
//        if #available(iOS 16.0, *) {
//            let interaction = UIEditMenuInteraction(delegate: self)
//            messageBox.addInteraction(interaction)
//        }
    }
    
    @objc func willEnterForeground() {
        addKeyBoardObserver()
    }
    
    //MARK:- PRIVATE FUNCTION
    //=======================
    private func initialSetUp(){
        messageBox.font = AppFonts.SourceSansProRegular.withSize(16)
        tableViewSetUp()
        IQKeyboardManager.shared.enable = false
        self.chatController.delegate = self
        self.messageBox.delegate = self
        self.messageBox.isScrollEnabled = true
        msgTable.keyboardDismissMode = .onDrag
        msgTable.clipsToBounds = true
        messageBox.textContainerInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
        messageBox.returnKeyType = .default
        sendButton.isHidden = true
        inputContainerView.round()
        self.messageBox.isScrollEnabled = false
        self.messageBox.showsVerticalScrollIndicator = false
        [callLbl,profileLbl,moreLbl].forEach({$0?.font = AppFonts.SourceSansProRegular.withSize(13);$0?.textColor = AppColors.rgb35_31_32_opacity})
        userName.font = AppFonts.SourceSansProSemiBold.withSize(12)
        userName.textColor = .black
        optionViewHeight.constant = 0
        populateUserData()
        let tap = UITapGestureRecognizer(target: self, action: #selector(switchOptionView(_:)))
        tap.numberOfTapsRequired = 1
        userImage.addGestureRecognizer(tap)
        let callTap = UITapGestureRecognizer(target: self, action: #selector(callTapped))
        callTap.numberOfTapsRequired = 1
        callLbl.isUserInteractionEnabled = true
        let profileTap = UITapGestureRecognizer(target: self, action: #selector(profileTapped))
        profileTap.numberOfTapsRequired = 1
        profileLbl.isUserInteractionEnabled = true
        let moreTap = UITapGestureRecognizer(target: self, action: #selector(moreTapped))
        moreTap.numberOfTapsRequired = 1
        moreLbl.isUserInteractionEnabled = true
        callLbl.addGestureRecognizer(callTap)
        profileLbl.addGestureRecognizer(profileTap)
        moreLbl.addGestureRecognizer(moreTap)
        //        callApiForCheck()
        self.textviewHeightConstraint.constant = 40
        
        let fontSize =  UIFont.preferredFont(forTextStyle: .body)
        if fontSize.pointSize > 18.0{
            self.BottomViewheight.constant = 56
        }else{
            self.BottomViewheight.constant = 50
        }
    }
    
    // Function to remove the observer
    private func removeObserver() {
        guard let handle = observeHandle else {
            return // No handle, observer not added
        }
        let roomId = self.chatController.chatRoom.chatRoomId
        let nodeRef = databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
            .child(roomId)
        nodeRef.removeObserver(withHandle: handle)
        observeHandle = nil // Reset the handle
    }
    
    private func populateUserData(){
        userImage.round()
        userName.text = chatController.chatMember.fullName
        if chatController.chatMember.userImage.isBlank{
        }
        let url = URL(string: chatController.chatMember.userImage)
        
        var placeholderImage = UIImage()
        let name = self.chatController.chatMember.fullName.components(separatedBy: " ").first ?? ""
        let lastname = self.chatController.chatMember.fullName.components(separatedBy: " ").last ?? ""
        let fullName = "\(name) \(lastname)"
        
        if fullName.isBlank{
            placeholderImage = AppImages.profilePlaceholder
        }else{
            placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        }
        userImage.kf.setImage(with: url, placeholder: placeholderImage , options: nil)
        
        if self.chatController.chatMember.isPUURi{
            inputContainerView.isHidden = true
        }else{
            inputContainerView.isHidden = false
        }
        
        
    }
    @objc func menuWillShow(_ notification: Notification) {
        printDebug("Menu will show")
        isKeyboardMenuItem = true
    }
    
    /// Called when user switches keyboard (e.g. globe key). Layout is driven by keyboard frame notifications
    /// because primaryLanguage == "emoji" is unreliable on many iOS versions.
    @objc private func inputModeChanged() { }
    
    private func tableViewSetUp(){
        msgTable.delegate = self
        msgTable.dataSource = self
        msgTable.registerCell(with: ChatMsgCell.self)
        msgTable.registerCell(with: ChatInviteCell.self)
        msgTable.registerCell(with: ChatConflictCell.self)
    }
    
    private func enableCallBtn(startTime: Date) {
        
    }
    
    func updateTextViewContainer(_ textView: UITextView) {
        
        let oneLineHeight = textView.font?.lineHeight ?? 0.0
        let fixedWidth = textView.frame.size.width
        textView.sizeThatFits(CGSize(width: fixedWidth, height: CGFloat.greatestFiniteMagnitude))
        let newSize = textView.sizeThatFits(CGSize(width: fixedWidth, height: CGFloat.greatestFiniteMagnitude))
        var newFrame = textView.frame
        newFrame.size = CGSize(width: max(newSize.width, fixedWidth), height: newSize.height)
        
        
        if newSize.height < 6 * oneLineHeight {
            self.messageBox.isScrollEnabled = false
            textView.frame = newFrame
            self.textviewHeightConstraint.constant = newSize.height
            self.BottomViewheight.constant = newSize.height + 10
            
        } else {
            self.messageBox.isScrollEnabled = true
        }
        
        UIView.animate(withDuration: 0.2, animations: {
            
            self.view.layoutIfNeeded()
        })
    }
    
    func updateLastSeen(){
        if chatController.onlineStatus.isEmpty{
            if let tStamp = Double(chatController.chatMember.online){
                printDebug(tStamp)
                //let time = dateManager.string(from: tStamp,  dateFormat: "hh:mm a",inMilliSeconds: true)
                //printDebug(time)
                populateUserData()
            }else{
                populateUserData()
            }
        }else{
            populateUserData()
        }
    }
    
    func scrollToLastRow() {
        let lastSection = chatController.organisedKeys.count - 1
        // Ensure there's at least one section
        guard lastSection >= 0 else { return }
        let lastRow = msgTable.numberOfRows(inSection: lastSection) - 1
        // Ensure there are rows in the section
        guard lastRow >= 0 else { return }
        let indexPath = IndexPath(row: lastRow, section: lastSection)
        // Scroll to the last row
        DispatchQueue.main.async {
            self.msgTable.scrollToRow(at: indexPath, at: .bottom, animated: false)
        }
    }
    
    private func scrollToLastMessageAfterSending(){
        let section = chatController.organisedKeys.count
        if let row = chatController.organisedData["Today"]?.count{
            msgTable.scrollToRow(at: IndexPath(row: row - 1, section: section - 1), at: .none, animated: false)
        }
    }
    
    private func scrollToLastMessage(){
        if let visibleIndexPath = msgTable.indexPathsForVisibleRows{
            
            let section = chatController.organisedKeys.count
            if chatController.organisedData.isEmpty{
                return
            }
            if let count = chatController.organisedData[chatController.organisedKeys[section - 1]]?.count{
                
                for index in visibleIndexPath{
                    if index.row >= count - 4 && index.row <= count - 1{
                        msgTable.scrollToRow(at: IndexPath(row: count - 1, section: section - 1), at: .bottom, animated: false)
                        break
                    }
                }
            }
        }
    }
    func requestPal() {
        if UserModel.main.is14DayTrialCompleted {
            if UserModel.main.isSubscription {
                if UserModel.main.isProfileSetting2Complete {
                    // book puur
                    let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                    navigationController?.pushViewController(vc, animated: true)
                    return
                } else {
                    // show profile setting
                    let vc = PuurPerDayVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                    navigationController?.pushViewController(vc, animated: true)
                }
            } else {
                let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
                navigationController?.pushViewController(subscriptionVC, animated: true)
                return
            }
        } else {
            if UserModel.main.isFirstPuurScheduled {
                if UserModel.main.isProfileSetting2Complete {
                    // book puur
                    if UserModel.main.isFirstWeek{
                        let vc = CongratulationsVC.instantiate(fromAppStoryboard: .Congratulation)
                        vc.viewModel = CongratulationViewModel(delegate: vc)
                        navigationController?.pushViewController(vc, animated: true)
                    }else {
                        let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                        navigationController?.pushViewController(vc, animated: true)
                    }
                    return
                } else {
                    // show profile setting
                    let vc = PuurPerDayVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                    navigationController?.pushViewController(vc, animated: true)
                }
            } else {
                if UserModel.main.isMasterClassCompleted {
                    // book PUUR
                    if UserModel.main.isFirstWeek{
                        let vc = CongratulationsVC.instantiate(fromAppStoryboard: .Congratulation)
                        vc.viewModel = CongratulationViewModel(delegate: vc)
                        navigationController?.pushViewController(vc, animated: true)
                    }else {
                        let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
                        navigationController?.pushViewController(vc, animated: true)
                    }
                    return
                } else {
                    // show masterclass
                    //let vc = MasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                    let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
            
        }
    }
    func openMoreOptionSheet() {
        
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "Request a New Pal", style: .default , handler:{ (UIAlertAction)in
            self.requestPal()
        }))
        
        alert.addAction(UIAlertAction(title: "Report", style: .default , handler:{ (UIAlertAction)in
            if self.chatController.chatMember.userId != UserModel.main.uid {
                self.showActionSheet(postId: self.chatController.chatMember.userId)
            }
        }))
        if chatController.hasBlocked {
            alert.addAction(UIAlertAction(title: "Unblock User", style: .default , handler:{ (UIAlertAction) in
                ChatHelper.unBlock(userId: self.chatController.chatMember.userId, curUserId: UserModel.main.uid)
                let name = self.chatController.chatMember.fullName.components(separatedBy: " ").first ?? ""
                let params : JSONDictionary = [ApiKey.userId : self.chatController.chatMember.userId, "isBlock":false ]
                WebServices.blockUnblock(parameters: params, requireAccesstoken: true, success: { (json) in
                    CommonFunctions.showToastWithMessage("\(name) unblocked successfully.")
                    SocketIOManager.shared.emitBlockUser(params: ["opponentId" :self.chatController.chatMember.userId,
                                                                  "blockedUser": false]) {status in}
                    self.isBlockedbyMe = false
                }) { (error) -> (Void) in
                    printDebug(error.localizedDescription)
                }
            }))
        } else {
            alert.addAction(UIAlertAction(title: "Block User", style: .default , handler:{ (UIAlertAction) in
                let name = self.chatController.chatMember.fullName.components(separatedBy: " ").first ?? ""
                let fullName = self.chatController.chatMember.fullName
                self.showAlertWithBlock(title:"Block \(fullName)?\n",
                                        msg: "You will no longer be able to:\n\n• Send messages to \(name)\n• Receive messages from \(name)\n• Receive and manage PUUR invitations here\n\nThis account won’t be blocked. You can still see \(name)'s posts, comments and reactions on PUUR.",
                                        completion: {[weak self] index in
                    guard let `self` = self else { return }
                    if index == 1 {
                        ChatHelper.block(userId: self.chatController.chatMember.userId, curUserId: UserModel.main.uid)
                        let params : JSONDictionary = [ApiKey.userId : self.chatController.chatMember.userId, "isBlock":true ]
                        WebServices.blockUnblock(parameters: params, requireAccesstoken: true, success: { (json) in
                            CommonFunctions.showToastWithMessage("\(name) blocked successfully.")
                            self.isBlockedbyMe = true
                            self.msgTable.reloadData()
                            self.scrollToLastMessageAfterSending()
                            SocketIOManager.shared.emitBlockUser(params: ["opponentId" :self.chatController.chatMember.userId,
                                                                          "blockedUser": true]) {status in}
                            
                        }) { (error) -> (Void) in
                            printDebug(error.localizedDescription)
                        }
                    }
                })
            }))
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler:{ (UIAlertAction)in
            printDebug("User click Dismiss button")
        }))
        
        
        self.present(alert, animated: true, completion: {
            printDebug("completion block")
        })
    }
    func showAlert(postId : String, parentReason: Int) {
        
        showAlert(title: LocalizedString.reportUserProfileTitle.localized, msg: LocalizedString.reportPostMsg.localized, cancelTitle: LocalizedString.cancel.localized, actionTitle: LocalizedString.report.localized, actioncompletion: {
            
            WebServices.reportUser(params: [ApiKey.userId : postId, ApiKey.parentReason : parentReason], success: { (json) in
                CommonFunctions.showToastWithMessage(json[ApiKey.message].stringValue)
            }) { (error, code) in
                CommonFunctions.showToastWithMessage(error.localizedDescription)
            }
        }, cancelcompletion: nil)
    }
    func showActionSheet(postId : String) {
        let name = self.chatController.chatMember.fullName
        let alert = UIAlertController(title: "\(LocalizedString.reportProfile.localized)\nWe won’t let \(name) know who reported this.", message: nil, preferredStyle: .actionSheet)
        alert.addAction(UIAlertAction(title: LocalizedString.inappropriatePhoto.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 0)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.inappropriateLanguage.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 1)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.solicitation.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 2)
        }))
        
        alert.addAction(UIAlertAction(title: LocalizedString.scam.localized, style: .default , handler: { [weak self] (action)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 3)
        }))
        alert.addAction(UIAlertAction(title: "Something Else", style: .default , handler: { [weak self](UIAlertAction)in
            guard let self = self else {return}
            self.showAlert(postId: postId, parentReason: 4)
        }))
        alert.addAction(UIAlertAction(title: LocalizedString.cancel.localized, style: .cancel, handler:nil))
        self.present(alert, animated: true, completion: nil)
    }
    
    //    MARK:- IBAction
    //    =============================================
    
    @IBAction func switchOptionView(_ sender: UIButton){
        UIView.animate(withDuration: 0.2) {
            if self.asapPopUp{
                self.optionViewHeight.constant =  55
            }else{
                self.optionViewHeight.constant = self.optionViewHeight.constant == 0 ? 55 : 0
            }
            self.arrowBtn.setImage(self.optionViewHeight.constant == 0 ? AppImages.rightArrow  : AppImages.downArrow, for: .normal)
            
            if self.notificationType == .puurAsapNotification{
                self.callButton.isEnabled = true
                self.callLbl.isUserInteractionEnabled = true
                //                self.scrollToLastMessageAfterSending()
                
            }else{
                if AppDelegate.shared.puurData == nil {
                    self.callButton.isEnabled = false
                    self.callLbl.isUserInteractionEnabled = false
                } else {
                    if AppDelegate.shared.puurData?.from == self.chatController.chatMember.userId || AppDelegate.shared.puurData?.to == self.chatController.chatMember.userId {
                        self.repeatTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
                            self.enableCallBtn(startTime: AppDelegate.shared.puurData?.startTime ?? Date())
                        }
                    } else {
                        self.callButton.isEnabled = false
                        self.callLbl.isUserInteractionEnabled = false
                        return
                    }
                }
            }
            self.view.layoutIfNeeded()
            self.scrollToLastMessage()
            
        }
        
    }
    @IBAction func moreButtonTapped(_ sender: UIButton) {
        switch sender {
        case moreButton:
            moreTapped()
            break
        case profileButton:
            profileTapped()
            break
        case callButton:
            //callTap()
            checkMicroPhone()
            break
        default:
            break
        }
    }
    
    private func checkMicroPhone(){
        if CommonFunctions.microphonePermission() {
            callTap()
        }else{
            let alert = UIAlertController(title: "Alert!", message: "Please allow microphone usage from settings", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Open settings", style: .default, handler: { action in
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
            }))
            alert.addAction(UIAlertAction(title: "Cancel", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
        }
    }
    
    private func callTap(){
        
        //        if !UserModel.main.isAlarmPopUp{
        //            CommonFunctions.showAlarmAlert("Please Turn Off Alarm" ,LocalizedString.AlarmBody.localized, onVC: self) { Bool in
        //                self.callTapped()
        //                WebServices.updateUser(parameters: ["isAlarmPopUp":true], loader: false) { json in
        //                    UserModel.main.isAlarmPopUp = true
        //                } failure: { error, code in
        //                    printDebug("\(code)\(error)")
        //                }
        //            } yesBtnTapped: { Bool in
        //                self.callTapped()
        //            }
        //        }else{
        if !callBtnTapped{
            callBtnTapped = true
            self.callTapped()
        }
        //        }
    }
    
    @objc func moreTapped() {
        openMoreOptionSheet()
    }
    
    @objc func profileTapped() {
        view.endEditing(true)
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = chatController.chatMember.userId
        vc.userName = chatController.chatMember.fullName
        vc.isFromChat = true
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc func callTapped() {
        if notificationType == .puurAsapNotification{
            CommonFunctions.makeAPuurASAPSessionAndCall(userId: chatController.chatMember.userId) { puurModel in
                if puurModel.from.isBlank{
                    self.callBtnTapped = false
                }else{
                    let to =  UserModel.main.uid == puurModel.to ? puurModel.from : puurModel.to
                    self.paramsforAgora(to: to, puurId: puurModel.puurId, startTime: puurModel.startTime ?? Date(), isAsap: true)
                }
            }
        }else{
            if AppDelegate.shared.puurData == nil {
                return
            } else {
                if AppDelegate.shared.puurData?.from == chatController.chatMember.userId || AppDelegate.shared.puurData?.to == chatController.chatMember.userId {
                    let vc = GetReadyToCallVC.instantiate(fromAppStoryboard: .Community)
                    vc.puurData = AppDelegate.shared.puurData ?? PUURModel()
                    self.navigationController?.pushViewController(vc, animated: true)
                } else {
                    return
                }
            }
        }
    }
    
    @IBAction func backButtonTapped(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func sendButtonTapped(_ sender: UIButton) {
        
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        if chatController.hasBlocked {
            
            let blockTitle = "Cannot Send Message"
            let msg = "To send a message, you need to unblock this user first."
            //"Please unblock \(chatController.chatMember.fullName) to continue this chat."
            let alert = UIAlertController(title: blockTitle, message: msg, preferredStyle: .alert)
            let name = self.chatController.chatMember.fullName.components(separatedBy: " ").first ?? ""
            let block = UIAlertAction(title: "Unblock", style: .default) { (action) in
                ChatHelper.unBlock(userId: self.chatController.chatMember.userId, curUserId: UserModel.main.uid)
                let params : JSONDictionary = [ApiKey.userId : self.chatController.chatMember.userId, "isBlock":false ]
                WebServices.blockUnblock(parameters: params, requireAccesstoken: true, success: { (json) in
                    CommonFunctions.showToastWithMessage("\(name) unblocked successfully.")
                    SocketIOManager.shared.emitBlockUser(params: ["opponentId" :self.chatController.chatMember.userId,
                                                                  "blockedUser": false]) {status in}
                    
                    self.isBlockedbyMe = false
                }) { (error) -> (Void) in
                    printDebug(error.localizedDescription)
                }
            }
            let cancel = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
            alert.addAction(block)
            alert.addAction(cancel)
            present(alert, animated: true, completion: nil)
            return
        }
        
        self.messageBox.isScrollEnabled = false
        self.textviewHeightConstraint.constant = 40
        let msg = messageBox.text ?? ""
        chatController.sendTextMessage(text: messageBox.text,NonBlockMsg:blockedMsg)
        
        SocketIOManager.shared.emitSendMessage(params: ["opponentId" :chatController.chatMember.userId,
                                                        "isChatNotification": true,
                                                        "title":chatController.chatMember.fullName,
                                                        "body":msg,
                                                        "senderUserId":UserModel.main.uid,
                                                        "messageId":"fghsd345",
                                                        "messageText":msg,
                                                        "roomId":chatController.chatRoom.chatRoomId]) { status in }
    }
    
    private func fetchDataLastBlockedMsg() {
        // Reference the particular node whose data you want to retrieve
        let roomId = self.chatController.chatRoom.chatRoomId
        let nodeRef = databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
            .child(roomId)
        
        // Observe the data at the node for any value changes
        observeHandle = nodeRef.observe(.value, with: { snapshot in // Observe for any value changes
            // Handle changes to the data
            // snapshot contains all the data at this node
            // You can access it using snapshot.value
            // For example:
            guard let value = snapshot.value as? [String: Any] else {
                printDebug("No data available or data is not in the expected format")
                return
            }
            
            if let firstElement = value.first,
               let chatLastMessage = firstElement.value as? [String: Any],
               let blockedUserMsg = chatLastMessage["blockedUserMsg"] as? String {
                // Now you can use blockedUserMsg
                // printDebug("Blocked User Message: \(blockedUserMsg)")
                self.blockedMsg = blockedUserMsg.base64Decoded ?? ""
            }
        }) { error in
            printDebug("Error observing data changes: \(error.localizedDescription)")
        }
    }
    
    
    
}
//MARK:- TABLEVIEW DELEGATE AND DATASOURCE
//========================================
extension ChatMsgVC: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return chatController.organisedKeys.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if let arr = chatController.organisedData[chatController.organisedKeys[section]]{
            return arr.count
        }else{
            fatalError("Error \(#line) \(#function)")
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if let chatMessage = chatController.organisedData[chatController.organisedKeys[indexPath.section]]{
            
            let message = chatMessage[indexPath.row]
            //printDebug(chatMessage.count)
            
            if message.senderId == UserModel.main.uid{
                
                switch message.messageType{
                case .text:
                    let cell = tableView.dequeueCell(with: ChatMsgCell.self)
                    cell.populate(message: message)
                    let fullName = "\(UserModel.main.firstName) \(UserModel.main.lastName)"
                    let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
                    cell.userImage.setImage_kf(imageString: UserModel.main.profilepic,
                                               placeHolderImage: placeholderImage,
                                               loader: true)
                    return cell
                case .conflict:
                    let cell = tableView.dequeueCell(with: ChatConflictCell.self)
                    cell.populateData(message: message)
                    return cell
                    
                default:
                    let cell = tableView.dequeueCell(with: ChatInviteCell.self)
                    if message.senderId == UserModel.main.uid && message.messageType == MessageType.invite{
                        //printDebug("Sent-inviteee:--\(message)")
                    }
                    if isBlockedbyMe && (message.puurStatus == PUURStatus.invited.rawValue || message.puurStatus == PUURStatus.accepted.rawValue ){
                        ChatHelper.updatePuurSateOfMessage(roomId: self.chatController.chatRoom.chatRoomId, messageId: message.messageId, puurStatus: PUURStatus.canceled.rawValue)
                    }
                    cell.populateForSender(message: message,receiverName: chatController.chatMember.fullName)
                    cell.didTap = { [weak self] (button) in
                        switch button {
                        case cell.inviteAcceptBtn:
                            WebServices.updatePuurStatus(params: [ApiKey.puurId: message.puurId, ApiKey.status: PUURStatus.accepted.rawValue], loader: false, success: { [weak self] (json) in
                                guard let self = self else { return }
                                printDebug(json)
                                ChatHelper.updatePuurSateOfMessage(roomId: self.chatController.chatRoom.chatRoomId, messageId: message.messageId, puurStatus: PUURStatus.accepted.rawValue)
                            }, failure: { (error, code) in
                                CommonFunctions.showToastWithMessage(error.localizedDescription)
                            })
                            break
                        case cell.inviteEditBtn:
                            if message.repeatType == "None"{
                                self?.showChatAlerts(title:"Edit PUUR",msg: "Are you sure you want to propose a new time for this PUUR?",actionTitle:"Edit", actioncompletion: {
                                    self?.EditSlots(message: message,updateType: 0)
                                }, cancelcompletion: nil)
                            }else{
                                self?.showAlert(title: "Are you sure you want to Edit all PUUR in this recurring series?",msg: "If you only want to edit a single PUUR, tap Cancel > Go to Calendar > Pick a date > Edit.",actionTitle:"Edit All",
                                                actioncompletion: {
                                    self?.EditSlots(message: message,updateType: 3)
                                }, cancelcompletion: nil)
                            }
                            
                            break
                        case cell.inviteCancelBtn:
                            if message.repeatType == "None"{
                                self?.showAlert(title:"Cancel PUUR Invite",msg: "Are you sure you want to withdraw this PUUR invite?",
                                                cancelTitle:"Never Mind",
                                                actionTitle: "Cancel Invite",
                                                rightActionStyle:.destructive,
                                                leftActionStyle: .default,
                                                
                                                actioncompletion: {
                                    WebServices.updatePuurStatus(params: [ApiKey.puurId: message.puurId, ApiKey.status: PUURStatus.canceled.rawValue,ApiKey.cancelType:1], loader: false, success: { [weak self] (json) in
                                        guard let self = self else { return }
                                        printDebug(json)
                                        ChatHelper.updatePuurSateOfMessage(roomId: self.chatController.chatRoom.chatRoomId, messageId: message.messageId, puurStatus: PUURStatus.canceled.rawValue)
                                    }, failure: { (error, code) in
                                        CommonFunctions.showToastWithMessage(error.localizedDescription)
                                    })
                                }, cancelcompletion: nil)
                            }else{
                                let msg = UserModel.main.uid == message.senderId ? "cancel" : "decline"
                                self?.showAlert(title: "Are you sure you want to \(msg) all PUUR in this recurring series?",msg: "If you only want to \(msg) a single PUUR, tap Cancel > Go to Calendar > Pick a date > \(msg.capitalized).\n\(msg.capitalized) all cannot be undone.",actionTitle:"\(msg.capitalized) All",
                                                actioncompletion: {
                                    WebServices.updatePuurStatus(params: [ApiKey.puurId: message.puurId, ApiKey.status: PUURStatus.canceled.rawValue,ApiKey.cancelType:3], loader: false, success: { [weak self] (json) in
                                        guard let self = self else { return }
                                        printDebug(json)
                                        ChatHelper.updatePuurSateOfMessage(roomId: self.chatController.chatRoom.chatRoomId, messageId: message.messageId, puurStatus: PUURStatus.canceled.rawValue)
                                    }, failure: { (error, code) in
                                        CommonFunctions.showToastWithMessage(error.localizedDescription)
                                    })
                                }, cancelcompletion: nil)
                                
                            }
                            break
                        default:
                            break
                        }
                    }
                    return cell
                }
                
            }else{
                switch message.messageType{
                case .text:
                    let cell = tableView.dequeueCell(with: ChatMsgCell.self)
                    cell.populate(message: message)
                    
                    let placeholderImage = UIImage.getCharImage(with: chatController.chatMember.fullName.capitalized)
                    cell.userImage.setImage_kf(imageString: chatController.chatMember.userImage,
                                               placeHolderImage:#imageLiteral(resourceName: "ic-profile"),
                                               loader: true)
                    return cell
                default:
                    let cell = tableView.dequeueCell(with: ChatInviteCell.self)
                    //  printDebug("rec-inviteee:--\(message)")
                    if isBlockedbyMe && (message.puurStatus == PUURStatus.invited.rawValue || message.puurStatus == PUURStatus.accepted.rawValue ){
                        ChatHelper.updatePuurSateOfMessage(roomId: self.chatController.chatRoom.chatRoomId, messageId: message.messageId, puurStatus: PUURStatus.canceled.rawValue)
                    }
                    cell.populateForSender(message: message,receiverName: chatController.chatMember.fullName)
                    
                    cell.didTap = { [weak self] (button) in
                        switch button {
                        case cell.inviteAcceptBtn:
                            WebServices.updatePuurStatus(params: [ApiKey.puurId: message.puurId, ApiKey.status: PUURStatus.accepted.rawValue], loader: false, success: { [weak self] (json) in
                                guard let self = self else { return }
                                printDebug(json)
                                ChatHelper.updatePuurSateOfMessage(roomId: self.chatController.chatRoom.chatRoomId, messageId: message.messageId, puurStatus: PUURStatus.accepted.rawValue)
                            }, failure: { (error, code) in
                                CommonFunctions.showToastWithMessage(error.localizedDescription)
                            })
                            break
                        case cell.inviteEditBtn:
                            if message.repeatType == "None"{
                                self?.showChatAlerts(title:"Edit PUUR",msg: "Are you sure you want to propose a new time for this PUUR?",actionTitle:"Edit Time", actioncompletion: {
                                    self?.EditSlots(message: message,updateType: 0)
                                }, cancelcompletion: nil)
                            }else{
                                self?.showAlert(title: "Are you sure you want to Edit all PUUR in this recurring series?",msg: "If you only want to edit a single PUUR, tap Cancel > Go to Calendar > Pick a date > Edit.",actionTitle:"Edit All",
                                                actioncompletion: {
                                    self?.EditSlots(message: message,updateType: 3)
                                }, cancelcompletion: nil)
                            }
                            break
                            
                        case cell.inviteCancelBtn:
                            var msg = ""
                            var status = ""
                            if message.repeatType == "None"{
                                if message.puurStatus == "Accepted"{
                                    msg = "Cancel"
                                    status = PUURStatus.canceled.rawValue
                                }else{
                                    msg = UserModel.main.uid == message.senderId ? "Cancel" : "Decline"
                                    status = PUURStatus.declined.rawValue
                                }
                                self?.showAlert(title:"\(msg) PUUR Invite",msg: "Are you sure you want to turn down this PUUR invite?",
                                                cancelTitle:"Never Mind",
                                                actionTitle: "\(msg) Invite",
                                                rightActionStyle:.destructive,
                                                leftActionStyle: .default,
                                                actioncompletion: {
                                    WebServices.updatePuurStatus(params: [ApiKey.puurId: message.puurId, ApiKey.status:status ,ApiKey.cancelType:1], loader: false, success: { [weak self] (json) in
                                        guard let self = self else { return }
                                        printDebug(json)
                                        ChatHelper.updatePuurSateOfMessage(roomId: self.chatController.chatRoom.chatRoomId, messageId: message.messageId, puurStatus: PUURStatus.canceled.rawValue)
                                    }, failure: { (error, code) in
                                        CommonFunctions.showToastWithMessage(error.localizedDescription)
                                    })
                                }, cancelcompletion: nil)
                            }else{
                                let msg = UserModel.main.uid == message.senderId ? "cancel" : "decline"
                                self?.showAlert(title: "Are you sure you want to \(msg) all PUUR in this recurring series?",msg: "If you only want to \(msg) a single PUUR, tap Cancel > Go to Calendar > Pick a date > \(msg.capitalized).\n\(msg.capitalized) all cannot be undone.",actionTitle:"\(msg.capitalized) All",
                                                actioncompletion: {
                                    WebServices.updatePuurStatus(params: [ApiKey.puurId: message.puurId, ApiKey.status: PUURStatus.canceled.rawValue,ApiKey.cancelType:3], loader: false, success: { [weak self] (json) in
                                        guard let self = self else { return }
                                        printDebug(json)
                                        ChatHelper.updatePuurSateOfMessage(roomId: self.chatController.chatRoom.chatRoomId, messageId: message.messageId, puurStatus: PUURStatus.canceled.rawValue)
                                    }, failure: { (error, code) in
                                        CommonFunctions.showToastWithMessage(error.localizedDescription)
                                    })
                                }, cancelcompletion: nil)
                                
                            }
                            break
                        default:
                            break
                        }
                    }
                    return cell
                }
            }
        }else{
            fatalError("No message in cell for row. \nFile: \(#file) \nFunction: \(#function)")
        }
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return CGFloat.leastNormalMagnitude
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        var rect = CGRect(x: 0, y: 0, width: UIDevice.width, height: 0.1)
        var view = UIView(frame: rect)
        view.backgroundColor = .clear
        return view
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        
        var rect = CGRect(x: 0, y: 0, width: UIDevice.width, height: 40)
        
        var view = UIView(frame: rect)
        view.backgroundColor = .white
        
        let label = UILabel(frame: rect)
        label.text = chatController.organisedKeys[section]
        printDebug("=======>\(chatController.organisedKeys[section])")
        label.font = AppFonts.SourceSansProRegular.withSize(13)
        label.textColor = AppColors.blueyGrey
        label.textAlignment = .center
        if section == 0 {
            var line = 2
            let fontSize =  UIFont.preferredFont(forTextStyle: .body)
            if fontSize.pointSize > 18.0{
                line = 3
                headerText = "✨ If the invitation time doesn't work for you, chat to find a new time."
            }else{
                line = 2
                headerText = "✨ If the invitation time doesn't work for you,\n        chat to find a new time."
            }
            
            rect = CGRect(x: 0, y: 0, width: UIDevice.width, height: 100)
            view = UIView(frame: rect)
            let view2 = UIView(frame: CGRect(x: 24, y: 40, width: UIDevice.width-48, height: 50))
            view2.backgroundColor = AppColors.chatgry
            let label2 = UILabel()
            label2.frame.size.width = (UIDevice.width-48)-48
            label2.text = headerText
            label2.font = AppFonts.SourceSansProSemiBold.withSize(14)
            label2.textColor = AppColors.blueyGrey
            label2.textAlignment = .left
            label2.numberOfLines = line
            label2.sizeToFit()
            label2.frame.origin = CGPoint(x: 24, y: 10)
            view2.frame.size.height = label2.frame.height + 20
            view2.round()
            view2.addSubview(label2)
            view.addSubview(label)
            view.addSubview(view2)
            return view
        }
        view.addSubview(label)
        return view
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let chatMessage = chatController.organisedData[chatController.organisedKeys[indexPath.section]]{
            let message = chatMessage[indexPath.row]
            if message.senderId == UserModel.main.uid{
                switch message.messageType{
                case .conflict:
                    let vc = OnboardConciergeSelectSlotVC.instantiate(fromAppStoryboard: .Congratulation)
                    var model = PUURPalModel()
                    let name = self.chatController.chatMember.fullName
                    let firstName = String(name.split(separator: " ").first ?? "")
                    model.id = self.chatController.chatMember.userId
                    model.profilePicture = self.chatController.chatMember.userImage
                    model.firstName = firstName
                    model.lastName = ""
                    vc.isForEdit = true
                    vc.isFromCalendar = true
                    vc.message = message
                    vc.lastMessage = message.messageId == chatMessage.last?.messageId ? chatMessage[chatMessage.count - 2] : nil
                    let timestamp = (message.startTime as NSString).intValue
                    vc.selectedDate = Date(timeIntervalSince1970: TimeInterval(timestamp))
                    vc.viewModel = OnboardConciergeSelectSlotViewModel(delegate: vc, pal: model, datePicked: Int(timestamp) * 1000)
                    self.navigationController?.pushViewController(vc, animated: true)
                    break
                default:
                    break
                }
            }
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0{
            let label2 = UILabel()
            label2.frame.size.width = (UIDevice.width-48)-48
            label2.text = headerText
            label2.font = AppFonts.SourceSansProRegular.withSize(13)
            label2.textColor = AppColors.blueyGrey
            label2.textAlignment = .left
            label2.numberOfLines = 2
            label2.sizeToFit()
            return label2.height + 70
        }
        return 30
    }
    
    private func EditSlots(message:ChatMessage,updateType:Int){
        let vc = OnboardConciergeSelectSlotVC.instantiate(fromAppStoryboard: .Congratulation)
        var model = PUURPalModel()
        let name = self.chatController.chatMember.fullName
        let firstName = String(name.split(separator: " ").first ?? "")
        let lastName = String(name.split(separator: " ").last ?? "")
        model.id = self.chatController.chatMember.userId
        model.profilePicture = self.chatController.chatMember.userImage
        model.firstName = firstName
        model.lastName = lastName
        vc.message = message
        vc.isForEdit = true
        vc.updateType = updateType
        vc.isFromCalendar = true
        vc.userName = chatController.chatMember.fullName
        vc.isFromChat = true
        let timestamp = (message.date as NSString).doubleValue
        let inviteTime =  NSDate(timeIntervalSince1970: timestamp/1000) as Date
        let inviteTimetoLocal = inviteTime//.toLocalTime()
        let pickedDate = Double(inviteTimetoLocal.timeIntervalSince1970 * 1000)
        vc.viewModel = OnboardConciergeSelectSlotViewModel(delegate: vc, pal: model,datePicked: Int(pickedDate))
        
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
}



//    MARK:- SingleChatControllerDelegate
//    =======================================
extension ChatMsgVC: SingleChatControllerDelegate{
    
    private func makeScreenForASAP(type: NotificationType){
        self.notificationType = type
        switchOptionView(arrowBtn)
        callButton.isEnabled = true
        callLbl.isUserInteractionEnabled = true
    }
    
    
    func asapTimeHasEnd(){
        self.notificationType = .other
        callButton.isEnabled = false
        callLbl.isUserInteractionEnabled = false
    }
    
    func makeAsapSchedule(userId: String,existingRecord:Bool,forRequester:Bool) {
        makeScreenForASAP(type: .puurAsapNotification)
        if self.asapPopUp{
            self.showAlert(title: "PUUR ASAP Ready", msg: "Chat with your PUUR Pal to find a time then use the 📞 icon on top to start your PUUR.", nil)
        }
    }
    
    func asapAlreadyFound(isCancel:Bool) {
        // self.dismiss(animated: false, completion: nil)
        if isCancel{
            showAlert(title: "PUUR ASAP Cancelled",
                      msg: "Thank you for volunteering! 🙏  This request has been cancelled."){
                self.navigationController?.popViewController(animated: true)
            }
        }else{
            showAlert(title: "PUUR Pal Already Found",
                      msg: "Thank you for helping a fellow PUUR pal 🙌. Someone already accepted the request."){
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    
    func didRemoveMemer() {
        msgTable.reloadData()
    }
    
    func didDeleteMessage(at indexPath: IndexPath) {
        msgTable.reloadData()
    }
    
    
    func messagesStatus(isEmpty: Bool) {
        isMsgUpdated = true
        printDebug("statusss\(isEmpty)")
        
        CommonFunctions.hideActivityLoader()
        if !chatController.organisedData.isEmpty{
            scrollToLastMessageAfterSending()
        }
    }
    
    
    func didChangeTypingStatus(sender: SingleChatController, isTyping: Bool) {
        // printDebug("Typing: \(isTyping)")
        // checkNewUser()
    }
    
    func didSendMessage(sender: SingleChatController, message: ChatMessage) {
        if !chatController.organisedData.isEmpty && message.messageType != .image {
            scrollToLastMessageAfterSending()
        }
        messageBox.text = ""
        chatController.updateTyping(status: false)
        self.msgTable.reloadData()
        self.scrollToLastMessage()
        self.scrollToLastMessageAfterSending()
        let fontSize =  UIFont.preferredFont(forTextStyle: .body)
        if fontSize.pointSize > 18.0{
            self.BottomViewheight.constant = 56
        }else{
            self.BottomViewheight.constant = 50
        }
        scrollToLastRow()
        self.msgTable.contentInset = .zero
    }
    
    func didGetMessages(sender: SingleChatController, organisedData: [String : [ChatMessage]]) {
        fetchDataLastBlockedMsg()
        CommonFunctions.hideActivityLoader()
        isMsgUpdated = true
        AppDelegate.shared.currentRoomId = chatController.chatRoom.chatRoomId
        
        self.msgTable.reloadData()
        scrollToLastRow()
    }
    
    func didChangeOnlineStatus(sender: SingleChatController, status: String) {
        updateLastSeen()
    }
    
    func didUpdateChatMember(sender: SingleChatController, updatedKey key: ChatmemberKeys) {
        switch key {
        case .image:
            msgTable.reloadData()
        case .onlineStatus, .name:
            updateLastSeen()
        default:
            break
        }
    }
}

//    MARK:- TextView_DELEGATE
//    ==========================
extension ChatMsgVC: UITextViewDelegate{
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        //chatController.updateTyping(status: true)
        return true
    }
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        //chatController.updateTyping(status: true)
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        //chatController.updateTyping(status: false)
    }
    
    func textViewDidChange(_ textView: UITextView) {
        if textView.text.isEmpty {
            sendButton.isHidden = true
        } else {
            sendButton.isHidden = false
        }
        updateTextViewContainer(messageBox)
    }
  
    override func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        printDebug("✏️ Action requested: \(action)")
        if !messageBox.text.isEmpty && action != #selector(UIResponderStandardEditActions.paste(_:)){
            isKeyboardMenuItem = true
        }
        return super.canPerformAction(action, withSender: sender)
    }
}


//ENABLE DISABLE CALL ICON FOR ASAP CALL
extension ChatMsgVC {
    func callApiForCheck(){
        var param = JSONDictionary()
        if self.notificationType == .other{
            param["fromId"] = chatController.chatMember.userId
            param["toId"] = UserModel.main.uid
        }else{
            param["fromId"] = chatController.chatMember.userId
            param["toId"] = UserModel.main.uid
        }
        if !asapPuurID.isEmpty{
            param["asapUserId"] = asapPuurID
        }
        WebServices.chatCallStatus(parameters: param) { [weak self] json in
            guard let self = self else {return}
            isBlockedbyMe = json[ApiKey.data]["isBlocked"].boolValue
            msgTable.reloadData()
            scrollToLastMessageAfterSending()
            if isMsgUpdated{
                CommonFunctions.hideActivityLoader()
            }else{
                CommonFunctions.showActivityLoader()
            }
            printDebug("*******")
            printDebug(json["data"])
            
            if !json[ApiKey.data]["scheduledPuur"].isEmpty{
                if UserModel.main.uid == json[ApiKey.data]["scheduledPuur"]["from"].stringValue{
                    AppDelegate.shared.puurData?.from = json[ApiKey.data]["scheduledPuur"]["from"].stringValue
                    AppDelegate.shared.puurData?.to = json[ApiKey.data]["scheduledPuur"]["to"].stringValue
                }else{
                    AppDelegate.shared.puurData?.to = json[ApiKey.data]["scheduledPuur"]["from"].stringValue
                    AppDelegate.shared.puurData?.from = json[ApiKey.data]["scheduledPuur"]["to"].stringValue
                }
                AppDelegate.shared.puurData?.palProfilePicture = self.chatController.chatMember.userImage
                AppDelegate.shared.puurData?.palName = self.chatController.chatMember.fullName
                AppDelegate.shared.puurData?.puurId = json[ApiKey.data]["scheduledPuur"]["_id"].stringValue
                AppDelegate.shared.puurData?.startTime = CommonFunctions.utcToLocalDate(dateStr: json[ApiKey.data]["scheduledPuur"][ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
            }
            if !json[ApiKey.data]["enable"].boolValue{
                
                if self.notificationType == .puurAsapNotification || self.notificationType == .puurAsapMatchNotification{
                    if json["data"]["isCancelled"].boolValue{
                        self.showAlert(title: "PUUR ASAP Cancelled",
                                       msg: "Thank you for volunteering! 🙏  This request has been cancelled."){
                            self.navigationController?.popViewController(animated: true)
                        }
                    }else{
                        self.showAlert(title: "PUUR Pal Already Found",
                                       msg: "Thank you for helping a fellow PUUR pal 🙌. Someone already accepted the request."){
                            self.navigationController?.popViewController(animated: true)
                        }
                    }
                }
                self.asapTimeHasEnd()
            }else{
                if self.asapPuurID.isBlank {
                    //self.msgTable.reloadData()
                    if json[ApiKey.data]["isAsapTrue"].boolValue {
                        self.makeScreenForASAP(type: .puurAsapNotification)
                    }else{
                        self.makeScreenForASAP(type: .other)
                    }
                }else{
                    if json[ApiKey.data]["showAcceptPopUp"].boolValue {
                        showAlertForASAP()
                    }else{
                        self.asapPopUp = true
                        self.chatController.asapMatch(notificationType: self.notificationType)
                        //self.msgTable.reloadData()
                        self.makeScreenForASAP(type: .puurAsapNotification)
                    }
                }
            }
        } failure: { error in
            printDebug(error.localizedDescription)
            //self.msgTable.reloadData()
        }
    }
    
    private func showAlertForASAP(){
        let name = self.chatController.chatMember.fullName.components(separatedBy: " ").first ?? ""
        let refreshAlert = UIAlertController(title: "Confirm PUUR ASAP Request", message: "Are you sure you want to accept \(name)'s request?", preferredStyle: UIAlertController.Style.alert)
        
        refreshAlert.addAction(UIAlertAction(title: "Cancel", style: .default, handler: { (action: UIAlertAction!) in
            printDebug("Handle Cancel Logic here")
            self.pop()
        }))
        
        
        refreshAlert.addAction(UIAlertAction(title: "Accept", style: .default, handler: { (action: UIAlertAction!) in
            self.asapPopUp = true
            self.chatController.asapMatch(notificationType: self.notificationType)
            self.msgTable.reloadData()
            self.makeScreenForASAP(type: .puurAsapNotification)
        }))
        
        
        present(refreshAlert, animated: true, completion: nil)
    }
}

extension ChatMsgVC{
    func paramsforAgora(to:String,puurId:String,startTime:Date,isAsap:Bool){
        var param = JSONDictionary()
        param["to"]         =   to
        param["puurId"]     =   puurId
        param["startTime"]  =   "\(startTime.unixTimestamp)".replace(string: ".", withString: "") //toTimeStamp()
        getChannel(param: param,
                   to: to, puurID: puurId, isASAP: isAsap)
        
    }
    
    
    func getChannel(param:JSONDictionary,to:String,puurID:String,isASAP:Bool){
        WebServices.getChannel(parameters: param,success: { (json) in
            printDebug(json)
            WebServices.sendVoipPushForCall(params: ["to":to,
                                                     "channelName":json["data"]["channelName"].stringValue,
                                                     "token":json["data"]["token"].stringValue,
                                                     "puurId":puurID]) { json in
                printDebug(json)
                let chName = json["data"]["channelName"].stringValue.replace(string: ".", withString: "")
                FirebaseCallsController.shared.saveCall(channelId: chName, dict: ["callStatus":"Initiated"])
                AppUserDefaults.save(value: chName, forKey: .channelName)
                AppUserDefaults.save(value: json["data"]["token"].stringValue, forKey: .channelToken)
                AppUserDefaults.save(value: false, forKey: .agoraCallStatus)
                let data = self.setData(data:PuurVoipModel(json["data"]),id:puurID)
                ChatHelper.updatecallData(data: data, status: "Initiated", callType: "ASAP",channelID: chName)
                let vc = CallScreenVC.instantiate(fromAppStoryboard: .Call)
                vc.channelNAme = chName
                vc.channelToken = json["data"]["token"].stringValue
                vc.puurData = data
                vc.isAsapCall = isASAP
                vc.notificationID = self.notificationID
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            } failure: { [self] (err, code) in
                self.callBtnTapped = false
                if code == .sameCall{
                    printDebug("samecall")
                }else{
                    CommonFunctions.showToastWithMessage(err.localizedDescription)
                }
            }
        }, failure: {  (err, code) in
            self.callBtnTapped = false
        })
    }
    
    func setData(data:PuurVoipModel,id:String) -> PUURModel{
        var model = PUURModel()
        model.puurId = id
        
        if UserModel.main.uid == data.puur.from {
            model.from = data.puur.from
            model.to = data.puur.to
        }else{
            model.from = data.puur.to
            model.to = data.puur.from
        }
        model.userName = data.senderName
        model.palName = data.receiverName
        model.palProfilePicture = data.receiverImage
        model.userProfilePicture = data.senderImage
        model.palAvgRating = data.receiverRating
        model.userAvgRating = data.senderRating
        
        model.startTime = data.puur.startTime.toDate(dateFormat: DateFormat.yyyyMMddHHmmssz.rawValue)
        model.endTime =  data.puur.endTime.toDate(dateFormat: DateFormat.yyyyMMddHHmmssz.rawValue)
        model.puurStartDate = data.puur.puurDate.toDate(dateFormat: DateFormat.yyyyMMddHHmmssz.rawValue)
        model.createdDate = data.puur.createdAt
        model.joinedUsers = data.puur.joinedUsers
        model.isFirstWeekCase = false
        model.repeatPuur = data.puur.repeatPuur
        model.repeatPuurId = data.puur.Id
        model.isRepeatPuur = data.puur.isRepeatPuur
        model.id = data.puur.Id
        model.completedBy = ""
        model.isUserCommunityUnlocked = data.isUserCommunityUnlocked
        model.isPalCommunityUnlocked = data.isPalCommunityUnlocked
        model.sharer = data.sharer
        model.receiverFirstName = data.receiverFirstName
        model.senderFirstName = data.senderFirstName
        //        model.emotions = AppConstants.pickerData.shuffled()
        //data.emotion.shuffled()
        //        newEmotions.removeLast()
        
        model.emotions = newEmotions//.shuffled()
        printDebug("==>\(newEmotions)")
        
        return model
    }
    
    func insertSurprises(into array: [String]) -> [String] {
        let randomNumber = Int.random(in: 0...3)
        var result = [String]()
        var count = 0
        printDebug(randomNumber)
        for (index, value) in array.enumerated() {
            result.append(value)
            if (randomNumber < 4 && index == randomNumber) || ((index - (randomNumber < 4 ? randomNumber : -1)) % 3 == 2) {
                result.append("\(count)surprise")
                count += 1
            }
        }
        
        return result
    }
    
    //INSERTION ADDING SURPRISE
    func insertSurprise(in array: [String]) -> [String] {
        var result = [String]()
        let totalElements = array.count
        var surpriseCount = 0
        
        for i in stride(from: 0, to: totalElements, by: 3) {
            result.append(contentsOf: array[i..<min(i+3, totalElements)])
            result.append("\(surpriseCount)surprise")
            surpriseCount += 1
        }
        
        return result
    }
    
    func reshuffleArray(_ arr: [String]) -> [String] {
        // Create a new array for the reshuffled result
        var reshuffled: [String] = []
        
        // Collect surprise elements while iterating through the input array
        var surpriseElements: [String] = []
        var nonSurpriseElements: [String] = []
        
        for element in arr {
            if element.contains("surprise") {
                surpriseElements.append(element)
            } else {
                nonSurpriseElements.append(element)
            }
        }
        
        // Shuffle both arrays
        nonSurpriseElements.shuffle()
        surpriseElements.shuffle()
        
        var surpriseIndex = 0
        // Iterate through the non-surprise elements and add surprise elements every 3rd position
        for i in 0..<nonSurpriseElements.count {
            reshuffled.append(nonSurpriseElements[i])
            
            // Add a surprise element every third non-surprise element
            if (i + 1) % 3 == 0 && surpriseIndex < surpriseElements.count {
                reshuffled.append(surpriseElements[surpriseIndex])
                surpriseIndex += 1
            }
        }
        
        // Add any remaining surprise elements at the end of the reshuffled array
        while surpriseIndex < surpriseElements.count {
            reshuffled.append(surpriseElements[surpriseIndex])
            surpriseIndex += 1
        }
        
        return reshuffled
    }
}

extension ChatMsgVC{
    func setUnreadMessageText() {
        var unreadCount = 0
        for inbox in inboxController.inboxList {
            if inbox.unreadCount > 0 {
                unreadCount = unreadCount + inbox.unreadCount
            }
        }
        if unreadCount>0 {
        } else {
            self.tabBarController?.tabBar.removeItemBadge(atIndex: 1)
            SocketIOManager.shared.emitReadMessage(params: [:]) { status in }
        }
    }
}

//    MARK:- InboxControllerDelegate
//    =======================================
extension ChatMsgVC: InboxControllerDelegate{
    
    func inboxStatus(isEmpty: Bool) {
        
    }
    
    func willFetchInbox() {
        printDebug("inboxxxx")
    }
    
    func didFetchInbox(message: String) {
        setUnreadMessageText()
    }
    
    func inboxChangesOccurs() {
        
    }
    
    func didFailToFetchInbox(error: Error) {
        
    }
    
    func reloadRow(at index: Int) {
        
    }
    
    func deleteRow(at index: Int) {
        
    }
}

//MARK:- KEYBOARDSHOW HIDE
//========================
extension ChatMsgVC{
    
    func addKeyBoardObserver(){
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillShow(_:)),
                                               name: UIResponder.keyboardWillShowNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillHide(_:)),
                                               name: UIResponder.keyboardWillHideNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(self.keyboardWillChangeFrame(_:)),
                                               name: UIResponder.keyboardWillChangeFrameNotification,
                                               object: nil)
    }
    
    func removeKeyboardObserver(){
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillHideNotification,
                                                  object: nil)
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillShowNotification,
                                                  object: nil)
        NotificationCenter.default.removeObserver(self,
                                                  name: UIResponder.keyboardWillChangeFrameNotification,
                                                  object: nil)
    }
    
    /*
     
     @objc func keyboardWillShow(_ sender: Notification) {
     if let keyboardSize = (sender.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
     let bottomInset = keyboardSize.height + 5 - self.view.safeAreaInsets.bottom
     
     // Debugging output
     printDebug("Keyboard Height: \(keyboardSize.height)")
     printDebug("Bottom Safe Area Inset: \(self.view.safeAreaInsets.bottom)")
     printDebug("Calculated Bottom Inset: \(bottomInset)")
     
     if let keyboardDuration = sender.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey] as? NSNumber {
     //                UIView.animate(withDuration: keyboardDuration.doubleValue, animations: {
     UIView.animate(withDuration: 0.0, animations: {
     let insets = UIEdgeInsets( top: 0, left: 0, bottom: keyboardSize.height - 40, right: 0 )
     self.msgTable.contentInset = insets
     self.msgTable.scrollIndicatorInsets = insets
     self.scrollToLastRow()
     self.msgTable.tableFooterView = nil
     self.inputContainerView.isHidden = false
     //self.bottomTextfieldConstraint.constant = bottomInset
     self.view.layoutIfNeeded()
     }, completion: { (true) in
     self.bottomTextfieldConstraint.constant = bottomInset
     self.view.layoutIfNeeded()
     printDebug("TableView Frame: \(self.msgTable.frame)")
     printDebug("TableView Content Offset: \(self.msgTable.contentOffset)")
     
     })
     }
     }
     }
     
     
     @objc func keyboardWillHide(_ sender: Notification) {
     UIView.animate(withDuration: 0.33, animations: {
     self.bottomTextfieldConstraint.constant = 5
     self.msgTable.contentInset = .zero
     // self.msgTable.setBottomInset(to: 0)
     self.scrollToLastRow()
     self.view.layoutIfNeeded()
     },completion: { (true) in
     })
     }
     */
    
    
    func scrollToLastRowN(animated: Bool = false) {
        let lastSection = chatController.organisedKeys.count - 1
        guard lastSection >= 0 else { return }
        
        let lastRow = msgTable.numberOfRows(inSection: lastSection) - 1
        guard lastRow >= 0 else { return }
        
        let indexPath = IndexPath(row: lastRow, section: lastSection)
        
        DispatchQueue.main.async {
            self.msgTable.scrollToRow(at: indexPath, at: .bottom, animated: animated)
        }
    }
    
    @objc func keyboardWillShow(_ sender: Notification) {
        if isKeyboardVisible { return }
        guard let userInfo = sender.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else {
            return
        }
        
        let keyboardSize = keyboardFrame.cgRectValue
        lastKeyboardHeight = keyboardSize.height
        let bottomInset = keyboardSize.height - self.view.safeAreaInsets.bottom
        
        UIView.animate(withDuration: 0.25) {
            printDebug("ackk")
            // Adjust table view insets
            self.msgTable.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
            self.msgTable.scrollIndicatorInsets = UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
            
            // Adjust input container constraint
            if self.isKeyboardMenuItem {
                self.bottomTextfieldConstraint.constant = (bottomInset + 50)
                self.isKeyboardMenuItem = false
            } else {
                self.bottomTextfieldConstraint.constant = (bottomInset + 5)
            }
            printDebug("bottomInset === \(bottomInset)")
            self.inputContainerView.isHidden = false
            self.scrollToLastMessage()
            self.scrollToLastMessageAfterSending()
            self.view.layoutIfNeeded()
        }
        isKeyboardVisible = true
    }
    
    /// Fires when keyboard frame changes (e.g. switching to emoji keyboard with search bar).
    /// Use this instead of relying on primaryLanguage — the system reports the actual taller frame.
    @objc func keyboardWillChangeFrame(_ sender: Notification) {
        guard let userInfo = sender.userInfo,
              let keyboardFrame = userInfo[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else {
            return
        }
        let endFrame = keyboardFrame.cgRectValue
        let screenHeight = view.window?.bounds.height ?? UIScreen.main.bounds.height
        let keyboardBottom = endFrame.origin.y + endFrame.height
        let keyboardIsVisible = endFrame.origin.y < screenHeight - 50
        
        if keyboardIsVisible, isKeyboardVisible {
            // Keyboard resized (e.g. switched to emoji) — update layout to new height
            let newHeight = endFrame.height
            guard abs(newHeight - lastKeyboardHeight) > 1 else { return }
            lastKeyboardHeight = newHeight
            let bottomInset = newHeight - view.safeAreaInsets.bottom
            UIView.animate(withDuration: 0.25) {
                self.msgTable.contentInset = .zero//UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
                self.msgTable.scrollIndicatorInsets = .zero//UIEdgeInsets(top: 0, left: 0, bottom: bottomInset, right: 0)
                self.bottomTextfieldConstraint.constant = bottomInset + 5
                self.view.layoutIfNeeded()
            }
            scrollToLastMessage()
        } else if !keyboardIsVisible, keyboardBottom >= screenHeight {
            // Keyboard moved off screen — treat as hide
            isKeyboardVisible = false
            UIView.animate(withDuration: 0.25) {
                self.msgTable.contentInset = .zero
                self.msgTable.scrollIndicatorInsets = .zero
                self.bottomTextfieldConstraint.constant = 5
                self.view.layoutIfNeeded()
            }
        }
    }
    
    @objc func keyboardWillHide(_ sender: Notification) {
      //  isKeyboardMenuItem = false
        isKeyboardVisible = false
        UIView.animate(withDuration: 0.25) {
            // Reset table view insets
            self.msgTable.contentInset = .zero
            self.msgTable.scrollIndicatorInsets = .zero

            // Reset input container constraint
            self.bottomTextfieldConstraint.constant = 5
            self.view.layoutIfNeeded()
        }
        messageBox.resignFirstResponder()
    }
    
    
}

@available(iOS 16.0, *)
extension ChatMsgVC: UIEditMenuInteractionDelegate {
    func editMenuInteraction(_ interaction: UIEditMenuInteraction,
                             menuFor configuration: UIEditMenuConfiguration,
                             suggestedActions: [UIMenuElement]) -> UIMenu? {
        printDebug("💡 Menu will show (UIEditMenuInteraction)")
        isKeyboardMenuItem = true
        return UIMenu(children: suggestedActions)
    }
}
