

import Foundation

struct PostReactionBaseDataModel : Codable {
	let data : PostReactionDataModel?
	let message : String?
	let statusCode : Int?
	let type : String?

	enum CodingKeys: String, CodingKey {

		case data = "data"
		case message = "message"
		case statusCode = "statusCode"
		case type = "type"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		data = try values.decodeIfPresent(PostReactionDataModel.self, forKey: .data)
		message = try values.decodeIfPresent(String.self, forKey: .message)
		statusCode = try values.decodeIfPresent(Int.self, forKey: .statusCode)
		type = try values.decodeIfPresent(String.self, forKey: .type)
	}

}
