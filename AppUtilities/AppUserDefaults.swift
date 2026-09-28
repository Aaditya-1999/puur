//
//  AppUserDefaults.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import SwiftyJSON
import SwiftKeychainWrapper

enum AppUserDefaults {

    static func value(forKey key: Key,
                      file: String = #file,
                      line: Int = #line,
                      function: String = #function) -> JSON {

        guard let value = UserDefaults.standard.object(forKey: key.rawValue) else {

           // printDebug("No Value Found in UserDefaults\nFile: \(file) \nLine Number: \(line) \nFunction: \(function)")

            return JSON.null
        }

        return JSON(value)
    }

    static func value<T>(forKey key: Key,
                      fallBackValue: T,
                      file: String = #file,
                      line: Int = #line,
                      function: String = #function) -> JSON {

        guard let value = UserDefaults.standard.object(forKey: key.rawValue) else {

           // printDebug("No Value Found in UserDefaults\nFile: \(file) \nFunction: \(function)")
            return JSON(fallBackValue)
        }

        return JSON(value)
    }

    static func save(value: Any, forKey key: Key) {
        UserDefaults.standard.set(value, forKey: key.rawValue)
        UserDefaults.standard.synchronize()
    }
    
    static func saveCodeableData<T: Codable>(value: T, forKey key: Key) {
            let encodeData = try! JSONEncoder().encode(value)
            UserDefaults.standard.set(encodeData, forKey: key.rawValue)
            UserDefaults.standard.synchronize()
        }
        
        static func getPlaces<T: Codable>(key: Key) -> T {
            let placeData = UserDefaults.standard.data(forKey: key.rawValue)
            let placeArray = try! JSONDecoder().decode(T.self, from: placeData!)
            return placeArray
        }


    static func removeValue(forKey key: Key) {

        UserDefaults.standard.removeObject(forKey: key.rawValue)
        UserDefaults.standard.synchronize()
    }

    static func removeAllValues() {
        KeychainWrapper.standard.removeAllKeys()
        let appDomain = Bundle.main.bundleIdentifier!
        UserDefaults.standard.removePersistentDomain(forName: appDomain)
        UserDefaults.standard.synchronize()

    }
}

// MARK: - KEYS
//==============
extension AppUserDefaults {

    enum Key: String {
        case tutorialDisplayed
        case fullUserProfile
        case userProfile2
        case isWelcomed
        case lastWatchedPuurDate
        case isNexmoUserConnected
        case isFirstPUUR
        case masterClassSeenTime
        case firebaseCustomToken
        case puurMapurl
        case transactionReceipt
        case subscribedUserId
        case productID
        case productIdentifier
        case deepLinkUrl
        case calLastSynced
        case accessToken
        case asapPuurPalID
        case senderAsap
        case bookDate
        case isbookScreen
        case voipToken
        case channelName
        case channelToken
        case ongoingCall
        case newCallreceived
        case agoraCallStatus
        case declineInComingCall
        case isMuted
        case isCurrentUdid
        case pastDataSync
        case pastDataSyncDate
        //case alarmPopup
        case lastSelectedDateincal
        case loggedIn
        case callCompleted
        case headerPersonSocketData
        case isNewMsgExist
        case calPermissionPopup
        case isBlockedByMe
        case callScreenOpened
        case newInvite
        case masterVideoURL
        case LocalmasterVideoURL
        case savedmasterVideoURL

    }
}

extension Notification.Name {
    static let receivedCall         =   Notification.Name("receivedCall")
    static let decline              =   Notification.Name("decline")
    static let completed            =   Notification.Name("completed")
    static let joinChannel          =   Notification.Name("joinChannel")
    static let callKitMuted         =   Notification.Name("callKitMuted")
    static let unlocked             =   Notification.Name("unlocked")
    static let calndarInvite        =   Notification.Name("calndarInvite")
}
