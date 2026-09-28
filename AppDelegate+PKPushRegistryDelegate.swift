//
//  AppDelegate+PKPushRegistryDelegate.swift
//  PUUR
//
//  Created by  on 31/08/17.
//  Copyright © 2017. All rights reserved.
//

import PushKit
import SwiftyJSON
import UIKit

// MARK: PKPushRegistryDelegate
//=============================
extension AppDelegate: PKPushRegistryDelegate {
    func pushRegistry(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType, completion: @escaping () -> Void) {
        UIApplication.shared.applicationIconBadgeNumber = 0
        NSLog("Got new callback incoming notification")
        if !AppUserDefaults.value(forKey: .ongoingCall).boolValue{
            self.pushRegistry(registry, didReceiveIncomingPushWith: payload, for: type)
        }
        else{
            if let id = (payload.dictionaryPayload[AnyHashable("aps")] as? [AnyHashable:Any])?["channelName"] as? String{
                printDebug("otherCallID--\(id)")
                FirebaseCallsController.shared.saveCall(channelId: id, dict: ["callStatus":"NoAnswer"])
            }
        }
        
        DispatchQueue.main.async {
            completion()
        }
    }
    
    func pushRegistry(_ registry: PKPushRegistry, didUpdate pushCredentials: PKPushCredentials, for type: PKPushType) {
        let token = pushCredentials.token.map { String(format: "%02.2hhx", $0) }.joined()
        AppUserDefaults.save(value: token, forKey: .voipToken)
        printDebug("token:--\(token)")
        DeviceDetail.voipToken = token
    }
    
    func pushRegistry(_ registry: PKPushRegistry, didReceiveIncomingPushWith payload: PKPushPayload, for type: PKPushType) {
        printDebug(" PKPushPayload: %@\(payload.dictionaryPayload), push type: \(String(describing: type))");
        UIApplication.shared.applicationIconBadgeNumber = 0
        guard type == .voIP else { return }
        var caller = Caller(name: "PUUR USER", identifier:  "PUUR ID", hasVideo: false, type: NotificationTypes.calling.rawValue, callerImage: "", jobTitle: "", specilitiesName: "")
        
        let data = payload.dictionaryPayload
        var image = ""
        var channelName = ""
        var calltoken = ""
        var callerId = ""
        var callerName = "PUUR USER"
        
        if let callTok =  data[AnyHashable("token")] as? String {
            calltoken = callTok
            
        }
        if let nameChannel =  data[AnyHashable("channelName")] as? String {
            channelName = nameChannel
            
        }
        if let aps = data[AnyHashable("aps")] as? [AnyHashable:Any] {
            if let sound = aps["sound"] as? String {
                if sound != "ping.aiff" {
                    return
                }
            }
            
            if let userImage = aps["senderImage"] as? String{
                image = userImage
            }
            if let cName = aps["channelName"] as? String{
                channelName = cName
            }
            if let cToken = aps["token"] as? String{
                calltoken = cToken
            }
            
            if let callerID = aps["senderId"] as? String{
                callerId = callerID
            }
            
            if let callName = aps["senderName"] as? String{
                callerName = callName
            }
            let apsData = JSON(aps)
            let data = self.setData(data:PuurVoipModel(apsData))
            
            if aps["alert"] is String {
                caller = Caller(name: callerName, identifier:  callerId, hasVideo: false, type: NotificationTypes.calling.rawValue, callerImage: image, jobTitle: "", specilitiesName: "")
                AppUserDefaults.save(value: channelName, forKey: .channelName)
                AppUserDefaults.save(value: calltoken, forKey: .channelToken)
                self.displayIncomingCall(for: caller,token: calltoken,channelName: channelName, puurData: data) { _ in
                }
            }
        }
    }
    
    // Display the incoming call to the user
    @available(iOS 10.0, *)
    func displayIncomingCall(for caller: Caller,token:String,channelName:String,puurData:PUURModel ,completion: ((NSError?) -> Void)? = nil) {
        AppDelegate.shared.displayIncomingCall(uuid: globalCallUUID ?? UUID(),
                                               handle: caller.name,
                                               hasVideo: false,
                                               pic: caller.callerImage,
                                               id: caller.identifier,
                                               puurData:puurData) { error in
        }
    }
    
    func setData(data:PuurVoipModel) -> PUURModel{
        var model = PUURModel()
        model.puurId = data.puur.Id
        if UserModel.main.uid == data.puur.from{
            model.from = data.puur.to
            model.to = data.puur.from
        }else{
            model.from = data.puur.from
            model.to = data.puur.to
        }
        printDebug("CallByEmma\(data.puur.isPuurINow) \(data.isPuurISession)")
        if data.puur.isPuurINow ||  data.puur.isPuurISession{
            model.isPuurISession = true
        }
        model.isCallBack = data.isCallBack
        model.startTime = data.puur.startTime.toDate(dateFormat: DateFormat.yyyyMMddHHmmssz.rawValue)
        model.endTime =  data.puur.endTime.toDate(dateFormat: DateFormat.yyyyMMddHHmmssz.rawValue)
        model.puurStartDate = data.puur.puurDate.toDate(dateFormat: DateFormat.yyyyMMddHHmmssz.rawValue)
        model.createdDate = data.puur.createdAt
        model.joinedUsers = data.puur.joinedUsers
        model.userName = data.senderName
        model.palName = data.receiverName
        model.palProfilePicture = data.receiverImage
        model.userProfilePicture = data.senderImage
        model.palAvgRating = data.receiverRating
        model.userAvgRating = data.senderRating
        model.isFirstWeekCase = false
        model.repeatPuur = data.puur.repeatPuur
        model.repeatPuurId = data.puur.Id
        model.isRepeatPuur = data.puur.isRepeatPuur
        model.id = data.puur.Id
        model.completedBy = ""
        model.isUserCommunityUnlocked = data.isUserCommunityUnlocked
        model.isPalCommunityUnlocked = data.isPalCommunityUnlocked
        model.sharer = data.sharer
        model.receiverFirstName = data.receiverFirstName
        model.senderFirstName = data.senderFirstName
        model.emotions = AppConstants.pickerData//data.emotion
        return model
    }
}

