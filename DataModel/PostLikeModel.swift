//
//  PostLikeModel.swift
//  Puur
//
//  Created by Rhytam Gulati on 30/11/20.
//

import Foundation

class PostLikeModel:Codable{
    var data:PostLikeModelData?
    var statusCode:Int?
    var msg:String?
}
class PostLikeModelData:Codable{
    var _id:String?
    var totalLike:Int?
    var totalThumpsUp:Int?
    var isLike:Bool?
    var isThumpsUp:Bool?
}

