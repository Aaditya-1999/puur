//
//  UserInputKeys.swift
//  Created by Admin on 17/06/2020.
//

import Foundation

// MARK: - Keys
enum Keys {
    static var signupAccessToken: String { return "signupAccessToken" }
    static var accessToken: String { return "accessToken" }
    static var deviceId: String { return "deviceId" }
    static var password: String {return "password"}
    static var userName: String {return "userName"}
    static var firstLaunch: String {return "FirstLaunch"}
}

// MARK: - Api Keys
//=======================
enum ApiKey {
    static var isEmailVerified: String { return "isEmailVerified" }
    static var me: String { return "me" }
    static var success: String { return "success" }
    static var emails: String { return "emails" }
    static var statusCode: String { return "statusCode" }
    static var status: String { return "status" }
    static var CODE: String { return "CODE" }
    static var result: String { return "RESULT" }
    static var data: String {return "data"}
    static var picture: String {return "picture"}
    static var message: String {return "message"}
    static var api_key: String { return "api_key"}
    static var Authorization: String { return "Authorization" }
    static var userId: String { return "userId" }
    static var name: String { return "name" }
    static var first_name: String { return "first_name" }
    static var last_name: String { return "last_name" }
    static var firstName: String { return "firstName" }
    static var lastName: String { return "lastName" }
    static var email: String { return "email" }
    static var password: String { return "password" }
    static var confirmPassword: String { return "confirmPassword" }
    static var gender: String { return "gender" }
    static var phone: String { return "phone" }
    static var dob: String { return "dob" }
    static var address: String { return "address" }
    static var lat: String { return "latitude" }
    static var long: String { return "longitude" }
    static var countryId: String { return "country_id" }
    static var stateId: String { return "state_id" }
    static var cityId: String { return "city_id" }
    static var deviceId: String { return "deviceId" }
    static var deviceToken: String { return "deviceToken" }
    static var voipToken: String { return "voipToken" }
    static var deviceType: String { return "device_type" }
    static var ios: String { return "ios" }
    static var otp: String { return "otp" }
    static var underScoreId: String {return "_id"}
    static var platform: String { return "platform" }
    static var socialLoginType: String {return "socialType"}
    static var token: String { return "accessToken"} //"token" }
    static var refreshToken: String { return "refresh_token" }
    static var code: String { return "code" }
    static var url: String { return "url" }
    static var profile: String {return "profilePicUrl"}
    static var profilePicture: String {return "profilePicture"}
    static var isWelcomed: String {return "isWelcomed"}
    static var isNewUser: String {return "isNewUser"}
    static var images: String {return "images"}
    static var accessToken: String { return "accessToken" }
    static var id: String { return "id"}
    static var childDetails: String { return "childDetails"}
    static var isExistingUser: String {return "isExistingUser"}
    static var facebookId: String { return "facebook_id" }
    static var googleId: String { return "google_id" }
    static var loginType: String {return "loginType"}
    static var type: String {return "type"}
    static var contentType: String { return "Content-Type" }
    static var accept: String { return "Accept" }
    static var fields: String { return "fields" }
    static var birthday: String { return "birthday" }
    static var largePictureType: String { return "picture.type(large)" }
    static var mobileNo: String { return "mobileNo"}
    static var countryCode: String { return "countryCode"}
    static var socialId:String{ return "socialId"}
    static var interestAspects: String { return "interestAspects" }
    static var mobileNumber: String { return "mobileNumber" }
    static var mobileNumberVerificationCode: String { return "mobileNumberVerificationCode" }
    static var isMobileNumberLogin: String { return "isMobileNumberLogin" }
    static var isSMS: String { return "isSMS" }
    static var isShowLastName: String { return "isShowLastName" }
    static var ispushNotification: String { return "ispushNotification" }
    static var puurPals: String { return "puurPals" }
    static var puurPerDay: String { return "puurPerDay" }
    static var meridiem: String { return "meridiem" }
    static var earliestPuurTime: String { return "earliestPuurTime" }
    static var latestPuurTime: String { return "latestPuurTime" }
    static var isSubscription: String { return "isSubscription" }
    static var isPuurIUser: String { return "isPuurIUser" }

    static var emailVerificationCode: String { return "emailVerificationCode" }
    static var video: String { return "video" }
    static var image: String { return "image" }
    static var media: String { return "media" }
    static var title: String { return "title" }
    static var description: String { return "description" }
    static var limit: String { return "limit" }
    static var pageNo: String { return "pageNo" }
    static var currentDate: String { return "currentDate" }
//    static var created_date: String { return "created_date" }
    static var created_date: String { return "createdAt" }
    static var postId: String { return "postId" }    
    static var isLikePost: String { return "isLikePost" }
    static var isFirstPuurScheduled: String { return "isFirstPuurScheduled" }
    static var nexmoJwt: String { return "nexmoJwt" }
    static var nexmoUserId: String { return "nexmoUserId" }
    static var reportCount: String { return "reportCount" }
    static var isMasterClassCompleted: String { return "isMasterClassCompleted" }
    static var isPushNotification: String { return "isPushNotification" }
    static var isBlocked: String { return "isBlocked" }
    static var requestFor: String { return "requestFor" }
    static var isUpcomingTenMinutes: String { return "isUpcomingTenMinutes" }
    static var startTime: String { return "startTime" }
    static var endTime: String { return "endTime" }
    static var palId: String { return "palId" }
    static var selectedDate: String { return "selectedDate" }
    static var state: String { return "state" }
    static var puurId: String { return "puurId" }
    static var palTimeSlots: String { return "palTimeSlots" }
    static var mediaType: String { return "mediaType" }
    static var from: String { return "from" }
    static var to: String { return "to" }
    static var isFreeTrialSubscription: String { return "isFreeTrialSubscription" }    
    static var joinedUsers: String { return "joinedUsers" }
    static var ratingDetails: String { return "rating_details" }
    static var rating: String { return "rating" }
    static var palName: String { return "palName" }
    static var userName: String { return "userName" }
    static var pals: String { return "pals" }
    static var userDetails: String { return "user_details" }
    static var uid: String { return "uid" }
    static var isAdminPost: String { return "isAdminPost" }
    static var totalLike: String { return "totalLike" }
    static var totalThumpsUp: String { return "totalThumpsUp" }
    static var isLike: String { return "isLike" }
    static var isThumpsUp: String { return "isThumpsUp" }
    static var posts: String { return "posts" }
    static var selectedTimeSlot: String { return "selectedTimeSlot" }
    static var palProfilePicture: String {return "palProfilePicture"}
    static var userProfilePicture: String {return "userProfilePicture"}
    static var palAverageRating: String {return "palAverageRating"}
    static var userAverageRating: String {return "userAverageRating"}
    static var isFirstWeek: String { return "isFirstWeek" }
    static var isProfileSetting2Complete: String { return "isProfileSetting2Complete" }
    static var isFirstWeekCase: String { return "isFirstWeekCase" } 
    static var masterclassPuurmap: String { return "masterclassPuurmap" }
    static var masterclassUrl: String { return "masterclassUrl" }
    static var masterclassThumbnailUrl: String { return "masterclassThumbnailUrl" }
    static var puurMapUrl: String { return "puurMapUrl" }
    static var isCalendarSynced: String { return "isCalendarSynced" }
    static var nextHit: String { return "next_hit" }
    static var pageSize: String { return "pageSize" }
//    static var requestList: String { return "requestList" }
    static var requestList: String { return "list" }
    static var pageIndex: String { return "pageIndex" }
    static var isAsapSchedule: String { return "isAsapSchedule" }
    static var isScheduleAsap: String { return "isScheduleAsap" }
    static var repeatValue: String { return "repeat" }
    static var yourPuurPals: String { return "yourPuurPals" }
    static var averageRating: String {return "rating"}   //{ return "averageRating" }
    static var eircaPoints: String { return "eircaPoints" }
    static var isSeniorPal: String { return "isSeniorPal" }
    static var isBlock: String { return "isBlock" }
    static var isMyPosts: String { return "isMyPosts" }
    static var isMobileNumberVerified: String{ return "isMobileNumberVerified" }
    static var aboutMe: String { return "aboutMe" }
    static var parentReason: String { return "parentReason" }
    static var childReason: String { return "childReason" }
    static var selectedMonth: String { return "selectedMonth" }
    static var selectedYear: String { return "selectedYear" }
    static var eventId: String { return "eventId" }
    static var fromEventId: String { return "fromEventId" }
    static var toEventId: String { return "toEventId" }
    static var startDate: String { return "startDate" }
    static var endDate: String { return "endDate" }
    static var repeatPuur: String { return "repeatPuur" }
    static var bookedSlots: String { return "bookedSlots" }
    static var commonSubscriptionEndAt: String  { return "commonSubscriptionEndAt" }
    static var repeatPuurId: String {return "repeatPuurId" }
    static var isAsapPuur: String { return "isAsapPuur" }
    static var mobileNumberSetting: String { return "mobileNumberSetting" }
    static var isMobileNumberVerifiedSetting: String { return "isMobileNumberVerifiedSetting" }
    static var emailSetting: String { return "emailSetting" }
    static var isEmailVerifiedSetting: String { return "isEmailVerifiedSetting" }
    static var isPuurRemindersPushNotification: String { return "isPuurRemindersPushNotification" }
    static var isPuurRemindersEmailNotification: String { return "isPuurRemindersEmailNotification" }
    static var isInvitationsPushNotification: String { return "isInvitationsPushNotification" }
    static var isInvitationsEmailNotification: String { return "isInvitationsEmailNotification" }
    static var isNewsfeedPushNotification: String { return "isNewsfeedPushNotification" }
    static var isNewsfeedEmailNotification: String { return "isNewsfeedEmailNotification" }
    static var isPuurNewsOffersPushNotification: String { return "isPuurNewsOffersPushNotification" }
    static var isPuurNewsOffersEmailNotification: String { return "isPuurNewsOffersEmailNotification" }
    static var isCalendarPuur: String{return "isCalendarPuur"}
    static var notificationId: String{return "notificationId"}
    static var notificationPayload: String{return "notificationPayload"}
    static var totalUnseenNotificationCounter: String{return "totalUnseenNotificationCounter"}
    static var isPofileSetting2Complete: String{return "isProfileSetting2Complete"}
    static var showRecommendedPalsBand: String{return "showRecommendedPalsBand"}
    static var remainToCompletePuurCounter: String{return "remainToCompletePuurCounter"}
    static var totalBookedPuurCounter: String { return "totalBookedPuurCounter" }
    static var selectedOption: String{return "selectedOption"}
    static var timeSlotsDetails:String {return "timeSlotsDetails"}
    static var cancelType:String {return "cancelType"}
    static var SERVER_URL: String{return "SERVER_URL"}
    static var updateType:String {return "updateType"}
    static var isSubscriptionEnded:String {return "isSubscriptionEnded"}
    static var subscriptionEndAtUtcTime: String{return "subscriptionEndAtUtcTime"}
    static var repeatPuurList: String{return "repeatPuurList"}
    static var conflictPuur: String{return "conflictPuur"}
    static var directBook: String{return "directBook"}
    static var authorization: String{return "authorization"}
    static var mentionSearch: String { "search" }
    static var totalPages: String { "totalPages" }
    static var commentId: String { return "commentId" }
    static var isLikeComment: String { return "isLikeComment" }
    static var isHide: String { return "hide" }

}

// MARK: - Api Code
//=======================
enum ApiCode {
    static var success: Int { return 200 } // Success
    //    static var created: Int { return 201 } // Success
    //    static var updated: Int { return 202 } // Success
    static var emailNotVerified: Int { return 431 } // email not verified
    static var phoneNotVerified: Int { return 432 } // phone not verified
    static var unauthorizedRequest: Int { return 206 } // Unauthorized request
    static var headerMissing: Int { return 207 } // Header is missing
    static var phoneNumberAlreadyExist: Int { return 208 } // Phone number alredy exists
    static var requiredParametersMissing: Int { return 418 } // Required Parameter Missing or Invalid
    static var fileUploadFailed: Int { return 421 } // File Upload Failed
    static var pleaseTryAgain: Int { return 500 } // Please try again
    static var tokenExpired: Int { return 419 } // Token expired refresh token needed to be generated
    static var userDeleted: Int { return 410 } // Token expired refresh token needed to be generated
    static var accountBlocked: Int { return 401 } // account blocked by admin
    static var blocked: Int { return 403 } // account blocked by admin
    static var liveStreamOver: Int { return 444 } // account blocked by admin
    static var dataNotFound: Int { return 451 } // Unauthorized request
    static var freeLimitReached: Int { return 509 } // Free trial expire
    static var paymentRequired: Int { return 402 } // Free trial expire
    static var notAcceptable: Int { return 406 } // invalid ios Reciept
    static var socialIdNotExist: Int { return 424 } // invalid ios Reciept
    static var noInternet: Int { return -1009 } // no internet
    static var userNotFound: Int { return 205 } // invalid ios Reciept
    static var logouut: Int { return 438 } // invalid ios Reciept

}

//OK: 200,
//CREATED: 201,
//UPDATED: 202,
//NO_CONTENT: 204,
//BAD_REQUEST: 400,
//UNAUTHORIZED: 401,
//PAYMENY_REQUIRED: 402,
//ACCESS_FORBIDDEN: 403,
//URL_NOT_FOUND: 404,
//METHOD_NOT_ALLOWED: 405,
//UNREGISTERED: 410,
//PAYLOAD_TOO_LARGE: 413,
//CONCURRENT_LIMITED_EXCEEDED: 429,
// TOO_MANY_REQUESTS: 429,
//INTERNAL_SERVER_ERROR: 500,
//BAD_GATEWAY: 502,
//SHUTDOWN: 503
