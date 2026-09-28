//
//  UserModel.swift
//  NowCrowdApp
//
//  Created by Sankalp Kalra on 15/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//
import Foundation
import SwiftyJSON

// MARK:- User Model
//====================
struct UserModel {
    
    static var main:UserModel {
        get{
            return UserModel(AppUserDefaults.value(forKey: .fullUserProfile))
        }
        set{
            newValue.saveToUserDefaults()
        }
    }
    var firstName: String
    var mobileNumber: String
    var email:String
    var lastName:String
    var profilepic: String
    var gender: Int
    var interestAspects: [Int]
    var token: String
    var isWelcomed: Bool
    var isBlocked: Bool
    var isNewUser: Bool
    var uid: String
    var isEmailVerified: Bool
    var isFirstPuurScheduled: Bool
    var nexmoJwt: String
    var nexmoUserId: String
    var reportCount: Int
    
    var isMasterClassCompleted: Bool
    
    
    var isPushNotification: Bool
    var createdDate: String
    var isSubscription: Bool
    var isCommunityCompleted:Bool
    
    
    var isProfileSetting2Complete: Bool
    
    
    var puurPerDay: Int
    var timeSelection: Int
    var earliestTime: String
    var latestTime: String
    var earliestTime1: String
    var latestTime1: String
    var isCalendarSynced: Bool
    var isMobileNumberVerified: Bool
    var eircaPoints: Int
    var aboutMe: String
    var mobileNumberSetting: String
    var isMobileNumberVerifiedSetting: Bool
    var yourPuurPals: Int
    var averageRating: String
    var isPuurRemindersPushNotification: Bool
    var isPuurRemindersEmailNotification: Bool
    var isInvitationsPushNotification: Bool
    var isInvitationsEmailNotification: Bool
    var isNewsfeedPushNotification: Bool
    var isNewsfeedEmailNotification: Bool
    var isPuurNewsOffersPushNotification: Bool
    var isPuurNewsOffersEmailNotification: Bool
    var remainToCompletePuurCounter: Int
    var remainToBookPuurCounter: Int
    var totalBookedPuurCounter: Int
    var subscriptionEndDate:String
    var isFreeTrialSubscription:Bool
    var masterclassThumbnailUrl:String
    var masterclassUrl:String
    var isUnreadMessage:Bool
    var isAlarmPopUp:Bool
    var isFirstWeek: Bool {
        let days = dateValue(for: createdDate).daysFrom(Date())
        return days < -7
    }
    var is14DayTrialCompleted: Bool {
        let days = dateValue(for: createdDate).daysFrom(Date())
        return days < -7
    }
    
    var hasPurchasedSubscription:Bool{
        return (!isFreeTrialSubscription && isSubscription)
    }
    
    var dictValue : JSONDictionary {
        return [ApiKey.firstName:firstName,
                ApiKey.mobileNumber:mobileNumber,
                ApiKey.email:email,
                ApiKey.lastName:lastName,
                ApiKey.interestAspects: interestAspects,
                ApiKey.profilePicture: profilepic,
                ApiKey.gender: gender,
                ApiKey.token: token,
                ApiKey.isWelcomed: isWelcomed,
                ApiKey.isNewUser: isNewUser,
                ApiKey.underScoreId: uid,
                ApiKey.isEmailVerified: isEmailVerified,
                ApiKey.isFirstPuurScheduled: isFirstPuurScheduled,
                ApiKey.nexmoJwt: nexmoJwt,
                ApiKey.nexmoUserId: nexmoUserId,
                ApiKey.reportCount: reportCount,
                ApiKey.isMasterClassCompleted: isMasterClassCompleted,
                ApiKey.isPushNotification: isPushNotification,
                ApiKey.isBlocked: isBlocked,
                ApiKey.created_date: createdDate,
                ApiKey.isSubscription: isSubscription,
                ApiKey.isProfileSetting2Complete: isProfileSetting2Complete,
                ApiKey.puurPerDay: puurPerDay,
                ApiKey.meridiem: timeSelection,
                ApiKey.earliestPuurTime: earliestTime,
                ApiKey.latestPuurTime: latestTime,
                ApiKey.isCalendarSynced: isCalendarSynced,
                ApiKey.isMobileNumberVerified: isMobileNumberVerified,
                ApiKey.eircaPoints: eircaPoints,
                ApiKey.aboutMe: aboutMe,
                ApiKey.mobileNumberSetting: mobileNumberSetting,
                ApiKey.isMobileNumberVerifiedSetting: isMobileNumberVerifiedSetting,
                ApiKey.averageRating: averageRating,
                ApiKey.yourPuurPals: yourPuurPals,
                ApiKey.isPuurRemindersPushNotification: isPuurRemindersPushNotification,
                ApiKey.isPuurRemindersEmailNotification: isPuurRemindersEmailNotification,
                ApiKey.isInvitationsPushNotification: isInvitationsPushNotification,
                ApiKey.isInvitationsEmailNotification: isInvitationsEmailNotification,
                ApiKey.isNewsfeedPushNotification: isNewsfeedPushNotification,
                ApiKey.isNewsfeedEmailNotification: isNewsfeedEmailNotification,
                ApiKey.isPuurNewsOffersPushNotification: isPuurNewsOffersPushNotification,
                ApiKey.isPuurNewsOffersEmailNotification: isPuurNewsOffersEmailNotification,
                ApiKey.remainToCompletePuurCounter: remainToCompletePuurCounter,
                ApiKey.totalBookedPuurCounter: totalBookedPuurCounter,
                ApiKey.subscriptionEndAtUtcTime: subscriptionEndDate,
                "isCommunityCompleted":isCommunityCompleted,
                "remainToBookPuurCounter":remainToBookPuurCounter,
                ApiKey.isFreeTrialSubscription: isFreeTrialSubscription,
                "masterclassThumbnailUrl":masterclassThumbnailUrl,
                "masterclassUrl":masterclassUrl,
                "isAlarmPopUp" : isAlarmPopUp,
                "earliestTime1": earliestTime1,
                "latestTime1": latestTime1,
                "isUnreadMessage":isUnreadMessage

        ]
    }
    
    init() {
        self.init(JSON([:]))
    }
    
    init (_ json: JSON = JSON()) {
        firstName = json[ApiKey.firstName].stringValue
        mobileNumber = json[ApiKey.mobileNumber].stringValue
        email = json[ApiKey.email].stringValue
        lastName = json[ApiKey.lastName].stringValue
        profilepic = json[ApiKey.profilePicture].stringValue
        gender = json[ApiKey.gender].intValue
        interestAspects = json[ApiKey.interestAspects].arrayValue.map({ $0.intValue })
        token = json[ApiKey.token].stringValue
        isWelcomed = json[ApiKey.isWelcomed].boolValue
        isNewUser = json[ApiKey.isNewUser].boolValue
        uid = json[ApiKey.underScoreId].stringValue
        isBlocked = json[ApiKey.isBlocked].boolValue
        isEmailVerified = json[ApiKey.isEmailVerified].boolValue
        isFirstPuurScheduled = json[ApiKey.isFirstPuurScheduled].boolValue
        nexmoJwt = json[ApiKey.nexmoJwt].stringValue
        nexmoUserId = json[ApiKey.nexmoUserId].stringValue
        reportCount = json[ApiKey.reportCount].intValue
        isMasterClassCompleted = json[ApiKey.isMasterClassCompleted].boolValue
        isPushNotification = json[ApiKey.isPushNotification].boolValue
        createdDate = json[ApiKey.created_date].stringValue
        isSubscription = json[ApiKey.isSubscription].boolValue
        isProfileSetting2Complete = json[ApiKey.isProfileSetting2Complete].boolValue
        puurPerDay = json[ApiKey.puurPerDay].intValue
        timeSelection = json[ApiKey.meridiem].intValue
        earliestTime = json[ApiKey.earliestPuurTime].stringValue
        latestTime = json[ApiKey.latestPuurTime].stringValue
        isCalendarSynced = json[ApiKey.isCalendarSynced].boolValue
        isMobileNumberVerified = json[ApiKey.isMobileNumberVerified].boolValue
        eircaPoints = json[ApiKey.eircaPoints].intValue
        aboutMe = json[ApiKey.aboutMe].stringValue
        mobileNumberSetting = json[ApiKey.mobileNumberSetting].stringValue
        isMobileNumberVerifiedSetting = json[ApiKey.isMobileNumberVerifiedSetting].boolValue
        averageRating = json[ApiKey.averageRating].stringValue
        yourPuurPals = json[ApiKey.yourPuurPals].intValue
        isPuurRemindersPushNotification = json[ApiKey.isPuurRemindersPushNotification].boolValue
        isPuurRemindersEmailNotification = json[ApiKey.isPuurRemindersEmailNotification].boolValue
        isInvitationsPushNotification = json[ApiKey.isInvitationsPushNotification].boolValue
        isInvitationsEmailNotification = json[ApiKey.isInvitationsEmailNotification].boolValue
        isNewsfeedPushNotification = json[ApiKey.isNewsfeedPushNotification].boolValue
        isNewsfeedEmailNotification = json[ApiKey.isNewsfeedEmailNotification].boolValue
        isPuurNewsOffersPushNotification = json[ApiKey.isPuurNewsOffersPushNotification].boolValue
        isPuurNewsOffersEmailNotification = json[ApiKey.isPuurNewsOffersEmailNotification].boolValue
        remainToCompletePuurCounter = json[ApiKey.remainToCompletePuurCounter].intValue
        totalBookedPuurCounter = json[ApiKey.totalBookedPuurCounter].intValue
        isFreeTrialSubscription = json[ApiKey.isFreeTrialSubscription].boolValue
        if !json[ApiKey.SERVER_URL].stringValue.isEmpty {
            AppUserDefaults.save(value: json[ApiKey.SERVER_URL].stringValue, forKey: .deepLinkUrl)
        }
        subscriptionEndDate = json[ApiKey.subscriptionEndAtUtcTime].stringValue
        isCommunityCompleted = json["isCommunityCompleted"].boolValue
        remainToBookPuurCounter = json["remainToBookPuurCounter"].intValue
        masterclassThumbnailUrl = json["masterclassThumbnailUrl"].stringValue
        masterclassUrl = json["masterclassUrl"].stringValue
        isAlarmPopUp = json["isAlarmPopUp"].boolValue
        latestTime1 = json["latestTime1"].stringValue
        earliestTime1 = json["earliestTime1"].stringValue
        isUnreadMessage = json["isUnreadMessage"].boolValue
    }
    
    func saveToUserDefaults() {
        AppUserDefaults.save(value: dictValue, forKey: .fullUserProfile)
    }
    
    static func getUserArray(_ json: JSON) -> [UserModel] {
        return json.arrayValue.map{UserModel($0)}
    }
    func dateValue(for string: String) -> Date {
        CommonFunctions.utcToLocalDate(dateStr: string, format: .yyyyMMddTHHmmssSSSZ) ?? Date()
    }
}
