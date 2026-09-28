//
//  AppImages.swift
//  Puur
//
//  Created by Aashima Anand on 10/11/20.
//

import Foundation

import UIKit


enum AppImages {
    static var icPhoneDropDown: UIImage { getImage("ic-phone-drop-down") }
    static var splash: UIImage { getImage("Splash") }
    static var icBack: UIImage { getImage("icBack") }
    static var landingBG: UIImage { getImage("LandingBG") }
    static var icApple: UIImage { getImage("icApple") }
    static var icFacebook: UIImage { getImage("facebook") }
    static var icGoogle: UIImage { getImage("icGmail") }
    static var icMail: UIImage { getImage("icMail2") }
    static var icPhone: UIImage { getImage("icPhone") }
    static var icBetterSleepNormal: UIImage { getImage("icBetterSleepNormal") }
    static var icBoostEqSuccessNormal: UIImage { getImage("icBoostEqSuccessNormal") }
    static var icBuildResilienceGritNormal: UIImage { getImage("icBuildResilienceGritNormal") }
    static var icImproveRelationshipsNormal: UIImage { getImage("icImproveRelationshipsNormal") }
    static var icIncreaseHappinessNormal: UIImage { getImage("icIncreaseHappinessNormal") }
    static var icReduceAnxietyStressNormal: UIImage { getImage("icReduceAnxietyStressNormal") }
    static var icSharpenFocusMemoryNormal: UIImage { getImage("icSharpenFocusMemoryNormal") }
    static var icUS: UIImage { getImage("US") }
    static var defaultUserImage: UIImage {getImage("icProfile")}//icProfile
    static var icBetterSleepSelected: UIImage { getImage("icBetterSleepSelected") }
    static var icBoostEqSuccessSelected: UIImage { getImage("icBoostEqSuccessSelected") }
    static var icBuildResilienceGritSelected: UIImage { getImage("icBuildResilienceGritSelected") }
    static var icImproveRelationshipsSelected: UIImage { getImage("icImproveRelationshipsSelected") }
    static var icIncreaseHappinessSelected: UIImage { getImage("icIncreaseHappinessSelected") }
    static var icReduceAnxietyStressSelected: UIImage { getImage("icReduceAnxietyStressSelected") }
    static var icSharpenFocusMemorySelected: UIImage { getImage("icSharpenFocusMemorySelected") }
    static var icOkEmoticons: UIImage { getImage("icOkEmoticons") }
    static var icPlaceholder: UIImage { getImage("icPlaceholder") }
    static var icMailSent: UIImage { getImage("icMailSent") }
    static var icHonoredStart: UIImage { getImage("icHonoredStart") }
    static var icNoUnsolicited: UIImage { getImage("icNoUnsolicited") }
    static var icQuietBackground: UIImage { getImage("icQuietBackground") }
    static var icFollowedGuidlines: UIImage { getImage("icFollowedGuidlines") }
    static var icBodyListening: UIImage { getImage("icBodyListening") }
    static var iconInfo: UIImage { getImage("iconInfo") }
    static var emptyHeart: UIImage { getImage("ic_inactive") }
    static var icAm: UIImage { getImage("icAm") }
    static var icPm: UIImage { getImage("icPm") }
    static var icAMUnSelected: UIImage { getImage("frame6") }
    static var icPmUnselected: UIImage { getImage("icPmUnselected") }
    static var filledHeart: UIImage { getImage("icLikeActive") }
    static var giftIcon: UIImage { getImage("icGift") }
    static var thumbsUpFilled: UIImage { getImage("thumbsUpFilled") }
    static var thumbsUpEmpty: UIImage { getImage("like") }
    static var icSmallHeart: UIImage { getImage("ic_smallHeart") }
    static var icStar: UIImage { getImage("ic_star") }
    static var icPal: UIImage { getImage("ic_pal") }
    static var icUserImglaceholder: UIImage { getImage("ic-placeholder") }
    static var ic_Divider: UIImage { getImage("ic_Divider") }
    static var forwardSlash: UIImage { getImage("forwardSlash")}
    
    static var notificationHeart: UIImage { getImage("icHeartNoti") }
    static var notificationMail: UIImage { getImage("icMailNoti") }
    static var notificationTime: UIImage { getImage("icTimeNoti") }
    static var postPlaceHolder: UIImage { getImage("ic-post-placeholder") }

    static var icBrain: UIImage { getImage("icBrain") }
    static var icBrainWhite: UIImage { getImage("icBrainWhite") }
    static var icRelationship: UIImage { getImage("icRelationship") }
    static var icRelationshipWhite: UIImage { getImage("icRelationshipWhite") }
    static var icResiliance: UIImage { getImage("ic_higherresilience") }
    static var icResilianceWhite: UIImage { getImage("ic_resiliance_white") }
    static var icHealthy: UIImage { getImage("icHealthy") }
    static var icHealthyWhite: UIImage { getImage("icHealthyWhite") }
    static var icSuccess: UIImage { getImage("icSuccess") }
    static var icSuccessWhite: UIImage { getImage("icSuccessWhite") }
    static var icSleep: UIImage { getImage("icSleep") }
    static var icSleepWhite: UIImage { getImage("icSleepWhite") }
    static var icConfidence: UIImage { getImage("icConfidence") }
    static var icConfidenceWhite: UIImage { getImage("icConfidenceWhite") }
    static var thumbsUpActive: UIImage { getImage("icThumbsUpActive") }
    static var thumbsUpInactive: UIImage { getImage("ic_like_inactive") }
    static var puurCallIcon: UIImage { getImage("puurCallIcon") }
    
    static var thumpsupp: UIImage { getImage("thumpsup") }
    static var firstLike: UIImage { getImage("ic_like") }
    
    static var selMention: UIImage { getImage("selMention") }
    static var selPost: UIImage { getImage("selPost") }
    static var unselMention: UIImage { getImage("unselMention") }
    static var unselPost: UIImage { getImage("unselPost") }
    
    static var reactionOnPost: UIImage { getImage("reacted") }
    static var reactOnComment: UIImage { getImage("iCcomment") }
    static var mentionOnPost: UIImage { getImage("mention") }
    static var createdOnPost: UIImage { getImage("post") }
    static var lockIcon: UIImage { getImage("lockIcon") }
    static var call_request: UIImage { getImage("call_request") }
    
    static var dummyIcomn: UIImage { getImage("dummyProfileIcons") }
    //

    
    static var landingBGG: UIImage { getImage("Lnk") }
    
    static func getImage(_ name: String) -> UIImage {
        return UIImage(named: name) ?? UIImage()
    }
    static var rightArrow:UIImage{getImage("icArrowRight")}
    static var downArrow:UIImage{getImage("down_arrow")}
    static var likeReaction:UIImage{getImage("like")}
    static var redheartReaction:UIImage{getImage("heart")}
    static var sadReaction:UIImage{getImage("sad")}
    static var wowReaction:UIImage{getImage("wowReact")}
    static var angryReaction:UIImage{getImage("angry")}
    static var careReaction:UIImage{getImage("care")}
    static var hahaReaction:UIImage{getImage("haha")}
    static var userPostsSelected: UIImage{getImage("like")}
    static var userPostsUnselected:UIImage{getImage("heart")}
    static var userMentionSelected:UIImage{getImage("laugh")}
    static var userMentionUnselected:UIImage{getImage("angry")}
    static var profilePlaceholder:UIImage{getImage("icProfile")}
    static var goldenSurprise:UIImage{getImage("goldenSurprise")}
    static var eyeSl:UIImage{getImage("EyeSl")}
    static var eyeSlash:UIImage{getImage("EyeSlash")}

    
    //
}
//icProfile
