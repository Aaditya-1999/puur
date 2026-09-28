//
//  CallProviderDelegate.swift
//  Puur
//
//  Created by Admin on 30/11/22.
//

import Foundation
import AVFoundation
import CallKit
import SwiftyJSON
import Realm
import AgoraRtcKit
import AVKit


class ProviderCallDelegate: NSObject {
    
    let callManager: CallManagers
    var puurModel = PUURModel()
    var callData:Calls?
    var ongoinCall: Calls?
    var agoraKit: AgoraRtcEngineKit!
    var callstaus:CallStates = .idle
    private var isCallStarted:Bool=false
    private var isCallAnswered:Bool=false
    fileprivate let provider: CXProvider
    
    init(callManager: CallManagers) {
        self.callManager = callManager
        provider = CXProvider(configuration: type(of: self).providerConfiguration)
        super.init()
        provider.setDelegate(self, queue: nil)
    }
    
    static var providerConfiguration: CXProviderConfiguration {
        let providerConfiguration = CXProviderConfiguration(localizedName: AppConstants.appName)
        providerConfiguration.iconTemplateImageData = AppImages.puurCallIcon.pngData()
        providerConfiguration.supportsVideo = false
        providerConfiguration.maximumCallsPerCallGroup = 1
        providerConfiguration.supportedHandleTypes = [.phoneNumber]
        return providerConfiguration
    }
    
    func endAllOngoingCall(uuid:UUID,to:String=""){
        isCallStarted = false
        DisableAudioObserver()
        provider.reportCall(with: uuid, endedAt: Date(), reason: .remoteEnded)
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            let topVC = UIApplication.topViewController()
            self.agoraKit = AgoraRtcEngineKit.sharedEngine(withAppId: AppConstants.AgoraAppId, delegate: nil)
            if !self.puurModel.isPuurISession {
                self.agoraKit.leaveChannel()
            }
            AppUserDefaults.save(value: true, forKey: .agoraCallStatus)
            AppUserDefaults.save(value: true, forKey: .declineInComingCall)
            AppUserDefaults.save(value: false, forKey: .ongoingCall)
            AppUserDefaults.save(value: false, forKey: .newCallreceived)
            let callComplete = AppUserDefaults.value(forKey: .callCompleted).boolValue
            if (topVC is CallScreenVC) || (topVC is PuurListenerVC) || (topVC is PurrIcallVC) || (topVC is PuurISelectionVC) || (topVC is PuurIVideoPlayer){
                if !callComplete {
                    if !self.puurModel.isPuurISession {
                        guard let agora = agoraKit else {
                            print("⚠️ Agora not initialized — cannot leave channel")
                            AppDelegate.shared.makeRootToTabBarVC()
                            return
                        }
                        agora.leaveChannel()
                    }
                    AppDelegate.shared.makeRootToTabBarVC()
                }
            }
        }
    }
    
    private func setupAudio(){
        do {
            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: AVAudioSession.Mode.voiceChat, options: [.defaultToSpeaker, .mixWithOthers, .allowBluetoothHFP,.allowBluetoothA2DP])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            printDebug("Speaker error : \(error)")
        }
    }
    
    private func DisableAudioObserver(){
        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            printDebug("Speaker error : \(error)")
        }
    }
    

    
    func reportIncomingCall(uuid: UUID, handle: String, hasVideo: Bool = false,id:String,pic:String,puurData:PUURModel, completion: ((NSError?) -> Void)?) {
        //setupAudio()
        AppUserDefaults.save(value: true, forKey: .newCallreceived)
        let update = CXCallUpdate()
        update.remoteHandle = CXHandle(type: .phoneNumber, value: handle)
        update.localizedCallerName = handle
        printDebug(handle)
        update.hasVideo = hasVideo
//        do {
//            try AVAudioSession.sharedInstance().setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker,.mixWithOthers, .allowBluetoothA2DP])
//            try AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
//            try AVAudioSession.sharedInstance().setActive(true)
//        } catch {
//        }
        provider.reportNewIncomingCall(with: uuid, update: update) { [weak self] error in
            DispatchQueue.main.async { [weak self] in
                if !SocketIOManager.isSocketConnected {
                    SocketIOManager.shared.establishConnection()
                }
                printDebug("callKit_newCall_id=>\(uuid)")
                guard let self = self else {return}
                self.isCallAnswered = false
                if error == nil {
                    self.agoraKit = AgoraRtcEngineKit.sharedEngine(withAppId: AppConstants.AgoraAppId, delegate: nil)
                    AppUserDefaults.save(value: false, forKey: .agoraCallStatus)
                    AppUserDefaults.save(value: true, forKey: .ongoingCall)
                    AppUserDefaults.save(value: false, forKey: .declineInComingCall)
                    let call = Calls(uuid: uuid, handle: handle,id: id,pic: pic)
                    self.puurModel = puurData
                    self.callData = call
                    self.callManager.add(call: call)
                }
                completion?(error as NSError?)
            }
        }
        
        var callCut = false
        // Check if isPuurISession is true and schedule auto-drop after 30 seconds
        if puurData.isPuurISession == true {
            DispatchQueue.main.asyncAfter(deadline: .now() + 20.0) { [weak self] in
                guard let self = self else { return }
                
                // Check if call is still active and not answered
                if !self.isCallAnswered && AppUserDefaults.value(forKey: .ongoingCall).boolValue {
                    printDebug("Auto-dropping call after 30 seconds due to isPuurISession = true")
                    
                    // End the call
                    AppDelegate.shared.providerDelegate.endAllOngoingCall(uuid: uuid)
                    AppDelegate.shared.callManagers.endCall(uuid: uuid) { error in
                        printDebug("Auto-drop error: \(String(describing: error))")
                    }
                    
                    // Update call status
                    AppUserDefaults.save(value: false, forKey: .ongoingCall)
                    AppUserDefaults.save(value: false, forKey: .newCallreceived)

                    // Show missed call notification
                    let senderId = UserModel.main.uid == puurData.to ? puurData.from : puurData.to
                    self.showMissedCallNotification(userName: handle, senderId: senderId)
                }
            }
        }
        let id = AppUserDefaults.value(forKey: .channelName).stringValue
        FirebaseCallsController.shared.addCallListener(channelId: id) { value in
            if value == "End"{
                if callCut{
                    return
                }
                DispatchQueue.main.async {
                    AppDelegate.shared.providerDelegate.endAllOngoingCall(uuid: globalCallUUID ?? UUID())
                    AppDelegate.shared.callManagers.endCall(uuid: globalCallUUID ?? UUID()) { error in
                        printDebug(error)
                    }
                    AppUserDefaults.save(value: false, forKey: .ongoingCall)
                    AppUserDefaults.save(value: false, forKey: .newCallreceived)
                    FirebaseCallsController.shared.removecallNode(channelId: id)
                    if !self.isCallAnswered{
                        let id = UserModel.main.uid == self.puurModel.to ? self.puurModel.from : self.puurModel.to
                        self.showMissedCallNotification(userName: handle, senderId: id)
                    }
                }
                callCut = true
            }else if value == "killed"{
                DispatchQueue.main.async {
                    AppUserDefaults.save(value: false, forKey: .ongoingCall)
                    AppUserDefaults.save(value: false, forKey: .newCallreceived)

                    AppDelegate.shared.callManagers.endCall(uuid: globalCallUUID ?? UUID()) { error in
                        printDebug(error)
                        let tabBarVC = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
                        AppDelegate.shared.window?.rootViewController = tabBarVC
                    }
                }
            }
        }
        
        SocketIOManager.shared.listenCallState{  json in
            printDebug("1stt")
            if callCut{
                return
            }
            DispatchQueue.main.async {
                if json.state == 99 {
                    //callCut = true
                    AppUserDefaults.save(value: true, forKey: .agoraCallStatus)
                    AppDelegate.shared.providerDelegate.endAllOngoingCall(uuid: globalCallUUID ?? UUID())
                    AppDelegate.shared.callManagers.endCall(uuid: globalCallUUID ?? UUID()) { error in
                        printDebug(error)
                    }
                }
            }
        }
    }
    
    func showMissedCallNotification(userName:String,senderId:String) {
        let content = UNMutableNotificationContent()
        content.title = "Missed Call from \(userName)"
        content.body = "Tap here to call back now."
        content.sound = UNNotificationSound.default
        if puurModel.isPuurISession{
            content.userInfo = ["notificationId": 30,"senderId":senderId,"isPuurISession":true]
        }else{
            content.userInfo = ["notificationId": 30,"senderId":senderId]
        }

        // Customize notification presentation
        let request = UNNotificationRequest(identifier: "missedCallNotification", content: content, trigger: nil)

        // Add the notification request
        UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
    }
    
    
    func showCallingScreen(callType:CallType,isAsapCall:Bool){
        guard let topVC = (UIApplication.shared.delegate as! AppDelegate).window?.rootViewController as? MainTabBarController, let nav = topVC.viewControllers?.first as? UINavigationController else{return}
        topVC.selectedIndex = 0
        let vc = CallScreenVC.instantiate(fromAppStoryboard: .Call)
        vc.isAsapCall = isAsapCall
        vc.hidesBottomBarWhenPushed = true
        vc.callType = callType
        vc.puurData = self.puurModel
        vc.callData = self.callData
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        nav.pushViewController(vc, animated: true)
    }
    
    func gotoPuurListiner(callType:CallType,isAsapCall:Bool){
        guard let topVC = (UIApplication.shared.delegate as! AppDelegate).window?.rootViewController as? MainTabBarController, let nav = topVC.viewControllers?.first as? UINavigationController else{return}
        topVC.selectedIndex = 0
        let EFFECT_ID = Int32()
        let litsenerVC = PuurListenerVC.instantiate(fromAppStoryboard: .StartPuur)
        litsenerVC.isAsapCall = isAsapCall
        litsenerVC.hidesBottomBarWhenPushed = true
        litsenerVC.notificationID = ""
        litsenerVC.puurData = self.puurModel
        litsenerVC.EFFECT_ID = EFFECT_ID
        litsenerVC.call = self.callData
        if callType == .receive{
            litsenerVC.isReceiver = true
        }
        AppConstants.switchCount = 0
        AppConstants.switchChatRole = .listener
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        nav.pushViewController(litsenerVC, animated: true)
    }
    
    
    func gotoPuurIspace(){
        guard let topVC = (UIApplication.shared.delegate as! AppDelegate).window?.rootViewController as? MainTabBarController, let nav = topVC.viewControllers?.first as? UINavigationController else{return}
        topVC.selectedIndex = 0
        let litsenerVC = PuurIVideoPlayer.instantiate(fromAppStoryboard: .PuurI)
        litsenerVC.isReciver = true
        litsenerVC.isCallBack = puurModel.isCallBack
        printDebug("callback--\(puurModel.isCallBack)")
        litsenerVC.isFromNowButtonTapped = true
        litsenerVC.hidesBottomBarWhenPushed = true
        nav.pushViewController(litsenerVC, animated: true)
    }
    
    
    
    func updatePuurStatus(){
        let puurID = self.puurModel.puurId
        WebServices.updatePuurStatus(params: [ApiKey.puurId: puurID, ApiKey.status: PUURStatus.initiated.rawValue], loader: true, success: { (json) in
        }, failure: { (error, code) in
        })
    }
    
    func endCallPush(uuid:UUID){
        let userID = UserModel.main.uid == puurModel.from ? puurModel.to : puurModel.from
        let params:JSONDictionary = [ApiKey.to:userID,ApiKey.notificationId:10,ApiKey.notificationPayload:["callUUID":"\(uuid)"]]
        WebServices.postNotification(params: params)
        printDebug("ENDCALLCOMPle CALL UUID \(uuid)")
        if !puurModel.isPuurISession {
            guard let agora = agoraKit else {
                print("⚠️ Agora not initialized — cannot leave channel")
                return
            }
            agora.leaveChannel()
        }
    }
    
    func joinChannel() {
        let token = AppUserDefaults.value(forKey: .channelToken).stringValue
        let channelId = AppUserDefaults.value(forKey: .channelName).stringValue
        agoraKit?.setDefaultAudioRouteToSpeakerphone(true)
        joinedSetup(token: token, channelId: channelId)
    }
    
    private func joinedSetup(token:String,channelId:String){
        let userRole: AgoraClientRole = .broadcaster
        let option = AgoraRtcChannelMediaOptions()
        option.clientRoleType = .broadcaster
        option.channelProfile = .communication
        let result = agoraKit.joinChannel(
            byToken: token, channelId: channelId, uid: 0, mediaOptions: option,
            joinSuccess: { (channel, uid, elapsed) in }
        )
        if (result == 0) {
            self.agoraKit.enableAudio()
            self.agoraKit.setParameters("{\"che.audio.echo_cancellation\":true}")
            alramSetup()
            print("Successfully joined the channel as \(userRole)")
        }else{
            print("notjoineeed")
        }
    }
    
    fileprivate func alramSetup() {
        let session = PuurCallAudio.sharedHelper.audioSession
        do {
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowAirPlay, .allowBluetoothA2DP,.allowBluetoothHFP])
            if let BLinput = session.availableInputs?.filter({$0.portType == .bluetoothHFP || $0.portType == .bluetoothLE || $0.portType == .bluetoothA2DP || $0.portType == .headphones}).first{
                try session.setPreferredInput(BLinput)
                self.agoraKit.setEnableSpeakerphone(false)
                printDebug("CallPEarphoness")
            }else{
                try session.overrideOutputAudioPort(.speaker)
                self.agoraKit.setEnableSpeakerphone(true)
                printDebug("CallPSpeaker")
            }
        } catch {
            printDebug("Failed to change AVSession preferences, \(error.localizedDescription)")
            return
        }
    }
}

// MARK: - CXProviderDelegate

extension ProviderCallDelegate: CXProviderDelegate {
    func providerDidReset(_ provider: CXProvider) {
        stopAudio()
        for call in callManager.calls {
            call.end()
        }
        callManager.removeAllCalls()
    }
    
    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        guard let call = callManager.callWithUUID(uuid: action.callUUID) else {
            action.fail()
            return
        }
        FirebaseCallsController.shared.saveCall(channelId: AppUserDefaults.value(forKey: .channelName).stringValue,
                                                dict: ["callStatus":"Accept"])
        configureAudioSession()
        if !puurModel.isPuurISession {
            joinChannel()
        }
        self.ongoinCall = call
        //self.showCallingScreen(callType: .receive, isAsapCall: false)
        printDebug("isEmaaCalling==>\(puurModel.isPuurISession)")
        if !puurModel.isPuurISession {
            self.gotoPuurListiner(callType: .receive, isAsapCall: false)
        }else{
            self.gotoPuurIspace()
        }
        call.answer()
        isCallStarted = true
        isCallAnswered = true
        action.fulfill()
    }
    
    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        
        guard let call = callManager.callWithUUID(uuid: action.callUUID) else {
            action.fail()
            return
        }
        printDebug("callKit_end_id=>\(action.callUUID)")
        stopAudio()
        isCallStarted = false
        DisableAudioObserver()
        call.end()
        
        let id = AppUserDefaults.value(forKey: .channelName).stringValue
        WebServices.endVoipCall(parameters: ["puurId":self.puurModel.id],success: { (json) in
        }, failure: {  (err, code) in
            
        })
        if !id.isEmpty{
            FirebaseCallsController.shared.saveCall(channelId: id, dict: ["callStatus":"End"])
            FirebaseCallsController.shared.removecallNode(channelId: id)
            FirebaseCallsController.shared.removeCallSateNode(channelId: id)
        }
        self.ongoinCall = nil
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        AppDelegate.shared.callManagers.end(call: call) { [weak self] error in
            DispatchQueue.main.async { [weak self] in
                guard let self else {return()}
                if let error = error {
                    printDebug(" >>> Error in ending call from callKit delegate method \(error.localizedDescription)")
                    action.fail()
                } else {
                    self.callManager.end(call: call)
                    self.callManager.remove(call: call)
                    if "\(call.uuid)".isBlank {
                        self.endCallPush(uuid: action.callUUID)
                    }else{
                        self.endCallPush(uuid: call.uuid)
                    }
                    PuurCallAudio.sharedHelper.stopRingTone()
                    printDebug("callEndedddd")
                    action.fulfill()
                }
                if !self.puurModel.isPuurISession {
                    guard let agora = agoraKit else {
                        print("⚠️ Agora not initialized — cannot leave channel")
                        AppDelegate.shared.providerDelegate.endAllOngoingCall(uuid: globalCallUUID ?? UUID())
                        return
                    }
                    self.agoraKit.leaveChannel()
                }
                AppDelegate.shared.providerDelegate.endAllOngoingCall(uuid: globalCallUUID ?? UUID())
            }
        }
    }
    
    func provider(_ provider: CXProvider, perform action: CXSetHeldCallAction) {
        guard let call = callManager.callWithUUID(uuid: action.callUUID) else {
            action.fail()
            return
        }
        
        call.state = action.isOnHold ? .held : .active
        
        if call.state == .held {
            stopAudio()
        } else {
            startAudio()
        }
        
        action.fulfill()
    }
    
    func provider(_ provider: CXProvider, perform action: CXSetMutedCallAction) {
        printDebug("callKit_muteddd_id=>\(action.uuid)")
        self.agoraKit = AgoraRtcEngineKit.sharedEngine(withAppId: AppConstants.AgoraAppId, delegate: nil)
        self.agoraKit.muteLocalAudioStream(action.isMuted)
        AppUserDefaults.save(value: "\(action.uuid)", forKey: .isCurrentUdid)
        AppUserDefaults.save(value: action.isMuted, forKey: .isMuted)
        action.fulfill()
    }
    
    func provider(_ provider: CXProvider, perform action: CXStartCallAction) {
        let call = Calls(uuid: action.callUUID, outgoing: true, handle: action.handle.value)
        call.connectedStateChanged = { [weak self] in
            guard let strongSelf = self else { return }
            
            if case .pending = call.connectedState {
                strongSelf.provider.reportOutgoingCall(with: call.uuid, startedConnectingAt: Date())
            } else if case .complete = call.connectedState {
                strongSelf.provider.reportOutgoingCall(with: call.uuid, connectedAt: Date())
            }
        }
        call.start { [weak self] success in
            guard let strongSelf = self else { return }
            if success {
                action.fulfill()
                strongSelf.callManager.add(call: call)
                globalCallUUID = action.callUUID
            } else {
                action.fail()
            }
        }
    }
    
    func provider(_ provider: CXProvider, didActivate audioSession: AVAudioSession) {
        print("✅ CallKit activated audio session")
        try? audioSession.setCategory(
            .playAndRecord,
            mode: .voiceChat,
            options: [
                .defaultToSpeaker,
                .allowBluetoothHFP,
                .allowBluetoothA2DP,
                .mixWithOthers
            ]
        )
    }
    
    func provider(_ provider: CXProvider, didDeactivate audioSession: AVAudioSession) {
        printDebug("didDeactivate called")
    }
}



//MARK:- call Manager Class//
//========================//
class CallManagers {
    
    static let shared: CallManagers = CallManagers()
    var callsChangedHandler: (() -> Void)?
    
    private(set) var calls = [Calls]()
    private let callController = CXCallController()
    
    func muteUnMute(_ trns:CXTransaction, completion:((NSError?)->Void)? = nil){
        printDebug("kkp=\(trns.uuid)")
        requestTransactions(trns)
    }
    
    func startCall(handle: String, videoEnabled: Bool=false,isEmaa:Bool=false) {
        let handle = CXHandle(type: .phoneNumber, value: handle)
        let id = UUID()
        let startCallAction = CXStartCallAction(call: id, handle: handle)
        globalCallUUID = id
        startCallAction.isVideo = videoEnabled
        let transaction = CXTransaction(action: startCallAction)
        requestTransactions(transaction)
    }
    
    func endCall(uuid: UUID, completionHandler: ((NSError?) -> Void)? = nil) {
        //printDebug("endFunctionWithUuid==>uuid\(uuid)")
        let endCallAction = CXEndCallAction(call: uuid)
        let transaction = CXTransaction(action: endCallAction)
        self.requestTransaction(transaction, completionHandler: completionHandler)
    }
    
    func end(call: Calls, completionHandler: ((NSError?) -> Void)? = nil) {
        //printDebug("endFunctionWithCall==>id\(call.uuid) **** \(call)")
        let endCallAction = CXEndCallAction(call: call.uuid)
        let transaction = CXTransaction(action: endCallAction)
        self.requestTransaction(transaction, completionHandler: completionHandler)
    }
    
    func endOutGoing(call: UUID, completionHandler: ((NSError?) -> Void)? = nil) {
        let endCallAction = CXEndCallAction(call: call)
        let transaction = CXTransaction(action: endCallAction)
        self.requestTransaction(transaction, completionHandler: completionHandler)
    }
    
    func endlockScreencall(call: Calls, idToke:UUID, completionHandler: ((NSError?) -> Void)? = nil) {
        printDebug("newFunction==>id\(call.uuid) **** \(call)")
        let endCallAction = CXEndCallAction(call: idToke)
        let transaction = CXTransaction(action: endCallAction)
        self.requestTransaction(transaction)
    }
    
    func setHeld(call: Calls, onHold: Bool, completionHandler: ((NSError?) -> Void)? = nil) {
        let setHeldCallAction = CXSetHeldCallAction(call: call.uuid, onHold: onHold)
        let transaction = CXTransaction()
        transaction.addAction(setHeldCallAction)
        self.requestTransaction(transaction, completionHandler: completionHandler)
    }
    
    private func requestTransaction(_ transaction: CXTransaction) {
        self.callController.request(transaction) { [weak self] error in
            if let error = error {
                printDebug("Error requesting transaction: \(error)")
            } else {
                printDebug("Requested transaction successfully")
                self?.removeAllCalls()
            }
        }
    }
    
    private func requestTransactions(_ transaction: CXTransaction) {
        callController.request(transaction) { error in
            if let error = error {
                print("Error requesting transaction: \(error)")
            } else {
                print("Requested transaction successfully")
            }
        }
    }
    
    private func requestTransaction(_ transaction: CXTransaction, completionHandler: ((NSError?)->Void)? = nil) {
        self.callController.request(transaction) { [weak self] error in
            if let error = error {
                let controller = CXCallController()
                let transaction = CXTransaction(action:CXEndCallAction(call: UUID()))
                controller.request(transaction,completion: { error in
                    if error == nil{
                        printDebug(" >>> Sucessss uuid...: \(String(describing: error))")
                    }else{
                        printDebug(" >>> Error uuid...: \(String(describing: error))")
                    }
                })
                printDebug(" >>> Error requesting transaction in CallManagers...: \(error)")
            } else {
                printDebug(" >>> Requested transaction successfully in CallManagers...")
                self?.removeAllCalls()
            }
            completionHandler?(error as NSError?)
        }
    }
    
    func callWithUUID(uuid: UUID) -> Calls? {
        guard let index = calls.firstIndex(where: { $0.uuid == uuid }) else {
            return nil
        }
        return calls[index]
    }
    
    func add(call: Calls) {
        calls.append(call)
        call.stateChanged = { [weak self] in
            guard let strongSelf = self else { return }
            strongSelf.callsChangedHandler?()
        }
        callsChangedHandler?()
    }
    
    func remove(call: Calls) {
        guard let index = calls.firstIndex(where: { $0 === call }) else { return }
        calls.remove(at: index)
        callsChangedHandler?()
    }
    
    func removeAllCalls() {
        calls.removeAll()
        callsChangedHandler?()
        calls = []
    }
}


//MARK:- call enum
enum CallState {
    case connecting
    case active
    case held
    case ended
}

enum ConnectedState {
    case pending
    case complete
}

class Calls {
    
    let uuid: UUID
    let outgoing: Bool
    let handle: String
    let id:String
    let pic:String
    
    var state: CallState = .ended {
        didSet {
            stateChanged?()
        }
    }
    
    var connectedState: ConnectedState = .pending {
        didSet {
            connectedStateChanged?()
        }
    }
    
    var stateChanged: (() -> Void)?
    var connectedStateChanged: (() -> Void)?
    
    init(uuid: UUID, outgoing: Bool = false, handle: String,id:String="",pic:String="") {
        self.uuid = uuid
        self.outgoing = outgoing
        self.handle = handle
        self.id = id
        self.pic = pic
        
    }
    
    func start(completion: ((_ success: Bool) -> Void)?) {
        completion?(true)
        
        DispatchQueue.main.asyncAfter(wallDeadline: DispatchWallTime.now() + 3) {
            self.state = .connecting
            self.connectedState = .pending
            
            DispatchQueue.main.asyncAfter(wallDeadline: DispatchWallTime.now() + 1.5) {
                self.state = .active
                self.connectedState = .complete
            }
        }
    }
    
    func answer() {
        state = .active
    }
    
    func end() {
        state = .ended
    }
}

