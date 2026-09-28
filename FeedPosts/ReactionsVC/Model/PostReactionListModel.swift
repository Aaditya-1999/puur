
import Foundation

struct PostReactionListModel : Codable {
	let eircaPoints : Int?
	let lastName : String?
	let subscriptionEndAtLocalTime : String?
	let isSubscription : Bool?
	let profilePicture : String?
	let rating : Double?
	let isInvited : Bool?
	let createdAt : String?
	let subscriptionEndAtUtcTime : String?
	let type : String?
	let firstName : String?
	let isFreeTrialSubscription : Bool?
	let _id : String?
	let isMe : Bool?
	let palCount : Int?
	let totalPuurToDate : Int?
	let isPuurPal : Bool?
	let uid : String

	enum CodingKeys: String, CodingKey {

		case eircaPoints = "eircaPoints"
		case lastName = "lastName"
		case subscriptionEndAtLocalTime = "subscriptionEndAtLocalTime"
		case isSubscription = "isSubscription"
		case profilePicture = "profilePicture"
		case rating = "rating"
		case isInvited = "isInvited"
		case createdAt = "createdAt"
		case subscriptionEndAtUtcTime = "subscriptionEndAtUtcTime"
		case type = "type"
		case firstName = "firstName"
		case isFreeTrialSubscription = "isFreeTrialSubscription"
		case _id = "_id"
		case isMe = "isMe"
		case palCount = "palCount"
		case totalPuurToDate = "totalPuurToDate"
		case isPuurPal = "isPuurPal"
		case uid = "uid"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		eircaPoints = try values.decodeIfPresent(Int.self, forKey: .eircaPoints)
		lastName = try values.decodeIfPresent(String.self, forKey: .lastName)
		subscriptionEndAtLocalTime = try values.decodeIfPresent(String.self, forKey: .subscriptionEndAtLocalTime)
		isSubscription = try values.decodeIfPresent(Bool.self, forKey: .isSubscription)
		profilePicture = try values.decodeIfPresent(String.self, forKey: .profilePicture)
		rating = try values.decodeIfPresent(Double.self, forKey: .rating)
		isInvited = try values.decodeIfPresent(Bool.self, forKey: .isInvited)
		createdAt = try values.decodeIfPresent(String.self, forKey: .createdAt)
		subscriptionEndAtUtcTime = try values.decodeIfPresent(String.self, forKey: .subscriptionEndAtUtcTime)
		type = try values.decodeIfPresent(String.self, forKey: .type)
		firstName = try values.decodeIfPresent(String.self, forKey: .firstName)
		isFreeTrialSubscription = try values.decodeIfPresent(Bool.self, forKey: .isFreeTrialSubscription)
		_id = try values.decodeIfPresent(String.self, forKey: ._id)
		isMe = try values.decodeIfPresent(Bool.self, forKey: .isMe)
		palCount = try values.decodeIfPresent(Int.self, forKey: .palCount)
		totalPuurToDate = try values.decodeIfPresent(Int.self, forKey: .totalPuurToDate)
		isPuurPal = try values.decodeIfPresent(Bool.self, forKey: .isPuurPal)
		uid = try values.decode(String.self, forKey: .uid)
	}

}
