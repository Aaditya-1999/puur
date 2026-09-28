

import Foundation

struct PostReactionDataModel : Codable {
	let pageNo : Int?
	let nextHit : Int?
	let list : [PostReactionListModel]?
	let limit : Int?
    let post: Postss?
    let commentPost: CommentModal?

	enum CodingKeys: String, CodingKey {

		case pageNo = "pageNo"
		case nextHit = "nextHit"
		case list = "list"
		case limit = "limit"
        case post = "post"
        case commentPost = "comment"
	}

	init(from decoder: Decoder) throws {
		let values = try decoder.container(keyedBy: CodingKeys.self)
		pageNo = try values.decodeIfPresent(Int.self, forKey: .pageNo)
		nextHit = try values.decodeIfPresent(Int.self, forKey: .nextHit)
		list = try values.decodeIfPresent([PostReactionListModel].self, forKey: .list)
		limit = try values.decodeIfPresent(Int.self, forKey: .limit)
        post = try values.decodeIfPresent(Postss.self, forKey: .post)
        commentPost = try values.decodeIfPresent(CommentModal.self, forKey: .commentPost)
	}

}


struct Postss: Codable {
    let totalHaha: Int
    let isSchedulePost: Bool
    let commentCount: Int
    let isActive: Bool
    let totalWow: Int
    let uid, createdAt, updatedAt, description: String
    let isAdminPost: Bool
    let totalThumpsUp: Int
    let totalLike: Int
    let totalSad, totalCare: Int
    let notificationSent: [String]
    let isAdminPuurPost: Bool
    let id: String
    let totalAngry: Int

    enum CodingKeys: String, CodingKey {
        case totalHaha, isSchedulePost, commentCount, isActive, totalWow, uid, createdAt, updatedAt, description, isAdminPost, totalThumpsUp, totalLike, totalSad, totalCare, notificationSent, isAdminPuurPost
        case id = "_id"
        case totalAngry
    }
}

struct CommentModal: Codable {
    let totalSad: Int
    let updatedAt: String
    let commentCount, totalHaha: Int
    let isPostComment: Bool
    let description: String
    let totalLike, totalWow: Int
    let isUpdated: Bool
    let totalThumpsUp: Int
    let id, createdAt, mainParentID, uid: String
    let totalCare: Int
    let parentIDS: [String]
    let totalAngry: Int
    let parentID: String
    let reportCount: Int
    let isActive: Bool
    let postID, updated: String

    enum CodingKeys: String, CodingKey {
        case totalSad, updatedAt, commentCount, totalHaha, isPostComment, description, totalLike, totalWow, isUpdated, totalThumpsUp
        case id = "_id"
        case createdAt
        case mainParentID = "mainParentId"
        case uid, totalCare
        case parentIDS = "parentIds"
        case totalAngry
        case parentID = "parentId"
        case reportCount, isActive
        case postID = "postId"
        case updated
    }
}
