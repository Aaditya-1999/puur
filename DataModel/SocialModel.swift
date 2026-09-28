//
//  SocialModel.swift
//  PUUR APP
//
//  Created by Appinventiv on 27/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import Foundation
enum SocialLoginType {
    case fb
    case google
    case apple
}
//MARK:- Login Request Model using encodable protocol
struct SocialRequestModel: Encodable {
    var socialId:String = ""
    var socialLoginType:String = ""
    var email:String = ""
    var firstName:String = ""
    var lastName:String = ""
    var profilePicture:String = ""
    var gender:Int = 0
    var deviceId: String = DeviceDetail.deviceId
    var deviceToken: String = DeviceDetail.deviceToken
    var voipToken : String = ""
    
    var jsonDictionaryRepresentation: [String: Any] {
        return [
            ApiKey.socialId : socialId,
            ApiKey.socialLoginType : socialLoginType,
            ApiKey.deviceId : deviceId,
            ApiKey.email : email,
            ApiKey.firstName : firstName,
            ApiKey.lastName : lastName,
            ApiKey.gender : gender,
            ApiKey.deviceToken : deviceToken,
            ApiKey.voipToken : DeviceDetail.voipToken,
            ApiKey.profilePicture : profilePicture,
        ]
    }
    
    init(socialId: String, socialLoginType: SocialLoginType,email:String,firstName:String,lastName:String,profilePicture:String,gender:Int) { // default struct initializer
        self.socialId = socialId
        self.email = email
        self.firstName = firstName
        self.lastName = lastName
        self.profilePicture = profilePicture
        self.gender = gender
        switch socialLoginType {
        case .fb:
            self.socialLoginType = LocalizedString.facebook.localized
            //"fb"
            break
        case .google:
            self.socialLoginType = LocalizedString.google.localized
            //"google"
        default:
            self.socialLoginType = LocalizedString.apple.localized
            //"apple"
        }
    }
    enum CodingKeys: String, CodingKey {
        case socialId
        case socialLoginType
        case deviceId
        case deviceToken
        case email
        case firstName
        case lastName
        case gender
        case voipToken
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(socialId, forKey: .socialId)
        try container.encode(socialLoginType, forKey: .socialLoginType)
        try container.encode(deviceId, forKey: .deviceId)
        try container.encode(deviceToken, forKey: .deviceToken)
        try container.encode(email, forKey: .email)
        try container.encode(firstName, forKey: .firstName)
        try container.encode(lastName, forKey: .lastName)
        try container.encode(gender, forKey: .gender)
        try container.encode(voipToken, forKey: .voipToken)
    }
}
