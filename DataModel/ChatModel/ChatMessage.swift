//
//  ChatMessage.swift
//  RCC_CHAT
//
//  Created by Appinventiv on 12/11/18.
//  Copyright © 2018 Appinventiv. All rights reserved.
//

import Foundation
import SwiftyJSON

struct ChatMessage : Equatable {
    
    var isBlock, isDeleted: Bool
    let mediaDuration, messageCaption, messageId: String
    var messageRoomId, messageText: String
    var messageStatus : DeliveryStatus
    let messageTimestamp: TimeInterval
    let lattitude, longitude: Double
    var receiverId, senderId: String
    let messageType : MessageType
    let progress : Int
    var image : UIImage?
    var videoThumbnail, mediaURL,date,time,repeatType,puurId,puurStatus : String
    var startTime,endTime:String
    var blockedUserMsg:String?
    var blockedUserId:String?
    
}

// MARK: Convenience initializers

extension ChatMessage {
    
    init(puurId: String, repeatType: String, puurStatus: String) {
        self.puurId = puurId
        self.repeatType = repeatType
        mediaDuration      = ""
        mediaURL   = ""
        messageCaption    = ""
        messageId  = ""
        messageRoomId      = ""
        let messageStatusString = ""
        messageStatus = DeliveryStatus(rawValue: messageStatusString) ?? .read
        let messageTypeString = ""
        messageType = MessageType(rawValue: messageTypeString) ?? .none
        
        if messageType == .text {
            messageText = ""
        }else{
            messageText = ""
        }
        messageTimestamp = 0.0
        lattitude = 0.0
        longitude = 0.0
        receiverId = ""
        senderId = ""
        videoThumbnail = ""
        isBlock  = false
        isDeleted  = false
        progress  = 0
        date = ""
        time = ""
        self.puurStatus = puurStatus
        startTime = ""
        endTime = ""
        blockedUserMsg = ""
        blockedUserId = ""
    }
    
    init(with json: JSON) {
        mediaDuration      = json["mediaDuration"].stringValue
        mediaURL   = json["mediaUrl"].stringValue
        messageCaption    = json["messageCaption"].stringValue
        messageId  = json["messageId"].stringValue
        messageRoomId      = json["messageRoomId"].stringValue
        let messageStatusString = json["messageStatus"].stringValue
        messageStatus = DeliveryStatus(rawValue: messageStatusString) ?? .read
        let messageTypeString = json["messageType"].stringValue
        messageType = MessageType(rawValue: messageTypeString) ?? .none
        
        if messageType == .text {
            messageText = json["messageText"].stringValue.base64Decoded ?? ""
        }else{
            messageText = json["messageText"].stringValue
        }
        messageTimestamp = json["messageTimestamp"].doubleValue
        lattitude = json["lattitude"].doubleValue
        longitude = json["longitude"].doubleValue
        receiverId = json["receiverId"].stringValue
        senderId = json["senderId"].stringValue
        videoThumbnail = json["thumbnail"].stringValue
        isBlock  = json["isBlock"].boolValue
        isDeleted  = json["isDeleted"].boolValue
        progress  = json["progress"].intValue
        date = json["date"].stringValue
        time = json["time"].stringValue
        repeatType = json["repeatType"].stringValue
        puurId = json["puurId"].stringValue
        puurStatus = json["puurStatus"].stringValue        
        startTime = json[Message.startTime.rawValue].stringValue
        endTime = json[Message.endTime.rawValue].stringValue
        blockedUserMsg = json["blockedUserMsg"].stringValue ?? ""
        blockedUserId = json["blockedUserId"].stringValue ?? ""
    }
    
    static func ==(lhs: ChatMessage, rhs: ChatMessage) -> Bool {
        return lhs.messageId == rhs.messageId
    }
    
    var messageDict: [String:Any]{
        
        var message = JSONDictionary()
        
        message[Message.type.rawValue] = messageType.rawValue
        
        message[Message.message.rawValue] = messageType == .text ?  messageText.base64Encoded : messageText
        
        message[Message.sender.rawValue] = senderId //Int(senderId)
        message[Message.status.rawValue] = messageStatus.rawValue
        message[Message.mediaUrl.rawValue] = mediaURL
        message[Message.thumbnail.rawValue] = videoThumbnail
        message[Message.caption.rawValue] = messageCaption
        message[Message.isBlock.rawValue] = isBlock
        message[Message.timestamp.rawValue] = ChatHelper.timestamp
        message[Message.messageId.rawValue] = messageId
        message[Message.duration.rawValue] = mediaDuration
        message[Message.isDeleted.rawValue] = isDeleted
        message[Message.messageRoomId.rawValue] = messageRoomId
        message[Message.progress.rawValue] = progress
        message[Message.receiverId.rawValue] = receiverId//Int(receiverId)
        message[Message.date.rawValue] = date
        message[Message.time.rawValue] = time
        message[Message.repeatType.rawValue] = repeatType
        message[Message.puurId.rawValue] = puurId
        message[Message.startTime.rawValue] = startTime
        message[Message.endTime.rawValue] = endTime
        message[Message.puurStatus.rawValue] = puurStatus
        message[Message.blockedUserMsg.rawValue] = blockedUserMsg ?? ""
        message[Message.blockedUserId.rawValue] = blockedUserId ?? ""
        

        return message
    }
}
