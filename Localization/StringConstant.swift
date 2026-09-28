//
//  LocalizedString.swift
//  Created by Admin on 17/06/2020.
//

import Foundation

enum LocalizedString: String {
    
    // MARK: - App Title
    //===================
    case puur = "puur"
    
    // MARK: - UIViewController Extension
    //=================================
    case phoneNumberCountLimit = "phoneNumberCountLimit" //"Mobile number must be of minimum 6 dgits"
    case chooseOptions = "ChooseOptions"
    case camera = "Camera"
    case addImage = "addImage"
    case selectgender = "Select Gender"
    case male = "Male"
    case female = "Female"
    case openCamera = "openCamera"
    case cameraNotAvailable = "CameraNotAvailable"
    case chooseImage = "ChooseImage"
    case chooseFromGallery = "ChooseFromGallery"
    case takePhoto = "TakePhoto"
    case cancel = "Cancel"
    case alert = "Alert"
    case restrictedFromUsingCamera = "RestrictedFromUsingCamera"
    case changePrivacySettingAndAllowAccessToCamera = "ChangePrivacySettingAndAllowAccessToCamera"
    case restrictedFromUsingLibrary = "RestrictedFromUsingLibrary"
    case changePrivacySettingAndAllowAccessToLibrary = "ChangePrivacySettingAndAllowAccessToLibrary"
    case removePhoto = "removePhoto"
    case openCameraGallery = "openCameraGallery"
    case changePrivacySettingAndAllowAccessToLocation = "ChangePrivacySettingAndAllowAccessToLocation"
    
    case sessionExpired = "sessionExpired"
    case accountBlocked = "accountBlocked"
    case ok = "ok"
    case or = "or"
    case settings = "Settings"
    case TndCInfo = "I agree to the Terms of service and Privacy policy"
    case agreeTNC = "Please agree to the Terms of service and Privacy policy"
    case TermsService = "Terms of service"
    case privacypolicy = "Privacy Policy"
    case login = "Log in"
    case hey = "Hey, "
    case heyUnicorn = "Hey, Unicorn!"
    case Forgotpassword = "Forgot password ?"
    case forgotYourPasword = "forgotYourPasword"
    case enterValidUsername = "first name should be greater than 2 character"
    case enterValidLastName = "last name should be greater than 1 character"
    case selectGender = "Please select gender"
    case enterPhone = "Please enter phone number"
    case createAccount = "Create an Account"
    case uploadPicture = "Please upload your profile picture"
    case waitWhileUploadPicture = "Please wait while profile picture is uploading."
    case uploading = "uploading"
    //MARK:- Empty Data
    case invalidUrlParams = "invalidUrlParams"
    case enterValidPassword = "enterValidPassword"
    case enterPassword = "enterPassword"
    case enterCorrectEmailAddress = "enterCorrectEmailAddress"
    case enterEmailAddress = "enterEmailAddress"
    case noDataFound = "NoDataFound"
    case somethingWentWrong = "somethingWentWrong"
    case pleaseEnterMobileNumberOrEmail = "pleaseEnterMobileNumberOrEmail"
    case pleaseEnterValidPhoneNumber = "pleaseEnterValidPhoneNumber"
    case pleaseEnterValidEmail = "pleaseEnterValidEmail"
    case pleaseLoginValidEmail = "pleaseLoginValidEmail"
    case oopsNotARegisteredUser = "oopsNotARegisteredUser"
    case pleaseEnterPassword = "pleaseEnterPassword"
    case pleaseEnterValidLengthPassword = "pleaseEnterValidLengthPassword"
    case pleaseEnterValidPassword = "pleaseEnterValidPassword"
    case passwordIsIncorrect = "passwordIsIncorrect"
    case pleaseConfirmPasswordNotMatch = "pleaseConfirmPasswordNotMatch"
    case pleaseConfirmPassword = "pleaseConfirmPassword"
    case pleaseEnterValidEmailOrPassword = "pleaseEnterValidEmailOrPassword"
    case pleaseEnterEmailAndPassword = "pleaseEnterEmailAndPassword"
    case userIsAlreadyRegistered = "userIsAlreadyRegistered"
    case notARegisteredUser = "notARegisteredUser"
    case youHaveBeenBlockedByAdmin = "youHaveBeenBlockedByAdmin"
    case emailOrPasswordIsIncorrect = "emailOrPasswordIsIncorrect"
    case validOTP = "validOTP"
    case emailOrPhoneNumber = "emailOrPhoneNumber"
    case alreadyBooekd = "alreadyBooked"
    case pleaseEnterValidEmailOrPhoneNumber = "pleaseEnterValidEmailOrPhoneNumber"
    case passwordIsRequired = "passwordIsRequired"
    case emailIsRequired = "emailIsRequired"
    // MARK: - APP SPECIFIC
    //=================================
    case compassionateInquiry = "compassionateInquiry"
    case courageousSharing = "courageousSharing"
    case empatheticListening = "empatheticListening"
    case minDyadMeditation = "5MinDyadMeditation"
    case getStarted = "getStarted"
    case logIn = "logIn"
    case whatBringsYouToPUUR = "whatBringsYouToPUUR"
    case chooseAllThatApply = "chooseAllThatApply"
    case reduceAnxietyStress = "reduceAnxietyStress"
    case boostEQSuccess = "boostEQSuccess"
    case betterSleep = "betterSleep"
    case sharpenFocusMemory = "sharpenFocusMemory"
    case increaseHappiness = "increaseHappiness"
    case improveRelationships = "improveRelationships"
    case buildResilienceGrit = "buildResilienceGrit"
    case next = "next"
    case howWouldYouLikeToContinue = "howWouldYouLikeToContinue"
    case phone = "phone"
    case facebook = "facebook"
    case apple = "apple"
    case google = "google"
    case email = "email"
    case yourNumber = "yourNumber"
    case weWillTextACodeToConfirmYourNumber = "weWillTextACodeToConfirmYourNumberr"
    case otp_has_been_resend_to_your_number = "otp_has_been_resend_to_your_number"
    case otpSentToMail = "otpSentToMail"
    case FivtyNineSeconds = "? (00:59)"
    case verificationCode = "verificationCode"
    case enterTheCodeWeSentTo = "enterTheCodeWeSentTo"
    case didntGetAnSMS = "didntGetAnSMS"
    case sendAgain = "sendAgain"
    case callMe = "callMe"
    case instead = "instead"
    case sharperAndSmarterBrain = "sharperAndSmarterBrain"
    case BetterRelationships = "BetterRelationships"
    case HigherResilience = "HigherResilience"
    case HealthierMindAndbody = "HealthierMindAndbody"
    case HigherSuccessAndEQ = "HigherSuccessAndEQ"
    case BetterSleepAndEnergy = "BetterSleepAndEnergy"
    case MoreConfidenceAndCourage = "MoreConfidenceAndCourage"
    
    //MARK:- PROFILE SETTING
    //=======================
    case firstName = "firstName"
    case lastName = "lastName"
    case pleaseEnterValidData = "pleaseEnterValidData"
    case password = "password"
    case createPassword = "createPassword"
    case haveAnAccountLogin = "haveAnAccountLogin"
    case passwordStrengthgood = "passwordStrengthgood"
    case passwordStrengthweak = "passwordStrengthweak"
    case resetPasswordMailSentSuccessfullyToYourEmailAddress = "resetPasswordMailSentSuccessfullyToYourEmailAddress"
    //MARK:- Forgot Password
    case backToLogin = "backToLogin"
    //MARK:- Notification premission VC
    case yesNotifyMe = "yesNotifyMe"
    case skip = "skip"
    case weCanLetYouKnowWhenSomeoneMessagesYouOrNotifyYouAboutOtherImportantActivity = "weCanLetYouKnowWhenSomeoneMessagesYouOrNotifyYouAboutOtherImportantActivity"
    case turnOnPushNotifications = "turnOnPushNotifications"
    case PUURInsider = "PUURInsider"
    case welcome = "welcome"
    case weAreGladYouAreHere = "weAreGladYouAreHere"
    case welcomeDescription = "welcomeDescription"
    case letsUsBeginPUURMasterClass = "letsUsBeginPUURMasterClass"
    case begin = "begin"
    case call = "call"
    case plsSelectRating = "plsSelectRating"
    case sorryWeCouldntUpdateYourProfile = "sorryWeCouldntUpdateYourProfile"
    case weHavesentAVerificationCode = "weHavesentAVerificationCode"
    case CreatePostPlaceholder = "CreatePostPlaceholder"
    case maxImageSelected
    case enterFirstName = "enterFirstName"
    case enterLastName = "enterLastName"
    case hide = "hide"
    case show = "show"
    case youShallReceiveACallSoon = "youShallReceiveACallSoon"
    
    //MARK:- Rating
    //==============
    case honoredstartendtime = "honoredstartendtime"
    case noUnsolicitedAdvice = "NoUnsolicitedAdvice"
    case quietBackground = "QuietBackground"
    case followedGuidelines = "FollowedGuidelines"
    case bodyListening = "BodyListening"
    case submit = "Submit"
    
    case emptyPostError
    case justNow
    case posted
    case ago
    case today = "today"
    case tomorrow = "tomorrow"
    case yesterday
    case enterFirstNameAndLastName = "enterFirstNameAndLastName"
    case communityguidelines = "communityguidelines"
    case guidelines = "guidelines"
    case iAgree = "iAgree"
    case readCommunityGuidelines = "readCommunityGuidelines"
    case coolWithAnyOne = "coolWithAnyOne"
    case synccalendarTitle = "synccalendarTitle"
    case synCalendarMsg = "synCalendarMsg"
    case yes = "yes"
    case defaultMessage = "defaultMessage"
    case notConfiguredMail = "notConfiguredMail"
    case notConfiguredMessage = "notConfiguredMessage"
    case message
    case share
    case invite
    case puurConcierge
    case workingOnMatches
    case matchedWithSeniorPals
    case extraMilesForYou
    case notifiedWhenMacthesAreReady
    case msg1
    case msg2
    case msg3
    case msg4
    case masterClassCompletedLetBookYourPUUR = "masterClassCompletedLetBookYourPUUR"
    case congratulations = "congratulations"
    case chooseAPuurPal = "chooseAPuurPal"
    case msg5
    case msg6
    case msg7
    case msg8
    case msg9
    case sorrySomeErrorOccuredWhileBookingThePUURPleaseTryAgain = "sorrySomeErrorOccuredWhileBookingThePUURPleaseTryAgain"
    case thisSlotIsNowUnavailable 
    case PleaseCheckInternetConnection = "PleaseCheckInternetConnection"
    case accountInfo = "accountInfo"
    case aboutMe = "aboutMe"
    case subscription = "subscription"
    case notifications = "notifications"
    case doNotDisturb = "doNotDisturb"
    case giveUsFeedback = "giveUsFeedback"
    case faq = "faq"
    case termsOfService = "termsOfService"
    case myPuurHours = "myPuurHours"
    case letsBookYourPUUR = "letsBookYourPUUR"
    case unverified = "unverified"
    case verified = "Verified"
    case add = "add"
    case emailVerified = "emailVerified"
    case updateEmail = "updateEmail"
    case updateEmailSubheading = "updateEmailSubheading"
    case verifyEmailHeading = "verifyEmailHeading"
    case verifyEmailSubHeading = "verifyEmailSubHeading"
    case updateEmailMsg = "updateEmailMsg"
    case phoneNumber = "phoneNumber"
    case phoneNumberSubHeading = "phoneNumberSubHeading"
    case numberVerified = "numberVerified"
    case updateNumber = "updateNumber"
    case updateNumberMsg = "updateNumberMsg"
    case reportPost = "reportPost"
    case reportProfile = "reportProfile"
    case inappropriatePhoto = "inappropriatePhoto"
    case inappropriateLanguage = "inappropriateLanguage"
    case solicitation = "solicitation"
    case scam = "scam"
    case itsASpam = "itsASpam"
    case itsInAppropriate = "itsInAppropriate"
    case hateSpeech = "hateSpeech"
    case defamation = "defamation"
    case incitement = "incitement"
    case report = "report"
    case reportPostTitle = "reportPostTitle"
    case reportPostMsg = "reportPostMsg"
    case reportUserProfileTitle = "reportUserProfileTitle"
    case verifyNow = "verifyNow"
    case none = "none"
    case weekly = "weekly"
    case monthly = "monthly"
    case daily = "daily"
    case biweekly = "biweekly"
    case PUURReminders = "PUURReminders"
    case soYouWontMissYourPUUR = "soYouWontMissYourPUUR"
    case invitations = "invitations"
    case whenAnInvitationIsReceived = "whenAnInvitationIsReceived"
    case newsfeed = "newsfeed"
    case stayTunedWhenPeopleReactToYourActivities = "stayTunedWhenPeopleReactToYourActivities"
    case PUURNewsOffers = "PUURNews&Offers"
    case newsPromosAndNewFeaturesForYou = "newsPromosAndNewFeaturesForYou"
    case pushNotification = "pushNotification"
    case emailNotification = "emailNotification"
    case calendarSync = "calendarSync"
    case calendarMsgForSync = "calendarMsgForSync"
    case newUserRatingless4 = "newUserRatingless4"
    case newUserRating4 = "newUserRating4"
    case weAreWorkingOnYourMatches = "weAreWorkingOnYourMatches"
    case ForTheNext5PuurYouWillBeMatchedWithSeniorPals = "ForTheNext5PuurYouWillBeMatchedWithSeniorPals"
    case weAreStillWorkingOnIt = "We're still working on it!"
    case youWillNotifyWhenMatchesAreReady = "youWillNotifyWhenMatchesAreReady"
    case noNewNotifications = "noNewNotifications"
    case TermsAndCondionAndPrivacyPolicy = "TermsAndCondionAndPrivacyPolicy"
    case thankYouForYourFeedback = "thankYouForYourFeedback"
    
    // Home Screen Top To Pot list
    case masterClassNotCompletedTitle = "masterClassNotCompletedTitle"
    case setUpPreferencesLaterTitle = "setUpPreferencesLaterTitle"
    case acceptSeniorPalLaterTitle = "acceptSeniorPalLaterTitle"    
    case masterClassNotCompletedBody = "masterClassNotCompletedBody"
    case setUpPreferencesLaterBody = "setUpPreferencesLaterBody"
    case acceptSeniorPalLaterBody = "acceptSeniorPalLaterBody"
    case remainingCommunityCounter = "remainingCommunityCounter"
    case remainingCommunityCounterBody = "remainingCommunityCounterBody"
    
    case no = "no"
    case logoutMessage = "logoutMessage"
    case deleteMessage = "deleteMessage"
    case logoutTitle = "logoutTitle"
    case postSharedSuccessfully = "postedSuccessfully"
    case thisSlotIsUnavailablePleaseTryAnotherOne = "thisSlotIsUnavailablePleaseTryAnotherOne"
    case attention = "attention"
    case pushNotificationMsg = "pushNotificationMsg"
    case syncCalendar = "syncCalendar"
    case deleteRecurringPUUR = "deleteRecurringPUUR"
    case UnlimitedPUURPals = "UnlimitedPUURPals"
    case UnLimitedPUUR = "UnLimitedPUUR"
    case Puur247FeelconnectedtoMsg = "Puur247FeelconnectedtoMsg"
    case PUUR247 = "PUUR247"
    case belovedEveryWhereBelongToACommunityMsg = "belovedEveryWhereBelongToACommunityMsg"
    case belovedEverywhere = "belovedEverywhere"
    case deletePost = "deletePost"
    case subscriptionTermsAndPrivacyPolicy = "subscriptionTermsAndPrivacyPolicy"
    case editRecurringEvent = "editRecurringEvent"
    case AlarmBody = "AlarmBody"
    case AlarmMsg = "AlarmMsg"
    case DontShow = "DontShow"
    case updateAvailable = "updateAvailable"
    case updateMsg = "updateMsg"
    case appUpdate = "appUpdate"
    case recommendations

    case areYouSure, areYouSureWantToGoBack , editPost, update
    
    case nameEmailRequired
    case nameEmailRequiredMsg
    case nameEmailRequiredForComment
    case nameEmailRequiredForSharing
    case nameEmailRequiredForReaction
    case nameEmailRequiredForReport
    case nameEmailRequiredForLikePost
    case PostDeletedSuccessfully
    case RemovePost
    case EditPostt
    case DeletePostt

    
}

extension LocalizedString {
    var localized: String {
        return self.rawValue.localized
    }
}

enum AppMessages: String{
   
    // Messages
    case none = ""
    case errorMessage = "Something went wrong...Please try again"
    case internetNotFound = "No Internet Connection Available"
    case internetAvailable = "Internet Connection Available"
    case underDevelopment = "Under Development"
   
    // Chats VC
    case noChatMessages    = "You don’t have any messages in this chat"
    case noGroupMessages    = "You don’t have any messages in this group"
    
    case noCalendarAuthorization = "ESBO does not have access to your calendar .To enable access, tap Settings and turn on calendar."
    case noAuthorization = "ESBO does not have access to your camera and microphone.To enable access, tap Settings and turn on camera and microphone."
    case noMicrophoneAuthorization = "ESBO does not have access to your microphone.To enable access, tap Settings and turn on microphone."
    case noCameraAuthorization = "ESBO does not have access to your camera.To enable access, tap Settings and turn on camera."
    case tapToReload = "Tap to reload"
    case listOfYourCallsWillBeShownHere = "List of your calls will be shown here"
    case youDidntSearchAnythingYet = "You Didn't Search Anything Yet"
    case no_Data_found = "No Data found"
    case no_Search_Data_found = "No search result with data is found"
    case cantOpenUrl = "Can't open url"
    case ListOfYourMeetingsWillBeShownHere = "List of your meetings will be shown here"
    case meetingIsSuccesfullyAddedToYourCalendar = "Meeting is succesfully added to your calendar"
    case pleaseEnterYourDescription = "Please enter your description."
    case contactDetailWillBeShownHere = "Contact Detail will be shown here"
    case listOfSpecilitiesWillShownHere = "List of specilities will shown here"
    case listOfYourOnCallTeamContactWillShownHere = "List of your on call team contact will shown here"
    case listOfContactWillShownHere = "List of contact will shown here"
    case listOfYourFavoriteContactWillShownHere = "List of your favorite contact will shown here"
    case listOfYourGroupWillBeShownHere = "List of your group will be shown here"
    case listOfYourChatWillBeShownHere = "List of your chat will be shown here"

    var message: String {
       return self.rawValue
    }
}
