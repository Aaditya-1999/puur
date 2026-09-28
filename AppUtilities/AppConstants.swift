//
//  AppConstants.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
struct S3PoolId {
    static var KeyValue: String {
        
        //Stg//DEV
//        return "us-east-1:c35b34f5-ec5a-43d5-a4ee-a1c846380c25"
      //PROD
        return "us-east-1:a79378a7-05a1-4bb4-a2b8-db13a1193583"
    }
}

struct S3BucketName {
    static var KeyValue: String {
     //   return "puur-media-bucket"
        return "puur-prod"
    }
}

// MARK: - URL to validate app receipt
struct ReceiptValidationUrl {
    static var KeyValue: String {
        return "https://buy.itunes.apple.com/verifyReceipt"
        //        #if ENV_DEV
        //        return "https://sandbox.itunes.apple.com/verifyReceipt"
        //        #elseif ENV_STAGE
        //        return "https://sandbox.itunes.apple.com/verifyReceipt"
        //        #elseif ENV_PROD
        //
        //        #elseif ENV_QA
        //        return "https://sandbox.itunes.apple.com/verifyReceipt"
        //        #elseif ENV_PREPROD
        //
        //        #else
        //        return ""
        //        #endif
    }
}

struct S3BaseUrl {
    static var KeyValue: String {
        return "https://di2dueqf3ptin.cloudfront.net/"
        // return "https://s3.us-east-1.amazonaws.com/"
    }
}

struct AppConstants {
    let rawValue: String
    static let sinchAppKey          =   "974d59c9-db67-4549-98ff-4000055a1cdc"
    static let sinchAppSecretKey    =   "rU5IpiEkVE+J7Wtn4zXHOg=="
    static let sinchEnvironment     =   "clientapi.sinch.com"
    
    static let s3cloudFront         =  "https://video.puur.com/"
    
//    static let s3cloudFront         =  "https://di2dueqf3ptin.cloudfront.net/"
    
    // For Inapp Subscription
    static var receiptValidationUrl =   AppConstants(rawValue: ReceiptValidationUrl.KeyValue)
    static var inAppKey             =   AppConstants(rawValue: "")
    static var appStoreId           =   AppConstants(rawValue: "")
    
    // API Key
    static var api_key              =   AppConstants(rawValue: "1234")
    // For AWS
    static var s3PoolApiKey         =   AppConstants(rawValue: S3PoolId.KeyValue)
    static var s3BucketName         =   AppConstants(rawValue: S3BucketName.KeyValue)
    static var s3BaseUrl            =   AppConstants(rawValue: S3BaseUrl.KeyValue)
    // For Google Client ID
    static var googleClientId       =   AppConstants(rawValue: "158493519836-ik488biloknvtc56d19gnerq8bn76f6h.apps.googleusercontent.com")
    static var fbScheme             =   AppConstants(rawValue: "fb645229332813072")
    static let BUCKET_DIRECTORY     =   AppConstants(rawValue: "iOS")
    static let AppStoreUrl          =   "https://apps.apple.com/us/app/puur-10-min-zen-conversation/id1541202317"
    static let AgoraAppId           =   "94b208550576402eb1cf3fddc8bd597d"
    static let GifyURL              =   "zYYDVcI09hMXYBgsZVvym92gkyaqTrKU"
    static let loopCount = -1
    static let pitch = 1
    static let pan = 1
    static let publish = false
    static let gain = 70
    static let startPos = 500
    static let setEffectsVolumeUnit = 60
    static let volumeOfEffectUnit = 60
    static let appName = "PUUR Audio"
    static var switchCount = 0
    static var switchChatRole: ChatType = .sharer
    
    
    
    
    static var pickerData = ["Stress", "Overwhelmed", "Anxiety", "Worry", "Avoidance", "Excitement", "Dread", "Fear", "Fear Of People", "Vulnerability", "Admiration", "Reverence", "Envy", "Jealousy", "Resentment", "Inner-Pain", "Judging", "Distrust", "Boredom", "Disappointment", "Regret", "Bitterness", "Discouragement", "Frustration", "Awe", "Wonder", "Confusion", "Curiosity", "Interest", "Surprised", "Anguish", "Hopelessness", "Despair", "Sadness", "Grief", "Compassion", "Self-Compassion", "Self-Pity", "Pity", "Empathy", "Sympathy", "Boundaries", "Safety", "Relaxed", "Freedom", "Comparative Suffering", "Shame", "Perfectionism", "Guilt", "Humiliation", "Embarrassment", "Belonging", "Rejection", "Faking It", "Connection", "Disconnection", "Insecurity", "Invisibility", "Loneliness", "Happiness", "Peace", "Stillness", "Contentment", "Foreboding Joy", "Relief", "Tranquility", "Success", "Failure", "Anger", "Contempt", "Disgust", "Apathy", "Hate", "Blame", "Self-Righteousness", "Pride", "Hubris", "Humility", "Self-Entitlement", "Numbness", "Regret", "Uncertainty", "Hurting", "Inspiration", "Happy", "Anticipation", "Being Wronged", "Anticipating Rejection", "Being Muzzled", "Darkness", "Warmth", "Cold", "Blah", "Victory", "Getting Caught", "Hot Flashes", "Common Humanity", "Unforgiveness", "Forgiveness", "Letting Go", "Criticizing", "Self-Acceptance", "Small", "Unworthiness", "Not Enough", "Unheard", "Shocked", "Exhilaration", "Wholeness", "Exhaustion", "Burnout", "Stupid/Dumb", "Miserable", "Suffering","Contrition"]
    
    static var surpriseData = 
    ["0SURPRISE", "1SURPRISE", "2SURPRISE", "3SURPRISE", "4SURPRISE", "5SURPRISE", "6SURPRISE", "7SURPRISE", "8SURPRISE", "9SURPRISE", "10SURPRISE", "11SURPRISE", "12SURPRISE", "13SURPRISE", "14SURPRISE", "15SURPRISE", "16SURPRISE", "17SURPRISE", "18SURPRISE", "19SURPRISE", "20SURPRISE", "21SURPRISE", "22SURPRISE", "23SURPRISE", "24SURPRISE", "25SURPRISE", "26SURPRISE", "27SURPRISE", "28SURPRISE", "29SURPRISE", "30SURPRISE", "31SURPRISE", "32SURPRISE", "33SURPRISE", "34SURPRISE", "35SURPRISE", "36SURPRISE", "37SURPRISE"]
    
    
    static let surpriseMessage = [
        "What happy thing have you experienced in the past week, and how did it feel in your body?",
        "Was there anything that was fearful to you recently, and how did that feel in your body?",
        "What exciting thing have you experienced recently, and how did it feel in your body?",
        "When have you achieved success, and how did that feel in your body?",
        "Was there anything that was shameful to you, and how did that feel in your body?",
        "Was there anything that was hurtful for you, and how did that feel in your body?",
        "When was the last time you felt sad, and how did that feel in your body?",
        "When was the last time someone showed you kindness, and how did it feel in your body?",
        "When was the last time you were deeply hugged, and how did that feel in your body?",
        "Was there anything you saw recently that was cute, and how did it feel in your body?",
        "When was the last time you felt pain, and how did that feel in your body?",
        "What has angered you recently, and how did it feel in your body?",
        "What was one of the best gifts you ever received, and how did that feel in your body?",
        "Was there anything you felt anxious about recently, and how did it feel in your body?",
        "When was the last time you felt beautiful or strong, and how did that feel in your body?",
        "When did something amazing happen to you, and how did that feel in your body?",
        "When was the last time you were in nature, and how did it feel in your body?",
        "When was the last time you heard birds chirping, and how did it feel in your body?",
        "When was the last time you felt the wind, and how did that feel in your body?",
        "When did you see or play with your favorite animal, and how did it feel in your body?",
        "When did you visit your favorite place, and how did it feel in your body?",
        "When did you show kindness to someone, and how did that feel in your body?",
        "When was the last time you were generous, and how did it feel in your body?",
        "When did you smell your favorite scent, and how did that feel in your body?",
        "What does hearing one of your favorite songs feel like in your body?",
        "When was the last time someone complimented you, and how did it feel in your body?",
        "When did you sincerely compliment someone, and how did it feel in your body?",
        "When was the last time you felt whole and enough, and how did that feel in your body?",
        "When was the last time you felt fortunate, and how did it feel in your body?",
        "When did you feel like a winner, and how did that feel in your body?",
        "When did you feel like you failed, and how did that feel in your body?",
        "When did you experience tranquility, and how did that feel in your body?",
        "When was the last time you felt rejected, and how did that feel in your body?",
        "What have you done recently that excited you, and how did it feel in your body?",
        "When did you make something beautiful, and how did that feel in your body?",
        "When did you eat one of your favorite foods, and how did that feel in your body?",
        "When have you been truly heard, and how did that feel in your body?",
        "When did you volunteer for something, and how did it feel in your body?",
        "When was the last time you were deeply inspired, and how did it feel in your body?",
        "When was the last time you felt really good, and how did that feel in your body?"]



    static let surpriseVideoLinks: [Int: String] = [
        0: "https://video.puur.com/Emma_Surprise_Q1.mp4/index.m3u8",
        1: "https://video.puur.com/Emma_Surprise_Q2.mp4/index.m3u8",
        2: "https://video.puur.com/Emma_Surprise_Q3.mp4/index.m3u8",
        3: "https://video.puur.com/Emma_Surprise_Q4.mp4/index.m3u8",
        4: "https://video.puur.com/Emma_Surprise_Q5.mp4/index.m3u8",
        5: "https://video.puur.com/Emma_Surprise_Q6.mp4/index.m3u8",
        6: "https://video.puur.com/Emma_Surprise_Q7.mp4/index.m3u8",
        7: "https://video.puur.com/Emma_Surprise_Q8.mp4/index.m3u8",
        8: "https://video.puur.com/Emma_Surprise_Q9.mp4/index.m3u8",
        9: "https://video.puur.com/Emma_Surprise_Q10.mp4/index.m3u8",
        10: "https://video.puur.com/Emma_Surprise_Q11.mp4/index.m3u8",
        11: "https://video.puur.com/Emma_Surprise_Q12.mp4/index.m3u8",
        12: "https://video.puur.com/Emma_Surprise_Q13.mp4/index.m3u8",
        13: "https://video.puur.com/Emma_Surprise_Q14.mp4/index.m3u8",
        14: "https://video.puur.com/Emma_Surprise_Q15.mp4/index.m3u8",
        15: "https://video.puur.com/Emma_Surprise_Q16.mp4/index.m3u8",
        16: "https://video.puur.com/Emma_Surprise_Q17.mp4/index.m3u8",
        17: "https://video.puur.com/Emma_Surprise_Q18.mp4/index.m3u8",
        18: "https://video.puur.com/Emma_Surprise_Q19.mp4/index.m3u8",
        19: "https://video.puur.com/Emma_Surprise_Q20.mp4/index.m3u8",
        20: "https://video.puur.com/Emma_Surprise_Q21.mp4/index.m3u8",
        21: "https://video.puur.com/Emma_Surprise_Q22.mp4/index.m3u8",
        22: "https://video.puur.com/Emma_Surprise_Q23.mp4/index.m3u8",
        23: "https://video.puur.com/Emma_Surprise_Q24.mp4/index.m3u8",
        24: "https://video.puur.com/Emma_Surprise_Q25.mp4/index.m3u8",
        25: "https://video.puur.com/Emma_Surprise_Q26.mp4/index.m3u8",
        26: "https://video.puur.com/Emma_Surprise_Q27.mp4/index.m3u8",
        27: "https://video.puur.com/Emma_Surprise_Q28.mp4/index.m3u8",
        28: "https://video.puur.com/Emma_Surprise_Q29.mp4/index.m3u8",
        29: "https://video.puur.com/Emma_Surprise_Q30.mp4/index.m3u8",
        30: "https://video.puur.com/Emma_Surprise_Q31.mp4/index.m3u8",
        31: "https://video.puur.com/Emma_Surprise_Q32.mp4/index.m3u8",
        32: "https://video.puur.com/Emma_Surprise_Q33.mp4/index.m3u8",
        33: "https://video.puur.com/Emma_Surprise_Q34.mp4/index.m3u8",
        34: "https://video.puur.com/Emma_Surprise_Q35.mp4/index.m3u8",
        35: "https://video.puur.com/Emma_Surprise_Q36.mp4/index.m3u8",
        36: "https://video.puur.com/Emma_Surprise_Q37.mp4/index.m3u8",
        37: "https://video.puur.com/Emma_Surprise_Q38.mp4/index.m3u8",
        38: "https://video.puur.com/Emma_Surprise_Q39.mp4/index.m3u8",
        39: "https://video.puur.com/Emma_Surprise_Q40.mp4/index.m3u8"
    ]


    static let emotionVideos: [Int: String] = [
        0: "https://video.puur.com/Emma_Emotion_Q01.mp4/index.m3u8",
        1: "https://video.puur.com/Emma_Emotion_Q02.mp4/index.m3u8",
        2: "https://video.puur.com/Emma_Emotion_Q03.mp4/index.m3u8",
        3: "https://video.puur.com/Emma_Emotion_Q04.mp4/index.m3u8",
        4: "https://video.puur.com/Emma_Emotion_Q05.mp4/index.m3u8",
        5: "https://video.puur.com/Emma_Emotion_Q06.mp4/index.m3u8",
        6: "https://video.puur.com/Emma_Emotion_Q07.mp4/index.m3u8",
        7: "https://video.puur.com/Emma_Emotion_Q08.mp4/index.m3u8",
        8: "https://video.puur.com/Emma_Emotion_Q09.mp4/index.m3u8",
        9: "https://video.puur.com/Emma_Emotion_Q10.mp4/index.m3u8",
        10: "https://video.puur.com/Emma_Emotion_Q11.mp4/index.m3u8",
        11: "https://video.puur.com/Emma_Emotion_Q12.mp4/index.m3u8",
        12: "https://video.puur.com/Emma_Emotion_Q13.mp4/index.m3u8",
        13: "https://video.puur.com/Emma_Emotion_Q14.mp4/index.m3u8",
        14: "https://video.puur.com/Emma_Emotion_Q15.mp4/index.m3u8",
        15: "https://video.puur.com/Emma_Emotion_Q16.mp4/index.m3u8",
        16: "https://video.puur.com/Emma_Emotion_Q17.mp4/index.m3u8",
        17: "https://video.puur.com/Emma_Emotion_Q18.mp4/index.m3u8",
        18: "https://video.puur.com/Emma_Emotion_Q19.mp4/index.m3u8",
        19: "https://video.puur.com/Emma_Emotion_Q20.mp4/index.m3u8",
        20: "https://video.puur.com/Emma_Emotion_Q21.mp4/index.m3u8",
        21: "https://video.puur.com/Emma_Emotion_Q22.mp4/index.m3u8",
        22: "https://video.puur.com/Emma_Emotion_Q23.mp4/index.m3u8",
        23: "https://video.puur.com/Emma_Emotion_Q24.mp4/index.m3u8",
        24: "https://video.puur.com/Emma_Emotion_Q25.mp4/index.m3u8",
        25: "https://video.puur.com/Emma_Emotion_Q26.mp4/index.m3u8",
        26: "https://video.puur.com/Emma_Emotion_Q27.mp4/index.m3u8",
        27: "https://video.puur.com/Emma_Emotion_Q28.mp4/index.m3u8",
        28: "https://video.puur.com/Emma_Emotion_Q29.mp4/index.m3u8",
        29: "https://video.puur.com/Emma_Emotion_Q30.mp4/index.m3u8",
        30: "https://video.puur.com/Emma_Emotion_Q31.mp4/index.m3u8",
        31: "https://video.puur.com/Emma_Emotion_Q32.mp4/index.m3u8",
        32: "https://video.puur.com/Emma_Emotion_Q33.mp4/index.m3u8",
        33: "https://video.puur.com/Emma_Emotion_Q34.mp4/index.m3u8",
        34: "https://video.puur.com/Emma_Emotion_Q35.mp4/index.m3u8",
        35: "https://video.puur.com/Emma_Emotion_Q36.mp4/index.m3u8",
        36: "https://video.puur.com/Emma_Emotion_Q37.mp4/index.m3u8",
        37: "https://video.puur.com/Emma_Emotion_Q38.mp4/index.m3u8",
        38: "https://video.puur.com/Emma_Emotion_Q39.mp4/index.m3u8",
        39: "https://video.puur.com/Emma_Emotion_Q40.mp4/index.m3u8",
        40: "https://video.puur.com/Emma_Emotion_Q41.mp4/index.m3u8",
        41: "https://video.puur.com/Emma_Emotion_Q42.mp4/index.m3u8",
        42: "https://video.puur.com/Emma_Emotion_Q43.mp4/index.m3u8",
        43: "https://video.puur.com/Emma_Emotion_Q44.mp4/index.m3u8",
        44: "https://video.puur.com/Emma_Emotion_Q45.mp4/index.m3u8",
        45: "https://video.puur.com/Emma_Emotion_Q46.mp4/index.m3u8",
        46: "https://video.puur.com/Emma_Emotion_Q47.mp4/index.m3u8",
        47: "https://video.puur.com/Emma_Emotion_Q48.mp4/index.m3u8",
        48: "https://video.puur.com/Emma_Emotion_Q49.mp4/index.m3u8",
        49: "https://video.puur.com/Emma_Emotion_Q50.mp4/index.m3u8",
        50: "https://video.puur.com/Emma_Emotion_Q51.mp4/index.m3u8",
        51: "https://video.puur.com/Emma_Emotion_Q52.mp4/index.m3u8",
        52: "https://video.puur.com/Emma_Emotion_Q53.mp4/index.m3u8",
        53: "https://video.puur.com/Emma_Emotion_Q54.mp4/index.m3u8",
        54: "https://video.puur.com/Emma_Emotion_Q55.mp4/index.m3u8",
        55: "https://video.puur.com/Emma_Emotion_Q56.mp4/index.m3u8",
        56: "https://video.puur.com/Emma_Emotion_Q57.mp4/index.m3u8",
        57: "https://video.puur.com/Emma_Emotion_Q58.mp4/index.m3u8",
        58: "https://video.puur.com/Emma_Emotion_Q59.mp4/index.m3u8",
        59: "https://video.puur.com/Emma_Emotion_Q60.mp4/index.m3u8",
        60: "https://video.puur.com/Emma_Emotion_Q61.mp4/index.m3u8",
        61: "https://video.puur.com/Emma_Emotion_Q62.mp4/index.m3u8",
        62: "https://video.puur.com/Emma_Emotion_Q63.mp4/index.m3u8",
        63: "https://video.puur.com/Emma_Emotion_Q64.mp4/index.m3u8",
        64: "https://video.puur.com/Emma_Emotion_Q65.mp4/index.m3u8",
        65: "https://video.puur.com/Emma_Emotion_Q66.mp4/index.m3u8",
        66: "https://video.puur.com/Emma_Emotion_Q67.mp4/index.m3u8",
        67: "https://video.puur.com/Emma_Emotion_Q68.mp4/index.m3u8",
        68: "https://video.puur.com/Emma_Emotion_Q69.mp4/index.m3u8",
        69: "https://video.puur.com/Emma_Emotion_Q70.mp4/index.m3u8",
        70: "https://video.puur.com/Emma_Emotion_Q71.mp4/index.m3u8",
        71: "https://video.puur.com/Emma_Emotion_Q72.mp4/index.m3u8",
        72: "https://video.puur.com/Emma_Emotion_Q73.mp4/index.m3u8",
        73: "https://video.puur.com/Emma_Emotion_Q74.mp4/index.m3u8",
        74: "https://video.puur.com/Emma_Emotion_Q75.mp4/index.m3u8",
        75: "https://video.puur.com/Emma_Emotion_Q76.mp4/index.m3u8",
        76: "https://video.puur.com/Emma_Emotion_Q77.mp4/index.m3u8",
        77: "https://video.puur.com/Emma_Emotion_Q78.mp4/index.m3u8",
        78: "https://video.puur.com/Emma_Emotion_Q79.mp4/index.m3u8",
        79: "https://video.puur.com/Emma_Emotion_Q80.mp4/index.m3u8",
        80: "https://video.puur.com/Emma_Emotion_Q81.mp4/index.m3u8",
        81: "https://video.puur.com/Emma_Emotion_Q82.mp4/index.m3u8",
        82: "https://video.puur.com/Emma_Emotion_Q83.mp4/index.m3u8",
        83: "https://video.puur.com/Emma_Emotion_Q84.mp4/index.m3u8",
        84: "https://video.puur.com/Emma_Emotion_Q85.mp4/index.m3u8",
        85: "https://video.puur.com/Emma_Emotion_Q86.mp4/index.m3u8",
        86: "https://video.puur.com/Emma_Emotion_Q87.mp4/index.m3u8",
        87: "https://video.puur.com/Emma_Emotion_Q88.mp4/index.m3u8",
        88: "https://video.puur.com/Emma_Emotion_Q89.mp4/index.m3u8",
        89: "https://video.puur.com/Emma_Emotion_Q90.mp4/index.m3u8",
        90: "https://video.puur.com/Emma_Emotion_Q91.mp4/index.m3u8",
        91: "https://video.puur.com/Emma_Emotion_Q92.mp4/index.m3u8",
        92: "https://video.puur.com/Emma_Emotion_Q93.mp4/index.m3u8",
        93: "https://video.puur.com/Emma_Emotion_Q94.mp4/index.m3u8",
        94: "https://video.puur.com/Emma_Emotion_Q95.mp4/index.m3u8",
        95: "https://video.puur.com/Emma_Emotion_Q96.mp4/index.m3u8",
        96: "https://video.puur.com/Emma_Emotion_Q97.mp4/index.m3u8",
        97: "https://video.puur.com/Emma_Emotion_Q98.mp4/index.m3u8",
        98: "https://video.puur.com/Emma_Emotion_Q99.mp4/index.m3u8",
        99: "https://video.puur.com/Emma_Emotion_Q100.mp4/index.m3u8",
        100: "https://video.puur.com/Emma_Emotion_Q101.mp4/index.m3u8",
        101: "https://video.puur.com/Emma_Emotion_Q102.mp4/index.m3u8",
        102: "https://video.puur.com/Emma_Emotion_Q103.mp4/index.m3u8",
        103: "https://video.puur.com/Emma_Emotion_Q104.mp4/index.m3u8",
        104: "https://video.puur.com/Emma_Emotion_Q105.mp4/index.m3u8",
        105: "https://video.puur.com/Emma_Emotion_Q106.mp4/index.m3u8",
        106: "https://video.puur.com/Emma_Emotion_Q107.mp4/index.m3u8",
        107: "https://video.puur.com/Emma_Emotion_Q108.mp4/index.m3u8",
        108: "https://video.puur.com/Emma_Emotion_Q109.mp4/index.m3u8",
        109: "https://video.puur.com/Emma_Emotion_Q110.mp4/index.m3u8",
        110: "https://video.puur.com/Emma_Emotion_Q111.mp4/index.m3u8",
        111: "https://video.puur.com/Emma_Emotion_Q112.mp4/index.m3u8",
        112: "https://video.puur.com/Emma_Emotion_Q113.mp4/index.m3u8",
        113: "https://video.puur.com/Emma_Emotion_Q114.mp4/index.m3u8",
        114: "https://video.puur.com/Emma_Emotion_Q115.mp4/index.m3u8"
    ]
}
