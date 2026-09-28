//
//  ChatHelper.swift
//  RCC_CHAT
//
//  Created by Appinventiv on 12/11/18.
//  Copyright © 2018 Appinventiv. All rights reserved.
//

import Foundation
import SwiftyJSON
import Firebase

let databaseReference = Database.database().reference()

class ChatHelper {
    
    static func validate(_ text: String)->String?{
        let messageStr = text.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        if messageStr.isEmpty{
            return nil
        }
        return messageStr
    }
    
    static func getUnsentMediaMessages(_ receiverId: String)->[ChatMessage]{
        return []
    }
    
}

extension ChatHelper{
    
    /**
     Get message id for a chatroom
     */
    
    static func getMessageId(forRoom roomId: String)->String{
        
        if let id = databaseReference.child(DatabaseNode.Root.messages.rawValue).child(roomId).childByAutoId().key{
            return id
        }else{
            fatalError("Cannot generate message")
        }
    }
    
    /**
     Get timestamp
     */
    
    static var timestamp: [AnyHashable:Any]{
        return ServerValue.timestamp()
    }
    
    static func getMessage(forPuurId puurId: String,roomId:String, completion: @escaping (String?)->()) {
        
        databaseReference.child(DatabaseNode.Root.messages.rawValue).child(roomId).observeSingleEvent(of: .value) { (snapshot) in
            if let value = snapshot.value{
               // printDebug(JSON(value))
                printDebug("messagePuurID:-\(puurId)")
                var msgId = ""
                for (key,val) in JSON(value) {
                    if val[ApiKey.puurId].stringValue == puurId {
                        //printDebug("KeyValue\(key)")
                        msgId = key
                        break
                    }
                }
                completion(msgId)
            }else{
                completion("")
            }
        }
    }
}


extension ChatHelper{
    
    //MARK:- Delete chat
    static func deleteChat(otherUserId : String,roomId: String) {
        
        guard !otherUserId.isEmpty,!roomId.isEmpty else { return }
        
        let userId = UserModel.main.uid
//        databaseReference.child(DatabaseNode.Root.roomInfo.rawValue)
//            .child(roomId).child(DatabaseNode.RoomInfo.chatRoomMembers.rawValue)
//            .child(userId).child(DatabaseNode.Rooms.memberDelete.rawValue)
//            .setValue(ServerValue.timestamp())
//        databaseReference.child(DatabaseNode.Root.inbox.rawValue)
//            .child(userId)
//            .child(otherUserId)
//            .removeValue()
//
//        databaseReference.child(DatabaseNode.Root.messages.rawValue)
//            .child(roomId)
//            .removeValue()
//
//        databaseReference.child(DatabaseNode.Root.inbox.rawValue)
//            .child(otherUserId)
//            .child(userId)
//            .removeValue()
        
        databaseReference.child(DatabaseNode.Root.roomInfo.rawValue)
                    .child(roomId).child(DatabaseNode.RoomInfo.chatRoomMembers.rawValue)
                    .child(userId).child(DatabaseNode.Rooms.memberDelete.rawValue)
                    .setValue(ServerValue.timestamp())
                databaseReference.child(DatabaseNode.Root.inbox.rawValue)
                    .child(userId)
                    .child(otherUserId)
                    .removeValue()
        
    }
    //MARK:- Delete chat
    static func updatePuurSateOfMessage(roomId: String,messageId:String,puurStatus:String,updateMore:Bool=false,date:String="",time:String="",senderId:String="",receiverId:String="") {
        
        guard !roomId.isEmpty,!messageId.isEmpty else { return }
        
        databaseReference.child(DatabaseNode.Root.messages.rawValue)
            .child(roomId).child(messageId)
            .child(Message.puurStatus.rawValue)
            .setValue(puurStatus)
        if updateMore {
            
            databaseReference.child(DatabaseNode.Root.messages.rawValue)
                .child(roomId).child(messageId)
                .child(Message.date.rawValue)
                .setValue(date)
            
            databaseReference.child(DatabaseNode.Root.messages.rawValue)
                .child(roomId).child(messageId)
                .child(Message.time.rawValue)
                .setValue(time)
            
            databaseReference.child(DatabaseNode.Root.messages.rawValue)
                .child(roomId).child(messageId)
                .child(Message.sender.rawValue)
                .setValue(senderId)
            
            databaseReference.child(DatabaseNode.Root.messages.rawValue)
                .child(roomId).child(messageId)
                .child(Message.receiverId.rawValue)
                .setValue(receiverId)
            
            databaseReference.child(DatabaseNode.Root.messages.rawValue)
                .child(roomId).child(messageId)
                .child(Message.timestamp.rawValue)
                .setValue(ChatHelper.timestamp)
        }
        
    }
}
//MARK:- User related details
//===================================
extension ChatHelper{
    
    static func getUserDetails(userId: String, completion: @escaping (ChatMember?)->()) {
        let node: DatabaseNode.Root = .users
        DispatchQueue.global(qos: .background).async{
        databaseReference.child(node.rawValue).child(userId).observeSingleEvent(of: .value) { (snapshot, error) in
            DispatchQueue.global(qos: .background).async{
                if let value = snapshot.value{
                    let json = JSON(value)
                    if json == .null{
                        completion(nil)
                    }else{
                        let chatMember = ChatMember(with: JSON(value))
                        completion(chatMember)
                    }
                }else{
                    completion(nil)
                }
            }
        }
        }
        
    }
    
    static func signInAnonymously(){
        
        Auth.auth().signInAnonymously { (signinResult, error) in
            if let signinResult = signinResult{
                printDebug("Logged in userId: \(signinResult.user.uid)")
                ChatHelper.updateUserDetails()
                let userId = UserModel.main.uid
                self.setOnline(userId: userId, status: true)
            }else if let error = error{
                printDebug("Error Encountered: \(error.localizedDescription)")
            }else{
                printDebug("Unknown error occurred")
            }
        }
    }
    
    /**
     Login user to the firebase
     */
    static func signIn(withEmail email: String, password: String, completion: @escaping (Bool)->()){
        
        Auth.auth().signIn(withEmail: email, password: password) { (authResult, error) in
            if let authResult = authResult{
                printDebug(authResult.user.uid)
            }else if let error = error{
                printDebug(error.localizedDescription)
            }else{
                printDebug("Unknown error")
            }
        }
    }
    
    /**
     Create user using the email and default password
     */
    static func createUser(withEmail email: String, password: String, completion: @escaping (Bool)->()){
        
        Auth.auth().createUser(withEmail: email, password: password, completion: { (authResult, error) in
            
            if let authResult = authResult{
                printDebug(authResult.user.uid)
                ChatHelper.updateUserDetails()
                completion(true)
            }else if let error = error{
                printDebug(error.localizedDescription)
                completion(false)
            }else{
                printDebug("Unknown error")
                completion(false)
            }
        })
    }
    
    /**
     Login Via custom token
     */
    
    static func loginWithCustom(token: String){
        AppUserDefaults.save(value: token, forKey: .firebaseCustomToken)
        Auth.auth().signIn(withCustomToken: token) { (signinResult, error) in
            if let signinResult = signinResult{
                printDebug("Logged in userId: \(signinResult.user.uid)")
                ChatHelper.updateUserDetails()
                let userId = UserModel.main.uid
                self.setOnline(userId: userId, status: true)
            }else if let error = error{
                printDebug("Error Encountered: \(error.localizedDescription)")
            }else{
                printDebug("Unknown error occurred")
            }
        }
    }
    
    /**
     Create user using the email and default password
     */
    
    static func updateUserDetails(_ isOnline: Bool = false, isLogout:Bool=false){
        
        let user  = UserModel.main
        
        var userDetails: [String: Any] = [:]
        
        userDetails[DatabaseNode.Users.deviceId.rawValue] = DeviceDetail.deviceId
        if isLogout{
            userDetails[DatabaseNode.Users.deviceToken.rawValue] = ""
        }else{
            userDetails[DatabaseNode.Users.deviceToken.rawValue] = DeviceDetail.deviceToken
        }
        userDetails[DatabaseNode.Users.name.rawValue] = "\(user.firstName) \(user.lastName)"
        userDetails[DatabaseNode.Users.email.rawValue] = user.email
        userDetails[DatabaseNode.Users.profilePic.rawValue] = user.profilepic
        userDetails[DatabaseNode.Users.userId.rawValue] = user.uid
        userDetails[DatabaseNode.Users.DeviceType.rawValue] = "2"
        userDetails[DatabaseNode.Users.mobile.rawValue] = user.mobileNumber
        if isOnline{
            userDetails[DatabaseNode.Users.online.rawValue] = isOnline
        }else{
            userDetails[DatabaseNode.Users.online.rawValue] = ChatHelper.timestamp
        }
        ChatHelper.updateUserDetails(userId: user.uid, details: userDetails)
    }
    
    static func updateUserDetails(userId: String, details: [String: Any]){
        databaseReference.child(DatabaseNode.Users.root.rawValue).child(userId).setValue(details)
    }
    
    
    static func updatecallData(data:PUURModel,status:String,callType:String,channelID:String){
        var callData: [String: Any] = [:]
        callData[DatabaseNode.Calls.callStatus.rawValue]    = status
        updateCallDetails(userId: channelID, details: callData)
    }
    
    static func updateCallDetails(userId: String, details: [String: Any]){
        databaseReference.child(DatabaseNode.Calls.root.rawValue).child(userId).setValue(details)
    }
    
    /**
     Update device token
     */
    
    static func updateDeviceToken(userId: String, deviceToken: String){
        
        let userRef = databaseReference.child(DatabaseNode.Users.root.rawValue).child(userId)
        userRef.child(DatabaseNode.Users.deviceToken.rawValue).setValue(deviceToken)
    }
    
    /**
     Check user login status
     */
    static func checkStatusAndSignIn(){
        
        if Auth.auth().currentUser == nil {
            self.signIn(withEmail: UserModel.main.email, password: "Test@123", completion: { (success) in
                if success{
                    printDebug("========================\n\n")
                    printDebug("User logged in firebase\n\n")
                    printDebug("========================")
                    setOnline()
                }else{
                    printDebug("========================\n\n")
                    printDebug("User cannot log in firebase\n\n")
                    printDebug("========================")
                }
            })
        } else {
            setOnline()
        }
    }
    
    /**
     SetOnline status
     */
    
    private static func setOnline(userId: String, status: Bool){
        
        let userRef = databaseReference.child(DatabaseNode.Users.root.rawValue).child(userId)
        if status{
            userRef.child(DatabaseNode.Users.online.rawValue).setValue(status)
        }else{
            userRef.child(DatabaseNode.Users.online.rawValue).setValue(timestamp)
        }
    }

    /**
     set onffline
     */
    static func setOffLine(){
        let fullUserProfile = AppUserDefaults.value(forKey: .fullUserProfile)
        guard !fullUserProfile.isEmpty else { return }
        let userId = UserModel(fullUserProfile).uid
        guard !userId.isEmpty else { return }
        self.setOnline(userId: userId, status: false)
    }
    /**
     set online
     */
    static func setOnline(){
        let userId = UserModel.main.uid
        self.setOnline(userId: userId, status: true)
    }

    
    /// Check if the chat is new or old
    static func checkifNewSingleChat(forUserId userId: String, curUserId: String, completion: @escaping (String?)->()){
        
        let roomId = [userId,curUserId].sorted().joined(separator: "_")
        
        let roomRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue)
        DispatchQueue.global(qos: .background).async {
        roomRef.observeSingleEvent(of: .value) { (snapshot) in
            DispatchQueue.global(qos: .background).async {
            if snapshot.hasChild(roomId){
                completion(roomId)
            } else{
                completion(nil)
            }
            }
        }
        }
    }
    
    static func getChatRoomDetails(roomId: String, completion: @escaping (ChatRoom?)->()){
        DispatchQueue.global(qos: .background).async {
            databaseReference.child(DatabaseNode.Root.roomInfo.rawValue).child(roomId).observeSingleEvent(of: .value) { (snapshot) in
                DispatchQueue.global(qos: .background).async {
                if let value = snapshot.value{
                    //printDebug(JSON(value))
                    let room = ChatRoom(with: JSON(value))
                    completion(room)
                }else{
                    completion(nil)
                }
                }
            }
        }
       
    }
}

//MARK:- Sending messages
//====================================
extension ChatHelper{
    
    /**
     Create last message node
     */
    static func setLastMessage(_ message: ChatMessage){
        
        let lastMessageRef = databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
        let lastMsgRoom = lastMessageRef.child(message.messageRoomId).child(DatabaseNode.LastMessage.chatLastMessage.rawValue)
        lastMsgRoom.setValue(message.messageDict)
    }
    
    static func deleteMessage(_ message:ChatMessage){
        let messageRef = databaseReference.child(DatabaseNode.Root.messages.rawValue).child(message.messageRoomId).child(message.messageId)
        messageRef.removeValue()
    }
    
    /**
     Create message node
     */
    static func sendMessage(_ message: ChatMessage){
        
        let messageRef = databaseReference.child(DatabaseNode.Root.messages.rawValue).child(message.messageRoomId).child(message.messageId)
        messageRef.setValue(message.messageDict)
    }
    
    /**
     Set last updates
     */
    static func setLastUpdates(forRoom roomId: String, userId: String) {
        
        /*userID: Current user id*/
        
        let roomRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue).child(roomId)
        
        // set chat last update
        roomRef.child(DatabaseNode.RoomInfo.lastUpdate.rawValue).setValue(timestamp)
        
        // set sender time stamp
        roomRef.child(DatabaseNode.RoomInfo.lastUpdates.rawValue)
            .child(userId).setValue(timestamp)
        
        self.setUserLastUpdate(forRoom: roomId, userId: userId)
    }
    
    static func setUserLastUpdate(forRoom roomId: String, userId: String){
        
        let roomRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue)
            .child(roomId)
        // set sender time stamp
        roomRef.child("chatLastUpdates").updateChildValues([userId: timestamp])
    }
    
    /**
     Create Inbox in case of single chat
     */
    static func createSingleInbox(forUserId userId: String, roomId: String, otherUserId: String){
        
        let inboxRef = databaseReference.child(DatabaseNode.Root.inbox.rawValue)
        
        inboxRef.child(userId).updateChildValues([otherUserId:roomId])
        inboxRef.child(otherUserId).updateChildValues([userId:roomId])
    }
    
    static func createInbox(forUserId userId: String, roomId: String, otherUserId: String, unreadCount: Int){
        let inboxRef = databaseReference.child(DatabaseNode.Root.inbox.rawValue)
        
        // create current user inbox
        let data: [String:Any] = ["roomId":roomId,
                                  "unreadMessages":unreadCount]
        inboxRef.child(otherUserId).child(userId).updateChildValues(data)
        inboxRef.child(userId).child(otherUserId).updateChildValues(["roomId":roomId])
    }
    
    static func resetUnreadCount(chatMember: ChatMember?){
        if chatMember == nil {
            return
        }
        databaseReference.child(DatabaseNode.Root.inbox.rawValue)
            .child(UserModel.main.uid)
            .child(chatMember?.userId ?? "")
            .updateChildValues(["unreadMessages":0])
    }
}

extension ChatHelper{
    
    /*
     create Single chat room for the user
     */
    static func createRoom(forUserId userId: String, curUserId: String,type: RoomType, members: [ChatMember] )->ChatRoom{
        
        let roomId: String = [userId,curUserId].sorted().joined(separator: "_")
        
        let chatroom = self.createRoom(roomId: roomId,
                                       curUserId: curUserId,
                                       members: members,
                                       chatRoomPic: "",
                                       chatRoomTitle: "",
                                       chatRoomType: .single)
        
        return chatroom
    }
    
    private static func createRoom(roomId: String, curUserId: String, members: [ChatMember], chatRoomPic: String, chatRoomTitle: String, chatRoomType: RoomType)->ChatRoom{
        
        let roomRef = databaseReference.child(DatabaseNode.Root.roomInfo.rawValue)
            .child(roomId)
        
        var roomData: [String:Any] = [:]
        
        roomData[DatabaseNode.RoomInfo.lastUpdate.rawValue] = timestamp
        roomData[DatabaseNode.RoomInfo.roomId.rawValue] = roomId
//        roomData[DatabaseNode.RoomInfo.chatRoomPic.rawValue] = chatRoomPic
//        roomData[DatabaseNode.RoomInfo.ti.rawValue] = chatRoomTitle
        roomData[DatabaseNode.RoomInfo.chatType.rawValue] = chatRoomType.rawValue
        
        var updates: [String: Any] = [:]
        var chatRoomMembers: [String:Any] = [:]
        var isTyping: [String:Any] = [:]
        
        for member in members{
            
            if member.userId == curUserId{
                updates[member.userId] = ChatHelper.timestamp
                //chatRoomMembers.append(["":""])
            }else{
                updates[member.userId] = 0
            }
            
            chatRoomMembers[member.userId] = [ DatabaseNode.Rooms.memberLeave.rawValue:0,
                                               DatabaseNode.Rooms.memberDelete.rawValue: ChatHelper.timestamp,
                                              DatabaseNode.Rooms.memberJoin.rawValue: ChatHelper.timestamp]
            
            isTyping[member.userId] = false
        }
        
        roomData[DatabaseNode.RoomInfo.typing.rawValue] = isTyping
        roomData[DatabaseNode.RoomInfo.lastUpdates.rawValue] = updates
        roomData[DatabaseNode.RoomInfo.chatRoomMembers.rawValue] = chatRoomMembers
        
        roomRef.setValue(roomData)
        let chatroom = ChatRoom(with: JSON(roomData))
        
        return chatroom
    }
    
    static func checkIfNodeIsEmpty(ref: DatabaseReference, completion: @escaping((Bool)->())){
        ref.observeSingleEvent(of: .value) { (snapshot) in
            completion(!snapshot.hasChildren())
        }
    }
}

//MARK:- Block/Unblock
//========================================
extension ChatHelper{
    
    static func block(userId: String, curUserId: String){
        let blockRef = databaseReference.child(DatabaseNode.Root.block.rawValue)
        blockRef.child(curUserId).child(userId).setValue(timestamp)
        let roomId: String = [userId,curUserId].sorted().joined(separator: "_")
        self.getLastMessageFor(roomId: roomId) { (message) in
            if let message = message{
                let ref = databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
                    .child(roomId)
                    .child(curUserId).child("chatLastMessage")
                ref.setValue(message.messageDict)
                let msg = message.messageText.base64Encoded
          
                databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
                    .child(roomId).child("chatLastMessage").child("blockedUserMsg").setValue(msg)
                
                databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
                   .child(roomId).child("chatLastMessage").child("isBlock").setValue(true)

            }
        }
        
         databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
            .child(roomId).child("chatLastMessage").child("blockedUserId").setValue(curUserId)
       
    }
    
    static func unBlock(userId: String, curUserId: String){
        let blockRef = databaseReference.child(DatabaseNode.Root.block.rawValue)
        blockRef.child(curUserId).child(userId).removeValue()
        
        let roomId: String = [userId,curUserId].sorted().joined(separator: "_")
        let ref = databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
            .child(roomId)
            .child(curUserId)
        ref.removeValue()
    }
    
    static func getLastMessageFor(roomId: String, completion: @escaping (ChatMessage?)->()){
        let lastMessageRef = databaseReference.child(DatabaseNode.Root.lastMessage.rawValue)
            .child(roomId)
            .child(DatabaseNode.LastMessage.chatLastMessage.rawValue)
        
        lastMessageRef.observeSingleEvent(of: .value) { (snapshot) in
            if let value = snapshot.value{
                let message = ChatMessage(with: JSON(value))
                completion(message)
            }else{
                completion(nil)
            }
        }
    }
}

//MARK:- Observe message
//========================================
extension ChatHelper{
    /// Observe message like status
    static func observeMessage(messageId: String, roomId: String, completion: @escaping((String, Any, Message)->()))->UInt{
        
        let likeRef = databaseReference.child(DatabaseNode.Root.messages.rawValue)
            .child(roomId)
            .child(messageId)
        
        return likeRef.observe(.childChanged) { (snapshot) in
            
            guard let value = snapshot.value else { return }
            switch snapshot.key{
//            case Message.isDeleted.rawValue:
//                completion(messageId,value,.isDeleted)
//            case ChatEnum.Message.like.rawValue:
//                completion(messageId,value,.like)
            case Message.status.rawValue:
                completion(messageId,value,.status)
            default:
                printDebug("\(snapshot.key) has changed")
            }
        }
    }
    
    /// Remove message like status observer
    static func removeMessageObserver(messageId: String, roomId: String, handle: UInt){
        
        let likeRef = databaseReference.child(DatabaseNode.Root.messages.rawValue)
            .child(roomId)
            .child(messageId)
        //.child(ChatEnum.Message.like.rawValue)
        
        likeRef.removeObserver(withHandle: handle)
    }
}
//MARK:- Push Notification
extension ChatHelper{
    
    /// Send push notification with device token
    static func sendPush(message: String, token: String, messageId: String, roomId: String, receiverId: String, count: Int, deviceType: DeviceType) {
        guard !token.isEmpty else { return }
        let user = UserModel.main
        
        let sender: JSONDictionary = ["user_id":user.uid,
                                      "first_name":user.firstName,
                                      "email":user.email,
                                      "image":user.profilepic,
                                      "device_token":DeviceDetail.deviceToken,
                                      "mobile":user.mobileNumber,
                                      "device_type":"2",
                                      "isOnline":true]
        guard let dic = self.convertToJsonFormat(sender)?.components(separatedBy: .whitespacesAndNewlines) else{return}
        
        var json = [String : Any] ()
        json["to"] = token
        json["priority"] = "high"
        
        switch deviceType{
        case .none:
            return
        case .iOS:
            json["notification"] = [
                "body" : "\(user.firstName): \(message)",
                "messageId":messageId,
                "messageText":message,
                "roomId":roomId,
                "roomName":"",
                "roomType":"single",
                "type":"chat",
                "sound" : "default",
                "badge" : count + 1,
                "device_type":DeviceType.iOS.rawValue,
                "sender": (dic.joined().replace(string: "\\", withString: ""))
            ]
            
        case .android:
            json["mutableContent"] = true
            
            
            let body: [String:Any] = ["title": user.firstName,
                                      "body" : message,
                                      "messageId":messageId,
                                      "messageText":message,
                                      "roomId":roomId,
                                      "roomType":"single",
                                      "type":"chat",
                                      "sound" : "default",
                                      "badge" : count + 1,
                                      "sender": UserModel.main.uid]
            json["data"] = ["data" : body]
        }
        
        
        
        
        if environment != .staging{
            self.sendNotification(with: json) //commentnon1aug
            printDebug(json)
        }
    }
    
    /// Send push  notification without asking for push notification
    static func sendPush(receiverId: String) {
        
        let user = UserModel.main
        
        
        let sender: JSONDictionary = ["user_id":user.uid,
                                      "first_name":user.firstName,
                                      "email":user.email,
                                      "image":user.profilepic,
                                      "device_token":DeviceDetail.deviceToken,
                                      "mobile":user.mobileNumber,
                                      "device_type":"2",
                                      "isOnline":true]
       // guard let dic = self.convertToJsonFormat(sender)?.components(separatedBy: .whitespacesAndNewlines) else{return}
        
        
        
        self.getDeviceToken(userId: receiverId) { (token, deviceType) in
            
        }
    }
    
    private static func convertToJsonFormat(_ array : [String : Any]) -> String?{
      
        do {
            //Convert to Data
            let jsonData = try JSONSerialization.data(withJSONObject: array, options: JSONSerialization.WritingOptions.prettyPrinted)
            //Convert back to string. Usually only do this for debugging
            return String(data: jsonData, encoding: String.Encoding.utf8)
            
        } catch {
            printDebug(error.localizedDescription)
        }
        return nil
    }
    
    /**
     Get device token of the user. Completion(device token and  device type)
     */
    static func getDeviceToken(userId: String, completion: @escaping (String,DeviceType)->()){
        
        self.getUserDetails(userId: userId) { (member) in
            
            if let member = member{
                completion(member.deviceToken,member.deviceType)
            }
        }
    }
    /// Hit service through URL session
    private static func sendNotification(with json : [String:Any]){
        
        var request = URLRequest(url: URL(string: "https://fcm.googleapis.com/fcm/send")!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        // key should be google apns key
        request.setValue("key=AAAAJObzL9w:APA91bGMBTB1_5tuHyYnyYFhGKpUq7dOc0mkFNYxCOehuD9-CrEUUVmOE92qDHj1w9rPDSjGVLtCeIfDsirsPwX4JT3CWaB2HUfgVa65sOJClzgoxR0do-ANet8XyaUpot_d8g3GBe7x", forHTTPHeaderField: "Authorization")
        request.setValue("Cache-Control", forHTTPHeaderField: "no-cache")
        
        do {
            let jsonData = try JSONSerialization.data(withJSONObject: json, options: .prettyPrinted)
            request.httpBody = jsonData
            let task = URLSession.shared.dataTask(with: request) { data, response, error in
                guard let data = data, error == nil else {
                    return
                }
                
                if let httpStatus = response as? HTTPURLResponse, httpStatus.statusCode != 200 {
                    // check for http errors
                    printDebug("Status Code should be 200, but is \(httpStatus.statusCode)")
                }
                let responseString = String(data: data, encoding: .utf8)
                printDebug(responseString)
            }
            task.resume()
        } catch {
            printDebug(error)
        }
    }
}
/*
extension ChatHelper{
    
    /// Send push notification with device token
    static func sendPush(message: String, token: String, messageId: String, roomId: String, receiverId: String, count: Int, deviceType: DeviceType, chatType: String, groupName:String, groupImage: String, isREq:Bool = false) {
        guard !token.isEmpty else { return }
        printDebug("token is \(token)")
        
        let user = UserModel(AppUserDefaults.value(forKey: .fullUserProfile))
        let to = "fDNkkrjbjKc:APA91bHyWnSX8hU0lTe2d-YoJFJO8VB_FtxOWLcvNPxJv1sabPk_-tWa4rWIfhkifTHDYHAuiqURgYWUIzbzimLBXmmsr5m9avpxtDBEuSr_pONi09eQ8ZYNHR6yYzbjA0WK0zd4k78M"
        let sender: JSONDictionary = ["user_id":user.userId,
                                      "first_name":user.fullName,
                                      "email":user.email,
                                      "image":user.image,
                                      "device_token": token, //DeviceDetail.deviceToken,
                                      "mobile":user.phone,
                                      "device_type":"2",
                                      "isOnline":true]
        guard let dic = self.convertToJsonFormat(sender)?.components(separatedBy: .whitespacesAndNewlines) else{return}
        printDebug("\(to) \(dic)")
        var userName = ""
        if isREq{
            userName = "You have received a new message request"
        }else{
            userName = user.fullName
        }
        
        var json = [String : Any] ()
        json["to"] = token
        json["priority"] = "high"
        switch deviceType{
        case .none:
            return
        case .iOS:
            
            json["notification"] = [
                "body" : "\(userName): \(message)",
                "messageId":messageId,
                "messageText":message,
                "roomId":roomId,
                "group_name":groupName,
                "chat_type":chatType,
                "group_image":groupImage,
                "user_id":user.userId,
                "isRequestMessage":isREq,
                "image": UserModel.main.image,
                "type":20,
                "sound" : "default",
                "badge" : count + 1,
                "device_type":DeviceType.iOS.rawValue,
            ]
        case .android:
            json["mutableContent"] = true
            let data_key: [String:Any] = ["id":user.userId,
                                          "roomId":roomId,
                                          "name": user.fullName,
                                          "messageId": messageId,
                                          "groupName": groupName,
                                          "groupImage":groupImage,
                                          "isRequestMessage":isREq,
                                          "image": UserModel.main.image]
            let body: [String:Any] = ["message":message,
                                      "title":userName,
                                      "notification_type": 20,
                                      "chat_type": chatType,
                                      "data_key": data_key]
            json["data"] = ["body" : body]
        }
        printDebug(JSON(json))
        self.sendNotification(with: json)
        printDebug(json)
    }
    
    /// Send push  notification without asking for push notification
    static func sendPush(message: String, messageId: String, roomId: String, receiverId: String, count: Int) {
        
        let user = UserModel(AppUserDefaults.value(forKey: .fullUserProfile))
        
        
        let sender: JSONDictionary = ["user_id":user.userId,
                                      "first_name":user.fullName,
                                      "email":user.email,
                                      "image":user.image,
                                      "device_token":DeviceDetail.deviceToken,
                                      "mobile":user.phone,
                                      "device_type":"2",
                                      "isOnline":true]
        guard let dic = self.convertToJsonFormat(sender)?.components(separatedBy: .whitespacesAndNewlines) else{return}
        
        self.getDeviceToken(userId: receiverId) { (token, deviceType) in
            
            var json = [String : Any] ()
            json["to"] = token
            json["priority"] = "high"
            
            switch deviceType{
            case .none:
                return
            case .iOS:
                json["notification"] = [
                    "body" : "\(user.fullName): \(message)",
                    "messageId":messageId,
                    "messageText":message,
                    "roomId":roomId,
                    "roomName":"",
                    "roomType":"single",
                    "type":"chat",
                    "sound" : "default",
                    "badge" : count + 1,
                    "device_type":DeviceType.iOS.rawValue,
                    "sender": (dic.joined().replace(string: "\\", withString: "")) as Any
                ]
            case .android:
                json["mutableContent"] = true
                let data_key: [String:Any] = ["id":user.userId,
                                              "roomId":roomId,
                                              "name": user.fullName,
                                              "messageId": messageId,
                                              "image": ""]
                let body: [String:Any] = ["message":message,
                                          "title":user.fullName,
                                          "notification_type": 20,
                                          "data_key": data_key]
                json["data"] = ["body" : body]
            }
            
            self.sendNotification(with: json)
            printDebug(json)
            
        }
    }
}
*/
