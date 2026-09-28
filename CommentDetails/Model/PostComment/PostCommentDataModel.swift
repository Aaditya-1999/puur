

import Foundation

struct PostCommentDataModel : Codable {
    
	let totalAngry : Int?
	let media : [CommentMediaModel]?
	let _id : String?
	let mention : [CommentMentionModel]?
	let commentCount : Int?
	let parentId : String?
	let description : String?
	let totalCare : Int?
	let isActive : Bool?
	let uid : String?
	let totalWow : Int?
	let createdAt : String?
	let isPostComment : Bool?
	let updatedAt : String?
	let totalLike : Int?
	let totalSad : Int?
	let totalHaha : Int?
	let totalThumpsUp : Int?

	enum CodingKeys: String, CodingKey {

		case totalAngry = "totalAngry"
		case media = "media"
		case _id = "_id"
		case mention = "mention"
		case commentCount = "commentCount"
		case parentId = "parentId"
		case description = "description"
		case totalCare = "totalCare"
		case isActive = "isActive"
		case uid = "uid"
		case totalWow = "totalWow"
		case createdAt = "createdAt"
		case isPostComment = "isPostComment"
		case updatedAt = "updatedAt"
		case totalLike = "totalLike"
		case totalSad = "totalSad"
		case totalHaha = "totalHaha"
		case totalThumpsUp = "totalThumpsUp"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		totalAngry = try values.decodeIfPresent(Int.self, forKey: .totalAngry)
		media = try values.decodeIfPresent([CommentMediaModel].self, forKey: .media)
		_id = try values.decodeIfPresent(String.self, forKey: ._id)
		mention = try values.decodeIfPresent([CommentMentionModel].self, forKey: .mention)
		commentCount = try values.decodeIfPresent(Int.self, forKey: .commentCount)
		parentId = try values.decodeIfPresent(String.self, forKey: .parentId)
		description = try values.decodeIfPresent(String.self, forKey: .description)
		totalCare = try values.decodeIfPresent(Int.self, forKey: .totalCare)
		isActive = try values.decodeIfPresent(Bool.self, forKey: .isActive)
		uid = try values.decodeIfPresent(String.self, forKey: .uid)
		totalWow = try values.decodeIfPresent(Int.self, forKey: .totalWow)
		createdAt = try values.decodeIfPresent(String.self, forKey: .createdAt)
		isPostComment = try values.decodeIfPresent(Bool.self, forKey: .isPostComment)
		updatedAt = try values.decodeIfPresent(String.self, forKey: .updatedAt)
		totalLike = try values.decodeIfPresent(Int.self, forKey: .totalLike)
		totalSad = try values.decodeIfPresent(Int.self, forKey: .totalSad)
		totalHaha = try values.decodeIfPresent(Int.self, forKey: .totalHaha)
		totalThumpsUp = try values.decodeIfPresent(Int.self, forKey: .totalThumpsUp)
	}

}
