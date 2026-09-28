//
//  ChatInboxVC.swift
//  Puur
//
//  Created by Appinventiv on 05/01/21.
//

import UIKit
import SwiftyJSON

class ChatInboxVC: BaseVC {
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var inboxTable: UITableView!
    @IBOutlet weak var unreadCountLbl: UILabel!
    @IBOutlet weak var noChatLbl: UILabel!
    //MARK:- PROPERTIES
    //=================
    let inboxController = InboxController()
    private var shouldShowNoDataMessage = false
    private var lastBlockedMsg = ""
    private var chatRooom: ChatRoom!
    private var databaseHandle: [String:UInt] = [:]
    private var organisedData: [String: [ChatMessage]] = [:]
    private var organisedKeys: [String] = []
    
    //MARK:- VIEW LIFE CYCLE
    //=======================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetUp()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        CommonFunctions.showActivityLoader()
        inboxController.observeInbox()
        AppUserDefaults.save(value: false, forKey: .isNewMsgExist)
        PuurOutBoundRinger.sharedHelper.stopOutBoundTone()
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        inboxController.removeFirebaseObservers()
    }
    //MARK:- PRIVATE FUNCTION
    //=======================
    private func initialSetUp(){
        noChatLbl.isHidden = true
        unreadCountLbl.isHidden = true
        inboxTable.prefetchDataSource = self
        inboxTable.estimatedRowHeight = 60
        inboxTable.rowHeight = UITableView.automaticDimension
        inboxTable.separatorStyle = .none
        inboxController.delegate = self
        tableViewSetUp()
    }
    private func tableViewSetUp(){
        inboxTable.delegate = self
        inboxTable.dataSource = self
        inboxTable.registerCell(with: ChatInboxCell.self)
    }
}
//    MARK:- Tableview datasources
//    =======================================
extension ChatInboxVC: UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        return self.inboxController.inboxList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(with: ChatInboxCell.self)
        if !inboxController.inboxList.isEmpty{
            cell.populate(inbox: inboxController.inboxList[indexPath.row])
        }
        return cell
    }
}

//    MARK:- Tableview delegate
//    =======================================
extension ChatInboxVC: UITableViewDelegate{
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if inboxController.inboxList.count > 0 {
            self.inboxTable.restore()
            noChatLbl.isHidden = true
            inboxTable.isHidden = false
        }else {
            noChatLbl.isHidden = false
            inboxTable.isHidden = true
        }
        return  UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Need to check why direct push is not working
        let inbox = inboxController.inboxList[indexPath.row]
        if let chatRoom = inbox.chatRoom, let chatMember = inbox.chatMember{
            printDebug(chatRoom)
            FlowManager.pushToChatVC(room: chatRoom, type: .old, memberDetail: chatMember, notificationType: .other, notificationId: "", asapId: "")
        }else{
            printDebug("Either chatroom of chatmember is nil")
        }
    }
    
    func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
        return true
    }
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let contextItem = UIContextualAction(style: .destructive, title: "Delete") { [weak self]  (contextualAction, view, boolValue) in
            guard let self else {return}
            self.presentDeletionFailsafe(indexPath: indexPath)
        }
        let swipeActions = UISwipeActionsConfiguration(actions: [contextItem])
        
        return swipeActions
    }
}
//    MARK:- Tableview Prefetch datasource
//    ==================================
extension ChatInboxVC: UITableViewDataSourcePrefetching{
    func tableView(_ tableView: UITableView, prefetchRowsAt indexPaths: [IndexPath]) {
        for indexP in indexPaths{
            let inbox = inboxController.inboxList[indexP.row]
            if let image = inbox.chatMember?.userImage, let url = URL(string: image){
               // KingfisherManager.shared.retrieveImage(with: url, completionHandler: nil)
            }
        }
    }
}
//    MARK:- InboxControllerDelegate
//    =======================================
extension ChatInboxVC: InboxControllerDelegate{
    
    func inboxStatus(isEmpty: Bool) {
        if self.inboxController.inboxList.count > 0 {
            self.restore()
        }else {
            self.setEmptyMessage("You are yet to start a conversation.", isList: true)
        }
        shouldShowNoDataMessage = isEmpty
        CommonFunctions.hideActivityLoader()
        inboxTable.reloadData()
    }
    func willFetchInbox() {
        
    }
    
    func didFetchInbox(message: String) {
        if self.inboxController.inboxList.count > 0 {
            self.inboxTable.restore()
        }else {
            self.inboxTable.setEmptyMessage("You are yet to start a conversation.", isList: true)
        }
        setUnreadMessageText()
        CommonFunctions.hideActivityLoader()
        self.inboxTable.reloadData()
    }
    
    func inboxChangesOccurs() {
        
    }
    
    func didFailToFetchInbox(error: Error) {
        CommonFunctions.showToastWithMessage(error.localizedDescription)
    }
    
    func reloadRow(at index: Int) {
        setUnreadMessageText()
        self.inboxTable.reloadRows(at: [IndexPath(row: index, section: 0)], with: .none)
    }
    
    func deleteRow(at index: Int) {
        setUnreadMessageText()
        self.inboxTable.reloadData()
    }
   
    func setUnreadMessageText() {
        var unreadCount = 0
        for inbox in inboxController.inboxList {
            if inbox.unreadCount > 0 {
                unreadCount = unreadCount + inbox.unreadCount
            }
        }
        let unreadText = unreadCount > 1 ? "You have \(unreadCount) unread messages":"You have \(unreadCount) unread message"
      
        if unreadCount>0 {
            unreadCountLbl.isHidden = false
            unreadCountLbl.text = unreadText
            self.tabBarController?.tabBar.addItemBadge(atIndex: 1)
            SocketIOManager.shared.emitSendMessage(params: ["opponentId" :UserModel.main.uid]) { status in
            }

        } else {
            unreadCountLbl.isHidden = true
            unreadCountLbl.text = unreadText
            self.tabBarController?.tabBar.removeItemBadge(atIndex: 1)
            SocketIOManager.shared.emitReadMessage(params: [:]) { status in }
        }
    }
    
    func setEmptyMessage(_ message: String, isList: Bool) {
        
        let messageLabel = UILabel(frame: CGRect(x: 0, y: 0 , width: self.inboxTable.bounds.size.width, height: self.inboxTable.bounds.size.height))
        if isList{
            messageLabel.center = inboxTable.center
        }
        messageLabel.text = message
        messageLabel.textColor = AppColors.rgb35_31_32_opacity
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.font = AppFonts.SourceSansProSemiBold.withSize(15)
        self.inboxTable.tableHeaderView = messageLabel
        self.inboxTable.separatorStyle = .none
    }
    
    func restore() {
        self.inboxTable.tableHeaderView = nil
    }
}

extension ChatInboxVC{
    func presentDeletionFailsafe(indexPath: IndexPath) {
        let alert = UIAlertController(title: nil, message: "Are you sure you'd like to delete this chat", preferredStyle: .alert)
        
        // yes action
        let yesAction = UIAlertAction(title: "Delete", style: .destructive) { _ in
            // replace data variable with your own data array
            self.inboxController.delete(row: indexPath.row)
        }
        
        alert.addAction(yesAction)
        
        // cancel action
        //alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel,handler: { action in
            self.dismiss(animated: true) {
                self.inboxTable.reloadData()
            }
        }))
        
        present(alert, animated: true, completion: nil)
    }
}
