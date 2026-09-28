//
//  Webservice+EndPoints.swift
//  Created by Admin on 17/06/2020.
//

import Foundation

//MARK:- API URLs
//==============
var baseUrl: String {
    switch environment {
    case .qa:
        return "https://puurapiqa.appskeeper.in/api/v1/"
    case .dev:
        return "https://puurapidev.appskeeper.in/api/v1/"
    case .staging:
        return "https://puurapistg.appskeeper.in/api/v1/"
    case .production:
        return "https://apis.puur.com/api/v1/"
    }
}

var socketBaseURL : String{
    switch environment{
    case .qa:
        return "https://puurapiqa.appskeeper.in"
    
    case .dev:
        return "https://socketpuurdev.appskeeper.in/"
        
    case .staging:
        return "https://socketpuurstg.appskeeper.in/"
    
    case .production:
        return "https://socket.puur.com"
        //"https://apis.puur.com"
    }
}

var firebasePlistFile : String{
    switch environment {
    case .qa,.staging:
        return Bundle.main.path(forResource: "GoogleService-Info-stg", ofType: "plist")!
//        return Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist")!
    case .production:
            return Bundle.main.path(forResource: "GoogleService-Info", ofType: "plist")!
    case .dev:
        return Bundle.main.path(forResource: "GoogleService-Info-dev", ofType: "plist")!
   
    }
}

enum ChannelUrl: String {
    case facebook = "https://www.facebook.com/"
    case twitter = "https://www.twitter.com/"
    case youtube = "https://www.youtube.com/"
}

enum Environment {
    case qa
    case dev
    case staging
    case production
}


var appStoreURL = "https://apps.apple.com/app/id"
var environment: Environment = .dev

//MARK:- APIs ENDPOINTS
//=====================
extension WebServices {
    
    enum EndPoint: String {
        
        ///Onboarding APIs
        case signup                 =   "user"
        case verifyOtp              =   "user/verify-mobile"
        case sendEmailOTP           =   "user/resend-email-otp"
        case resendOtp              =   "user/resend-mobile-otp"
        case verifyEmailOTP         =   "user/verify-email"
        case login                  =   "user/login"
        case logout                 =   "user/logout"
        case forgotPassword         =   "user/forgot-password"
        case getMasterClass         =   "master-class"
        case socialLogin            =   "user/social-login"
        case setEmailFromSetting    =   "user/email"
        case forceUpdateAPI         =   "user/latest-version"
        case setFirebaseCustomToken =   "user/refreshFirebaseCustomToken"
        
        
        case verifyUserMobileNumberFromSetting = "user/mobile"
        case verifyUserEmailFromSetting = "user/verify-set-email"
        case setMobileNumberFromSetting = "user/verify-set-mobile"
        case getUnseenNotificationcount = "user/setting"
        case getNotificationList        = "user/notification"
        
        
        
        case reportUser             =   "user/report"
        case reportPost             =   "post/report"
        case post                   =   "post"
        case likePost               =   "post/like"
        case setDailyPuurPostSeen   =   "post/daily"
        case getMaleFemalePal       =   "puur"
        case usersSlots             =   "pals"
        case purchaseSubscription   =   "user/purchase-subscription"
        case scheduleAsap           =   "scheduleAsap"
        case matchesPals            =   "matchesPals"
        case asapMatch              =   "asapMatch"
        
        case sendPuurInvite         =   "puur/invite"
        case sendMultiplePuurInvite =   "puur/multi-invite"
        case getCalDots             =   "puur/date-wise"
        case allSlots               =   "puur/upcoming"
        case prevSlots              =   "puur/completed"
        case updateEvent            =   "puur/eventId"
        case updatePuurTime         =   "puur-time"
        
        case submitRating           =   "puur/rate"
        
        case listPUUR               =   "puur/list"
        case callState              =   "puur/call-state"
        case chatCallStatus         =   "puur/update-call-status"
        
        case channel                =   "agora-call-token"
        case acceptCall             =   "puur/accept-call"
        case callingEventData       =   "puur/calling-event-data"
        case postNotification       =   "user/send-notification"
        case syncCanceledPuurFromCalendar   = "puur/syncCanceledPuurFromCalendar"
        
        case refreshNexmoDetails            = "user/refreshNexmoDetails"
        case palSlots                       = "pal/palTimeSlots"
        
        case getPalforFirstWeek             = "pal"
        case syncCalendar                   = "pal/syncCalendar"
        case getConflictDetails             = "pal/getConflictPuurDetails"
        case calendarDataOnHome             = "pal/stream-calender-puur"
        case newPUUR                        = "puur/new-puur"
        case shuffledEmotion                = "puur/shuffled"
        case comment                        = "comment"
        case likeComment                    = "comment/like"
        case mentionUser                    = "user/search"
        case postReaction                   = "post/reaction"
        case commentReaction                = "comment/reaction"
        case reportComment                  = "comment/report"
        case hideComment                    = "hide-comment"
        case subComment                     = "comment/sub"
        case mentionedPost                  = "mentions"
        case endViop                        = "end"
        case blockUser                      = "user/block"
        case puurCalendarSync               = "puur/calender"
        
        case recommendation                 = "user/recommendation"
        case getPuurIUsers                  = "user/puur-i"
        case puurINow                       = "puur-i-now"
        case removeSession                  = "user/remove-sessions"
        
        
        
        var path: String {
            return baseUrl + self.rawValue
        }
    }
}


//MARK:- NOTIFICATIONS TYPES
//==========================
enum NotificationTypes : String {
    case none                   = "none"
    case chat                   = "chat"
    case missed                 = "MissedCall"
    case audio                  = "Audio"
    case video                  = "Video"
    case rejected               = "Rejected"
    case calling                = "calling"
    case adminPush              = "adminpush"
}

enum AddType : String {
    case specilities                    = "on_speciality_list"
    case favourites                     = "favourites"
    case groupChat                      = "groupChat"
    case meeting                        = "on_meeting_list"
    case audioCall                      = "on_audio_call"
    case onCall                         = "on_oncall_list"
    case none                           = "none"
}

struct  UserInputKey {
    static let response                                 = "response"
    static let code                                     = "code"
    static let msg                                      = "msg"
    static let total                                    = "total"
    static let data                                     = "data"
    static let page                                     = "page"
    static let appVersion                               = "appVersion"
    static let id                                       = "_id"
    static let Id                                       = "id"
    static let accessToken                              = "accessToken"
    static let userId                                   = "userId"
    static let firstName                                = "first_name"
    static let lastName                                 = "last_name"
    static let bio                                      = "bio"
    static let profileImage                             = "profileImage"
    static let status                                   = "status"
    static let curStatus                                = "cur_status"
    static let userType                                 = "userType"
    static let email                                    = "email"
    static let countryCode                              = "country_code"
    static let phone                                    = "phone"
    static let hospitalId                               = "hospitalId"
    static let hospitalName                             = "hospital_name"
    static let deviceToken                              = "deviceToken"
    static let deviceTokenVOIP                          = "deviceTokenVOIP"
    static let deviceType                               = "deviceType"
    static let deviceId                                 = "deviceId"
    static let isFavorite                               = "IsFavorite"
    static let isFutureDoc                              = "isFutureDoc"
    static let isOnlineDoc                              = "isOnlineDoc"
    static let lastSeen                                 = "lastSeen"
    static let jobTitleName                             = "jobtitle_name"
    static let createAt                                 = "createAt"
    static let createdAt                                = "createdAt"
    static let specialityId                             = "specialityId"
    static let subspecialityId                          = "subspecialityId"
    static let subSpecialityId                          = "subSpecialityId"
    static let specialitydetail                         = "specialitydetail"
    static let subSpecialityName                        = "sub_speciality_name"
    static let isPhonePrivate                           = "is_phone_private"
    static let isEmailPrivate                           = "is_email_private"
    static let name                                     = "name"
    static let specialityImage                          = "specialityImage"
    static let countryCodeFir                           = "countryCode"
    static let phnNoFir                                 = "phnNo"
    static let userImageFir                             = "userImage"
    static let firstNameFir                             = "firstName"
    static let lastNameFir                              = "lastName"
    static let isActive                                 = "isActive"
    static let count                                    = "count"
    static let meetingTitle                             = "meetingTitle"
    static let description                              = "description"
    static let venue                                    = "venue"
    static let unixMeetingDate                          = "unixMeetingDate"
    static let unixEndTime                              = "unixEndTime"
    static let unixStartTime                            = "unixStartTime"
    static let meetingCoordinators                      = "meetingCoordinators"
    static let jobTitleId                               = "jobTitleId"
    static let otp                                      = "OTP"
    static let otpToken                                 = "OTPToken"
    static let isBlocked                                = "isBlocked"
    static let image                                    = "image"
    static let noOfSubspeciality                        = "no_of_subspeciality"
    static let noOfUsers                                = "no_of_users"
    static let subspecialityList                        = "subspecialityList"
    static let callStartTime                            = "callStartTime"
    static let duration                                 = "duration"
    static let isCallerDeleted                          = "isCallerDeleted"
    static let callType                                 = "callType"
    static let isRecieverDeleted                        = "isRecieverDeleted"
    static let callStatus                               = "callStatus"
    static let recieverDetail                           = "recieverDetail"
    static let callerDetail                             = "callerDetail"
    static let source                                   = "_source"
    static let type                                     = "_type"
    static let title                                    = "title"
    static let adsCode                                  = "adsCode"
    static let attachedMedia                            = "attached_media"
    static let exrUrlLink                               = "exr_url_link"
    static let timeInterval                             = "time_interval"
    static let adsType                                  = "adsType"
    static let searchText                               = "searchtext"
    static let searchType                               = "searchType"
    static let callerType                               = "type"
    static let callerCallType                           = "call_type"
    static let callerName                               = "caller_name"
    static let callerId                                 = "caller_id"
    static let twillioAccessToken                       = "twillio_access_token"
    static let callingRoomName                          = "calling_room_name"
    static let callerImage                              = "caller_image"
    static let hasVideo                                 = "hasVideo"
    static let identity                                 = "identity"
    static let room                                     = "room"
    static let callHistoryId                            = "call_history_id"
    static let pushType                                 = "push_type"
    static let aps                                      = "aps"
    static let date                                     = "date"
    static let callerIdBackEnd                          = "callerId"
    static let twillio_access_token_caller              = "twillio_access_token_caller"
    static let badge                                    = "badge"
    static let badgeCount                               = "badgeCount"
    static let poweredBy                                = "poweredBy"
    static let message                                  = "message"
    static let aboutMe                                  = "aboutMe"
    static let chatlistLastVisit                        = "chatlistLastVisit"
    static let isHavingMissedcall                       = "is_having_missedcall"
    static let callId                                   = "callId"
    static let recieverId                               = "recieverId"
    static let callingRoomNameSend                      = "callingRoomName"
    static let pageno                                   = "pageno"
    static let action                                   = "action"
    static let callIds                                  = "callIds"
    static let durationinseconds                        = "durationinseconds"
    static let callstarttime                            = "callstarttime"
    static let callendtime                              = "callendtime"
    static let monthno                                  = "monthno"
    static let yearno                                   = "yearno"
    static let search_like                              = "search_like"
    static let cur_time_zone                            = "cur_time_zone"
    static let colleagueId                              = "colleagueId"
    static let follower_id                              = "follower_id"
    static let searchval                                = "searchval"
    static let searchId                                 = "searchId"
    static let keyword                                  = "keyword"
    static let endtimemillisec                          = "endtimemillisec"
    static let isPostComment                            = "isPostComment"
    static let commentDescription                       = "description"
    static let commentMedia                             = "media"
    static let commentMediaType                         = "mediaType"
    static let mention                                  = "mention"
    static let mediaURL                                 = "url"
    static let mediaThumpURL                            = "thumb"
    static let parentId                                 = "parentId"
    static let commentId                                = "commentId"
    
}
