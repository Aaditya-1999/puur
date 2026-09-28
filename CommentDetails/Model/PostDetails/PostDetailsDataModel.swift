

import Foundation

struct PostDetailsDataModel : Codable {
	let totalCare : Int?
	let totalWow : Int?
	let updatedAt : String?
	let description : String?
	let isActive : Bool?
	let totalThumpsUp : Int?
	let media : [String]?
	let totalHaha : Int?
	let totalLike : Int?
	let isSchedulePost : Bool?
	let isAdminPost : Bool?
	let totalAngry : Int?
	let uid : String?
	let totalSad : Int?
	let isAdminPuurPost : Bool?
	let mention : [String]?
	let _id : String?
	let notificationSent : [String]?
	let createdAt : String?
	let commentCount : Int?

	enum CodingKeys: String, CodingKey {

		case totalCare = "totalCare"
		case totalWow = "totalWow"
		case updatedAt = "updatedAt"
		case description = "description"
		case isActive = "isActive"
		case totalThumpsUp = "totalThumpsUp"
		case media = "media"
		case totalHaha = "totalHaha"
		case totalLike = "totalLike"
		case isSchedulePost = "isSchedulePost"
		case isAdminPost = "isAdminPost"
		case totalAngry = "totalAngry"
		case uid = "uid"
		case totalSad = "totalSad"
		case isAdminPuurPost = "isAdminPuurPost"
		case mention = "mention"
		case _id = "_id"
		case notificationSent = "notificationSent"
		case createdAt = "createdAt"
		case commentCount = "commentCount"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		totalCare = try values.decodeIfPresent(Int.self, forKey: .totalCare)
		totalWow = try values.decodeIfPresent(Int.self, forKey: .totalWow)
		updatedAt = try values.decodeIfPresent(String.self, forKey: .updatedAt)
		description = try values.decodeIfPresent(String.self, forKey: .description)
		isActive = try values.decodeIfPresent(Bool.self, forKey: .isActive)
		totalThumpsUp = try values.decodeIfPresent(Int.self, forKey: .totalThumpsUp)
		media = try values.decodeIfPresent([String].self, forKey: .media)
		totalHaha = try values.decodeIfPresent(Int.self, forKey: .totalHaha)
		totalLike = try values.decodeIfPresent(Int.self, forKey: .totalLike)
		isSchedulePost = try values.decodeIfPresent(Bool.self, forKey: .isSchedulePost)
		isAdminPost = try values.decodeIfPresent(Bool.self, forKey: .isAdminPost)
		totalAngry = try values.decodeIfPresent(Int.self, forKey: .totalAngry)
		uid = try values.decodeIfPresent(String.self, forKey: .uid)
		totalSad = try values.decodeIfPresent(Int.self, forKey: .totalSad)
		isAdminPuurPost = try values.decodeIfPresent(Bool.self, forKey: .isAdminPuurPost)
		mention = try values.decodeIfPresent([String].self, forKey: .mention)
		_id = try values.decodeIfPresent(String.self, forKey: ._id)
		notificationSent = try values.decodeIfPresent([String].self, forKey: .notificationSent)
		createdAt = try values.decodeIfPresent(String.self, forKey: .createdAt)
		commentCount = try values.decodeIfPresent(Int.self, forKey: .commentCount)
	}

}
