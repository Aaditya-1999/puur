//
//  PostListDataModel.swift
//  Puur
//
//  Created by Rhytam Gulati on 24/11/20.
//

import Foundation

class PostListDataModel:Codable{
    
    var data: PostListData?
    var type: String?
    var statusCode: Int?
    var message: String?
    
}


class PostListData:Codable{
    var total: Int?
    var totalPage: Int?
    var list: [PostListModel] = []
    var limit: Int?
    var nextHit: Int?
    var pageNo: Int?
}

struct EditPostResponseData: Codable {
    let statusCode: Int?
    let type: String?
    let data: PostListModel?
    let message: String?
}

class PostListModel:Codable {
    
    var lastName: String?
    var totalLike: Int?
    var description: String?
    var firstName: String?
    var rating: Double?
    var media: [PostMedia] = []
    var totalWow: Int?
    var likeType: String = "ic_like"
    var profilePicture: String?
    var totalSad: Int?
    var createdAt: String?
    var totalThumpsUp: Int?
    var commentCount: Int?
    var uid: String?
    var eircaPoints: Int?
    var title: String?
    var comments: [Comments]? = []
    var isAdminPost: Bool?
    var mention: [Mention] = []
    var totalHaha: Int?
    var isDailyPostUnseen: Int?
    var isLiked: Bool?
    var lastLikeDetails: [LastLikeDetails] = []
    var totalAngry: Int?
    var isAdminPuurPost: Bool?
    var totalCare: Int?
    var _id: String?
    var isSelected: Bool? = true
    var isSeen: Bool? = false
    var lastIndex:Int? = 0
    var totalReaction:Int?
    var randomCode:String?
   
    var totalEmotions: Int {
        let totalReEmotion = totalReaction ?? 0
        let isLikedPost = isLiked ?? false
        
        if isLikedPost  {
            return totalReEmotion == 0 ? totalReEmotion : totalReEmotion - 1
        } else {
            return totalReEmotion
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case lastName = "lastName"
        case totalLike = "totalLike"
        case description = "description"
        case firstName = "firstName"
        case rating = "rating"
        case media = "media"
        case totalWow = "totalWow"
        case likeType = "likeType"
        case profilePicture = "profilePicture"
        case totalSad = "totalSad"
        case createdAt = "createdAt"
        case totalThumpsUp = "totalThumpsUp"
        case commentCount = "commentCount"
        case uid = "uid"
        case eircaPoints = "eircaPoints"
        case title = "title"
        case comments = "comments"
        case isAdminPost = "isAdminPost"
        case mention = "mention"
        case totalHaha = "totalHaha"
        case isDailyPostUnseen = "isDailyPostUnseen"
        case isLiked = "isLiked"
        case lastLikeDetails = "lastLikeDetails"
        case totalAngry = "totalAngry"
        case isAdminPuurPost = "isAdminPuurPost"
        case totalCare = "totalCare"
        case _id = "_id"
        case totalReaction = "totalReaction"
        case randomCode = "randomCode"
    }
    
}

//CommentModel
struct Comment: Codable {
    
    let commentCount: Int?
    let parentId: String?
    let totalHaha: Int?
    let totalCare: Int?
    let updatedAt: String?
    let isActive: Bool?
    let uid: String?
    let totalWow: Int?
    var mention: [Mention] = []
    let totalThumpsUp: Int?
    let totalLike: Int?
    let isPostComment: Bool?
    let totalAngry: Int?
    var media: [PostMedia] = []
    let description: String?
    let Id: String?
    let totalSad: Int?
    let createdAt: String?
    
    private enum CodingKeys: String, CodingKey {
        case commentCount = "commentCount"
        case parentId = "parentId"
        case totalHaha = "totalHaha"
        case totalCare = "totalCare"
        case updatedAt = "updatedAt"
        case isActive = "isActive"
        case uid = "uid"
        case totalWow = "totalWow"
        case mention = "mention"
        case totalThumpsUp = "totalThumpsUp"
        case totalLike = "totalLike"
        case isPostComment = "isPostComment"
        case totalAngry = "totalAngry"
        case media = "media"
        case description = "description"
        case Id = "_id"
        case totalSad = "totalSad"
        case createdAt = "createdAt"
    }
    
}

struct Comments: Codable {
    
    let lastName: String?
    let firstName: String?
    let uid: String?
    let profilePicture: String?
    let comment: Comment?
    
    private enum CodingKeys: String, CodingKey {
        case lastName = "lastName"
        case firstName = "firstName"
        case uid = "uid"
        case profilePicture = "profilePicture"
        case comment = "comment"
    }
    
}

struct LastLikeDetails: Codable {
    
    let Id: String?
    
    private enum CodingKeys: String, CodingKey {
        case Id = "_id"
    }
    
}

//==================
class PostUserDetail:Codable{
    var _id: String?
    var firstName:String?
    var lastName:String?
    var profilePicture:String?
    
}

class PostMedia: Codable{
    
    internal init(thumb: String? = nil, url: String? = nil, mediaType: String? = nil,hls:String? = nil,hls1080:String? = nil,hls480:String? = nil,hls720:String? = nil) {
        self.thumb = thumb
        self.url = url
        self.hls = hls
        self.hls1080 = hls1080
        self.hls480 = hls480
        self.hls720 = hls720
        self.mediaType = mediaType
    }
    
    var thumb:String?
    var url:String?
    var hls : String?
    var hls1080 : String?
    var hls480 : String?
    var hls720 : String?
    var mediaType:String?
    
}

struct Mention: Codable,Hashable {
    
    let userId: String
    var name: String
    
    func hash(into hasher: inout Hasher) {
            hasher.combine(name)
            hasher.combine(userId)
            // Combine other properties if needed
        }

        // Implement the equality operator for Hashable conformance
        static func == (lhs: Mention, rhs: Mention) -> Bool {
            return lhs.name == rhs.name && lhs.userId == rhs.userId
            // Compare other properties if needed
        }
    
}
