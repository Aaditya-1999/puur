

import Foundation

struct CommentPostBaseModel : Codable {
	let statusCode : Int?
	let type : String?
	let message : String?
	let data : CommentDataModel?

	enum CodingKeys: String, CodingKey {

		case statusCode = "statusCode"
		case type = "type"
		case message = "message"
		case data = "data"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		statusCode = try values.decodeIfPresent(Int.self, forKey: .statusCode)
		type = try values.decodeIfPresent(String.self, forKey: .type)
		message = try values.decodeIfPresent(String.self, forKey: .message)
		data = try values.decodeIfPresent(CommentDataModel.self, forKey: .data)
	}

}
