//
//  ChatEnum.swift
//  RCC_CHAT
//
//  Created by Appinventiv on 12/11/18.
//  Copyright © 2018 Appinventiv. All rights reserved.
//

import Foundation

import UIKit
import SwiftyJSON

enum AppRouter {
    static func goChatScreen(roomId : String, userId: String, chatType:String,title: String,groupImage: String,isReq:Bool ){
        CommonFunctions.showActivityLoader()
        ChatHelper.getUserDetails(userId: userId) { (member) in
            CommonFunctions.hideActivityLoader()
            if let member = member{
                ChatHelper.getChatRoomDetails(roomId: roomId, completion: { (room) in
                    if let room = room{
                        if chatType == "single"{
                            let singleChatVc = ChatMsgVC.instantiate(fromAppStoryboard: .PuurChat)
                            singleChatVc.chatController.chatRoom = room
                            singleChatVc.chatController.chatMember = member
                            singleChatVc.chatController.chatType = .old
                            if isReq{
                                singleChatVc.screenTypeCheck = .chatRequest
                                if userId.isBlank || userId == ""
                                {
                                    return
                                }
                                singleChatVc.senderID = userId
                            }
                            singleChatVc.modalPresentationStyle = .fullScreen
                            
                            UIApplication.getTopViewController()?.present(singleChatVc, animated: true, completion: nil)
                        }
                    }else{
                        CommonFunctions.showToastWithMessage("Cannot fetch Chat Room")
                    }
                })
            }else{
                CommonFunctions.showToastWithMessage("Cannot fetch user details")
            }
        }
    }
}

enum MessageType: String {
    
    case none = "none"
    case text = "text"
    case audio = "audio"
    case video = "video"
    case image = "image"
    case left = "left"
    case added = "added"
    case created = "created"
    case changed = "changed"
    case header = "header"
    case action = "action"
    case location = "location"
    case invite = "invite"
    case conflict = "conflict"
    
    var text: String {
        switch self {
        case .image:
            return "Image"
        case .video:
            return "Video"
        case .audio:
            return "Audio"
        case .invite:
            return "Invite"
        default:
            return ""
        }
    }
}

enum DatabaseNode {
    
    enum Root: String {
        
        case roomInfo = "room_info"
        case inbox = "inbox"
        case requestInbox = "requestInbox"
        case messages = "messages"
        case lastMessage = "lastMessage"
        case users = "users"
        case block = "block"
        case accessToken = "accessToken"
        case userBlockStatus = "users_block_status"
        case CallState = "CallState"
    }
    
    enum Rooms: String {
        
        case memberDelete = "memberDelete"
        case memberLeave = "memberLeave"
        case memberJoin = "memberJoin"
    }
    
    enum RoomInfo: String {
        case lastUpdates = "chatLastUpdates"
        case lastUpdate = "chatLastUpdate"
        case roomId = "chatRoomId"
        case chatType = "chatRoomType"
        case chatRoomMembers = "chatRoomMembers"
        case typing = "typing"
    }
    
    enum Inbox : String {
        case roomId = "roomId"
        case unreadCount = "unreadCount"
    }
    
    enum Users: String {
        case root = "users"
        case name = "name"
        case email = "email"
        case userId = "userId"
        case profilePic = "image"
        case deviceToken = "deviceToken"
        case online = "onlineStatus"
        case deviceId = "deviceId"
        case userType = "userType"
        case DeviceType = "deviceType"
        case mobile = "mobile"
        case isPUURi = "puurI"

    }
    
    enum Calls: String {
        case root = "Calls"
        case callId         = "callID"
        case senderrId      = "senderrId"
        case callStatus     = "callStatus"
        case recevierId     = "recevierId"
        case deviceToken    = "deviceToken"
        case callType       = "callType"
    }
    
    enum CallState: String {
        case root       = "CallState"
        case opponentId = "opponentId"
        case state      = "state"
        case shuffled   = "shuffled"
        case isNewPuur  = "newPuur"
    }
    
    enum LastMessage: String {
        case chatLastMessage = "chatLastMessage"
    }
    
}

enum Chat {
    case none
    case new
    case existing
}

enum RoomType: String {
    case none
    case single = "single"
    case group = "group"
}

enum DeliveryStatus: String {
    case send
    case read
}
enum screenType {
    case chatRequest
    case normalChat
}
/// Device in which user is logged in
enum DeviceType: String{
    /// Device type cannot be determined
    case none = "0"
    /// User is logged in iPhone
    case iOS = "2"
    /// User is logged in Android
    case android = "1"
}
enum Message: String {
    case type = "messageType"
    case message = "messageText"
    case postId = "postId"
    case sender = "senderId"
    case status = "messageStatus"
    case mediaUrl = "mediaUrl"
    case thumbnail = "thumbnail"
    case caption = "messageCaption"
    case isBlock = "isBlock"
    case timestamp = "messageTimestamp"
    case messageId = "messageId"
    case duration = "mediaDuration"
    case lattitude = "lattitude"
    case longitude = "longitude"
    case isDeleted = "isDeleted"
    case receiverId = "receiverId"
    case progress = "progress"
    case messageRoomId = "messageRoomId"
    case date = "date"
    case time = "time"
    case repeatType = "repeatType"
    case puurId = "puurId"
    case puurStatus = "puurStatus"
    case startTime = "startTime"
    case endTime = "endTime"
    case blockedUserMsg = "blockedUserMsg"
    case blockedUserId = "blockedUserId"
}

enum ObserverKeys: String { 
    case message
    case messageAdded
    case typing
    case roomInfo
    case leaveGroup
    case unreadCount
    case user
    case callUpdated
    case CallState
    case state
}
enum ChatmemberKeys: String{
    case userId = "userId"
    case name = "name"
    case image = "image"
    case email = "email"
    case deviceToken = "deviceToken"
    case onlineStatus = "onlineStatus"
    case deviceType = "deviceType"
}
