//
//  PuurListenerVC.swift
//  Puur
//
//  Created by Admin on 14/12/20.
//

import UIKit
import RealmSwift
import AVFoundation
import MediaPlayer
import AgoraRtcKit
import CallKit
import AudioToolbox

class PuurListenerVC: BaseVC {
    
    //MARK:- IBOutlets
    //=================
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var listenerTableView: UITableView!
    @IBOutlet weak var secondViewImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var roleLabel: UILabel!
    @IBOutlet weak var firstView: UIView!
    @IBOutlet weak var secondView: UIView!
    @IBOutlet weak var thirdView: UIView!
    @IBOutlet weak var activeListeningLabel: UILabel!
    @IBOutlet weak var gestureLabel: UILabel!
    @IBOutlet weak var noAdviceLabel: UILabel!
    @IBOutlet weak var muteButton: UIButton!
    @IBOutlet weak var speakerButton: UIButton!
    @IBOutlet weak var toastMsgView: UIView!
    @IBOutlet weak var clockImage: UIImageView!
    @IBOutlet weak var mainStack: UIStackView!
    @IBOutlet weak var firstImage: UIImageView!
    @IBOutlet weak var thirdImage: UIImageView!
    
    //MARK:- Varibles
    //====================
    
    var agoraKit: AgoraRtcEngineKit?
    var EFFECT_ID = Int32()
    var call:Calls?
    var isReceiver=false
    var isCheersPushed = false
    var isMuted = false {
        didSet {
            muteButton.setImage(isMuted ? #imageLiteral(resourceName: "icMute") : #imageLiteral(resourceName: "icUnmute"), for: .normal)
            
        }
    }
    var isAsapCall:Bool = false
    var isOnSpeaker = true  {
        didSet { }
    }
    var showSharerEndMessage = false
    var ericaPoints:Int?
    var isDoneTapped = false
    var asapNotificationID=""
    var notificationID=""
    var isCheersVCPushed: Bool = false
    var puurData : PUURModel = PUURModel()
    var messages = ""
    var messages2 = ""
    var musicPlayed=false
    var isSharer=false
    let msges = ["\(UserModel.main.firstName), \(LocalizedString.msg1.localized)", LocalizedString.msg2.localized,LocalizedString.msg5.localized, LocalizedString.msg6.localized, LocalizedString.msg7.localized]
    
    var labelMsg = ""
    var labelSwitchMsg = ""
    var sharerStartMsg = NSAttributedString()
    var listenerStartMsg = ""
    var labelDoneMsg = ""
    var isPhoneON = false
    var sharerArray = [LocalizedString.msg8.localized,LocalizedString.msg9.localized,LocalizedString.msg9.localized,LocalizedString.msg9.localized,LocalizedString.msg9.localized]
    var NewPuurSharerArray = [LocalizedString.msg9.localized]
    private var numberOfUsers: Int = 0
 
    var rows : Int = 4 {
        didSet {
            DispatchQueue.main.async {
                let endIndex = IndexPath(row: self.rows - 1, section: 0)
                self.listenerTableView.scrollToRow(at: endIndex, at: .bottom, animated: false)
            }
            listenerTableView.reloadData()
        }
    }
    
    var newPuurrows : Int = 1 {
        didSet {
            DispatchQueue.main.async {
                let endIndex = IndexPath(row: self.newPuurrows - 1, section: 0)
                self.listenerTableView.scrollToRow(at: endIndex, at: .bottom, animated: false)
            }
            listenerTableView.reloadData()
        }
    }
    var timer : Timer?
    var messageChagetimer : Timer?
    var firstMessageChangetimer : Timer?
    var extraTiming : Timer?
    var timeCount:Int = 0
    var switchTimeCount:Int  = 0
    //var count = 0
    var state = 0
    var newPuurState = 0
    var otherName = ""
    var isRedbuttonTap=false
    var muteONOff=false
    var dingPlayed=false
    var switchDingPlayed=false
    var endLitsnerMessage = "Thank you for listening. I will keep my mind on common humanity and doing my PUUR daily."
    var isSharedClicked=false
    var isBeginedClicked=false
    var iscallcompleted=false
    var filePath:URL?
    var callbackCount = 0
    var isHeightUpadted = false
    var sharerRows : Int  = -1{
        didSet {
            if (sharerRows > 0 && sharerRows < 11){
                DispatchQueue.main.async {
                    self.listenerTableView.scrollToBottomm()
                }
                listenerTableView.reloadData()
            }
        }
    }
    
    var newsharerRows : Int  = -1 {
        didSet {
            if (newsharerRows > 0 && newsharerRows < 5){
                DispatchQueue.main.async {
                    self.listenerTableView.scrollToBottomm()
                }
                listenerTableView.reloadData()
            }
        }
    }
    var sharerCount = 0
    var sharerTimeStart : Bool = true
    var changingTosharer : Bool = false
    var automaticSwitch : Bool = false
    var onSwitchTimer : Bool = false
    var changingUserState:Bool = false
    var isNewUser:Bool=false
    var isDeclined:Bool=false
    var isNewPuur:Bool=true
    var countIncrease:Bool=false
    var autoCounter:Bool=false
    var extraRunner:Bool=false
    var shrState=0
    var shrTimerState = -1
    var differentMsg = true
    var isOtherUserJoined=false
    var isOtherUserPhoneUnlocked=false
    var showNewPuurQuesonding=false
    var test:NetworkSpeedTest?=NetworkSpeedTest()
    var isEnded=false
    var puurType=""
    var isCompletedAPi = false
    var chatType : ChatType = .listener{
        didSet {
            printDebug(("Appconstant-->\(AppConstants.switchCount)"))
            AppConstants.switchCount += 1
            printDebug("counttt-->\(AppConstants.switchCount)")
            if isNewPuur{
                switchTimeCount = 1 * 60
            }else{
                switchTimeCount = 1 * 60
            }
            invalidateAllTimers()
            self.sharerTimeStart = true
            clockImage.image = UIImage(systemName:"clock")
            clockImage.tintColor = AppColors.rgb187_180_180
            timerLabel.textColor = AppColors.rgb187_180_180
            timerLabel.font = AppFonts.SourceSansProRegular.withSize(26)
            toastMsgView.isHidden = true
            let name =  UserModel.main.uid == self.puurData.from ? puurData.palName : puurData.userName
            self.otherName = String(name.split(separator: " ").first ?? "")
            
            labelMsg = "When \(otherName)'s done, say “Courageous Share”. Then tap NEXT"
            
            listenerStartMsg = "When \(otherName)'s ready, tap BEGIN "
            
            labelSwitchMsg = "After \(otherName)'s share, say “Courageous Share”. Then tap SWITCH"
            
            labelDoneMsg = "After \(otherName)'s share, say “Courageous Share”. Then tap DONE"
            
            messages = "\(otherName), let’s sit in a comfortable position with palms facing the sky. Gently close our eyes. Now, for presence, take a medium breath in through our nose and hold for 4 seconds. Feel our breath in our wonderfully made bodies. Wiggle our toes and fingers. And slowly exhale: 3, 2, 1.\n\n\(otherName), thank you for being my PUUR Pal and for the honor to listen to your PUUR story. Let me know when you’re ready."
            
            messages2 = "\(otherName), let’s continue to sit in a comfortable position with palms facing the sky. Gently close our eyes. Now, for presence, take a medium breath in and hold for 4 seconds. Feel our breath in our wonderfully made bodies. Wiggle our toes and fingers. And slowly exhale: 3, 2, 1.\n\n\(otherName), thank you for being my PUUR Pal and for the honor to listen to your PUUR story. Let me know when you’re ready."
            
            if !isDoneTapped{
                if isNewPuur{
                    timerLabel.text = "05:00"
                }else{
                    timerLabel.text = "07:00"
                }
            }
            printDebug("ChatType:---\(chatType)")
        
        switch AppConstants.switchChatRole {
            case .listener:
                thirdView.isHidden = false
                firstView.isHidden = false
                activeListeningLabel.text = "Active listening"
                gestureLabel.text = "No gesture sounds"
                noAdviceLabel.text = "No advice"
                secondViewImage.image = UIImage(named: "ic_cross")
                firstImage.image = UIImage(named: "ic_check")
                thirdImage.image = UIImage(named: "ic_cross")
                roleLabel.text = "Sharer"
                var normalText = ""
                var textFont = UIFont()
                if isNewPuur{
                    textFont = AppFonts.SourceSansProSemiBold.withSize(16)
                    normalText = "\n\(otherName.capitalized) started the call and thus\nwill choose the PUUR today!"
                }else{
                    textFont = AppFonts.SourceSansProSemiBold.withSize(16)
                    normalText  = "\nLet’s begin! You will lead PUUR breath."
                }
                
                
                let paragraphStyle = NSMutableParagraphStyle()
                paragraphStyle.alignment = .center
                paragraphStyle.lineSpacing = 0
            paragraphStyle.paragraphSpacing = 0.5//0.22 * (textFont.lineHeight)
                
                let attributes = [NSAttributedString.Key.font: textFont as Any,
                                  NSAttributedString.Key.paragraphStyle: paragraphStyle]
                
                let attrText = NSAttributedString(string: normalText, attributes: attributes)
                
                let attributedString = attrText
                sharerStartMsg = attributedString
                PuurListenerViewModel.shared.startMsges = true
                if AppConstants.switchCount > 1 {
                    if isNewPuur {
                        state = 2
                    }else{
                        if isSharer{
                            state = 6
                        }else{
                            state = 0
                        }
                    }
                }
                if self.shrTimerState == -1 && self.isNewPuur && !isSharer{
                }
            case .sharer:
                activeListeningLabel.text = " "
                noAdviceLabel.text = "   "
                gestureLabel.text = "Express body feelings"
                secondViewImage.image = UIImage(named: "ic_check")
                firstImage.image = nil
                thirdImage.image = nil
                roleLabel.text = "Listener"
                if differentMsg{
                    let name =  UserModel.main.uid == self.puurData.from ? puurData.userName : puurData.palName
                    let otherUser = String(name.split(separator: " ").first ?? "")
                    let normalText = "\nCongratulations, \( otherUser.capitalized)!\nYou started the call so you get to choose the PUUR for you and \(otherName.capitalized) today!"
                    let textFont = AppFonts.SourceSansProSemiBold.withSize(16)
                    let paragraphStyle = NSMutableParagraphStyle()
                    paragraphStyle.alignment = .center
                    paragraphStyle.lineSpacing = 0
                    //paragraphStyle.paragraphSpacing = 0.25 * (textFont.lineHeight)
                    
                    let attributes = [NSAttributedString.Key.font: textFont as Any,
                                      NSAttributedString.Key.paragraphStyle: paragraphStyle]
                    
                    let attrText = NSAttributedString(string: normalText, attributes: attributes)
                    
                    sharerStartMsg = attrText
                }else{
                    let normalText = "\nLet’s begin! \(otherName.capitalized) will lead PUUR breath.\n\nAfter listener says, “Please let me know when you are ready,” say:\n\n"
                    let boldText  = "“Thank you, \(otherName.capitalized), for being my PUUR Pal and for your kindness to listen to my PUUR story. I'm ready.”"
                    
                    let paragraphStyle1 = NSMutableParagraphStyle()
                    paragraphStyle1.alignment = .center
                    paragraphStyle1.lineSpacing = 0
                    let attributes = [NSAttributedString.Key.font: AppFonts.SourceSansProRegular.withSize(16) as Any,
                                      NSAttributedString.Key.paragraphStyle: paragraphStyle1]
                    
                    let attributedString = NSMutableAttributedString(string:normalText,attributes: attributes)
                    
                    let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                 NSAttributedString.Key.paragraphStyle : paragraphStyle1
                    ]
                    let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                    
                    attributedString.append(boldString)
                    sharerStartMsg = attributedString
                }
                
            case .new,.old,.none: break
            }
        }
    }
    
    //MARK:- ViewLife Cycle Methods
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        let idd = AppUserDefaults.value(forKey: .channelName).stringValue
        checkNetwork()
        addFirebaseListner(id: idd)
        isNewPuur = true
        if puurData.sharer == UserModel.main.uid {
            AppConstants.switchChatRole = .sharer
            chatType = .sharer
        }else{
            AppConstants.switchChatRole = .listener
            chatType = .listener
        }
        agoraSetup()
        PuurCalling.instance.delegate = self
   
        if isNewPuur{
            timeCount = 5 * 60
            switchTimeCount = 1 * 60
        }else{
            timeCount = 7 * 60
            switchTimeCount = 1 * 60//3 * 60
        }
        setupTableView()
        outerView.cornerRadius = 13
        nameLabel.text = UserModel.main.uid == puurData.from ? puurData.palName : puurData.userName
        
        nameLabel.font = AppFonts.SourceSansProSemiBold.withSize(17)
        roleLabel.font = AppFonts.SourceSansProRegular.withSize(13)
        
        profileImage.setImage_kf(imageString: UserModel.main.uid == puurData.from ? puurData.palProfilePicture : puurData.userProfilePicture , placeHolderImage: #imageLiteral(resourceName: "ic-placeholder"))
        NotificationCenter.default.addObserver(self, selector: #selector(willEnterForeground), name: UIApplication.willEnterForegroundNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appUnlocked), name: .unlocked, object: nil)
        
        
        isMuted = muteONOff
        self.setupAudioNotifications()
        SocketIOManager.shared.listenCallState{  json in  }
        
        if !SocketIOManager.isSocketConnected {
            SocketIOManager.shared.establishConnection()
        }
        updatePuurStatus()
        let id = AppUserDefaults.value(forKey: .channelName).stringValue
        
        FirebaseCallsController.shared.addCallstateListener(channelId: id) { [weak self] callMsgStatus in
            guard let self = self else {return}
            printDebug("2ndstt")
            DispatchQueue.main.async {
                if UserModel.main.uid == callMsgStatus.opponentId {
                    self.changeMessage(data: callMsgStatus)
                }
            }
        }
        let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
        
        if isReceiver{
            if UIApplication.shared.applicationState == .active || UIApplication.shared.applicationState == .inactive {
                
                if UIApplication.shared.isProtectedDataAvailable {
                    printDebug("Phone is unlocked and active")
                    FirebaseCallsController.shared.saveCallState(channelId: idd,
                                                                 dict: ["newPuur":true,"shuffled":[""],"state":"101","opponentId" :opponentId])
                    
                    FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"101","opponentId" :opponentId,"newPuur":true])
                    isPhoneON = true
                } else {
                    printDebug("Phone is active but locked")
                }
            }
        }

    }
    
    func addFirebaseListner(id:String){
        FirebaseCallsController.shared.addCallListener(channelId: id) { [weak self] callStatus in
            guard let self = self else {return}
            printDebug("==>\(callStatus)")
            if  callStatus == "End" && !isEnded{
                isEnded = true
                PuurCallAudio.sharedHelper.stopSwitchDingSound()
                invalidateAllTimers()
                leaveChannel()
                dismiss(animated: true)
            }
        }
    }
    
    func checkNetwork(){
        test?.delegate = self
        test?.networkSpeedTestStop()
        test?.networkSpeedTestStart(UrlForTestSpeed: "https://google.com/")
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        //   let called = AppUserDefaults.value(forKey: .callScreenOpened).boolValue
        //    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
        self.alramSetup()
        //        }
        UIApplication.shared.isIdleTimerDisabled = true
        self.tabBarController?.tabBar.isHidden = true
        AppUserDefaults.save(value: true, forKey: .callScreenOpened)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(true)
        removealarm()
        AppConstants.switchCount = 0
        self.state = 0
        self.callbackCount = 0
        isPhoneON = false
        UIApplication.shared.isIdleTimerDisabled = false
        PuurListenerViewModel.shared.isNewPuurSelection = false
        PuurCallAudio.sharedHelper.stopAllAudioSession()
        test?.networkSpeedTestStop()
        PuurCallAudio.sharedHelper.clearLastAirPlayRoute()
        invalidateAllTimers()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        AppUserDefaults.save(value: false, forKey: .callScreenOpened)
        
    }
    
    
    override var preferredStatusBarStyle : UIStatusBarStyle {
        return .lightContent
    }
    
    
    fileprivate func alramSetup() {
        let session = PuurCallAudio.sharedHelper.audioSession
        do {
            try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowAirPlay, .allowBluetoothA2DP,.allowBluetoothHFP])
            
            if let BLinput = session.availableInputs?.filter({$0.portType == .bluetoothHFP || $0.portType == .bluetoothLE || $0.portType == .bluetoothA2DP || $0.portType == .headphones}).first{
                try session.setPreferredInput(BLinput)
                self.agoraKit?.setEnableSpeakerphone(false)
                printDebug("CallBLEarphoness")
            }else{
                try session.overrideOutputAudioPort(.speaker)
                self.agoraKit?.setEnableSpeakerphone(true)
                printDebug("CallPSpeaker")
            }
        } catch {
            printDebug("Failed to change AVSession preferences, \(error.localizedDescription)")
            return
        }
    }
    
    
    @objc func appUnlocked(){
        self.isOtherUserPhoneUnlocked = true
    }
        
    fileprivate func removealarm(){
        do {
            try AVAudioSession.sharedInstance().setActive(false)
        } catch {
            printDebug("Failed to change AVSession to inactive, \(error.localizedDescription)")
            return
        }
    }
    
    func logAudioRoute() {
        let route = AVAudioSession.sharedInstance().currentRoute
        for output in route.outputs {
            printDebug("🔊 Output port: \(output.portType.rawValue) - \(output.portName)")
        }
    }
    
    @objc func willEnterForeground() {
        checkNetwork()
        if isReceiver{
//            self.alramSetup()
            agoraKit?.setDefaultAudioRouteToSpeakerphone(true)
            self.agoraKit?.setEnableSpeakerphone(true)
        }
        if  AppUserDefaults.value(forKey: .declineInComingCall).boolValue && isReceiver{
            AppUserDefaults.save(value: false, forKey: .declineInComingCall)
            agoraKit?.leaveChannel()
            agoraKit?.stopEffect(EFFECT_ID)
            agoraKit?.stopAllEffects()
            self.navigationController?.popToRootViewController(animated: true)
        }
        if AppUserDefaults.value(forKey: .isMuted).boolValue {
            isMuted = true
        }
        
        UIApplication.shared.isIdleTimerDisabled = true
        SocketIOManager.shared.listenCallState{  json in
        }
        let id = AppUserDefaults.value(forKey: .channelName).stringValue
        FirebaseCallsController.shared.addCallstateListener(channelId: id) { [weak self] callMsgStatus in
            guard let self = self else {return}
            printDebug("FBLIST->>\(callMsgStatus)")
            DispatchQueue.main.async {
                if UserModel.main.uid == callMsgStatus.opponentId {
                    self.changeMessage(data: callMsgStatus)
                }
            }
        }
        
        if !SocketIOManager.isSocketConnected {
            SocketIOManager.shared.establishConnection()
        }
        
        logAudioRoute()
        
        let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
     
        if isReceiver && !isPhoneON{
            let idd = AppUserDefaults.value(forKey: .channelName).stringValue
            if UIApplication.shared.isProtectedDataAvailable {
                printDebug("Phone is unlocked and active")
                FirebaseCallsController.shared.saveCallState(channelId: idd,
                                                             dict: ["newPuur":true,"shuffled":[""],"state":"101","opponentId" :opponentId])
                isPhoneON = true
                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"101","opponentId" :opponentId,"newPuur":true])

            } else {
                printDebug("Phone is active but locked")
            }
        }
    }
    
    func agoraSetup(){
        let config = AgoraRtcEngineConfig()
        config.appId = AppConstants.AgoraAppId
        logsSetup()
        agoraKit = AgoraRtcEngineKit.sharedEngine(with: config, delegate: self)
        joinChannel()
    }
    
    private func logsSetup(){
        //LOGS
        let config = AgoraRtcEngineConfig()
        config.appId = AppConstants.AgoraAppId
        let logConfig = AgoraLogConfig()
        logConfig.level = AgoraLogLevel.error
        let formatter = DateFormatter()
        formatter.dateFormat = "ddMMyyyyHHmm"
        let folder = NSSearchPathForDirectoriesInDomains(.documentDirectory, .allDomainsMask, true)
        logConfig.filePath = "\(folder[0])/logs/\(formatter.string(from: Date())).log"
        logConfig.fileSizeInKB = 2 * 1024
        printDebug("FilePAth\(logConfig.filePath ?? "empty")")
        config.appId = AppConstants.AgoraAppId
        config.logConfig = logConfig
        agoraKit?.setParameters("{\"rtc.debug.enable\":true}");
        agoraKit?.setParameters("{\"che.audio.frame_dump\":{\"location\":\"all\",\"action\":\"start\",\"max_size_bytes\":120000000,\"uuid\":\"123456789\",\"duration\":1200000}}")
        //
    }
    
    private func joinedSetup(token:String,channelId:String){
        let option = AgoraRtcChannelMediaOptions()
        option.clientRoleType = .broadcaster
        option.channelProfile = .communication
        
        let result = agoraKit?.joinChannel(
            byToken: token, channelId: channelId, uid: 0, mediaOptions: option,
            joinSuccess: { (channel, uid, elapsed) in
                printDebug("Pl User Joined with token")
                self.agoraKit?.setEnableSpeakerphone(true)
            }
        )
        if (result == 0) {
            self.agoraKit?.enableAudio()
            self.agoraKit?.setParameters("{\"che.audio.echo_cancellation\":true}")
            agoraKit?.setAudioProfile(AgoraAudioProfile.default)
            agoraKit?.setAudioScenario(AgoraAudioScenario.meeting)
            self.agoraKit?.setEnableSpeakerphone(true)
            
        }else{
            printDebug("notjoineeed")
            
        }
    }
    
    func joinChannel() {
        let token = AppUserDefaults.value(forKey: .channelToken).stringValue
        let channelId = AppUserDefaults.value(forKey: .channelName).stringValue
        agoraKit?.setDefaultAudioRouteToSpeakerphone(true)
        self.agoraKit?.setParameters("che.audio.restartWhenInterrupted:true")
        if !isReceiver{
            joinedSetup(token: token, channelId: channelId)
        }else{
            let session = PuurCallAudio.sharedHelper.audioSession
            do {
                try session.setCategory(.playAndRecord, mode: .voiceChat, options: [.defaultToSpeaker, .allowAirPlay, .allowBluetoothA2DP,.allowBluetoothHFP])
                
                if let BLinput = session.availableInputs?.filter({$0.portType == .bluetoothHFP || $0.portType == .bluetoothLE || $0.portType == .bluetoothA2DP || $0.portType == .headphones}).first{
                    try session.setPreferredInput(BLinput)
                    self.agoraKit?.setEnableSpeakerphone(false)
                    printDebug("BLEarphoness")
                }else{
                    printDebug("speakers")
                    self.agoraKit?.setEnableSpeakerphone(true)
//                    try session.overrideOutputAudioPort(.speaker)
                }
            } catch {
                printDebug("Failed to change AVSession preferences, \(error.localizedDescription)")
                return
            }
        }
        if muteONOff{
            self.agoraKit?.muteLocalAudioStream(true)
        }
    }
    
    
    func playBackgroungMusic() {
        agoraKit?.setParameters("che.audio.restartWhenInterrupted:true")
        
        let path = NSURL(fileURLWithPath: Bundle.main.path(forResource: "PUURMusic50", ofType: "mp3")!)
        let filePath: String = path.path ?? ""
        // Set up the audio session
        let audioSession = AVAudioSession.sharedInstance()
        agoraKit?.startAudioMixing(filePath, loopback: true, cycle: -1)
        // Listen to AVAudioSession route changes
        NotificationCenter.default.addObserver(self, selector: #selector(handleAudioRouteChange(_:)), name: AVAudioSession.routeChangeNotification, object: nil)
        
        // Check the initial route and volume adjustment
        if let route = audioSession.currentRoute.outputs.first {
            printDebug("Current route: \(route)")
            adjustVolumeBasedOnRoute(route)
        }else{
            agoraKit?.adjustAudioMixingVolume(22)
        }
    }
    
    // This method is triggered when there's a change in the audio route
    @objc func handleAudioRouteChange(_ notification: Notification) {
        guard let audioSession = notification.object as? AVAudioSession else { return }
        if let route = audioSession.currentRoute.outputs.first {
            printDebug("Route changed: \(route)")
            // adjustVolumeBasedOnRoute(route)
        }
    }
    
    // Adjust the volume if Bluetooth is attached
    func adjustVolumeBasedOnRoute(_ route: AVAudioSessionPortDescription) {
        // Check if the output route is Bluetooth
        if route.portType == .bluetoothA2DP || route.portType == .bluetoothHFP || route.portType == .bluetoothLE {
            agoraKit?.adjustAudioMixingVolume(25)
            printDebug("Bluetooth attached, volume reduced to \(23)")
        } else {
            agoraKit?.adjustAudioMixingVolume(30)
        }
        
    }
    
    func leaveChannel() {
        callbackCount = 0
        test?.networkSpeedTestStop()
        dismiss(animated: true)
        if !isReceiver{
            AppDelegate.shared.callManagers.endOutGoing(call: globalCallUUID ?? UUID())
        }
        AppUserDefaults.save(value: false, forKey: .agoraCallStatus)
        agoraKit?.leaveChannel()
        UIApplication.shared.isIdleTimerDisabled = false
        agoraKit?.stopEffect(EFFECT_ID)
        agoraKit?.stopAllEffects()
        agoraKit?.stopAudioMixing()
        let id = AppUserDefaults.value(forKey: .channelName).stringValue
        WebServices.endVoipCall(parameters: ["puurId":self.puurData.id],success: { (json) in
        }, failure: {  (err, code) in
        })
        
        FirebaseCallsController.shared.saveCall(channelId: id, dict: ["callStatus":"End"])
        
        
        FirebaseCallsController.shared.removecallNode(channelId: id)
        FirebaseCallsController.shared.removeCallSateNode(channelId: id)
        
        AppDelegate.shared.providerDelegate.endAllOngoingCall(uuid: self.call?.uuid ?? UUID())
        if isReceiver{
            AppDelegate.shared.callManagers.endCall(uuid: self.call?.uuid ?? UUID()) { error in
                self.endCallUpdate(type: "completed")
                if let error = error {
                    printDebug(" >>> Error requesting transaction in PuurListenerVC...: \(error)")
                } else {
                    printDebug(" >>> Requested transaction successfully in PuurListenerVC...")
                }
            }
        }else{
            self.endCallUpdate(type: "completed")
        }
        AppUserDefaults.save(value: false, forKey: .callScreenOpened)
    }
    
    func endCallUpdate(type:String){
        if !self.isCheersVCPushed {
            printDebug("====>PUSHEDDD from endcall")
            if !isCompletedAPi{
                self.puurCallCompleted(notificationId: self.notificationID)
            }
        }
    }
    
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let _ = super.gestureRecognizerShouldBegin(gestureRecognizer)
        return false
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        headerView.drawShadow(ofColor: #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.5), radius: 5, offset: .zero, opacity: 0.5, cornerRadius:0)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
    }
    
    func invalidateAllTimers() {
        self.messageChagetimer?.invalidate()
        self.messageChagetimer = nil
        timer?.invalidate()
        timer = nil
        messageChagetimer?.invalidate()
        messageChagetimer = nil
        firstMessageChangetimer?.invalidate()
        firstMessageChangetimer = nil
        extraTiming?.invalidate()
        extraTiming = nil
        self.timerLabel.text = "00:00"
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .callCompleted, object: nil)
        NotificationCenter.default.removeObserver(self, name: .completed, object: nil)
        NotificationCenter.default.removeObserver(self, name: .receivedCall, object: nil)
        NotificationCenter.default.removeObserver(self, name: .decline, object: nil)
        NotificationCenter.default.removeObserver(self, name: .joinChannel, object: nil)
        NotificationCenter.default.removeObserver(self, name: AVAudioSession.routeChangeNotification,
                                                  object: AVAudioSession.sharedInstance())
        self.removeAudioNotificationObserver()
        PuurCallAudio.sharedHelper.stopAllAudioSession()
        agoraKit?.stopEffect(EFFECT_ID)
        agoraKit?.stopAllEffects()
        agoraKit?.stopAudioMixing()
        self.state = 0
        AppConstants.switchCount = 0
        AppConstants.switchChatRole = .sharer
        invalidateAllTimers()
        
    }
    
    
    
    @objc private func didCallCompleted(_ notification: Notification) {
        DispatchQueue.main.async { [weak self] in
            if let self = self {
                self.completeCalling()
            }
        }
    }
    
    @objc private func updateUserConnectionStatus(_ notification: Notification) {
        
    }
    
    func goBackToCallScreen(){
        self.navigationController?.popViewController(animated: true)
    }
    
    func setupTableView(){
        listenerTableView.delegate = self
        listenerTableView.dataSource = self
        listenerTableView.registerCell(with: StartChatLabelCell.self)
        listenerTableView.registerCell(with: ChatCell.self)
        listenerTableView.registerCell(with: ButtonCell.self)
        listenerTableView.registerCell(with: SharerChatCell.self)
        listenerTableView.registerCell(with: QuestionSelCells.self)
    }
    
    func completeCalling() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.leaveChannel()
            if !self.isDoneTapped{
                PuurListenerViewModel.shared.deleteCallStateAPI(puurId: self.puurData.id)
            }
        }
    }
    //MARK:- IBAction
    @IBAction func endCall(_ sender: UIButton) {
        isRedbuttonTap = true
        self.leaveChannel()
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
        
        
        
        if AppUserDefaults.value(forKey: .isMuted).boolValue {
            printDebug("muteddd_id=>\(AppUserDefaults.value(forKey: .isCurrentUdid).stringValue)")
            self.isMuted = false
            AppUserDefaults.save(value: false, forKey: .isMuted)
//            setMuteUnmute()
            self.agoraKit?.muteLocalAudioStream(self.isMuted)
        }else{
            printDebug("nonmuteddd_id=>\(AppUserDefaults.value(forKey: .isCurrentUdid).stringValue)")
            self.isMuted = !self.isMuted
            self.agoraKit?.muteLocalAudioStream(self.isMuted)
        }
        playSystemSound()
    }
    
    @IBAction func onOffSpeaker(_ sender: UIButton) {
        self.agoraKit?.setEnableSpeakerphone(false)
        PuurCallAudio.sharedHelper.changeAudioRoute()
    }
    
    func playSystemSound() {
        let systemSoundID: SystemSoundID = 1104
        //1007 // Change this to the desired sound ID
        AudioServicesPlaySystemSound(systemSoundID)
    }
    
    func setMuteUnmute(){
        printDebug("isMuteed == \(isMuted)\n \(call?.uuid ?? UUID())")
        let setMutedAction = CXSetMutedCallAction(call: call?.uuid ?? UUID(), muted: isMuted)
        printDebug("isMuted == \(isMuted)")
        let transaction = CXTransaction(action: setMutedAction)
        AppDelegate.shared.callManagers.muteUnMute(transaction)
    }
}

//MARK:- PUUR CALLING DELEGATE
//============================
extension PuurListenerVC : PuurCallingDelegate{
    func callEnded(notificationId:String) {
        //        var puurType = isNewPuur ? "puur" : "puur+"
        AppConstants.switchCount = 0
        self.invalidateAllTimers()
        if !self.isCheersVCPushed && isDoneTapped {
            if ericaPoints == nil{
                if !AppNetworking.isConnected() {
                    CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
                    return
                }
                var param = JSONDictionary()
                if notificationId.isBlank{
                    param = [ApiKey.puurId: self.puurData.id, ApiKey.status: PUURStatus.completed.rawValue,"puurType":puurType]
                }else{
                    param = [ApiKey.puurId: self.puurData.id, ApiKey.status: PUURStatus.completed.rawValue,"notificationId":notificationId,
                             "puurType":puurType]
                }
                WebServices.updatePuurStatus(params:param , loader: true, success: {[weak self] (json) in
                    guard let self else {return}
                    self.ericaPoints = json["data"]["eircaPoints"].intValue
                    self.goToCheersVC()
                }, failure: {[weak self] (error, code) in
                    guard let self else {return}
                    self.navigationController?.popToRootViewController(animated: true)
                })
            }else{
                goToCheersVC()
            }
        }else{
            self.navigationController?.popToRootViewController(animated: true)
        }
    }
    
    func callConnected() {
        
    }
    
    func callAnswered() {
        
    }
    
    
    private func goToCheersVC(){
        
        DispatchQueue.main.async {
            let vc = RatingVC.instantiate(fromAppStoryboard: .Calendar)
            vc.puurData = self.puurData
            vc.ericaCount = self.ericaPoints ?? 0
            self.isCheersVCPushed = true
            NotificationCenter.default.removeObserver(self, name: .decline, object: nil)
            AppUserDefaults.save(value: false, forKey: .callCompleted)
            if self.iscallcompleted{
                return
            }
            self.navigationController?.pushViewController(vc, animated: true)
            self.iscallcompleted = true
        }
    }
    
    func callNewPuurAPI(isNewPuur:Bool,emotionArray:[String]){
        if isNewPuur{
            puurData.emotions = emotionArray
            DispatchQueue.main.async {
                self.gotoSpinner(puurID: self.puurData.puurId,isForSharer: false, value: "")
            }
        }else{
            DispatchQueue.global(qos: .userInteractive).async {
                self.playBackgroungMusic()
            }
        }
    }
    
    func callNewPuurScreen2(isNewPuur:Bool,vale:String,emotionArray:[String]){
        if isNewPuur{
            if !emotionArray.isEmpty{
                puurData.emotions = emotionArray
            }
            self.gotoSpinner(puurID: self.puurData.puurId,isForSharer: true,value: vale)
        }else{
            DispatchQueue.global(qos: .userInteractive).async {
                self.playBackgroungMusic()
            }
        }
    }
    
    func gotoSpinner(puurID:String,isForSharer:Bool,value:String){
        let vc = SpinQuestionVC.instantiate(fromAppStoryboard: .StartPuur)
        vc.agoraKit = agoraKit ?? AgoraRtcEngineKit()
        vc.EFFECT_ID = EFFECT_ID
        vc.puurID = puurID
        vc.puurData = puurData
        vc.delegate = self
        vc.isForSharer = isForSharer
        vc.isReceiver = isReceiver
        vc.sharerValue = value
        vc.modalPresentationStyle = .overCurrentContext
        self.present(vc, animated: true)
    }
}
//MARK:- AFTER PRESSING DONE FUNCTIONS
//====================================
extension PuurListenerVC{
    
    func updatePuurStatus(){
        let puurID = self.puurData.puurId
        WebServices.updatePuurStatus(params: [ApiKey.puurId: puurID, ApiKey.status: PUURStatus.initiated.rawValue], loader: false, success: { (json) in
        }, failure: { (error, code) in
        })
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self else {return}
            if !SocketIOManager.isSocketConnected {
                self.checkLockedState(5.0)
            }else{
                self.checkLockedState()
            }
        }
    }
    
    func checkLockedState(_ seconds:Double=0.0){
        switch UIApplication.shared.applicationState {
        case .active:
            if isReceiver {
                let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                if UIApplication.shared.isProtectedDataAvailable{
                    FirebaseCallsController.shared.saveCallState(channelId: idd,
                                                                 dict: ["newPuur":true,"shuffled":[""],"state":"101","opponentId" :opponentId])
                    
                    FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"101","opponentId" :opponentId,"newPuur":true])
                }
                
                var param = JSONDictionary()
                param["to"] = UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                param["type"] = "accept"
                WebServices.acceptCall(parameters: param,success: { (json) in
                    printDebug(json)
                }, failure: {  (err, code) in
                })
                
                DispatchQueue.main.asyncAfter(deadline: .now() + seconds) {
                    if opponentId.isEmpty{
                        printDebug("Empty ID")
                    }else{
                        SocketIOManager.shared.emitCallStatee(params: [ApiKey.state : 101,"opponentId" :opponentId]) { status in
                        }
                    }
                }
            }
        default:
            break
        }
    }
    
    func puurCallCompleted(notificationId:String) {
        //var puurType = isNewPuur ? "puur" : "puur+"
        AppConstants.switchCount = 0
        isOtherUserPhoneUnlocked = false
        isCompletedAPi = true
        printDebug("PUURR completeddd")
        if isAsapCall{
            let palID = puurData.from == UserModel.main.uid ? puurData.to : puurData.from
            let realmObject = try? Realm()
            if let existing = realmObject?.objects(RealmAsapModel.self).filter({$0.palUserID == palID}).first{
                try? realmObject?.write{
                    realmObject?.delete(existing)
                }
            }
        }
        DispatchQueue.main.async {[weak self] in
            guard let self else {return}
            self.invalidateAllTimers()
        }
        if !self.isCheersVCPushed && isDoneTapped {
            if ericaPoints == nil{
                if !AppNetworking.isConnected() {
                    CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
                    return
                }
                if !isAsapCall{
                    let palID = puurData.from == UserModel.main.uid ? puurData.to : puurData.from
                    let realmObject = try? Realm()
                    if let existing = realmObject?.objects(RealmAsapModel.self).filter({$0.palUserID == palID}).first{
                        try? realmObject?.write{
                            realmObject?.delete(existing)
                        }
                    }
                }
                var param = JSONDictionary()
                let otherUserId =  puurData.from == UserModel.main.uid ? puurData.to : puurData.from
                if notificationId.isBlank{
                    param = [ApiKey.puurId: self.puurData.id, ApiKey.status: PUURStatus.completed.rawValue,"toUserId":otherUserId,
                             "puurType":puurType]
                }else{
                    param = [ApiKey.puurId: self.puurData.id, ApiKey.status: PUURStatus.completed.rawValue,"notificationId":notificationId,"toUserId":otherUserId,
                             "puurType":puurType]
                }
                WebServices.updatePuurStatus(params:param , loader: true, success: { (json) in
                    self.ericaPoints = json["data"]["eircaPoints"].intValue
                    self.goToCheersVC()
                }, failure: {[weak self] (error, code) in
                    guard let self else {return}
                    if !self.isCheersVCPushed{
                        self.navigationController?.popToRootViewController(animated: true)
                    }
                })
            }else{
                goToCheersVC()
            }
        }else{
            NotificationCenter.default.removeObserver(self, name: .decline, object: nil)
            DispatchQueue.main.async {
                PuurListenerViewModel.shared.isNewPuurSelection = false
                self.navigationController?.popToRootViewController(animated: true)
            }
        }
        agoraKit?.stopEffect(EFFECT_ID)
        agoraKit?.stopAllEffects()
        self.agoraKit = nil
        extraTiming?.invalidate()
        extraTiming = nil
        test?.networkSpeedTestStop()
        test = nil
    }
}

//MARK: - Extension Audion interruption
//=====================================
extension PuurListenerVC {
    
    private func setupAudioNotifications() {
        NotificationCenter.default.addObserver(self, selector: #selector(handleInterruption),
                                               name: AVAudioSession.interruptionNotification,
                                               object: nil)
    }
    
    private func removeAudioNotificationObserver() {
        NotificationCenter.default.removeObserver(self,
                                                  name: AVAudioSession.interruptionNotification,
                                                  object: nil)
    }
    
    @objc func handleInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else { return }
        
        // Interruption began, take appropriate actions
        if type == .began {
            printDebug("Interruption by alarm")
            //self.agoraKit?.setEnableSpeakerphone(false)
            // PuurCallAudio.sharedHelper.configureAudio()
            
        } else if type == .ended { // Interruption Ended - playback should resume
            printDebug("Ended Interruption by alarm")
            self.agoraKit?.enableAudio()
        }
    }
}
//MARK:- AGORA DELEGATES
//======================
extension PuurListenerVC : AgoraRtcEngineDelegate {
    
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, didOfflineOfUid uid: UInt, reason: AgoraUserOfflineReason) {
        isEnded = true
        PuurCallAudio.sharedHelper.stopSwitchDingSound()
        invalidateAllTimers()
        leaveChannel()
        dismiss(animated: true)
        
    }
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, soundId: Int32) {
        printDebug(soundId)
    }
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, didJoinedOfUid uid: UInt, elapsed: Int) {
        numberOfUsers += 1
        printDebug("userJoinedd\(uid) \(numberOfUsers)")
        isOtherUserJoined = true
    }
    
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, audioQualityOfUid uid: UInt, quality: AgoraNetworkQuality, delay: UInt, lost: UInt) {
        //        printDebug("call- \(quality)")
    }
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, lastmileQuality quality: AgoraNetworkQuality) {
        //        printDebug("lastmileQuality-- \(quality)")
        
        
    }
    func rtcEngine(_ engine: AgoraRtcEngineKit, networkQuality uid: UInt, txQuality: AgoraNetworkQuality, rxQuality: AgoraNetworkQuality) {
        
    }
    
    func rtcEngine(_ engine: AgoraRtcEngineKit, localAudioStats stats: AgoraRtcLocalAudioStats) {
        //  printDebug("Local\(stats.description)")
        
    }
    
    /// Reports the statistics of the audio stream from each remote user/host.
    /// @param stats stats struct for current call statistics
    func rtcEngine(_ engine: AgoraRtcEngineKit, remoteAudioStats stats: AgoraRtcRemoteAudioStats) {
        //  printDebug("Remote \(stats.description)")
    }
    func rtcEngine(_ engine: AgoraRtcEngineKit, audioMixingStateChanged state: AgoraAudioMixingStateType, reasonCode: AgoraAudioMixingReasonCode) {
        //   printDebug("Reason--\(reasonCode)")
    }
    
}

//MARK:- Spinner DELEGATE
//=======================
extension PuurListenerVC:SpinnerDelegate{
    func selectedValue(value:String){
        PuurListenerViewModel.shared.isNewPuurSelection = true
        PuurListenerViewModel.shared.spinningValue = value
        DispatchQueue.main.async {
            self.listenerTableView.reloadData()
        }
        DispatchQueue.global(qos: .userInteractive).async {
            self.playBackgroungMusic()
        }
        
        PuurCallAudio.sharedHelper.stopSpinnerding()
        firstMessageChangetimer?.invalidate()
        firstMessageChangetimer = nil
        if AppConstants.switchChatRole == .sharer{
            sharerRows = -1
            newsharerRows = -3
            isBeginedClicked = true
            differentMsg = false
            
            let normalText = "\nLet’s begin! \(otherName) will lead PUUR breath.\n\nAfter listener says, “Please let me know when you are ready,” say:\n\n"
            let boldText  = "“Thank you, \(otherName), for being my PUUR Pal and for your kindness to listen to my PUUR story. I'm ready.”"
            let paragraphStyle1 = NSMutableParagraphStyle()
            paragraphStyle1.alignment = .center
            paragraphStyle1.lineSpacing = 0
            let attributes = [NSAttributedString.Key.font: AppFonts.SourceSansProRegular.withSize(16) as Any,
                              NSAttributedString.Key.paragraphStyle: paragraphStyle1]
            
            let attributedString = NSMutableAttributedString(string:normalText,attributes: attributes)
            
            let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                         NSAttributedString.Key.paragraphStyle : paragraphStyle1
            ]
            let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
            
            attributedString.append(boldString)
            sharerStartMsg = attributedString
            
            
            DispatchQueue.main.async {
                self.listenerTableView.reloadData()
            }
        }
    }
    
    func playMusic(){
        DispatchQueue.global(qos: .userInteractive).async {
            self.playBackgroungMusic()
        }
    }
}

extension PuurListenerVC{
    func showUserJoinedAlert(PuurType:String){
        let name =  UserModel.main.uid == self.puurData.from ? puurData.palName : puurData.userName
        let otherUser = String(name.split(separator: " ").first ?? "")
        let refreshAlert = UIAlertController(title: "Please Wait", message: "You can choose once \(otherUser) joins the PUUR room.", preferredStyle: UIAlertController.Style.alert)
        
        refreshAlert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action: UIAlertAction!) in
            self.getUnlockedData()
            
        }))
        AppDelegate.shared.window?.rootViewController?.present(refreshAlert, animated: true, completion: nil)
    }
    
    func getUnlockedData(){
        // Retrieve data for the specific user
        let idd = AppUserDefaults.value(forKey: .channelName).stringValue
        databaseReference.child(DatabaseNode.Root.CallState.rawValue).child(idd).observeSingleEvent(of: .value, with: {[weak self] (snapshot) in
            // Check if the snapshot contains data
            guard let self else {return}
            guard let userData = snapshot.value as? [String: Any] else {
                printDebug("No data found for user with ID: \(idd)")
                return
            }
            // Process the retrieved data
            // Example: Access specific fields from userData dictionary
            if let username = userData["state"] as? String {
                printDebug("state: \(username)")
                self.isOtherUserPhoneUnlocked = true
            }
        }) { (error) in
            // Handle any errors that occur while retrieving data
            printDebug("Error retrieving data: \(error.localizedDescription)")
        }
    }
}

extension PuurListenerVC :NetworkSpeedProviderDelegate{
    func showNetworkAlert(network:String){
        let refreshAlert = UIAlertController(title: "Poor Connection", message: "Check your internet and try again.", preferredStyle: UIAlertController.Style.alert)
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel) { (action:UIAlertAction!) in
            printDebug("Cancel button tapped");
            self.test?.arr.removeAll()
        }
        refreshAlert.addAction(cancelAction)
        
        refreshAlert.addAction(UIAlertAction(title: "End Call", style: .destructive, handler: { (action: UIAlertAction!) in
            self.test?.arr.removeAll()
            self.leaveChannel()
            self.dismiss(animated: true)
            self.test?.networkSpeedTestStop()
            
        }))
        
        
        AppDelegate.shared.window?.rootViewController?.present(refreshAlert, animated: true, completion: nil)
    }
    
    func callWhileSpeedChange(networkStatus: NetworkStatus) {
        switch networkStatus {
        case .poor:
            DispatchQueue.main.async {
                CommonFunctions.showToastWithMessage("Unstable Internet Connection")
                self.test?.arr.removeAll()
            }
            break
        case .good:
            break
        case .disConnected:
            break
        }
    }
}

extension PuurListenerVC{
    func saveCallRecord(callType:String){
        let puurID = self.puurData.puurId
        WebServices.updatePuurStatus(params: [ApiKey.puurId: puurID, ApiKey.status: PUURStatus.initiated.rawValue,"puurType":callType], loader: false, success: { (json) in
        }, failure: { (error, code) in
        })
    }
}




class SoundManager {
    
    static let shared = SoundManager()
    private var audioPlayer: AVAudioPlayer?
    
    private init() {}
    
    func playSound(fileName: String, fileType: String = "mp3") {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: fileType) else {
            print("Sound file not found")
            return
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.prepareToPlay()
            audioPlayer?.play()
        } catch {
            print("Error playing sound: \(error.localizedDescription)")
        }
    }
}
