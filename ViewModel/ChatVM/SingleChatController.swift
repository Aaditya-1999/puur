//
//  SingleChatController.swift
//  RCC_CHAT
//
//  Created by Appinventiv on 13/11/18.
//  Copyright © 2018 Appinventiv. All rights reserved.
//

import Foundation
import Firebase
import SwiftyJSON
import RealmSwift

protocol SingleChatControllerDelegate:AnyObject {
    func didSendMessage(sender: SingleChatController, message: ChatMessage)
    func didGetMessages(sender: SingleChatController, organisedData: [String: [ChatMessage]])
    func didChangeTypingStatus(sender: SingleChatController, isTyping: Bool)
    func didChangeOnlineStatus(sender: SingleChatController, status: String)
    func messagesStatus(isEmpty: Bool)
    func didUpdateChatMember(sender: SingleChatController, updatedKey key: ChatmemberKeys)
    func asapAlreadyFound(isCancel:Bool)
    func makeAsapSchedule(userId:String,existingRecord:Bool,forRequester:Bool)
    func asapTimeHasEnd()
}

class SingleChatController{
    
    var organisedData: [String: [ChatMessage]] = [:]
    var organisedKeys: [String] = []
    var chatRoom: ChatRoom!
    var chatType: ChatType = .none
    /// This cannot be nil. You have to initialise chatMember necessarily.
    var chatMember : ChatMember!
    var hasBlocked: Bool{
        return blockStatus.hasBlockedSomeOne
    }
    var isBlockedByOther: Bool {
        return blockStatus.someoneBlockedMe
    }
    var blockTitle: String{
        if blockStatus.hasBlockedSomeOne{
            return "Unblock"
        }else{
            return "Block"
        }
    }
    
    weak var delegate: SingleChatControllerDelegate?
    var reloadRowAtIndex: ((IndexPath)->Void)?
    
    private var blockStatus = BlockStatus()
    private var databaseHandle: [String:UInt] = [:]
    private var messageHandle: [String:UInt] = [:]
    private var blockHandle: [String:UInt] = [:]
    private var unreadHandle: UInt?
    private var unreadCount: Int = 0
    
    var onlineStatus: String  = ""{
        didSet{
            updateOnlineStatus()
        }
    }
    
    private func updateOnlineStatus(){
        if self.blockStatus.someoneBlockedMe{
            self.delegate?.didChangeOnlineStatus(sender: self, status: "NA")
        }else{
            self.delegate?.didChangeOnlineStatus(sender: self, status: onlineStatus)
        }
    }
}

//MARK:- Send Message
//================================
extension SingleChatController{
    
    func sendTextMessage(text: String,NonBlockMsg:String){
        let trimmedText = text.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        
        if trimmedText.isEmpty{
            return
        }
        
        self.sendMessage { () -> (ChatMessage) in
            let message = MessageComposer.composeTextMessage(text: trimmedText,
                                                             sender: UserModel.main.uid,
                                                             receiver: chatMember.userId,
                                                             roomId: chatRoom.chatRoomId,
                                                             isBlock: blockStatus.someoneBlockedMe,NonBlockMsg: NonBlockMsg)
            return message
        }
    }
    
    func sendInviteMessage(text: String,date:String,time:String,repeatType:String,puurId:String,puurStatus:String){
        let trimmedText = text.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        
        if trimmedText.isEmpty{
            return
        }
        
        self.sendMessage { () -> (ChatMessage) in
            let message = MessageComposer.composeInviteMessage(text: trimmedText,
                                                               sender: UserModel.main.uid,
                                                               receiver: chatMember.userId,
                                                               roomId: chatRoom.chatRoomId,
                                                               isBlock: blockStatus.someoneBlockedMe,date: date,time: time,repeatType: repeatType,puurId: puurId,puurStatus:puurStatus)
            return message
        }
    }
    
    func sendConflictMessage(puurSessionID:String,startTime:String,endTime:String){
        
        self.sendMessage { () -> (ChatMessage) in
            let message = MessageComposer.composeConflictMessage(sender: UserModel.main.uid, receiver: chatMember.userId, roomId: chatRoom.chatRoomId, startTime: startTime, endTime: endTime, puurSessionID: puurSessionID)
            return message            
        }
    }
    /**
     Set message at the firebase node
     */
    private func sendMessage(_ getMessage: ()->(ChatMessage)){
        
        switch self.chatType{
        case .new:
            self.createRoomInfo(self.getChatMembers(), self.chatMember.userId)
        case .old:
            printDebug("Room already exist")
        case .none:
            fatalError("Chat type cannot be none")
        case .sharer:
            printDebug("Room already exist")
        case .listener:
            printDebug("Room already exist")
        }
        let message = getMessage()
        
        ChatHelper.setLastMessage(message)
        
        if !message.isBlock{
            //ChatHelper.removeOtherUserLastMessage(message)
        }
        
        ChatHelper.sendMessage(message)
        ChatHelper.setLastUpdates(forRoom: message.messageRoomId,
                                  userId: message.senderId)
        self.createInbox()
        /*ChatHelper.setUnreadMessageCount(userId: self.chatMember.userId,
                                         roomId: message.roomId,
                                         count: self.otherUserUnreadMessageCount + 1)*/
        
        if chatType == .new{
            self.addFirebaseObservers(roomId: message.messageRoomId)
            self.chatType = .old
        }
        if !isBlockedByOther {
            if message.messageType != .invite { 
                self.sendPush(message: message, count: unreadCount)
            }
        }
        self.delegate?.didSendMessage(sender: self, message: message)
    }
    
    func createInbox(){
        
        if !blockStatus.someoneBlockedMe{
            unreadCount = unreadCount + 1
        }
        ChatHelper.createInbox(forUserId: UserModel.main.uid,
                               roomId: chatRoom.chatRoomId,
                               otherUserId: chatMember.userId,
                               unreadCount: unreadCount)
    }
}

//  MARK:- Firebase event Observers
//  ============================================
extension SingleChatController{
    
    func addObservers(){
        if self.chatRoom != nil{
            self.addFirebaseObservers(roomId: self.chatRoom.chatRoomId)
        }
    }
    private func addFirebaseObservers(roomId: String){
        
        observeMessages(forRoom: roomId)
        observeTypingStatus(roomId: roomId)
        getTypingStatus(roomId: roomId)
        observeUnreadCount()
        observerBlockStatus()
        ChatHelper.setUserLastUpdate(forRoom: roomId,
                                     userId: UserModel.main.uid)
        ChatHelper.resetUnreadCount(chatMember: chatMember)
        observeUser(forUser: chatMember.userId)
    }
    
    //    MARK:- Observe new messages
    //    =============================================
    private func observeMessages(forRoom roomId: String){
        
        guard let currentMember = self.chatRoom.currentUserUpdate else { return }
        
        let messageRef = databaseReference.child(DatabaseNode.Root.messages.rawValue).child(roomId)
        self.checkIfMessagesAreEmpty(ref: messageRef)
        //tolast 5000 //->last 15 messages
        self.databaseHandle[ObserverKeys.message.rawValue] = messageRef.queryLimited(toLast: 15).queryOrdered(byChild: "messageTimestamp").queryStarting(atValue: currentMember.memberDelete).observe(.childAdded) { [weak self](snapshot) in
         
            guard let self = self else { return }
            if let value = snapshot.value{
                let message = ChatMessage(with: JSON(value))
                self.refreshMessageData(message)
            }
        }
        //tolast 5000 //->last 15 messages
        self.databaseHandle[ObserverKeys.message.rawValue] = messageRef.queryLimited(toLast: 15).queryOrdered(byChild: "messageTimestamp").queryStarting(atValue: currentMember.memberDelete).observe(.childChanged) { [weak self](snapshot) in
            guard let self = self else { return }
           // printDebug(snapshot)
            if let value = snapshot.value{
                let message = ChatMessage(with: JSON(value))
                self.refreshMessageData(message)
               // printDebug(message.isDeleted)
            }
        }
    }
    //  MARK:- Observe other user typing status
    //  ========================================
    private func observeTypingStatus(roomId: String){
        
        let typingRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue).child(roomId)
            .child(DatabaseNode.RoomInfo.typing.rawValue)
        
        self.databaseHandle[ObserverKeys.typing.rawValue] = typingRef.observe(.childChanged) { [weak self](snapshot) in
            
            guard let _self = self else { return }
            if let value = snapshot.value as? Bool{
                
                if snapshot.key != UserModel.main.uid{
                    _self.delegate?.didChangeTypingStatus(sender: _self, isTyping: value)
                }
                
            }
        }
    }
    
    //    MARK:- Observe Online status
    //    =============================================
    private func observeUser(forUser userId: String){
        
        //guard let currentMember = self.chatRoom.currentUserUpdate else { return }
        if !chatMember.online.isEmpty{
            self.onlineStatus = chatMember.online
        }
        let userRef = databaseReference.child(DatabaseNode.Root.users.rawValue).child(userId)
        
        self.databaseHandle[ObserverKeys.user.rawValue] = userRef.observe(.childChanged, with: { [weak self] (snapshot) in
            
            guard let self = self else { return }
            if let value = snapshot.value{
              //  printDebug("\(snapshot.key) : \(value)")
                switch snapshot.key{
                case ChatmemberKeys.onlineStatus.rawValue:
                    if let _ = value as? Bool{
                        self.onlineStatus = "Online"
                    }else if let timeStamp = value as? Double{
                        let time = dateManager.string(from: timeStamp,
                                                      dateFormat: "hh:mm a",
                                                      inMilliSeconds: true)
                        self.onlineStatus = "Last seen on \(time)"
                    }else{
                       // printDebug("\(snapshot.key) : \(value)")
                    }
                    self.delegate?.didUpdateChatMember(sender: self, updatedKey: .onlineStatus)
                case ChatmemberKeys.deviceToken.rawValue:
                    if let deviceToken = value as? String{
                        self.chatMember.deviceToken = deviceToken
                    }
                case ChatmemberKeys.image.rawValue:
                    if let image = value as? String{
                        var dictionary = self.chatMember.dictionaryValue
                        dictionary["image"] = image
                        let member = ChatMember(with: JSON(dictionary))
                        self.chatMember = member
                        self.delegate?.didUpdateChatMember(sender: self, updatedKey: .image)
                    }else{
                        printDebug("Cannot get image")
                    }
                case ChatmemberKeys.name.rawValue:
                    if let name = value as? String{
                        var dictionary = self.chatMember.dictionaryValue
                        dictionary["name"] = name
                        let member = ChatMember(with: JSON(dictionary))
                        self.chatMember = member
                        self.delegate?.didUpdateChatMember(sender: self, updatedKey: .name)
                    }else{
                        printDebug("Cannot get name")
                    }
                default:
                    break
                }
            }
        })
    }
    
    
    //    MARK:- Get initial typing status
//    =============================================
    private func getTypingStatus(roomId: String){
        let typingRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue).child(roomId)
            .child(DatabaseNode.RoomInfo.typing.rawValue)
            .child(chatMember.userId)
        
        typingRef.observeSingleEvent(of: .value) { [weak self](snapshot) in
            
            guard let self = self else { return }
            if let value = snapshot.value as? Bool{
                
                if snapshot.key != UserModel.main.uid{
                    self.delegate?.didChangeTypingStatus(sender: self, isTyping: value)
                }
            }
        }
    }
}

//MARK:- Create room and inbox
//==================================
extension SingleChatController{
    /**
     Get chat members
     */
    private func getChatMembers()->[ChatMember]{
        
        let user = UserModel.main
        let dictionary: [String:Any] = ["name":user.firstName,
                                        "email": user.email,
                                        "userId": user.uid]
        let member2: ChatMember = ChatMember(with: JSON(dictionary))
        
        
        return [self.chatMember,member2]
    }
    /**
     Create room info
     */
    func createRoomInfo(_ members: [ChatMember], _ forUserId: String){
        
        self.chatRoom = ChatHelper.createRoom(forUserId: forUserId,
                                              curUserId: UserModel.main.uid,
                                              type: .single,
                                              members: members)
    }
    
    func sendPush(message: ChatMessage, count: Int){
        
        guard chatMember != nil else { return }
        guard !chatMember.deviceToken.isEmpty else { return }
//        let token = "ddAUHhvj84E:APA91bH0GrVcO6g36U0N3rjKyjX5GPSi7vbDQytFPfDdiw4h9yQJL7PgTBS02B0fPQIpctfVFdpB3UrvTu1m2EffLGAEoI_LQ-lFeAeQbu2V70rH65W6G106dvbfHdP6-xOHlA9s_T8K"
        ChatHelper.sendPush(message: message.messageText,
                            token: chatMember.deviceToken,
                            messageId: message.messageId,
                            roomId: message.messageRoomId,
                            receiverId: message.receiverId,
                            count: count,
                            deviceType: chatMember.deviceType)
    }
    
    private func checkIfMessagesAreEmpty(ref: DatabaseReference){
        ChatHelper.checkIfNodeIsEmpty(ref: ref) { [weak self] (status) in
            self?.delegate?.messagesStatus(isEmpty: status)
        }
    }
}

//MARK:- Organise messages
//==========================================
extension SingleChatController{
    
    private func refreshMessageData(_ message: ChatMessage){
        
        let currentUserId = UserModel.main.uid
        if ((currentUserId != message.senderId) && message.isBlock) || message.isDeleted{
            return
        }
        
        self.organise(message: message)
        self.delegate?.didGetMessages(sender: self,
                                      organisedData: self.organisedData)
    }
    
    private func organise(message: ChatMessage){
        
        let key = dateManager.getNotationFor(timestamp: message.messageTimestamp)
        
        if !self.organisedKeys.contains(key){
            self.organisedKeys.append(key)
        }
        
        if var arr = self.organisedData[key]{
            
            if let index = arr.firstIndex(of: message){
                arr.remove(at: index)
            }
            
            let index = arr.insertionIndexOf(elem: message, isOrderedBefore: { (m1, m2) -> Bool in
                return m1.messageTimestamp < m2.messageTimestamp
            })
            
            arr.insert(message, at: index)
            arr.sort(by: { (m1, m2) -> Bool in
                return m1.messageTimestamp < m2.messageTimestamp
            })
            
            self.organisedData[key] = arr
        }else{
            self.organisedData[key] = [message]
        }
        
    }
}
//MARK:- Typing
//======================================
extension SingleChatController{
    
    func updateTyping(status: Bool){
        if self.chatRoom != nil{
            updateSelfTypingStatus(status, self.chatRoom.chatRoomId)
        }
    }
    
    private func updateSelfTypingStatus(_ isTyping: Bool, _ roomId: String){
        
        let typingRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue)
            .child(roomId)
            .child(DatabaseNode.RoomInfo.typing.rawValue)
        
        typingRef.updateChildValues([UserModel.main.uid: isTyping])
    }
    //    MARK:- Observe message change
    func observeMessageChange(message: ChatMessage){
        messageHandle[message.messageId] = ChatHelper.observeMessage(messageId: message.messageId, roomId: message.messageRoomId, completion:  { [weak self](messageId, value, key) in
            
            guard let _self = self else { return }
            
            switch key{
            case .isDeleted:
                if let isDelete = value as? Bool{
                    printDebug(isDelete)
                    //_self.updateDeleteStatus(message: message, isDelete: isDelete)
                }else{
                    printDebug("deleted cannot be fetched.\nOriginal value: \(value)")
                }
            /*case .like:
                if let likes = value as? String{
                    _self.updateLikeStatus(message: message, likes: likes)
                }else{
                    printDebug("Like is empty.\nOriginal value: \(value)")
                }*/
            case .status:
                if let seen = value as? String{
                    _self.updateSeenStatus(message: message, seen: seen)
                }else{
                    printDebug("Seen is empty.\nOriginal value: \(value)")
                }
            default:
                break
            }
        })
    }
    
    private func updateSeenStatus(message: ChatMessage, seen: String){
        
        let key = dateManager.getNotationFor(timestamp: message.messageTimestamp)
        guard let messages = organisedData[key] else { return }
        
        if let section = organisedKeys.firstIndex(of: key), let row = messages.firstIndex(of: message){
            organisedData[key]?[row].messageStatus = .read
            reloadRowAtIndex?((IndexPath(row: row, section: section)))
        }
    }
    //    MARK:- Observe unread count
    private func observeUnreadCount(){
        let inboxRef = databaseReference.child(DatabaseNode.Root.inbox.rawValue)
            .child(chatMember.userId)
        unreadHandle = inboxRef.child(UserModel.main.uid)
            .child("unreadMessages")
            .observe(DataEventType.value) { (snapshot) in
                if let value = snapshot.value as? Int{
                    self.unreadCount = value
                }
        }
    }
}

//MARK:- Block status
//======================================
extension SingleChatController{
    
    func observerBlockStatus(){
        checkIfIBlockedChatMember()
        checkIfChatMemberBlockedMe()
    }
    
    private func checkIfChatMemberBlockedMe(){
        let userId = UserModel.main.uid
        let blockRef = databaseReference.child(DatabaseNode.Root.block.rawValue)
            .child(chatMember.userId)
            .child(userId)
        blockHandle[userId] = blockRef.observe(.value) { [weak self] (snapshot) in
            guard let self = self else { return }
            if let value = snapshot.value as? Double{
               // printDebug(value)
                self.blockStatus.someoneBlockedMe = true
            }else{
                self.blockStatus.someoneBlockedMe = false
            }
            self.updateOnlineStatus()
        }
    }
    
    private func checkIfIBlockedChatMember(){
        let userId = UserModel.main.uid
        let blockRef = databaseReference.child(DatabaseNode.Root.block.rawValue)
            .child(userId)
            .child(chatMember.userId)
        
        blockHandle[chatMember.userId] = blockRef.observe(.value) { [weak self] (snapshot) in
            guard let self = self else { return }
            if let value = snapshot.value as? Double{
               // printDebug(value)
                self.blockStatus.hasBlockedSomeOne = true
            }else{
                self.blockStatus.hasBlockedSomeOne = false
            }
            self.updateOnlineStatus()
        }
    }
}

//MARK:- Remove Firebase observers
//======================================
extension SingleChatController{
    
    func removeObservers(){
        if chatRoom != nil{
            removeFirebaseObservers(roomId: self.chatRoom.chatRoomId)
            ChatHelper.resetUnreadCount(chatMember: chatMember)
            //            removeBlockObservers()
        }
    }
    
    private func removeFirebaseObservers(roomId: String){
        
        let user = UserModel.main
        
        ChatHelper.setUserLastUpdate(forRoom: roomId,
                                     userId: UserModel.main.uid)
        
        if let handle = self.databaseHandle[ObserverKeys.message.rawValue]{
            
            let messageRef = databaseReference.child(DatabaseNode.Root.messages.rawValue).child(roomId)
            messageRef.queryLimited(toLast: 20)
                .queryOrdered(byChild: "isBlock")
                .queryEqual(toValue: false)
                .removeObserver(withHandle: handle)
            
        }
        
        if let handle = self.databaseHandle[ObserverKeys.typing.rawValue]{
            databaseReference.child(DatabaseNode.Root.roomInfo.rawValue)
                .child(roomId)
                .child(DatabaseNode.RoomInfo.typing.rawValue)
                .removeObserver(withHandle: handle)
        }
        if let handle = self.unreadHandle{
            databaseReference.child(DatabaseNode.Root.inbox.rawValue).child(UserModel.main.uid).child(chatMember.userId).child("unreadMessages").removeObserver(withHandle: handle)
        }
        
        if let handle = self.databaseHandle[ObserverKeys.user.rawValue]{
            let userRef = databaseReference.child(DatabaseNode.Root.users.rawValue)
                .child(chatMember.userId)
            userRef.removeObserver(withHandle: handle)
        }
        
        
        if let handle = blockHandle[chatMember.userId]{
            
            databaseReference.child(DatabaseNode.Root.block.rawValue)
                .child(user.uid)
                .child(chatMember.userId)
                .removeObserver(withHandle: handle)
        }
        
        if let handle = blockHandle[user.uid]{
            
            databaseReference.child(DatabaseNode.Root.block.rawValue)
                .child(chatMember.userId)
                .child(user.uid)
                .removeObserver(withHandle: handle)
        }
        
        
        
        /*if let handle = self.databaseHandle[ObserverKeys.unreadCount.rawValue]{
         databaseReference.child(ChatEnum.Root.unreadMessage.rawValue)
         .child(roomId)
         .child(self.chatMember.userId)
         .removeObserver(withHandle: handle)
         }*/
    }
}

extension Array {
    func insertionIndexOf(elem: Element, isOrderedBefore: (Element, Element) -> Bool) -> Int {
        var lo = 0
        var hi = self.count - 1
        while lo <= hi {
            let mid = (lo + hi)/2
            if isOrderedBefore(self[mid], elem) {
                lo = mid + 1
            } else if isOrderedBefore(elem, self[mid]) {
                hi = mid - 1
            } else {
                return mid // found at position mid
            }
        }
        return lo // not found, would be inserted at position lo
    }
}
/*
 If user has blocked someone or,
 user is blocked by someone
 */
struct BlockStatus{
    
    var hasBlockedSomeOne: Bool = false
    var someoneBlockedMe: Bool = false
}

/*
 If user has reported someone or,
 user is reported by someone
 */

struct ReportStatus {
    
    var isReported: Bool = false
    var hasReported: Bool = false
}

/*
 
 Read receipt
 
 */
struct ReadReceipt {
    
    var timeStamp: Double = 0.0
    var enable: Bool = false
}

extension SingleChatController {
    func asapMatch(notificationType:NotificationType) {
        
        if notificationType == NotificationType.puurAsapNotification{
            WebServices.asapMatch(params: ["userId" : chatMember.userId]) { (json) in
                self.delegate?.makeAsapSchedule(userId: self.chatMember.userId, existingRecord: false,forRequester:false)
            } failure: { (error, code) in
                if code.rawValue == 204{
                    if error.localizedDescription == "ASAP already canceled"{
                        self.delegate?.asapAlreadyFound(isCancel:true)
                    }else{
                        self.delegate?.asapAlreadyFound(isCancel:false)
                    }
                }else{
                    if code.rawValue == 400{
                        if error.localizedDescription == "ASAP Success"{
                            self.delegate?.makeAsapSchedule(userId: self.chatMember.userId, existingRecord: false,forRequester:false)
                        }else if error.localizedDescription == "ASAP already canceled"{
                            self.delegate?.asapAlreadyFound(isCancel:true)
                        }else{
                            self.delegate?.asapAlreadyFound(isCancel:false)
                        }
                    }
                }
            }
        } else if notificationType == NotificationType.puurAsapMatchNotification{
            self.delegate?.makeAsapSchedule(userId: self.chatMember.userId , existingRecord: true,forRequester:true)
        }else if notificationType == NotificationType.other{

                    delegate?.asapTimeHasEnd()
        }else{
        }
    }
}
