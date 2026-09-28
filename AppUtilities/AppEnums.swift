//
//  AppEnums.swift
//  Puur
//
//  Created by Aashima Anand on 17/11/20.
//

import Foundation

enum OnboardingInitiatedBy {
    case signup
    case login
}
enum Survey: Int {
    case reduceAnxietyStress = 0
    case boostEQSuccess = 1
    case betterSleep =  2
    case sharpenFocusMemory = 3
    case increaseHappiness = 4
    case improveRelationship = 5
    case buildResilienceGrit = 6
}

enum Gender: Int {
    case notSet = 0
    case male = 1
    case female =  2
    case other = 3
}

enum Rating: Int {
    case startEndTime = 0
    case advice = 1
    case background = 2
    case guidline = 3
    case listening = 4
}

enum TypeOfScreen {
    case Concierge1
    case Concierge2
}

enum ChatType {
    case sharer
    case listener
    /// Default status
    case none
    /// New chat will be started
    case new
    /// Old chat will be continued
    case old
}
enum CallType {
    case send
    case receive
}

enum PUURType: String {
    case upcoming
    case past
}
enum PUURStatus : String {
    case invited = "Invited"
    case canceled = "Canceled"
    case accepted = "Accepted"
    case declined = "Declined"
    case initiated = "Initiated"
    case completed = "Completed"
    case expired = "Expired"
    case rescheduled = "Rescheduled"
    case palDidNotShowUp = "palDidNotShowUp"
    case conflict = "Conflict"
}

enum Repeat : Int {
    case na = 0
    case daily = 1
    case weekly = 2
    case monthly = 3
    case biweekly = 4
} 
enum AsapPopType {
    case asap
    case invite
}
enum Meridian: String {
    case am
    case pm
    case open
}

enum EmailUpdation {
    case updateEmail
    case verifyEmail
    case loginEmail
}

enum PhoneNumberVerificationType {
    case updateNumber
    case addNumber
    case login
    case signup
}

enum DatePickerType {
    case normal
    case myHours
}

enum EditType {
    case normal
    case conflict
}

enum WebViewType: String {
    case terms
    case privacyPolicy
    case faq
    case autoRenewal
    
    var url:URL?{
        switch self {
        case .terms:
            return URL(string: "https://www.termsfeed.com/live/36a24484-80fe-4a88-8d2c-ca19ee8f7e95")
        case .privacyPolicy:
            return URL(string: "https://www.termsfeed.com/live/cda0c61e990f06982a2badc95006486c")
        case .faq:
            return URL(string: "http://www.puur.com/faq")
        case .autoRenewal:
            return URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")
        }
    }
}


// This enum is used for handling deep link on app
enum DeepLinkType: String {
    
    case postShare = "/share/post"
    
    var getURLString: String {
        switch self {
        case .postShare:
            let baseUrl = AppUserDefaults.value(forKey: .deepLinkUrl).stringValue
            return "\(baseUrl)\(self.rawValue)"
        }
    }
    
}


enum FirebaseKeys: String {
    
    case Chat = "Chat"
    case Users = "Users"
    case userInfo = "userInfo"
    case Messages = "Messages"
    case Inbox = "Inbox"
    case roomId = "roomId"
    case messageId = "messageId"
    case deleteFor = "deleteFor"
    case mediaUrl = "mediaUrl"
    case isSelected = "isSelected"
    case messageRoomId = "messageRoomId"
    case receiverId = "receiverId"
    case replyingTo = "replyingTo"
    case senderId = "senderId"
    case senderImageURL = "senderImageURL"
    case senderName = "senderName"
    case status = "status"
    case text = "text"
    case thumbnail = "thumbnail"
    case timestamp = "timestamp"
    case type = "type"
    case chatLastUpdate = "chatLastUpdate"
    case chatRoomId = "chatRoomId"
    case chatRoomMembers = "chatRoomMembers"
    case isAdmin = "admin"
    case unreadCount = "unreadCount"
    case chatRoomType = "chatRoomType"
    case lastMessage = "lastMessage"
    case room_info = "room_info"
    case rooms = "rooms"
    case id = "id"
    case name = "name"
    case deviceIDs = "deviceIDs"
    case deviceTokens = "deviceTokens"
    case isOnline = "isOnline"
    case showOnline = "showOnline"
    case deviceDetails = "deviceDetails"
    case lastSeen = "lastSeen"
    case image = "image"
    case email = "email"
    
    case isMuted = "muted"
    case memberDelete = "memberDelete"
    case memberJoin = "memberJoin"
    case memberLeave = "memberLeave"
    case memberName = "memberName"
    case typing = "typing"
    case memberId = "memberId"
    case all = "all"
    case forwarded = "forwarded"
    case total_unread = "total_unread"
    case missedCall = "missedCall"
    case unreadMessage = "unreadMessage"
    case localMedia = "localMedia"
    case media = "media"
    case Block = "Block"
    case isBlocked = "isBlocked"
    
    case groups = "groups"
    case groupInfo = "groupInfo"
    case createdAt = "createdAt"
    case groupId = "groupId"
    case highlightedKeys = "highlightedKeys"
    case appRunning = "appRunning"
    case calls = "calls"
    
}

enum CallStates {
    case idle
    case incomingCall
    case outgoingCall
    case activeCall
}

enum HeaderLevelHeight {
    
    case firstImage
    case secondImage
    case thirdImage
    case fourthImage
    case fiveImage
    case sixImage
    case sevenImage
    case eightImage
    case nineImage
    case tenImage
    
    var imageHeight: CGFloat {
        switch self {
        case .firstImage:
            return 40
        case .secondImage:
            return 34
        case .thirdImage:
            return 27
        case .fourthImage:
            return 25
        case .fiveImage:
            return 30
        case .sixImage:
            return 25
        case .sevenImage:
            return 21
        case .eightImage:
            return 12
        case .nineImage:
            return 12
        case .tenImage:
            return 12
        }
    }
}
