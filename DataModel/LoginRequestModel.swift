//
//  LoginRequestModel.swift
//  Created by Admin on 14/03/20.
//

import Foundation

//MARK:- Login Request Model using encodable protocol
struct LoginRequestModel: Encodable {
    var email:String = ""
    var mobileNo:String = ""
    var password:String = ""
    var deviceId: String = DeviceDetail.deviceId
    var deviceToken: String = DeviceDetail.deviceToken
    var voipToken:String = DeviceDetail.voipToken
    
    var jsonDictionaryRepresentation: [String: Any] {
        return [
            ApiKey.email : email,
            ApiKey.password : password,
            ApiKey.deviceId : deviceId,
            ApiKey.deviceToken : deviceToken,
            ApiKey.voipToken : voipToken
        ]
    }
    
    init(email: String, password: String) { // default struct initializer
      self.email = email
      self.password = password
    }
    enum CodingKeys: String, CodingKey {
        case email
        case password
        case deviceId
        case deviceToken
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(email, forKey: .email)
        try container.encode(password, forKey: .password)
        try container.encode(deviceId, forKey: .deviceId)
        try container.encode(deviceToken, forKey: .deviceToken)
    }
}
