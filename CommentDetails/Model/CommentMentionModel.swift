
import Foundation

struct CommentMentionModel : Codable {
	let userId : String?
	let name : String?

	enum CodingKeys: String, CodingKey {

		case userId = "userId"
		case name = "name"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		userId = try values.decodeIfPresent(String.self, forKey: .userId)
		name = try values.decodeIfPresent(String.self, forKey: .name)
	}
    
    init(userId : String, name : String) {
        self.userId = userId
        self.name = name
    }

}
