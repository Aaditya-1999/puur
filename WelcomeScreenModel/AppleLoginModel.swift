//
//  AppleUserModel.swift
//  WomensCommunityApp
//
//  Created by Appinventiv on 19/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import Foundation
// MARK: - Model class to store the apple user information...
//=======================
struct AppleLoginModel {
    var dictionary : [String:Any]!
    var id = ""
    var email = ""
    var first_name = ""
    var last_name = ""
    
    init(withDictionary dict: [String:Any]) {
        
        self.id = "\(dict[ApiKey.id] ?? "")"
        self.first_name = "\(dict[ApiKey.first_name] ?? "")"
        self.email = "\(dict[ApiKey.email] ?? "")"
        self.last_name = "\(dict[ApiKey.last_name] ?? "")"
        
    }
    
}
