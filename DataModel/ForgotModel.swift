//
//  ForgotRequestModel.swift
//  PUUR APP
//
//  Created by Appinventiv on 29/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import Foundation

//MARK:- Login Request Model using encodable protocol
struct ForgotRequestModel: Encodable {
    var email:String = ""
    var mobileNo:String = ""
    var countryCode: String = "+1"
    
    var jsonDictionaryRepresentation: [String: Any] {
        if email.isNumberString {
            return [
                ApiKey.mobileNo : email,
                ApiKey.countryCode: countryCode
            ]
        }
        return [
            ApiKey.email : email
        ]
    }
    
    init(email: String) { // default struct initializer
      self.email = email
    }
    enum CodingKeys: String, CodingKey {
        case email
        case mobileNo
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(email, forKey: .email)
        try container.encode(email, forKey: .mobileNo)
    }
}
