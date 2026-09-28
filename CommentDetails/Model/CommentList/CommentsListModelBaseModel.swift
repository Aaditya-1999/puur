
import Foundation

struct CommentsListModelBaseModel : Codable {
	let data : CommentsListDataModel?
	let type : String?
	let statusCode : Int?
	let message : String?

	enum CodingKeys: String, CodingKey {

		case data = "data"
		case type = "type"
		case statusCode = "statusCode"
		case message = "message"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		data = try values.decodeIfPresent(CommentsListDataModel.self, forKey: .data)
		type = try values.decodeIfPresent(String.self, forKey: .type)
		statusCode = try values.decodeIfPresent(Int.self, forKey: .statusCode)
		message = try values.decodeIfPresent(String.self, forKey: .message)
	}

}
