//
//  InboxController.swift
//  RCC_CHAT
//
//  Created by Appinventiv on 12/11/18.
//  Copyright © 2018 Appinventiv. All rights reserved.
//

import Foundation
import Firebase
import SwiftyJSON

protocol ChatError:AnyObject {
    func didFailToFetchInbox(error: Error)
}

protocol InboxControllerDelegate: ChatError{
    func willFetchInbox()
    func didFetchInbox(message: String)
    func inboxChangesOccurs()
    func reloadRow(at index: Int)
    func deleteRow(at index: Int)
    func inboxStatus(isEmpty: Bool)
}


class InboxController {
    
    //    MARK:- Private Properties
    //    ===============================
    private var messageChangeHandle: [String:UInt] = [:]
    private var databaseHandle: [String:UInt] = [:]
    private var groupDetailHandle: [String:UInt] = [:]
    private var unsafeInboxList: [Inbox] = []
    private let inboxQueue = DispatchQueue(label: "InboxQueue", attributes: .concurrent)
    
    //    MARK:- Public Properties
    //    ===============================
    weak var delegate:InboxControllerDelegate?
    
    var inboxList:[Inbox] {
        var inboxCopy: [Inbox]!
        inboxQueue.sync {
            inboxCopy = self.unsafeInboxList
        }
        return inboxCopy
    }
}

extension InboxController{
    //    MARK:- Delete chat from inbox
    func delete(row: Int) {
        let inbox = self.inboxList[row]
        guard let otherUserId = inbox.chatMember?.userId else { return }
        ChatHelper.resetUnreadCount(chatMember: inbox.chatMember ?? nil)
        ChatHelper.deleteChat(otherUserId: otherUserId, roomId: inbox.roomId)
    }
}

//MARK:- Observers
//===============================
extension InboxController{
    
    /// Observe changes in the inbox
    func observeInbox(){
        let userId = UserModel.main.uid
        observeNewChatMessage(userId: userId)
        observeLastMessageChange(userId: userId)
        observeChatDelete(userId: userId)
    }
    
    /// Observe new chat received
    private func observeNewChatMessage(userId: String){
        let inboxRef = databaseReference.child(DatabaseNode.Root.inbox.rawValue)
            .child(userId)
        self.checkIfInboxIsEmpty(ref: inboxRef)
        self.databaseHandle[ObserverKeys.messageAdded.rawValue] = inboxRef.observe(.childAdded, with: { [weak self](snapshot) in
            
            guard let self = self, let value = snapshot.value else { return }
            var inbox = Inbox(with: JSON(value))
            guard !inbox.roomId.isEmpty else{return}
            self.addNew(inboxItem: inbox)
            inbox.roomType = .single
            self.observeRoomDetails(inbox: inbox)
            self.getBlockLeaveLastMessage(roomId: inbox.roomId, completion: { (lastMessage) in
                
                if let lastMessage = lastMessage{
                    self.update(lastMessage: lastMessage, inbox: inbox)
                }else{
                    self.setLastMessageObserver(inbox: inbox)
                }
            })
            
        }) { [weak self](error) in
            self?.delegate?.didFailToFetchInbox(error: error)
        }
    }
    //    TODO:- it should be observe delete in the inbox, if any.
    /// Observe when a message is deleted
    private func observeChatDelete(userId: String){
        
        let inboxRef = databaseReference.child(DatabaseNode.Root.inbox.rawValue)
            .child(userId)
        self.messageChangeHandle["deletedHandle"] = inboxRef.observe(.childRemoved, with: { [weak self](snapshot) in
            
            guard let self = self, let value = snapshot.value else { return }
            let inbox = Inbox(with: JSON(value))
            self.update(deleted: inbox)
            
        }) { [weak self](error) in
            self?.delegate?.didFailToFetchInbox(error: error)
        }
        
    }
    //    TODO:- it should be observe change in the inbox if any
    /// Observe if a message is changed.
    private func observeLastMessageChange(userId: String){
        
        let inboxRef = databaseReference.child(DatabaseNode.Root.inbox.rawValue)
            .child(userId)
        self.messageChangeHandle["messageChangedHandle"] = inboxRef.observe(.childChanged, with: { [weak self](snapshot) in
            
            guard let self = self, let value = snapshot.value else { return }
            var inbox = Inbox(with: JSON(value))
            self.updateUnreadCount(inbox: inbox)
            
            inbox.roomType = .single
            
        }) { [weak self](error) in
            self?.delegate?.didFailToFetchInbox(error: error)
        }
        
    }
    
    //    MARK:- Observe Chat room for latest data change
    //    ==================================================
    
    private func observeRoomDetails(inbox: Inbox){
        //guard !inbox.roomId.isEmpty else{return}
        let roomRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue).child(inbox.roomId)
        self.groupDetailHandle[inbox.roomId] = roomRef.observe(.value, with: { [weak self](snapshot) in
            
            guard let self = self else { return }
            
            if let value = snapshot.value{
                let chatRoom = ChatRoom(with: JSON(value))
                self.update(inboxItem: inbox, chatRoom: chatRoom)
            }
        })
    }
    
    //    MARK:- Observe last message change
    //    =======================================
    private func setLastMessageObserver(inbox: Inbox){
        
        let lastMessageRef = databaseReference.child(DatabaseNode.Root.lastMessage.rawValue).child(inbox.roomId).child(DatabaseNode.LastMessage.chatLastMessage.rawValue)
        
        self.databaseHandle[inbox.roomId] = lastMessageRef.observe(.value) { [weak self](snapshot) in
            
            guard let self = self else  { return }
            
            if let value = snapshot.value{
//                printDebug(JSON(value))
                let message = ChatMessage(with: JSON(value))
//                printDebug(message.messageText.base64Decoded ?? "Not decoded")
                self.update(lastMessage: message, inbox: inbox)
            }
        }
    }
}

//MARK:- Thread Safety
//===============================
extension InboxController{
    
    private func addNew(inboxItem inbox: Inbox){
        
        inboxQueue.async(flags: .barrier) { [weak self] in
            
            guard let self = self else { return }
            
            if let index = self.unsafeInboxList.firstIndex(of: inbox){
                var nInbox = inbox
                nInbox.chatMember = self.unsafeInboxList[index].chatMember
                nInbox.chatRoom = self.unsafeInboxList[index].chatRoom
                self.unsafeInboxList[index] = nInbox
            }else{
                self.unsafeInboxList.append(inbox)
            }
            self.sortListing()
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.didFetchInbox(message: "Completed")
            }
        }
    }
    
    private func update(inboxItem inbox: Inbox, chatRoom: ChatRoom){
        inboxQueue.async(flags: .barrier) { [weak self] in
            
            guard let self = self else { return }
            
            if let index = self.unsafeInboxList.firstIndex(of: inbox){
                self.unsafeInboxList[index].chatRoom = chatRoom
                // chatroom updated
            }
            self.sortListing()
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.didFetchInbox(message: "Completed")
            }
        }
    }
    
    private func update(userDetails chatMember: ChatMember, inbox: Inbox){
        inboxQueue.async(flags: .barrier) { [weak self] in
            
            guard let self = self else { return }
            
            if let index = self.unsafeInboxList.firstIndex(of: inbox){
                self.unsafeInboxList[index].chatMember = chatMember
                // chatmember updated
            }
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.didFetchInbox(message: "Completed")
            }
        }
    }
    
    private func update(lastMessage message: ChatMessage, inbox: Inbox){
        
        self.getUserDetails(message: message, inbox: inbox)
        inboxQueue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            if let index = self.unsafeInboxList.firstIndex(of: inbox){
                self.unsafeInboxList[index].lastMessage = message
                // last message updated
            }
            self.sortListing()
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.didFetchInbox(message: "Completed")
            }
        }
    }
    
    private func update(deleted inbox: Inbox){
        
        inboxQueue.async(flags: .barrier) { [weak self] in
            
            guard let self = self else { return }
            
            if let index = self.unsafeInboxList.firstIndex(of: inbox){
                self.unsafeInboxList.remove(at: index)
                
                let seconds = 0.5
                DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
                    // Put your code which should be executed with a delay here
                    self.delegate?.deleteRow(at: index)

                }
            }
        }
    }
    
    private func updateUnreadCount(inbox: Inbox){
        
        inboxQueue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            if let index = self.unsafeInboxList.firstIndex(of: inbox){
                self.unsafeInboxList[index].unreadCount = inbox.unreadCount
                // last message updated
                DispatchQueue.main.async { [weak self] in
                    self?.delegate?.reloadRow(at: index)
                }
            }
            
        }
    }
    
    private func sortListing(){
                
        self.unsafeInboxList.sort(by: { (firstDialogue, secondDialogue) -> Bool in
            if let messageFirst = firstDialogue.lastMessage, let secondMessage = secondDialogue.lastMessage{
                return messageFirst.messageTimestamp > secondMessage.messageTimestamp
            }else{
                return false
            }
        })
    }
}

//    MARK:- FIREBASE SINGLE EVENTS
//    =======================================
extension InboxController{
    
    /// Get last messages if user has blocked aomeone or left any group
    private func getBlockLeaveLastMessage(roomId: String, completion: @escaping (ChatMessage?)->()){
        
        let userId = UserModel.main.uid        
        guard !roomId.isEmpty else{completion(nil);return}
        let lastMessageRef = databaseReference.child(DatabaseNode.Root.lastMessage.rawValue).child(roomId)
        
        lastMessageRef.child(userId).child("chatLastMessage").observeSingleEvent(of: .value) { (snapshot) in
            
            if let value = snapshot.value{
                
                let json = JSON(value)
                
                if json == .null{
                    completion(nil)
                }else{
                    completion(ChatMessage(with: json))
                }
            }else{
                completion(nil)
            }
        }
    }
    
    private func getUserDetails(message: ChatMessage, inbox: Inbox){
        
        var userId: String = ""
        
        if UserModel.main.uid == message.receiverId{
            userId = message.senderId
        }else{
            userId = message.receiverId
        }
        ChatHelper.getUserDetails(userId: userId) { [weak self] (member) in
            if let member = member {
                self?.update(userDetails: member, inbox: inbox)
            }
        }
    }
    
    private func checkIfInboxIsEmpty(ref: DatabaseReference){
        ChatHelper.checkIfNodeIsEmpty(ref: ref) { [weak self] (status) in
            self?.delegate?.inboxStatus(isEmpty: status)
        }
    }
}
//    MARK:- RemoveObservers
//    ========================================
extension InboxController{
    
    func removeFirebaseObservers(){
        
        if let handle = self.databaseHandle[ObserverKeys.messageAdded.rawValue]{
            
            let inboxRef = databaseReference.child(DatabaseNode.Root.inbox.rawValue)
                .child(UserModel.main.uid)
            inboxRef.removeObserver(withHandle: handle)
        }
        
        if let handle = self.messageChangeHandle["messageChangedHandle"]{
            
            let inboxRef = databaseReference.child(DatabaseNode.Root.inbox.rawValue)
                .child(UserModel.main.uid)
            inboxRef.removeObserver(withHandle: handle)
        }
        
        for item in self.inboxList{
            // remove last message observers
            if let handle = databaseHandle[item.roomId]{
                databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
                    .child(item.roomId)
                    .child(DatabaseNode.LastMessage.chatLastMessage.rawValue)
                    .removeObserver(withHandle: handle)
            }
            // remove group details observers
            if let handle = self.groupDetailHandle[item.roomId]{
                
                let roomRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue)
                    .child(item.roomId)
                roomRef.removeObserver(withHandle: handle)
            }
        }
        
        /*for (roomId,handle) in self.unreadCountHandle{
         
         databaseReference.child(ChatEnum.Root.unreadMessage.rawValue)
         .child(roomId)
         .child(UserModel.getUserModel().userID)
         .removeObserver(withHandle: handle)
         }
         
         for (userId,handle) in self.onlineStatusHandle{
         
         let isOnline = ChatEnum.User.isOnline.rawValue
         databaseReference.child(ChatEnum.User.root.rawValue)
         .child(userId)
         .child(isOnline).removeObserver(withHandle: handle)
         
         }*/
    }
}
