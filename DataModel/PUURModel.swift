//
//  PUURModel.swift
//  Puur
//
//  Created by Aashima Anand on 17/12/20.
//

import Foundation
import SwiftyJSON

struct PUURModel {
    var puurId: String
    var from: String
    var to: String
    var startTime: Date?
    var endTime: Date?
    var puurStartDate: Date?
    var status: PUURStatus
    var createdDate: String?
    var joinedUsers: [String]
    var ratingDetails: [PUURRatingModel] = []
    var userName: String
    var palName: String
    var palProfilePicture: String
    var userProfilePicture: String
    var palAvgRating: String
    var userAvgRating: String
    var isFirstWeekCase: Bool
    var repeatPuur: Int
    var repeatPuurId: String
    var isRepeatPuur:Bool
    let isAsapPuur:Bool
    var id:String
    var completedBy:String
    var isUserCommunityUnlocked:Bool
    var isPalCommunityUnlocked:Bool
    var startTime1: Date?
    var endTime1:Date?
    var sharer:String
    var emotions:[String]
    var puuurId:String
    var receiverFirstName:String?
    var senderFirstName:String?
    var lastdate: Date?
    var isPuurISession :Bool
    var isCallBack:Bool
    
    
    init() {
        puurId = ""
        from = ""
        to = ""
        status = .invited
        joinedUsers = []
        ratingDetails = []
        userName = ""
        palName = ""
        startTime = nil
        endTime = nil
        createdDate = nil
        palProfilePicture = ""
        userProfilePicture = ""
        palAvgRating = ""
        userAvgRating = ""
        isFirstWeekCase = false
        repeatPuur = 0
        repeatPuurId = ""
        isRepeatPuur = false
        id=""
        completedBy=""
        puurStartDate = nil
        isUserCommunityUnlocked = true
        isPalCommunityUnlocked = false
        startTime1 = nil
        endTime1 = nil
        isAsapPuur = false
        sharer = ""
        emotions = []
        puuurId = ""
        senderFirstName = ""
        receiverFirstName = ""
        lastdate = nil
        isPuurISession = false
        isCallBack = false
    }
    
    init(json: JSON) {
        id = json[ApiKey.underScoreId].stringValue
        puurId = json[ApiKey.underScoreId].stringValue
        puuurId = json[ApiKey.puurId].stringValue
        from = json[ApiKey.from].stringValue
        to = json[ApiKey.to].stringValue
        status = PUURStatus(rawValue: json[ApiKey.status].stringValue) ?? .invited
        joinedUsers = json[ApiKey.joinedUsers].arrayValue.map({ $0.stringValue })
        ratingDetails = json[ApiKey.ratingDetails].arrayValue.map({ (json) -> PUURRatingModel in
            PUURRatingModel(json: json)
        })
        userName = json[ApiKey.userName].stringValue
        palName = json[ApiKey.palName].stringValue
        palProfilePicture = json[ApiKey.palProfilePicture].stringValue
        userProfilePicture = json[ApiKey.userProfilePicture].stringValue
        createdDate = CommonFunctions.utcToLocal(dateStr: json[ApiKey.created_date].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        startTime = CommonFunctions.utcToLocalDate(dateStr: json[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        endTime = CommonFunctions.utcToLocalDate(dateStr: json[ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        palAvgRating = json[ApiKey.palAverageRating].stringValue
        userAvgRating = json[ApiKey.userAverageRating].stringValue
        isFirstWeekCase = json[ApiKey.isFirstWeekCase].boolValue
        repeatPuur = json[ApiKey.repeatPuur].intValue
        repeatPuurId = json[ApiKey.repeatPuurId].stringValue
        isRepeatPuur = json["isRepeatPuur"].boolValue
        completedBy = json["completedBy"].stringValue
        isUserCommunityUnlocked = json["isUserCommunityUnlocked"].boolValue
        isPalCommunityUnlocked = json["isPalCommunityUnlocked"].boolValue
        
        puurStartDate = CommonFunctions.utcToLocalDate(dateStr: json["puurStartDate"].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        startTime1 = CommonFunctions.localDate(dateStr: json["startTime1"].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        endTime1 = CommonFunctions.localDate(dateStr: json["endTime1"].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        isAsapPuur = json["isAsapPuur"].boolValue
        sharer = json["sharer"].stringValue
        emotions = json["emotions"].arrayValue.map({ $0.stringValue }).shuffled()
        receiverFirstName = json["receiverFirstName"].stringValue
        senderFirstName = json["senderFirstName"].stringValue
        isPuurISession = json["isPuurISession"].boolValue
        isCallBack = json["isCallBack"].boolValue
        lastdate = CommonFunctions.utcToLocalDate(dateStr: json["lastDate"].stringValue, format: .yyyyMMddTHHmmssSSSZ)

    }
}

struct PUURRatingModel {
    let from: String
    let to: String
    var isDeleted:Bool
    let rating: [Int]
    
    init() {
        isDeleted = false
        from = ""
        to = ""
        rating = []
    }
    
    init(json: JSON) {
        from = json[ApiKey.from].stringValue
        to = json[ApiKey.to].stringValue
        rating = json[ApiKey.rating].arrayValue.map({ $0.intValue })
        isDeleted = json["isDeleted"].boolValue
    }
    
}

struct CalendarListModel{
    var nextHit:Int?
    var pageSize:Int?
    var pageIndex:Int?
    var isFirstShedule:Bool?
    var posts:[PUURModel] = []
    let isAsapSchedule: Bool
    
    init(){
        self.init(JSON([:]))
    }
    init (_ json: JSON = JSON()){
        nextHit = json[ApiKey.nextHit].intValue
        pageSize = json[ApiKey.pageSize].intValue
        pageIndex = json[ApiKey.pageIndex].intValue
        posts = json[ApiKey.requestList].arrayValue.map({ (json) -> PUURModel in
            PUURModel(json: json)
        })
        isAsapSchedule = json[ApiKey.isAsapSchedule].boolValue
    }
}


struct PuurVoip {
    
    let startTime: String
    let updatedAt: String
    let endTime: String
    let isReminderNotificationSent: Bool
    let status: String
    let createdAt: String
    let repeatPuur: Int
    let day: Int
    let isRepeatPuur: Bool
    let year: Int
    let puurDate: String
    let month: Int
    let joinedUsers: [String]
    let from: String
    let timezonestring: String
    let reason: String
    let to: String
    let isAsapPuur: Bool
    let Id: String
    let sharer:String
    let isPuurINow:Bool
    let isPuurISession:Bool
    let isCallBack:Bool
    init(){
        self.init(JSON([:]))
    }
    init(_ json: JSON) {
        startTime = json["startTime"].stringValue
        updatedAt = json["updatedAt"].stringValue
        endTime = json["endTime"].stringValue
        isReminderNotificationSent = json["isReminderNotificationSent"].boolValue
        status = json["status"].stringValue
        createdAt = json["createdAt"].stringValue
        repeatPuur = json["repeatPuur"].intValue
        day = json["day"].intValue
        isRepeatPuur = json["isRepeatPuur"].boolValue
        year = json["year"].intValue
        puurDate = json["puurDate"].stringValue
        month = json["month"].intValue
        joinedUsers = json["joinedUsers"].arrayValue.map { $0.stringValue }
        from = json["from"].stringValue
        timezonestring = json["timezonestring"].stringValue
        reason = json["reason"].stringValue
        to = json["to"].stringValue
        isAsapPuur = json["isAsapPuur"].boolValue
        Id = json["_id"].stringValue
        sharer = json["sharer"].stringValue
        isPuurINow = json["isPuurINow"].boolValue
        isPuurISession = json["isPuurISession"].boolValue
        isCallBack = json["isCallBack"].boolValue
    }
    
}


struct PuurVoipModel {
    
    let isUserCommunityUnlocked: Bool
    let senderId: String
    let senderName: String
    let receiverId: String
    let receiverImage: String
    let receiverRating: String
    let senderImage: String
    let receiverName: String
    let puur: PuurVoip
    let channelName: String
    let senderRating: String
    let isPalCommunityUnlocked: Bool
    let token: String
    let sharer:String
    let emotion:[String]
    let senderFirstName:String
    let receiverFirstName:String
    let isPuurINow:Bool
    let isPuurISession:Bool
    let isCallBack:Bool
    init(){
        self.init(JSON([:]))
    }
    init(_ json: JSON) {
        isUserCommunityUnlocked = json["isUserCommunityUnlocked"].boolValue
        senderId = json["senderId"].stringValue
        senderName = json["senderName"].stringValue
        receiverId = json["receiverId"].stringValue
        receiverImage = json["receiverImage"].stringValue
        receiverRating = json["receiverRating"].stringValue
        senderImage = json["senderImage"].stringValue
        receiverName = json["receiverName"].stringValue
        puur = PuurVoip(json["puur"])
        channelName = json["channelName"].stringValue
        senderRating = json["senderRating"].stringValue
        isPalCommunityUnlocked = json["isPalCommunityUnlocked"].boolValue
        token = json["token"].stringValue
        sharer = json["sharer"].stringValue
        emotion = json["emotions"].arrayValue.map({ $0.stringValue }) //.shuffled()
        senderFirstName = json["senderFirstName"].stringValue
        receiverFirstName = json["receiverFirstName"].stringValue
        isPuurINow = json["isPuurINow"].boolValue
        isPuurISession = json["isPuurISession"].boolValue
        isCallBack = json["isCallBack"].boolValue
    }
    
}
