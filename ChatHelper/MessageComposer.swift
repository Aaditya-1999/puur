//
//  MessageComposer.swift
//  RCC_CHAT
//
//  Created by Appinventiv on 12/11/18.
//  Copyright © 2018 Appinventiv. All rights reserved.
//

import Foundation
import SwiftyJSON

enum MessageComposer {
    
    static func composeTextMessage(text message: String, sender: String, receiver: String, roomId: String, isBlock: Bool,NonBlockMsg:String)->ChatMessage{
        
        let messageId: String = ChatHelper.getMessageId(forRoom: roomId)
        var blockedMsg = ""

        if isBlock{
            blockedMsg = NonBlockMsg.isEmpty ? message.base64Encoded : NonBlockMsg.base64Encoded
        }else{
            blockedMsg = message.base64Encoded
        }
        
        let dictionary: [String:Any] = [Message.message.rawValue:message.base64Encoded,
                                        Message.sender.rawValue:sender,
                                        Message.receiverId.rawValue:receiver,
                                        Message.messageRoomId.rawValue: roomId,
                                        Message.isBlock.rawValue:isBlock,
                                        Message.messageId.rawValue:messageId,
                                        Message.type.rawValue: MessageType.text.rawValue,
                                        Message.status.rawValue:DeliveryStatus.send.rawValue,
                                        Message.blockedUserMsg.rawValue:blockedMsg,
                                        Message.blockedUserId.rawValue:receiver,
                                        Message.timestamp.rawValue:ChatHelper.timestamp]
        return ChatMessage(with: JSON(dictionary))
        
    }
    
    static func composeInviteMessage(text message: String, sender: String, receiver: String, roomId: String, isBlock: Bool,date:String,time:String,repeatType:String,puurId:String,puurStatus:String)->ChatMessage{
        
        let messageId: String = ChatHelper.getMessageId(forRoom: roomId)
        
        let dictionary: [String:Any] = [Message.message.rawValue:"Invite Sent",
                                        Message.sender.rawValue:sender,
                                        Message.receiverId.rawValue:receiver,
                                        Message.messageRoomId.rawValue: roomId,
                                        Message.isBlock.rawValue:isBlock,
                                        Message.messageId.rawValue:messageId,
                                        Message.type.rawValue: MessageType.invite.rawValue,
                                        Message.status.rawValue:DeliveryStatus.send.rawValue,
                                        Message.timestamp.rawValue:ChatHelper.timestamp,Message.date.rawValue:date,Message.time.rawValue:time,Message.repeatType.rawValue:repeatType,Message.puurId.rawValue:puurId,Message.puurStatus.rawValue:puurStatus]
        return ChatMessage(with: JSON(dictionary))
        
    }
    
    static func composeConflictMessage(sender:String,receiver:String,roomId:String,startTime:String,endTime:String,puurSessionID:String) -> ChatMessage{
        
        let messageId: String = ChatHelper.getMessageId(forRoom: roomId)
        
        let dictionary: [String:Any] = [Message.message.rawValue:PUURStatus.conflict.rawValue,
                                        Message.sender.rawValue:sender,
                                        Message.receiverId.rawValue:receiver,
                                        Message.messageRoomId.rawValue: roomId,
                                        Message.messageId.rawValue:messageId,
                                        Message.type.rawValue: MessageType.conflict.rawValue,
                                        Message.status.rawValue:DeliveryStatus.send.rawValue,
                                        Message.timestamp.rawValue:ChatHelper.timestamp,
                                        Message.startTime.rawValue:startTime,
                                        Message.endTime.rawValue:endTime,
                                        Message.puurId.rawValue:puurSessionID,
                                        Message.puurStatus.rawValue:PUURStatus.conflict.rawValue
                                        ]
        return ChatMessage(with: JSON(dictionary))
        
    }
    static func composeImageMessage(mediaUrl: String, roomId: String, receiverId : String, isBlock: Bool, timeStamp: Double?) -> ChatMessage? {
        
        let senderId = UserModel.main.uid
        
        let messageId = ChatHelper.getMessageId(forRoom: roomId)
        var message = JSONDictionary()
        
        message[Message.type.rawValue] = MessageType.image.rawValue
        message[Message.message.rawValue] = "Sent an image"
        message[Message.sender.rawValue] = senderId
        message[Message.status.rawValue] = DeliveryStatus.send.rawValue
        message[Message.mediaUrl.rawValue] = mediaUrl
        message[Message.timestamp.rawValue] = timeStamp ?? ChatHelper.timestamp
        message[Message.messageId.rawValue] = messageId
        message[Message.isDeleted.rawValue] = false
        message[Message.receiverId.rawValue] = receiverId
        message[Message.progress.rawValue] = 0
        message[Message.messageRoomId.rawValue] = roomId
        message[Message.isBlock.rawValue] = isBlock
        
        let chatMessage: ChatMessage = ChatMessage(with: JSON(message))
        
        return chatMessage
    }
    
    static func composeVideoMessage(mediaUrl: String, thumbnail: String, roomId: String, receiverId : String, isBlock: Bool, timeStamp: Double?) -> ChatMessage? {
        
        let senderId = UserModel.main.uid
        let messageId = ChatHelper.getMessageId(forRoom: roomId)
        var message = JSONDictionary()
        
        message[Message.type.rawValue] = MessageType.video.rawValue
        message[Message.message.rawValue] = "Sent a video"
        message[Message.sender.rawValue] = senderId
        message[Message.status.rawValue] = DeliveryStatus.send.rawValue
        message[Message.mediaUrl.rawValue] = mediaUrl
        message[Message.thumbnail.rawValue] = thumbnail
        message[Message.caption.rawValue] = ""
        message[Message.timestamp.rawValue] = ChatHelper.timestamp
        message[Message.messageId.rawValue] = messageId
        message[Message.isDeleted.rawValue] = false
        message[Message.receiverId.rawValue] = receiverId
        message[Message.progress.rawValue] = 0
        message[Message.messageRoomId.rawValue] = roomId
        message[Message.isBlock.rawValue] = isBlock
        
        let chatMessage: ChatMessage = ChatMessage(with: JSON(message))
        return chatMessage
    }
}
