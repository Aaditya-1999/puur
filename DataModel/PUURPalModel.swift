//
//  PUURPalModel.swift
//  Puur
//
//  Created by Aashima Anand on 17/12/20.
//

import Foundation
import SwiftyJSON


// MARK: - PUURPalModel
struct PUURPalModel {
    var id, firstName, lastName: String
    var profilePicture: String
    var createdDate: String?
    var startTime: String?
    var endTime: String?
    var eircaPoints: Int?
    var compassionScore :Int?
    var averageRating: String?
    var yourPuurPals: Int?
    var isSelectedAcceptBtn: Bool?
    var isSelectedEditBtn: Bool?
    var isSubscription: Bool?
    var aboutMe: String
    var posts: [PostModel]
    var palSlots: [TimeSlotsModel]
    var timeSlots:[PuurSlots]
    var isPuurIUser:Bool?
    
    init() {
        id = ""
        firstName = ""
        lastName = ""
        profilePicture = ""
        createdDate = ""
        startTime = ""
        endTime = ""
        eircaPoints = 0
        averageRating = ""
        compassionScore = 0
        yourPuurPals = 0
        isSelectedAcceptBtn = false
        isSelectedEditBtn = false
        isSubscription = false
        isPuurIUser = false
        aboutMe = ""
        posts = []
        palSlots = []
        timeSlots = []
    }
    
    init(json: JSON) {
        id = json[ApiKey.underScoreId].stringValue
        firstName = json[ApiKey.firstName].stringValue
        lastName = json[ApiKey.lastName].stringValue
        profilePicture = json[ApiKey.profilePicture].stringValue
        createdDate = CommonFunctions.utcToLocal(dateStr: json[ApiKey.created_date].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        startTime = CommonFunctions.utcToLocal(dateStr: json[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        endTime = CommonFunctions.utcToLocal(dateStr: json[ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        eircaPoints = json[ApiKey.eircaPoints].intValue
        averageRating = json[ApiKey.averageRating].stringValue
        yourPuurPals = json[ApiKey.yourPuurPals].intValue
        aboutMe = json[ApiKey.aboutMe].stringValue
        isSubscription = json[ApiKey.isSubscription].boolValue
        isPuurIUser = json[ApiKey.isPuurIUser].boolValue
        posts = json[ApiKey.posts].arrayValue.map({ PostModel(json: $0) })
        palSlots = json[ApiKey.palTimeSlots].arrayValue.map({TimeSlotsModel(json: $0)})
        timeSlots  = json["time"].arrayValue.map({PuurSlots(json: $0)})
        compassionScore = json["compassionScore"].intValue
        
    }
}
struct PuurSlots{
    let startTime: String
    
    init() {
        startTime = ""
    }
    
    init(json: JSON) {
        startTime = json[ApiKey.startTime].stringValue
    }
}



// MARK: - Post
struct PostModel {
    let postId, uid: String
    let userDetails: UserDetailsModel
    let title: String
    let postDescription: String
    let media: [MediaModel]
    let isAdminPost: Bool
    let createdDate: String?
    let totalLike, totalThumpsUp: Int
    let isLike, isThumpsUp: Bool
    
    init() {
        postId = ""
        uid = ""
        userDetails = UserDetailsModel()
        title = ""
        postDescription = ""
        media = []
        isAdminPost = false
        createdDate = ""
        totalLike = 0
        totalThumpsUp = 0
        isLike = false
        isThumpsUp = false
    }
    
    init(json: JSON) {
        postId = json[ApiKey.underScoreId].stringValue
        uid = json[ApiKey.uid].stringValue
        userDetails = UserDetailsModel()
        title = json[ApiKey.title].stringValue
        postDescription = json[ApiKey.description].stringValue
        media = json[ApiKey.media].arrayValue.map({ MediaModel(json: $0) })
        isAdminPost = json[ApiKey.isAdminPost].boolValue
        createdDate = CommonFunctions.utcToLocal(dateStr: json[ApiKey.created_date].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        totalLike = json[ApiKey.totalLike].intValue
        totalThumpsUp = json[ApiKey.totalThumpsUp].intValue
        isLike = json[ApiKey.isLike].boolValue
        isThumpsUp = json[ApiKey.isThumpsUp].boolValue
    }
}

// MARK: - Media
struct MediaModel {
    let url: String
    let mediaType: String
    
    init() {
        url = ""
        mediaType = ""
    }
    
    init(json: JSON) {
        url = json[ApiKey.url].stringValue
        mediaType = json[ApiKey.mediaType].stringValue
    }
}

// MARK: - UserDetails
struct UserDetailsModel {
    let firstName, lastName: String
    let profilePicture: String
    
    init() {
        firstName = ""
        lastName = ""
        profilePicture = ""
    }
    
    init(json: JSON) {
        firstName = json[ApiKey.firstName].stringValue
        lastName = json[ApiKey.lastName].stringValue
        profilePicture = json[ApiKey.profilePicture].stringValue
    }
}

struct PuurPalDetailModel {
    var pals : [PUURPalModel] = []
    var yourPuurPals : [PUURPalModel] = []
    
    init(){
        self.init(JSON([:]))
    }
    init (_ json: JSON = JSON()){
        pals = json[ApiKey.pals].arrayValue.map({ (json) -> PUURPalModel in
            PUURPalModel(json: json)
        })
        yourPuurPals = json[ApiKey.yourPuurPals].arrayValue.map({ (json) -> PUURPalModel in
            PUURPalModel(json: json)
        })
    }
    
}



struct MatchesPalModel {
    var pals : [PUURPalModel] = []
    
    init(){
        self.init(JSON([:]))
    }
    init (_ json: JSON = JSON()){
        pals = json[ApiKey.data].arrayValue.map({ (json) -> PUURPalModel in
            PUURPalModel(json: json)
        })
    }
    
}
