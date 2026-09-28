//
//  LoginResponseModel.swift
//  MVVM tutorial
//
//  Created by Admin on 14/03/20.
//  Copyright © 2020 Hemant Soni. All rights reserved.
//

import Foundation


class BasicResponseModel:Codable{
    var statusCode:Int?
    var message:String?    
}
//MARK:- Login Response Model Using decodable protocol
struct LoginResponseModel: Decodable {
    var id: String = ""
    var fullName: String = ""
    
    enum CodingKeys: String, CodingKey {
        case id = "_id"
        case fullName
    }
    
    init(fullName: String, id: String) { // default struct initializer
      self.fullName = fullName
      self.id = id
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self) // defining our (keyed) container
        let fullName: String = try container.decode(String.self, forKey: .fullName) // extracting the data
        let id: String = try container.decode(String.self, forKey: .id) // extracting the data
        self.init(fullName: fullName, id: id) // initializing our struct
    }
    
}
