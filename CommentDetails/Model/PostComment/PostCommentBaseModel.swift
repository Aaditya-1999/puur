

import Foundation

struct PostCommentBaseModel : Codable {
	let statusCode : Int?
	let type : String?
	let data : CommentsListDataModel?
	let message : String?

	enum CodingKeys: String, CodingKey {

		case statusCode = "statusCode"
		case type = "type"
		case data = "data"
		case message = "message"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		statusCode = try values.decodeIfPresent(Int.self, forKey: .statusCode)
		type = try values.decodeIfPresent(String.self, forKey: .type)
		data = try values.decodeIfPresent(CommentsListDataModel.self, forKey: .data)
		message = try values.decodeIfPresent(String.self, forKey: .message)
	}

}
