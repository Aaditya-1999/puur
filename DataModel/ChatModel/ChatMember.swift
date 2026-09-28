//
//  ChatMember.swift
//  RCC_CHAT
//
//  Created by Appinventiv on 12/11/18.
//  Copyright © 2018 Appinventiv. All rights reserved.
//

import Foundation
import SwiftyJSON

struct ChatMember: Hashable {
    var hashValue: Int
    let email, fullName: String
    let online: String
    let userId: String
    var userImage: String
    var deviceToken: String
    let deviceType: DeviceType
    let deviceId: String
    let isPUURi:Bool
//    let userType: UserType
    
    var jsonValue : JSON {
        
        let dict : [String : Any] = ["userId" : userId,
                                     "name" : fullName,
                                     "image" : userImage,
                                     "email" : email,
                                     "deviceToken" : deviceToken,
                                     "onlineStatus" : online,
                                     "deviceType": deviceType.rawValue,
                                     "deviceId": deviceId,
                                     "puurI":isPUURi]
        return JSON(dict)
    }
    
    var dictionaryValue : [String : Any]{
        let dict : [String : Any] = ["userId" : userId,
                                     "name" : fullName,
                                     "image" : userImage,
                                     "email" : email,
                                     "deviceToken" : deviceToken,
                                     "onlineStatus" : online,
                                     "deviceType": deviceType.rawValue,
                                     "deviceId": deviceId,
                                     "puurI":isPUURi]
        return dict
    }
}

extension ChatMember {
    
    init(with json: JSON) {
        userId      = json["userId"].stringValue
        fullName    = json["name"].stringValue
        userImage   = json["image"].stringValue
        email       = json["email"].stringValue
        deviceToken = json["deviceToken"].stringValue
        isPUURi     = json["puurI"].bool ?? false
        //online      = json["onlineStatus"].stringValue
        deviceType  = DeviceType(rawValue: json["deviceType"].stringValue) ?? .none
        deviceId    = json["deviceId"].stringValue
        if let _ = json["onlineStatus"].bool {
            online = "Online"
        }else if let timeStamp = json["onlineStatus"].double {
            let time = dateManager.string(from: timeStamp,
                                          dateFormat: "hh:mm a",
                                          inMilliSeconds: true)
            online = "Last seen on \(time)"
        }else{
            online = ""
        }
        hashValue   = userId.hashValue
    }
    
    static func ==(left:ChatMember, right:ChatMember) -> Bool {
        return left.userId == right.userId
    }
    
    static func models(from jsonArray: [JSON]) -> [ChatMember] {
        var models: [ChatMember] = []
        for json in jsonArray {
            let member = ChatMember(with: json)
            models.append(member)
        }
        return models
    }
}
