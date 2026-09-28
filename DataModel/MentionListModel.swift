//
//  MentionListModel.swift
//  Puur
//
//  Created by appinventiv on 06/06/23.
//

import Foundation
import SwiftyJSON

// MARK: - Business
struct MentionModel: Codable {
    var statusCode: Int?
    var data: MentionData?
    var message, type: String?
    
    init(_ json: JSON = JSON()) {
        self.data = MentionData(json[ApiKey.data])
        self.statusCode = json[ApiKey.statusCode].intValue
        self.message = json[ApiKey.message].stringValue
        self.type = json[ApiKey.type].stringValue
    }
}

// MARK: - DataClass
struct MentionData: Codable {
    var list: [MentionList]?
    var limit, nextHit, pageNo: Int?
    
    init(_ json: JSON = JSON()) {
        self.list = json["list"].arrayValue.map{MentionList($0)}
        self.limit = json[ApiKey.limit].intValue
        self.nextHit = json[ApiKey.limit].intValue
        self.pageNo = json[ApiKey.limit].intValue
    }
}

// MARK: - List
struct MentionList: Codable {
    var fullNameLower: String?
    var profilePicture: String?
    var id, fullName: String?

    enum CodingKeys: String, CodingKey {
        case fullNameLower, profilePicture
        case id = "_id"
        case fullName
    }
    
    init(_ json: JSON = JSON()) {
        self.fullNameLower = json["fullNameLower"].stringValue
        self.profilePicture = json["profilePicture"].stringValue
        self.fullName = json["fullName"].stringValue
        self.id = json["_id"].stringValue
    }
    
}


struct MentionListData {
    
    let fullName: String
    let fullNameLower: String
    let profilePicture: String
    let Id: String
    init(){
        self.init(JSON([:]))
    }
    init(_ json: JSON) {
        fullName        = json["fullName"].stringValue
        fullNameLower   = json["fullNameLower"].stringValue
        profilePicture  = json["profilePicture"].stringValue
        Id              = json["_id"].stringValue
    }
    
}
