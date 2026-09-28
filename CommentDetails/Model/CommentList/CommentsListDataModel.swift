

import Foundation

struct CommentsListDataModel : Codable {
	let limit : Int?
	let list : [CommentDataModel]?
	let nextHit : Int?
	let pageNo : Int?

	enum CodingKeys: String, CodingKey {

		case limit = "limit"
		case list = "list"
		case nextHit = "nextHit"
		case pageNo = "pageNo"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		limit = try values.decodeIfPresent(Int.self, forKey: .limit)
		list = try values.decodeIfPresent([CommentDataModel].self, forKey: .list)
		nextHit = try values.decodeIfPresent(Int.self, forKey: .nextHit)
		pageNo = try values.decodeIfPresent(Int.self, forKey: .pageNo)
	}

}
