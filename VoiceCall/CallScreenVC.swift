//
//  CallScreenVC.swift
//  Puur
//
//  Created by Appinventiv on 09/12/20.
//

import UIKit
import AVFoundation
import AVKit
import CallKit
import AgoraRtcKit

class CallScreenVC: BaseVC {
    
    //MARK:- Properties
    //================
    var callType = CallType.send
    var caller: Caller!
    var isAsapCall:Bool = false
    var isCallAccepted = false
    var notificationID=""
    var pic = ""
    var palName = ""
    var channelToken = ""
    var agoraKit: AgoraRtcEngineKit!
    var channelNAme = ""
    var filePath = ""
    var EFFECT_ID = Int32()
    var isJoined=false
    var countt=0
    var isdisapper=false
    
    //MARK:- IBOutlets
    //=================
    @IBOutlet weak var backgroundUserImageView: UIImageView!
    @IBOutlet weak var palImgView: UIImageView!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var palNameLbl: UILabel!
    @IBOutlet weak var hangUpButton: UIButton!
    @IBOutlet weak var muteBtn: UIButton!
    @IBOutlet weak var tapBtn: UIButton!
    @IBOutlet weak var acceptBtn: UIButton!
    @IBOutlet weak var rejectBtn: UIButton!
    @IBOutlet weak var callerStack: UIStackView!
    @IBOutlet weak var receiverStack: UIStackView!
    @IBOutlet weak var tapInfoLabel: UILabel!
    @IBOutlet weak var tapinfoVIew: UIView!
    @IBOutlet weak var speakerBtn: UIButton!
    @IBOutlet weak var minimizeButton:UIButton!
    
    // var litsenerVC:PuurListenerVC?
    var user: User!
    var isReceiver: Bool = false
    var isMuted = false {
        didSet {
            muteBtn.setImage(isMuted ? UIImage(named: "icDisabledMute") : UIImage(named: "icUnmute"), for: .normal)
        }
    }
    var isOnSpeaker = true  {
        didSet {
            //speakerBtn.setImage(isOnSpeaker ? UIImage(named: "icSpeaker") : UIImage(named: "icSpeakeroff"), for: .normal)
        }
    }
    var puurData : PUURModel = PUURModel()
    var timer: Timer?
    var isUserMoveToConversationScreen = false
    var enableLoudspeaker:Bool = true
    var hasCallConnected = false
    var callData:Calls?
    var callStaus:CallStates = .idle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        muteBtn.setImage(UIImage(named: "icUnmute"), for: .normal)
        speakerBtn.setImage(UIImage(named: "icSpeaker"), for: .normal)
        let imgStr = self.puurData.to == UserModel.main.uid ? self.puurData.userProfilePicture : self.puurData.palProfilePicture
        backgroundUserImageView.setImage_kf(imageString: imgStr, placeHolderImage: #imageLiteral(resourceName: "ic-placeholder"))
        palImgView.setImage_kf(imageString: imgStr, placeHolderImage: #imageLiteral(resourceName: "ic-placeholder"))
        palImgView.cornerRadius = palImgView.height / 2
     
        palNameLbl.text = self.puurData.to == UserModel.main.uid ? self.puurData.userName : self.puurData.palName
        palNameLbl.font = AppFonts.SourceSansProSemiBold.withSize(24)
        statusLabel.font = AppFonts.SourceSansProSemiBold.withSize(18)

        switch self.callType {
        case .send:
            setStatusLabelText("Connecting..")
            minimizeButton.isHidden = true
            receiverStack.isHidden = true
            callerStack.isHidden = false
            tapinfoVIew.isHidden = true
            if callType == .send{
                agoraSetup()
                let name = self.puurData.to == UserModel.main.uid ? self.puurData.userName : self.puurData.palName
                AppDelegate.shared.callManagers.startCall(handle: name)
                timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateTimer), userInfo: nil, repeats: true)
                AppUserDefaults.save(value: true, forKey: .ongoingCall)
            }
            break
        case .receive:
            minimizeButton.isHidden = false
            hasCallConnected = true
            setStatusLabelText("00:00")
            callerStack.isHidden = false
            receiverStack.isHidden = true
            tapinfoVIew.isHidden = false
            updatePuurStatus()
            break
        }
        let id = AppUserDefaults.value(forKey: .channelName).stringValue
        setFirebaseCaller(id: id)
        NotificationCenter.default.addObserver(self, selector: #selector(willEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        
        AnalyticsManager.shared.trackEvent(name: "CallScreenOpened", parameters: [
            "Userid": UserModel.main.uid,
            "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
        ])
    }
    
    @objc func updateTimer() {
        countt+=1
        printDebug(countt)
        let name = self.puurData.to == UserModel.main.uid ? self.puurData.palName : self.puurData.userName
        let idd = self.puurData.to == UserModel.main.uid ? self.puurData.from : self.puurData.to
        if countt >= 30 {
            // SocketIOManager.shared.connectSocket { (success) in
            SocketIOManager.shared.emitMissedCall(params: ["opponentId":idd,
                                                           "title":name,
                                                           "messageText":"Missed voice call by \(name)"]) { status in
                printDebug(status)
            }
            //            }
            handleEndCall()
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
       // stopMusicWhenRingtonePlays()
        if !CommonFunctions.microphonePermission(){
            handleEndCall()
            CommonFunctions.checkMicForIncoming(vc: self)
            PuurCallAudio.sharedHelper.stopAllAudioSession()
        }
        if let navigationController = self.navigationController {
            navigationController.interactivePopGestureRecognizer?.isEnabled = false
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        switch callType {
        case .receive:
            if !isUserMoveToConversationScreen{
                updateCallScreenWhenCallConnected()
            }
            if AppUserDefaults.value(forKey: .agoraCallStatus).boolValue{
                handleEndCall()
            }
            if AppUserDefaults.value(forKey: .isMuted).boolValue {
                isMuted = true
            }
        default:
            break
        }
        if isUserMoveToConversationScreen{
            tapinfoVIew.isHidden = true
            statusLabel.isHidden = true
        }
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        agoraKit.stopEffect(EFFECT_ID)
        agoraKit.stopAllEffects()
        timer?.invalidate()
        isdisapper = true
        PuurOutBoundRinger.sharedHelper.stopOutBoundTone()
        if let navigationController = self.navigationController {
            navigationController.interactivePopGestureRecognizer?.isEnabled = true
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        agoraKit.stopEffect(EFFECT_ID)
        agoraKit.stopAllEffects()
        isdisapper = true
        PuurOutBoundRinger.sharedHelper.stopOutBoundTone()
        
    }
    
    deinit {
        agoraKit.stopEffect(EFFECT_ID)
        agoraKit.stopAllEffects()
        printDebug("Call Screen deinit")
        PuurOutBoundRinger.sharedHelper.stopOutBoundTone()
        FirebaseCallsController.shared.removeListener(channelId: AppUserDefaults.value(forKey: .channelName).stringValue)
    }
    
    @objc func willEnterForeground() {
        if AppUserDefaults.value(forKey: .isMuted).boolValue {
            isMuted = true
        }
    }
    
    //MARK:- Methods
    
    private func setFirebaseCaller(id:String){
        if callType == .send{
            printDebug("\(id),\(AppUserDefaults.value(forKey: .channelName).stringValue)")
            FirebaseCallsController.shared.addCallListener(channelId: id) { [weak self] callStatus in
                guard let self = self else {return}
                printDebug("==>\(callStatus)")
                if callStatus == "Accept"{
                    if !isJoined{
                        isJoined = true
                        PuurCallAudio.sharedHelper.stopRingTone()
                        PuurOutBoundRinger.sharedHelper.stopOutBoundTone()
                        FirebaseCallsController.shared.removeListener(channelId: AppUserDefaults.value(forKey: .channelName).stringValue)
                        self.goToLitsnerScreen()
                    }else{
                        printDebug("notttttt")
                    }
                }else if callStatus == "End"{
                    if !isdisapper{
                        FirebaseCallsController.shared.removeListener(channelId: AppUserDefaults.value(forKey: .channelName).stringValue)
                        self.handleEndCall()
                    }
                }else if callStatus == "NoAnswer"{
                    if !isdisapper{
                        FirebaseCallsController.shared.removeListener(channelId: AppUserDefaults.value(forKey: .channelName).stringValue)
                        let name = self.puurData.to == UserModel.main.uid ? self.puurData.userName : self.puurData.palName
                        CommonFunctions.showToastWithMessage("\(name) is busy on another call")
                        handleBusyCall()
                    }
                }
            }
        }
    }
    
    func updatePuurStatus(){
        let puurID = self.puurData.puurId
        WebServices.updatePuurStatus(params: [ApiKey.puurId: puurID, ApiKey.status: PUURStatus.initiated.rawValue], loader: true, success: { (json) in
        }, failure: { (error, code) in
        })
    }
    
    func agoraSetup(){
        let config = AgoraRtcEngineConfig()
        config.appId = AppConstants.AgoraAppId
        agoraKit = AgoraRtcEngineKit.sharedEngine(with: config, delegate: self)
        DispatchQueue.delay(2.0) {
            self.playRingTone()
        }
       // let token = AppUserDefaults.value(forKey: .channelToken).stringValue
       // let channelId = AppUserDefaults.value(forKey: .channelName).stringValue
        agoraKit?.setDefaultAudioRouteToSpeakerphone(true)
        //joinedSetup(token: token, channelId: channelId)
        
    }
    
    private func joinedSetup(token:String,channelId:String){
        let option = AgoraRtcChannelMediaOptions()
        option.clientRoleType = .broadcaster
        option.channelProfile = .communication
        let result = agoraKit.joinChannel(
            byToken: token, channelId: channelId, uid: 0, mediaOptions: option,
            joinSuccess: { (channel, uid, elapsed) in
                printDebug("CL User Joined with token")
            }
        )
        if (result == 0) {
            //            playRingTone()
            printDebug("user-joineeed")
            //agoraKit?.setAudioProfile(AgoraAudioProfile.default)
            //agoraKit?.setAudioScenario(AgoraAudioScenario.meeting)
        }else{
            printDebug("user-joineeed")
        }
    }
    
    func playRingTone(){
        let path = NSURL(fileURLWithPath: Bundle.main.path(forResource: "basic_caller_tune", ofType: "mp3")!)
        let filePath:String = path.path ?? ""
        agoraKit.setAudioProfile(AgoraAudioProfile.default)
        agoraKit.setAudioScenario(AgoraAudioScenario.gameStreaming)
        agoraKit.playEffect(EFFECT_ID, filePath: filePath,
                            loopCount: -1,
                            pitch:1,
                            pan: 0.0,
                            gain: 100,
                            publish: false,
                            startPos: 0)
    }

    
    func setMuteUnmute(){
    }
    
    
    @objc func reachableNetwork() {
        PuurCallAudio.sharedHelper.stopRingTone()
        printDebug("****")
        printDebug(channelToken)
        printDebug(channelNAme)
        printDebug("========")
        goToLitsnerScreen()
    }
    
    func hitEndCall(id:String){
        if self.hasCallConnected {
            AppDelegate.shared.providerDelegate.endAllOngoingCall(uuid: globalCallUUID ?? UUID(),to: id)
            AppDelegate.shared.callManagers.endCall(uuid: globalCallUUID ?? UUID()) { error in
                printDebug(error)
            }
        }
        agoraKit.leaveChannel()
    }
    
    private func handleEndCall(notificationID:String=""){
        if callType == .send{
            AppDelegate.shared.callManagers.endOutGoing(call: globalCallUUID ?? UUID())
            agoraKit.stopEffect(EFFECT_ID)
            agoraKit.stopAllEffects()
            agoraKit.leaveChannel()
            PuurOutBoundRinger.sharedHelper.stopOutBoundTone()
            
            if countt < 28{
                let name = self.puurData.to == UserModel.main.uid ? self.puurData.palName : self.puurData.userName
                let idd = self.puurData.to == UserModel.main.uid ? self.puurData.from : self.puurData.to
                
                // SocketIOManager.shared.connectSocket { (success) in
                SocketIOManager.shared.emitMissedCall(params: ["opponentId":idd,
                                                               "title":"Missed Call from \(name)",
                                                               "messageText":"Tap here to call back now."]) { status in
                    printDebug(status)
                }
                //   }
            }
        }
        self.timer?.invalidate()
        let id = UserModel.main.uid == puurData.to ? puurData.from : puurData.to
        WebServices.endVoipCall(parameters: ["puurId":self.puurData.id],success: { (json) in
        }, failure: {  (err, code) in
        })
        hitEndCall(id: id)
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        PuurCallAudio.sharedHelper.stopAllAudioSession()
        let idd = AppUserDefaults.value(forKey: .channelName).stringValue
        FirebaseCallsController.shared.saveCall(channelId: idd, dict: ["callStatus":"End"])
        
        
        let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
        SocketIOManager.shared.emitCallState(params: [ApiKey.state : 99,"opponentId" :opponentId]) { status in
        }
        FirebaseCallsController.shared.removecallNode(channelId: idd)
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    private func handleBusyCall(notificationID:String=""){
        if callType == .send{
            AppDelegate.shared.callManagers.endOutGoing(call: globalCallUUID ?? UUID())
            agoraKit.stopEffect(EFFECT_ID)
            agoraKit.stopAllEffects()
            agoraKit.leaveChannel()
            PuurOutBoundRinger.sharedHelper.stopOutBoundTone()
        }
        self.timer?.invalidate()
        WebServices.endVoipCall(parameters: ["puurId":self.puurData.id],success: { (json) in
        }, failure: {  (err, code) in
        })
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        PuurCallAudio.sharedHelper.stopAllAudioSession()
        self.navigationController?.popToRootViewController(animated: true)
    }
    
    private func goToLitsnerScreen(){
        self.isUserMoveToConversationScreen = true
        let litsenerVC = PuurListenerVC.instantiate(fromAppStoryboard: .StartPuur)
        litsenerVC.isAsapCall = isAsapCall
        litsenerVC.notificationID = self.notificationID
        litsenerVC.puurData = self.puurData
        litsenerVC.EFFECT_ID = EFFECT_ID
        litsenerVC.call = self.callData
        litsenerVC.muteONOff = isMuted
        if callType == .receive{
            litsenerVC.isReceiver = true
        }
        PuurCallAudio.sharedHelper.stopRingTone()
        PuurOutBoundRinger.sharedHelper.stopOutBoundTone()
        agoraKit.stopEffect(EFFECT_ID)
        agoraKit.stopAllEffects()
        self.navigationController?.pushViewController(litsenerVC, animated: true)
    }
    
    //MARK:- IBAction
    
    @IBAction func backBtn(_ sender: UIButton) {
        goToLitsnerScreen()
    }
    
    @IBAction func endCall(_ sender: UIButton) {
        handleEndCall()
        PuurCalling.instance.stopRingTone()
    }
    
    
    @IBAction func muteUnmuteCall(_ sender: UIButton) {
        sender.isSelected.toggle()
            
            if sender.isSelected {
                // Muted
                SoundManager.shared.playSound(fileName: "mute")
            } else {
                // Unmuted
                SoundManager.shared.playSound(fileName: "unmute")
            }
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.isMuted = !self.isMuted
        }
    }
    @IBAction func tapToBegin(_ sender: UIButton) {
        if !isUserMoveToConversationScreen {
            goToLitsnerScreen()
        }
    }
    
    @IBAction func speakerBtn(_ sender: UIButton) {
        if sender == acceptBtn {
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.receiverStack.isHidden = true
                self.callerStack.isHidden = false
                if self.isReceiver {
                    
                    switch self.callType {
                    case .send:
                        break
                    case .receive:
                        if !self.isCallAccepted {
                            self.setStatusLabelText("Connecting...")
                            self.isCallAccepted = true
                        }
                    }
                }
                
            }
        } else {
            PuurCallAudio.sharedHelper.changeAudioRoute()
        }
    }
    //MARK:- Manual Speaker Enagle and Disable
    private func callAcceptedAction() {
        
    }
    private func connectAudioCall() {
    }
    
    private func setStatusLabelText(_ text: String?) {
        self.statusLabel.text = text
    }
    
    private func updateCallScreenWhenCallConnected() {
        PuurCallAudio.sharedHelper.stopRingTone()
        guard tapInfoLabel != nil else {return}
        tapinfoVIew.isHidden = false
        hasCallConnected = true
        if self.puurData.isFirstWeekCase {
            self.tapInfoLabel.text = UserModel.main.uid == self.puurData.to ? "Tap to join PUUR space, or you’ll be redirected in 00:05." : "Tap to join PUUR space, or you’ll be redirected in 00:05. You’ll👂🏻first "
        } else {
            self.tapInfoLabel.text = self.puurData.to == UserModel.main.uid ? "Tap to join PUUR space, or you’ll be redirected in 00:05. You’ll👂🏻first" : "Tap to join PUUR space, or you’ll be redirected in 00:05."
        }
        var counter = 0
        self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            self.tapinfoVIew.isHidden = false
            counter = counter + 1
            self.setStatusLabelText("00:0\(counter)")
            if counter == 5 {
                self.timer?.invalidate()
                if !self.isUserMoveToConversationScreen {
                    self.goToLitsnerScreen()
                }}
        }
    }
}


extension CallScreenVC:PuurCallingDelegate{
    func callEnded(notificationId: String) {
        //handleEndCall(notificationID:notificationId)
    }
    
    func callConnected() {
        self.setStatusLabelText("Ringing...")
    }
    
    func callAnswered() {
        // updateCallScreenWhenCallConnected()
    }
}


extension CallScreenVC : AgoraRtcEngineDelegate {
    func rtcEngine(_ engine: AgoraRtcEngineKit, didJoinedOfUid uid: UInt, elapsed: Int) {
        if !isJoined{
            isJoined = true
            agoraKit.stopEffect(EFFECT_ID)
            agoraKit.stopAllEffects()
            self.goToLitsnerScreen()
        }
    }
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, didJoinChannel channel: String, withUid uid: UInt, elapsed: Int) {
        printDebug(uid)
    }
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, remoteUserStateChangedOfUid uid: UInt, state: UInt) {
        if !isJoined{
            isJoined = true
            agoraKit.stopEffect(EFFECT_ID)
            agoraKit.stopAllEffects()
            self.goToLitsnerScreen()
            printDebug(state)
        }
    }
    func rtcEngine(_ engine: AgoraRtcEngineKit, didUserInfoUpdatedWithUserId uid: UInt, userInfo: AgoraUserInfo) {
        printDebug(userInfo)
    }
}
