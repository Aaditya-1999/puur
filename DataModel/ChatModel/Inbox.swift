//
//  Inbox.swift
//  RCC_CHAT
//
//  Created by Appinventiv on 12/11/18.
//  Copyright © 2018 Appinventiv. All rights reserved.
//

import Foundation
import SwiftyJSON

struct Inbox : Hashable {
    var hashValue: Int
    let roomId : String
    var unreadCount : Int = 0
    var chatRoom : ChatRoom?
    var chatMember : ChatMember?
    var lastMessage : ChatMessage?
    var roomType: RoomType = .none
    
    init(with json: JSON) {
        roomId                  = json["roomId"].stringValue
        unreadCount             = json["unreadMessages"].intValue
        hashValue               = roomId.hashValue
    }
    
    init(with roomId: String) {
        self.roomId                  = roomId
        hashValue               = roomId.hashValue
    }
    
    static func ==(lhs: Inbox, rhs: Inbox) -> Bool {
        return lhs.roomId == rhs.roomId
    }
    
}
