//
//  UserProfileModel.swift
//  Puur
//
//  Created by Admin on 07/01/21.
//

import Foundation
import SwiftyJSON

struct UserProfileModel {
    var firstName : String
    var lastName : String
    var id : String
    var averageRating : String
    var created_date : Date?
    var earliestPuurTime : Date?
    var eircaPoints : Int
    var isSeniorPal : Bool
    var email : String
    var profilePicture : String
    var platform : String
    var isBlock : Bool
    var latestPuurTime : Date?
    var puurPerDay : String
    var isSubscription : Bool
    var puurPals : String
    var mobileNumber : String
    var yourPuurPals: Int
    var aboutMe:String
    var isAlarmPopUp:Bool
    var earliestPuurTime1 : Date?
    var latestPuurTime1 : Date?

    
    init(){
        firstName = ""
        lastName = ""
        id = ""
        averageRating = ""
        created_date = nil
        earliestPuurTime = nil
        eircaPoints = 0
        isSeniorPal = false
        email = ""
        profilePicture = ""
        platform = ""
        isBlock = false
        latestPuurTime = nil
        puurPerDay = ""
        isSubscription = false
        puurPals = ""
        mobileNumber = ""
        yourPuurPals = 0
        aboutMe = ""
        isAlarmPopUp = false
        earliestPuurTime1 = nil
        latestPuurTime1 = nil


    }
    init(_ json: JSON = JSON()) {
        firstName = json[ApiKey.firstName].stringValue
        lastName = json[ApiKey.lastName].stringValue
        id = json[ApiKey.underScoreId].stringValue
        averageRating = json["rating"].stringValue.isEmpty ? "0" : json[ApiKey.averageRating].stringValue
//        averageRating = json[ApiKey.averageRating].stringValue.isEmpty ? "0" : json[ApiKey.averageRating].stringValue
        created_date = CommonFunctions.utcToLocalDate(dateStr: json[ApiKey.created_date].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        earliestPuurTime = CommonFunctions.localDate(dateStr: json[ApiKey.earliestPuurTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        //CommonFunctions.utcToLocalDate(dateStr: json[ApiKey.earliestPuurTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        eircaPoints = json[ApiKey.eircaPoints].intValue
        isSeniorPal = json[ApiKey.isSeniorPal].boolValue
        email = json[ApiKey.email].stringValue
        profilePicture = json[ApiKey.profilePicture].stringValue
        platform = json[ApiKey.platform].stringValue
        isBlock = json[ApiKey.isBlock].boolValue
        latestPuurTime = CommonFunctions.localDate(dateStr: json[ApiKey.latestPuurTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        //CommonFunctions.utcToLocalDate(dateStr: json[ApiKey.latestPuurTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        puurPerDay = json[ApiKey.puurPerDay].stringValue
        isSubscription = json[ApiKey.isSubscription].boolValue
        puurPals = json[ApiKey.puurPals].stringValue
        mobileNumber = json[ApiKey.mobileNumber].stringValue
        yourPuurPals = json[ApiKey.yourPuurPals].intValue
        aboutMe = json[ApiKey.aboutMe].stringValue
        isAlarmPopUp = json["isAlarmPopUp"].boolValue
        earliestPuurTime1 = CommonFunctions.localDate(dateStr: json["earliestPuurTime1"].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        latestPuurTime1 = CommonFunctions.localDate(dateStr: json["latestPuurTime1"].stringValue, format: .yyyyMMddTHHmmssSSSZ)

    }
}

struct SettingModel {
    var emailSetting: String
    var isEmailVerifiedSetting: Bool
    var mobileNumberSetting: String
    var isMobileNumberVerifiedSetting: Bool
    
    init() {
        emailSetting = ""
        isEmailVerifiedSetting = false
        mobileNumberSetting = ""
        isMobileNumberVerifiedSetting = false
    }
    
    init(_ json: JSON = JSON()) {
        emailSetting = json[ApiKey.emailSetting].stringValue
        isEmailVerifiedSetting = json[ApiKey.isEmailVerifiedSetting].boolValue
        mobileNumberSetting = json[ApiKey.mobileNumberSetting].stringValue
        isMobileNumberVerifiedSetting = json[ApiKey.isMobileNumberVerifiedSetting].boolValue
    }
}
