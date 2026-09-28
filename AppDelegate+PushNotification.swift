//
//  AppDelegate+PushNotification.swift
//  PUUR
//
//  Created by Aakash Srivastav on 28/06/18.
//  Copyright © 2018 Aakash. All rights reserved.
//

import SwiftyJSON
import PushKit
import UserNotifications
import Firebase
import FirebaseMessaging

extension AppDelegate {
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any]) {
        printDebug("1234567890 didReceiveRemoteNotification: %@ \( userInfo)");
    }
    
    func registerUserNotifications() {
        if #available(iOS 10.0, *) {
            let center = UNUserNotificationCenter.current()
            
            center.requestAuthorization(options: [.badge, .sound, .alert], completionHandler: { (grant, error)  in
                if error == nil, grant {
                    DispatchQueue.main.async {
                        self.registerUNNotificationCategory()
                        self.registerForPushNVoip()
                    }
                } else if error != nil {
                }
            })
        } else {
            self.registerForPushNVoip()
        }
    }
    
    private func registerForPushNVoip() {
        UIApplication.shared.registerForRemoteNotifications()
    }
    
    @available(iOS 10.0, *)
    private func registerUNNotificationCategory() {
        
        let answerableCategory: UNNotificationCategory = {
            let acceptAction = UNNotificationAction(
                identifier: "ACCEPT_IDENTIFIER",
                title: "ACCEPT",
                options: [.foreground])
            
            let rejectAction = UNNotificationAction(
                identifier: "REJECT_IDENTIFIER",
                title: "REJECT",
                options: [.destructive])
            
            return UNNotificationCategory(identifier: "ANSWER_CATEGORY", actions: [acceptAction, rejectAction], intentIdentifiers: [], options: [.customDismissAction])
        }()
        
        UNUserNotificationCenter.current().setNotificationCategories([answerableCategory])
    }
    
    func removeAllLocalNotifications() {
        if #available(iOS 10.0, *) {
            UNUserNotificationCenter.current().removeAllDeliveredNotifications()
        } else {
            UIApplication.shared.cancelAllLocalNotifications()
        }
    }
}

extension AppDelegate  {
    
    func initSinchClient() {
        
    }
    
    func callDisconnected() {
    }
    
    func callConnected(caller: Caller) {
    }
    
}

//AppDelegate PUSH Files
//MARK: Remote push notification methods/delegates
//=================================================
extension AppDelegate:UNUserNotificationCenterDelegate {
    
    func registerForPushNotifications() {
        UNUserNotificationCenter.current().delegate = self
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { [weak self] (granted, error) in
            // 1. Check if permission granted
            guard granted else { return }
            
            // 2. Attempt registration for remote notifications on the main thread
            self?.getNotificationSettings()
        }
    }
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        // 1. Convert device token to string
        //        let token = deviceToken.map { String(format: "%02.2hhx", $0) }.joined()
        //        let fcmDeviceToken = Messaging.messaging().fcmToken
        //DeviceDetail.deviceToken = fcmDeviceToken ?? "123"
        //printDebug("Device Token: \(token)")
    }
    
    
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: Error) {
        // 1. Print out error if PNs registration not successful
        printDebug(error.localizedDescription)
    }
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        
        let topVC = UIApplication.topViewController()
        let aps = JSON(notification.request.content.userInfo)
        
        var notificationID = 0
        var notificationType = NotificationType(rawValue: 0) ?? .other

        
        printDebug(aps)
        if( environment == .staging) || (environment == .production) || (environment == .dev){
            let notificationData = parseData(jsonString: aps["data"].stringValue)
          
            notificationID = notificationData?[ApiKey.notificationId].intValue ?? 0
            notificationType = NotificationType(rawValue: notificationID) ?? .other

        }else{
             notificationID = aps[ApiKey.notificationId].intValue
             notificationType = NotificationType(rawValue: notificationID) ?? .other
        }
     
        let name =  aps["name"].stringValue
        
        if (topVC is PuurListenerVC) {
            completionHandler([])
            return
        }
        
        if(UIApplication.shared.applicationState == .background || UIApplication.shared.applicationState == .inactive){
            printDebug("background")
            if notificationID == 21{ /// 21 for call decline and completed
                let callerID = aps["userId"].stringValue
                UIApplication.shared.applicationIconBadgeNumber = 0
                if aps["type"].stringValue == "accept"{//"decline"{
                    NotificationCenter.default.post(name: .unlocked, object: [name:name], userInfo: ["id": callerID])
                }else if aps["type"].stringValue == "completed"{
                    printDebug("completedddddd")
                    NotificationCenter.default.post(name: .completed, object: [name:name])
                }else{
                    NotificationCenter.default.post(name: .joinChannel, object: [name:name])
                }
                completionHandler([])
            }
            /* # App is in background, if content-available key of your notification is set to 1, poll to your backend to retrieve data and update your interface here */
        }
        
        // Can handle auto update badge for bell icon on home screen....
        //MARK:- For Syncing the Calendar and Call Accept and Decline Checks
        if notificationType == .syncCalendar {
            CommonFunctions.syncCalendar()
            completionHandler([])
        }else if notificationType == .callIsRejected{
            
            guard let uuid = UUID(uuidString: aps["callUUID"].stringValue) else{return}
            //            PuurCalling.instance.addEndAction(uuid: uuid, completion: nil)
            completionHandler([])
            
        }else if notificationID == 20{ /// 20 for call accept
            
            printDebug("call Received")
            let token = aps["gcm.notification.token"].stringValue
            let chaneelName = aps["gcm.notification.channelName"].stringValue
            let callerID = aps["userId"].stringValue
            AppUserDefaults.save(value: chaneelName, forKey: .channelName)
            AppUserDefaults.save(value: token, forKey: .channelToken)
            completionHandler([])
            
        }else if notificationID == 21{ /// 21 for call decline and completed
            
            let callerID = aps["userId"].stringValue
            UIApplication.shared.applicationIconBadgeNumber = 0
            if aps["type"].stringValue == "accept"{//"decline"{
                NotificationCenter.default.post(name: .unlocked, object: [name:name], userInfo: ["id": callerID])
            }else if aps["type"].stringValue == "completed"{
                printDebug("completedddddd")
                NotificationCenter.default.post(name: .completed, object: [name:name])
            }else{
                NotificationCenter.default.post(name: .joinChannel, object: [name:name])
            }
            completionHandler([])
        }else if notificationID == 6{
            if (topVC is PuurListenerVC) || (topVC is SpinQuestionVC){
                completionHandler([])
            }else{
                if #available(iOS 14, *) {
                    completionHandler([.list, .banner, .badge, .sound])
                } else {
                    completionHandler([.alert, .badge, .sound])
                }
            }
        }
        NSLog("User Info willPresent = ",notification.request.content.userInfo)
        let json = JSON(notification.request.content.userInfo)
        var roomId = ""
        if( environment == .staging) || (environment == .production) || (environment == .dev){
            let notificationData = parseData(jsonString: aps["data"].stringValue)
            roomId = notificationData?["roomId"].stringValue ?? ""
        }else{
            roomId = json["gcm.notification.roomId"].stringValue
        }
        
        if json["gcm.notification.type"].stringValue == "chat"{
            AppUserDefaults.save(value: true, forKey: .isNewMsgExist)
        }
        
        if (topVC is CalendarVC){
            NotificationCenter.default.post(name: .calndarInvite, object: [name:name])
        }
        
        if (topVC is ChatMsgVC) {
            if AppDelegate.shared.currentRoomId == roomId
            {
                completionHandler([])
            }
            else
            {
                if #available(iOS 14, *) {
                    completionHandler([.list, .banner, .badge, .sound])
                } else {
                    completionHandler([.alert, .badge, .sound])
                }
            }
        } else if (topVC is PuurISelectionVC || topVC is PurrIcallVC || topVC is PuurIVideoPlayer){
            completionHandler([])
        }else {
            if UIApplication.shared.applicationState == .active {
                if #available(iOS 14, *) {
                    completionHandler([.list, .banner, .badge, .sound])
                } else {
                    completionHandler([.alert, .badge, .sound])
                }
            } else {
                if #available(iOS 14, *) {
                    completionHandler([.list, .banner, .badge, .sound])
                } else {
                    completionHandler([.alert, .badge, .sound])
                }
            }
        }
        
    }
    
    
    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        // Make sure completionHandler method is at the bottom of this function
        let aps = JSON(response.notification.request.content.userInfo)
        printDebug(aps)
        
        if( environment == .staging) || (environment == .production) || (environment == .dev){
            
            if let notificationData = parseData(jsonString: aps["data"].stringValue) {
                
                if notificationData["type"].stringValue == "chat"
                {
                    let roomId = notificationData["roomId"].stringValue
                    let userIDs = roomId.split(separator: "_")
                    if userIDs.first ?? "" == UserModel.main.uid {
                        if roomId != ""
                        {
                            FlowManager.pushChatVC(receiverID: String(userIDs.last ?? ""), notificationType: .other)
                        }
                    } else if userIDs.last ?? "" == UserModel.main.uid {
                        if roomId != ""
                        {
                            FlowManager.pushChatVC(receiverID: String(userIDs.first ?? ""), notificationType: .other)
                        }
                    }
                } else {
                    // Parse the NotificationType from here from aps, notificationID key...
                    
                    let notificationID = notificationData[ApiKey.notificationId].intValue
                    let notificationType = NotificationType(rawValue: notificationID) ?? .other
                    handlePushTap(notificationType: notificationType, response: notificationData)
                }
            }else{
                let notificationID = aps[ApiKey.notificationId].intValue
                let notificationType = NotificationType(rawValue: notificationID) ?? .other
                handlePushTap(notificationType: notificationType, response: aps)
            }
        }else{
            if aps["gcm.notification.type"].stringValue == "chat"
            {
                let roomId = aps["gcm.notification.roomId"].stringValue
                let userIDs = roomId.split(separator: "_")
                if userIDs.first ?? "" == UserModel.main.uid {
                    if roomId != ""
                    {
                        FlowManager.pushChatVC(receiverID: String(userIDs.last ?? ""), notificationType: .other)
                    }
                } else if userIDs.last ?? "" == UserModel.main.uid {
                    if roomId != ""
                    {
                        FlowManager.pushChatVC(receiverID: String(userIDs.first ?? ""), notificationType: .other)
                    }
                }
            } else {
                // Parse the NotificationType from here from aps, notificationID key...
                
                let notificationID = aps[ApiKey.notificationId].intValue
                let notificationType = NotificationType(rawValue: notificationID) ?? .other
                handlePushTap(notificationType: notificationType, response: aps)
            }
        }
        
        completionHandler()
    }
    
    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        //CommonFunctions.syncCalendar()
        printDebug("Received: \(userInfo)")
        let aps = JSON(userInfo)
        let id = aps["notificationId"].intValue
        let name =  aps["name"].stringValue
        let callerID = aps["userId"].stringValue
        
      
        if(application.applicationState == .background || application.applicationState == .inactive){
            /* # App is in background, if content-available key of your notification is set to 1, poll to your backend to retrieve data and update your interface here */
            printDebug("background")
            if id == 21{ /// 21 for call decline and completed
                let callerID = aps["userId"].stringValue
                UIApplication.shared.applicationIconBadgeNumber = 0
                if aps["type"].stringValue == "accept"{//"decline"{
                    NotificationCenter.default.post(name: .unlocked, object: [name:name], userInfo: ["id": callerID])
                }else if aps["type"].stringValue == "completed"{
                    printDebug("completedddddd")
                    NotificationCenter.default.post(name: .completed, object: [name:name])
                }else{
                    NotificationCenter.default.post(name: .joinChannel, object: [name:name])
                }
                // completionHandler([])
            }
        }

        printDebug(userInfo)
        if id == 21{ /// for call completed and decline
            UIApplication.shared.applicationIconBadgeNumber = 0
            if aps["type"].stringValue == "accept"{//"decline"{
                NotificationCenter.default.post(name: .unlocked, object: [name:name], userInfo: ["id": callerID])
            }else if aps["type"].stringValue == "completed"{
                printDebug("completedddd")
                NotificationCenter.default.post(name: .completed, object: [name:name])
            }else{
                NotificationCenter.default.post(name: .joinChannel, object: [name:name])
            }
        }
    }
    
   
    /// Call this method for handling push tap.. for redirection purpose...
    /// - Parameters:
    ///   - notificationType: Type of notification
    ///   - response: response
    func handlePushTap(notificationType: NotificationType, response: JSON,senderID:String="") {
        switch notificationType {
      
        case .puurAsapNotification, .puurMissedNotification, .puurAsapMatchNotification,.missedPending,.waitingReminder,.puurSessionReminder:
            //TODO:  Parse receiver id from response....
            FlowManager.pushChatVC(receiverID: UserModel.main.uid == response["receiverUserId"].stringValue ? response["senderUserId"].stringValue : response["receiverUserId"].stringValue, notificationType: notificationType,notificationID: response["pushId"].stringValue,asapId: response["asapUserId"].stringValue)
            break
            
//        case .puurSessionReminder:
//            break
      
        case .puurCancelNotification:
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                if UserModel.main.is14DayTrialCompleted {
                    if UserModel.main.isSubscription {
                        if UserModel.main.isProfileSetting2Complete {
                            // book puur
                            FlowManager.pushPurTimeVC()
                            return
                        } else {
                            // show profile setting
                            FlowManager.pushPuurPerDayVC()
                        }
                    } else {
                        let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
                        // let subscriptionVC = SubscriptionVC.instantiate(fromAppStoryboard: .Subscription)
                        AppDelegate.shared.window?.rootViewController?.navigationController?.pushViewController(subscriptionVC, animated: true)
                        return
                    }
                } else {
                    if UserModel.main.isFirstPuurScheduled {
                        if UserModel.main.isProfileSetting2Complete {
                            // book puur
                            if UserModel.main.isFirstWeek{
                                FlowManager.pushCongratulationsVC()
                            }else {
                                FlowManager.pushPurTimeVC()
                            }
                            return
                        } else {
                            // show profile setting
                            FlowManager.pushPuurPerDayVC()
                        }
                    } else {
                        if UserModel.main.isMasterClassCompleted {
                            // book PUUR
                            if UserModel.main.isFirstWeek{
                                FlowManager.pushCongratulationsVC()
                            }else {
                                FlowManager.pushPurTimeVC()
                            }
                            return
                        } else {
                            // show masterclass
                            FlowManager.pushMasterClassVC()
                        }
                    }
                }
            }
            break
        case .freeTrialEndNotification:
            FlowManager.pushSubscriptionController()
      
        case .reactionOnPost, .reactionOnYourComment, .postedCommentOnYourPost, .repliedToYourComment, .mentionedYouInPost, .mentionedYouInComment, .mentionedYouInReply, .postedNewPost, .reactedOnYourReply:
            FlowManager.pushPostDetails(postID: response["postId"].stringValue)
            //self.pushCommentDetailsVC(postID:  response["postId"].stringValue)
        
        case .other:
            break
            
        case .adminDailyPost:
            if !response["postId"].stringValue.isBlank{
                FlowManager.pushPostDetails(postID: response["postId"].stringValue)
            }
        
        case .missedPuurCall:
            printDebug("handleMissedPuurCalls")
            let isPUURI = response["isPuurISession"].boolValue
            FlowManager.openEmmaProfile()
            if isPUURI {
            }else{
                FlowManager.pushChatVC(receiverID: response["senderId"].stringValue, notificationType: .other)

            }

            
        case .puurInviteNotification,.waitingForAcceptInvite:
            if response["startTime"].stringValue.isEmpty{
                FlowManager.pushChatVC(receiverID: UserModel.main.uid == response["receiverUserId"].stringValue ? response["senderUserId"].stringValue : response["receiverUserId"].stringValue, notificationType: notificationType,notificationID: response["pushId"].stringValue,asapId: response["asapUserId"].stringValue)
                break
            }else{
                FlowManager.makeCalendarTabRoot(invitationDate:response["startTime"].stringValue)
            }
        case .recommendedPuur:
            FlowManager.pushRecommendationController()
            
        default:
            break
        }
    }
    
    func pushCommentDetailsVC(postID: String) {
        guard let rootViewController = appDelegate.topViewController() else {
            return
        }
        let postDetailsVC = PuurCommentDetailsVC.instantiate(fromAppStoryboard: .CommentDetails)
        postDetailsVC.postID = postID
        postDetailsVC.hidesBottomBarWhenPushed = true
        rootViewController.navigationController?.pushViewController(postDetailsVC, animated: true)
    }
}



extension AppDelegate{
    func parseData(jsonString:String) -> JSON?{
        if let data = jsonString.data(using: .utf8) {
            do {
                // Parse the JSON data
                let json = try JSON(data: data)
                return json
                // Accessing values
              /*  let fid = json["google.c.fid"].stringValue
                let interruptionLevel = json["aps"]["interruption-level"].stringValue
                let alertBody = json["aps"]["alert"]["body"].stringValue
                let alertTitle = json["aps"]["alert"]["title"].stringValue
                let badge = json["aps"]["badge"].intValue
                let messageId = json["gcm.message_id"].stringValue
                let ae = json["google.c.a.e"].stringValue
                let senderId = json["google.c.sender.id"].stringValue
                
                // Parsing the nested 'data' JSON string
                if let dataString = json["data"].string,
                   let data = dataString.data(using: .utf8) {
                    let nestedData = try JSON(data: data)
                    let type = nestedData["type"].stringValue
                    let title = nestedData["title"].stringValue
                    let body = nestedData["body"].stringValue
                    let senderUserId = nestedData["senderUserId"].stringValue
                    let postId = nestedData["postId"].stringValue
                    let isAdminNotification = nestedData["isAdminNotification"].boolValue
                    let notificationId = nestedData["notificationId"].intValue
                    let pushId = nestedData["pushId"].stringValue
                    let receiverUserId = nestedData["receiverUserId"].stringValue
                    
                    // Print parsed values
                    print("Fid: \(fid)")
                    print("Interruption Level: \(interruptionLevel)")
                    print("Alert Body: \(alertBody)")
                    print("Alert Title: \(alertTitle)")
                    print("Badge: \(badge)")
                    print("Message ID: \(messageId)")
                    print("A.E: \(ae)")
                    print("Sender ID: \(senderId)")
                    print("Data Type: \(type)")
                    print("Data Title: \(title)")
                    print("Data Body: \(body)")
                    print("Sender User ID: \(senderUserId)")
                    print("Post ID: \(postId)")
                    print("Is Admin Notification: \(isAdminNotification)")
                    print("Notification ID: \(notificationId)")
                    print("Push ID: \(pushId)")
                    print("Receiver User ID: \(receiverUserId)")
                }*/
            } catch {
                print("Failed to parse JSON: \(error.localizedDescription)")
            }
        }
        return nil
    }
}
