

import Foundation

struct CommentMediaModel : Codable {
	let url : String?
	let mediaType : String?
	var thumb : String?

	enum CodingKeys: String, CodingKey {

		case url = "url"
		case mediaType = "mediaType"
		case thumb = "thumb"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		url = try values.decodeIfPresent(String.self, forKey: .url)
		mediaType = try values.decodeIfPresent(String.self, forKey: .mediaType)
		thumb = try values.decodeIfPresent(String.self, forKey: .thumb)
	}

    init(url : String, mediaType: String, thumb: String) {
        self.url = url
        self.mediaType = mediaType
        self.thumb = thumb
    }
    
}
