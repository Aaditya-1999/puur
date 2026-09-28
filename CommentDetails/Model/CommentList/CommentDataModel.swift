

import Photos
import UIKit
import Foundation

struct CommentDataModel : Codable {
    let parentId: String?
	let commentCount : Int?
	let rating : Double?
    var totalWow : Int?
	let lastName : String?
	let eircaPoints : Int?
	let firstName : String?
	var createdAt : String?
    var updated : String?
	let uid : String?
	let isLiked : Bool?
	var media : [CommentMediaModel]?
    var totalSad : Int?
	let _id : String
	let mention : [CommentMentionModel]?
	let replies : [CommentDataModel]?
    var totalAngry : Int?
    var totalLike : Int?
	let description : String?
	let profilePicture : String?
    var totalHaha : Int?
	var totalThumpsUp : Int?
	let likeType : String?
    var totalCare : Int?
    let isHidden: Bool?
    var isPostingComment: Bool = true
    var selctedAssetsToLoad: [(asset: PHAsset, image: UIImage, mediaType: Int , mediaUrl: String)] = []
    var commentLavel: CommentLevel = .first
    var isUpdated: Bool?
    var updatedAt: String?
    
	enum CodingKeys: String, CodingKey {

		case commentCount = "commentCount"
		case rating = "rating"
		case totalWow = "totalWow"
		case lastName = "lastName"
		case eircaPoints = "eircaPoints"
		case firstName = "firstName"
		case createdAt = "createdAt"
        case updated = "updated"
		case uid = "uid"
		case isLiked = "isLiked"
		case media = "media"
		case totalSad = "totalSad"
		case _id = "_id"
		case mention = "mention"
		case replies = "replies"
		case totalAngry = "totalAngry"
		case totalLike = "totalLike"
		case description = "description"
		case profilePicture = "profilePicture"
		case totalHaha = "totalHaha"
		case totalThumpsUp = "totalThumpsUp"
		case likeType = "likeType"
		case totalCare = "totalCare"
        case isHidden = "isHidden"
        case parentId = "parentId"
        case isUpdated = "isUpdated"
        case updatedAt = "updatedAt"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		commentCount = try values.decodeIfPresent(Int.self, forKey: .commentCount)
		rating = try values.decodeIfPresent(Double.self, forKey: .rating)
		totalWow = try values.decodeIfPresent(Int.self, forKey: .totalWow)
		lastName = try values.decodeIfPresent(String.self, forKey: .lastName)
		eircaPoints = try values.decodeIfPresent(Int.self, forKey: .eircaPoints)
		firstName = try values.decodeIfPresent(String.self, forKey: .firstName)
		createdAt = try values.decodeIfPresent(String.self, forKey: .createdAt)
        updated = try values.decodeIfPresent(String.self, forKey: .updated)
		uid = try values.decodeIfPresent(String.self, forKey: .uid)
		isLiked = try values.decodeIfPresent(Bool.self, forKey: .isLiked)
		media = try values.decodeIfPresent([CommentMediaModel].self, forKey: .media)
		totalSad = try values.decodeIfPresent(Int.self, forKey: .totalSad)
		_id = try values.decode(String.self, forKey: ._id)
		mention = try values.decodeIfPresent([CommentMentionModel].self, forKey: .mention)
		replies = try values.decodeIfPresent([CommentDataModel].self, forKey: .replies)
		totalAngry = try values.decodeIfPresent(Int.self, forKey: .totalAngry)
		totalLike = try values.decodeIfPresent(Int.self, forKey: .totalLike)
		description = try values.decodeIfPresent(String.self, forKey: .description)
		profilePicture = try values.decodeIfPresent(String.self, forKey: .profilePicture)
		totalHaha = try values.decodeIfPresent(Int.self, forKey: .totalHaha)
		totalThumpsUp = try values.decodeIfPresent(Int.self, forKey: .totalThumpsUp)
		likeType = try values.decodeIfPresent(String.self, forKey: .likeType)
		totalCare = try values.decodeIfPresent(Int.self, forKey: .totalCare)
        isHidden = try values.decodeIfPresent(Bool.self, forKey: .isHidden)
        parentId = try values.decodeIfPresent(String.self, forKey: .parentId)
        isUpdated =  try values.decodeIfPresent(Bool.self, forKey: .isUpdated)
        updatedAt = try values.decodeIfPresent(String.self, forKey: .updatedAt)

    }
    
    init(id: String,userId: String, firstName: String, lastName: String, profilePicture : String , description: String, media: [CommentMediaModel], replies : [CommentDataModel], isCommentPosting: Bool, selctedAssetsToLoad: [(asset: PHAsset, image: UIImage, mediaType: Int , mediaUrl: String)], mention : [CommentMentionModel], updated: String,updatedAt:String="", commentLavel: CommentLevel,isUpdated:Bool=false) {
        self._id = id
        self.firstName = firstName
        self.lastName = lastName
        self.description = description
        self.commentCount = 0
        self.rating = 0
        self.totalWow = 0
        self.eircaPoints = 0
        self.updated = updated
        self.uid = userId
        self.isLiked = false
        self.media = media
        self.totalSad = 0
        self.mention = mention
        self.replies = replies
        self.totalAngry = 0
        self.totalLike = 0
        self.profilePicture = profilePicture
        self.totalHaha = 0
        self.totalThumpsUp = 0
        self.likeType = ""
        self.totalCare = 0
        self.isHidden = false
        self.isPostingComment = isCommentPosting
        self.selctedAssetsToLoad = selctedAssetsToLoad
        self.commentLavel = commentLavel
        self.parentId = ""
        self.isUpdated = false
        self.updated = updated
    }
    
}
