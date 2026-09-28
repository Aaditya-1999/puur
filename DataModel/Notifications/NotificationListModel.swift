//
//  NotificationListModel.swift
//  Puur
//
//  Created by Deepak on 09/02/21.
//

import SwiftyJSON

//
//  NotificationListModel.swift
//  Puur
//
//  Created by Deepak on 09/02/21.
//

import SwiftyJSON

// MARK: - DataClass
struct NotificationListData {
    let pageSize = 20
    var pageIndex: Int
    var nextHit: Int//Bool = true
    var notificationList: [NotificationList] = []
    
    init() {
        pageIndex = 1
        nextHit = 0
    }
    
    init(_ json: JSON) {
        pageIndex           = json["pageNo"].intValue
        nextHit             = json["nextHit"].intValue
        notificationList    = json["list"].arrayValue.map{ NotificationList($0) }
    }
    
}

// MARK: - NotificationList
struct NotificationList {
    
    let body: String
    let notificationType: NotificationType
    let from: String
    let to: String
    let createdDate, id, title: String
    var hasRead: Bool
    let lastName, firstName, senderUserId: String
    let timeStamp: String
    let isCallCompleted :Bool
    let asapUserId :String
    let postID: String
    let startTime :String
    let isPuurISession :Bool
    let isPuurINow:Bool
    
    
    init(_ json: JSON) {
        notificationType = NotificationType(rawValue: json["notificationId"].intValue) ?? .other
        from = json["from"].stringValue
        to = json["to"].stringValue
        title = json["title"].stringValue
        createdDate = json["createdAt"].stringValue
        //        createdDate = json["created_date"].stringValue
        id = json["_id"].stringValue
        body = json["body"].stringValue
        lastName = json["lastName"].stringValue
        firstName = json["firstName"].stringValue
        hasRead = json["status"].boolValue
        senderUserId = json["senderUserId"].stringValue
        asapUserId = json["asapUserId"].stringValue
        isCallCompleted = json["isCallCompleted"].boolValue
        if let date = json["createdAt"].stringValue.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) {
            //        if let date = json["created_date"].stringValue.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) {
            timeStamp = date.notificationTimeAgoSince
        } else {
            timeStamp = ""
        }
        postID = json["postId"].stringValue
        startTime = json["startTime"].stringValue
        isPuurISession = json["isPuurISession"].boolValue
        isPuurINow = json["isPuurINow"].boolValue
        
    }
    
}


struct BlockData {
    
    let pageNo: Int
    let nextHit: Int
    let limit: Int
    var list: [BlockUsers]
    init(){
        self.init(JSON([:]))
    }
    init(_ json: JSON) {
        pageNo = json["pageNo"].intValue
        nextHit = json["nextHit"].intValue
        limit = json["limit"].intValue
        list = json["list"].arrayValue.map { BlockUsers($0) }
    }
    
}


struct BlockUsers {
    
    let fullName: String
    let eircaPoints: Int
    let rating: Double
    let blockedAt: String
    let palCount: Int
    let Id: String
    let profilePicture: String
    init(){
        self.init(JSON([:]))
    }
    init(_ json: JSON) {
        fullName = json["fullName"].stringValue
        eircaPoints = json["eircaPoints"].intValue
        rating = json["rating"].doubleValue
        blockedAt = json["blockedAt"].stringValue
        palCount = json["palCount"].intValue
        Id = json["_id"].stringValue
        profilePicture = json["profilePicture"].stringValue
    }
    
}

struct RecommendationData {
    
    let pageNo: Int
    let nextHit: Int
    let list: [RecommendationList]
    let limit: Int
    
    init(_ json: JSON) {
        pageNo = json["pageNo"].intValue
        nextHit = json["nextHit"].intValue
        list = json["list"].arrayValue.map { RecommendationList($0) }
        limit = json["limit"].intValue
    }
    
}


struct RecommendationList {
    
    let profilePicture: String
    let Id: String
    let rating: Double
    let firstName: String
    let isMe: Bool
    let isPuurPal: Bool
    let lastName: String
    let palCount: Int
    let isInvited: Bool
    let aboutMe: String
    let eircaPoints: Int
    
    init(){
        self.init(JSON([:]))
    }
    
    init(_ json: JSON) {
        profilePicture = json["profilePicture"].stringValue
        Id = json["_id"].stringValue
        rating = json["rating"].doubleValue
        firstName = json["firstName"].stringValue
        isMe = json["isMe"].boolValue
        isPuurPal = json["isPuurPal"].boolValue
        lastName = json["lastName"].stringValue
        palCount = json["palCount"].intValue
        isInvited = json["isInvited"].boolValue
        aboutMe = json["aboutMe"].stringValue
        eircaPoints = json["eircaPoints"].intValue
    }
    
}



struct PUURIUsersList {
    
    let statusCode: Int
    let type: String
    let message: String
    let data: [PuurIUsers]
    
    init(_ json: JSON) {
        statusCode = json["statusCode"].intValue
        type = json["type"].stringValue
        message = json["message"].stringValue
        data = json["data"].arrayValue.map { PuurIUsers($0) }
    }
    
}


struct PuurIUsers {
    
    let Id: String
    let aboutMe: String
    let eircaPoints: Int
    let firstName: String
    let lastName: String
    let profilePicture: String
    let rating: Int
    init(){
        self.init(JSON([:]))
    }
    init(_ json: JSON) {
        Id = json["_id"].stringValue
        aboutMe = json["aboutMe"].stringValue
        eircaPoints = json["eircaPoints"].intValue
        firstName = json["firstName"].stringValue
        lastName = json["lastName"].stringValue
        profilePicture = json["profilePicture"].stringValue
        rating = json["rating"].intValue
    }
    
}
