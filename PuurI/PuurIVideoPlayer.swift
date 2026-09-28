//
//  PuurIVideoPlayer.swift
//  Puur
//
//  Created by Admin on 04/07/25.
//

import UIKit
import AVFoundation
import AVKit


class PuurIVideoPlayer: UIViewController {
    
    //MARK:- IBOUTLEts
    @IBOutlet weak var nameImageTopConstrartint: NSLayoutConstraint!
    @IBOutlet weak var videoPlyerTopConstraint: NSLayoutConstraint!
    @IBOutlet weak var videoPlayerView: UIView!
    @IBOutlet weak var buttonsStack: UIStackView!
    @IBOutlet weak var doItNowButton: UIButton!
    @IBOutlet weak var laterButton: UIButton!
    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var timerIcon: UIImageView!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var callControlView: UIView!
    @IBOutlet weak var emmaNameLabel: UILabel!
    @IBOutlet weak var roleLabel: UILabel!
    
    //MARK:- Properties
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var pipController: AVPictureInPictureController?
    var viewModel = ChoosePeronaVM()
    var isFromNowButtonTapped: Bool = false
    var newEmotions = [""]
    var palID : String = ""
    var puurID : String = ""
    var isReciver: Bool = false
    var isCallBack: Bool = false
    private var didVideoFinish = false
    private var lastFrameImageView: UIImageView?
    
    private var videoHasEnded = false
    private var boundaryObserver: Any?
    
    // audio activation control
    private var isActivatingAudioSession: Bool = false
    private var audioActivationRetries = 0
    private let maxAudioActivationRetries = 2
    
    //MARK:- view Cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        didVideoFinish = false
        lastFrameImageView?.removeFromSuperview()
        lastFrameImageView = nil
    }
    
    private func initialSetup() {
        userImage.setImage_kf(imageString: "https://video.puur.com/1754997601613.png", placeHolderImage: nil)
        topView.isHidden = true
        callControlView.isHidden = true
        let emtion = CommonFunctions.shuffleAndAddElements()
        buttonsStack.isHidden = true
        viewModel.getPUURAIList(userId: "",isLoader: false)
        newEmotions = emtion
        doItNowButton.setTitle("PUUR NOW", for: .normal)
        laterButton.setTitle("PUUR LATER", for: .normal)
        
        doItNowButton.setTitleColor(.white, for: .normal)
        laterButton.setTitleColor(.white, for: .normal)

        doItNowButton.setTitleColor(.white, for: .selected)
        laterButton.setTitleColor(.white, for: .selected)
        
        doItNowButton.tintColor = .white
        laterButton.tintColor = .white


        if isFromNowButtonTapped {
            videoPlyerTopConstraint.constant = 60
            nameImageTopConstrartint.constant = 50
            topView.isHidden = false
            callControlView.isHidden = false
            AppUserDefaults.save(value: true, forKey: .ongoingCall)
        } else {
            videoPlyerTopConstraint.constant = 0
            nameImageTopConstrartint.constant = 0
            topView.isHidden = true
            timerIcon.isHidden = true
            timerLabel.isHidden = true
            callControlView.isHidden = true
        }
        
        if environment == .dev {
            palID = "68676b5f75ec77079e945016"
        } else if environment == .staging {
            palID = "6891d5c01220c0706e177dcf"
        } else {
            palID = "6883cad38683dd6d047a85bb"
        }
        
        if !isReciver || isFromNowButtonTapped{
            WebServices.getCallbackFormEmma(parameters: [ApiKey.palId:palID], success: { (json) in
                self.puurID = json["data"]["puur"]["_id"].stringValue
            }, failure: { (error, code) in
                
            })
        }
        setupAudioSession()
        setupVideo()
        
        // Consolidated lifecycle/notification observers (no duplicates)
        NotificationCenter.default.addObserver(self, selector: #selector(appDidEnterBackground), name: UIApplication.willResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appWillEnterForeground), name: UIApplication.didBecomeActiveNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleAudioSessionInterruption(notification:)), name: AVAudioSession.interruptionNotification, object: AVAudioSession.sharedInstance())
        
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActiveAfterCall), name: UIApplication.didBecomeActiveNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleAudioRouteChanges(_:)), name: AVAudioSession.routeChangeNotification, object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(handleScreenLock), name: UIApplication.protectedDataWillBecomeUnavailableNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(handleScreenUnlock), name: UIApplication.protectedDataDidBecomeAvailableNotification, object: nil)
        
        doItNowButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(16)
        laterButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(16)
        
        timerLabel.font = AppFonts.SourceSansProRegular.withSize(26)
        emmaNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(16)
        roleLabel.font = AppFonts.SourceSansProRegular.withSize(12)
    }
    
    // MARK: - Audio Session Setup (uses safe/robust activation)
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers, .allowAirPlay, .allowBluetoothHFP])
            try safeActivateAudioSession() // uses retry/delay strategy
        } catch {
            printDebug("Failed to set up audio session: \(error)")
        }
    }
    
    // Safe activation with retries + guarding against parallel activation attempts
    private func safeActivateAudioSession(options: AVAudioSession.SetActiveOptions = .notifyOthersOnDeactivation) throws {
        // If already activating from another flow, just return (avoid races).
        if isActivatingAudioSession { return }
        isActivatingAudioSession = true
        audioActivationRetries = 0
        
        var activationError: Error?
        let sem = DispatchSemaphore(value: 0)
        
        func attemptActivation() {
            do {
                try AVAudioSession.sharedInstance().setActive(true, options: options)
                activationError = nil
            } catch {
                activationError = error
            }
            sem.signal()
        }
        
        // Always attempt activation on main thread
        DispatchQueue.main.async {
            attemptActivation()
        }
        
        // Wait for activation attempt (short timeout to avoid deadlock)
        let _ = sem.wait(timeout: .now() + 2.0)
        
        if let err = activationError {
            printDebug(err)
            // Retry strategy: small delays, up to maxAudioActivationRetries
            while audioActivationRetries < maxAudioActivationRetries {
                audioActivationRetries += 1
                printDebug("⚠️ Audio activation failed (attempt \(audioActivationRetries)). Retrying...")
                let retrySem = DispatchSemaphore(value: 0)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    do {
                        try AVAudioSession.sharedInstance().setActive(true, options: options)
                        activationError = nil
                    } catch {
                        activationError = error
                    }
                    retrySem.signal()
                }
                _ = retrySem.wait(timeout: .now() + 2.0)
                if activationError == nil { break }
            }
        }
        
        isActivatingAudioSession = false
        if let err = activationError { throw err }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = videoPlayerView.bounds
        lastFrameImageView?.frame = videoPlayerView.bounds
    }
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    override var shouldAutorotate: Bool {
        return false
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        printDebug("⚠️ View will disappear - cleaning up")
        cleanupPlayer()
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = true

    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }
    
    deinit {
        printDebug("💀 PuurIVideoPlayer deinit")
        NotificationCenter.default.removeObserver(self)
        cleanupPlayer()
    }
}

//MARK:- Private Functions
extension PuurIVideoPlayer {
    
    private func setupVideo() {
        playLocalVideo()
    }
    
    private func playLocalVideo() {
        var videoName = ""
        if isCallBack {
            videoName = "EmmaCallback"
        } else {
            videoName = "PUURIintro"
        }
        guard let path = Bundle.main.path(forResource: videoName, ofType:"mp4") else {
            printDebug("video not found")
            return
        }
        
        let playerItem = AVPlayerItem(url: URL(fileURLWithPath: path))
        player = AVPlayer(playerItem: playerItem)
        
        // Create and configure player layer
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.frame = videoPlayerView.bounds
        playerLayer?.videoGravity = .resizeAspectFill
        
        if let layer = playerLayer {
            videoPlayerView.layer.addSublayer(layer)
        }
        
        player?.volume = 1.0
        
        // Setup PiP controller
        setupPictureInPicture()
        
        // Observe end of video
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(videoDidFinish),
                                               name: .AVPlayerItemDidPlayToEndTime,
                                               object: playerItem)
        
        // Add boundary time observer to stop PiP before video ends
        let duration = playerItem.asset.duration
        if duration.isValid && duration.seconds.isFinite {
            let endTime = CMTimeSubtract(duration, CMTime(seconds: 0.5, preferredTimescale: 600))
            boundaryObserver = player?.addBoundaryTimeObserver(forTimes: [NSValue(time: endTime)], queue: .main) { [weak self] in
                self?.prepareForVideoEnd()
            }
        }
        
        player?.play()
        printDebug("▶️ Video started playing")
    }
    
    private func setupPictureInPicture() {
        guard AVPictureInPictureController.isPictureInPictureSupported(),
              let playerLayer = playerLayer else {
            printDebug("❌ PiP is not supported on this device")
            return
        }
        
        pipController = AVPictureInPictureController(playerLayer: playerLayer)
        pipController?.delegate = self
        
        // This hides playback controls in PiP window
        pipController?.requiresLinearPlayback = true
        pipController?.setValue(1, forKey: "controlsStyle")
        
        // Enable auto PiP on background if available
        if #available(iOS 14.2, *) {
            pipController?.canStartPictureInPictureAutomaticallyFromInline = true
        }
        
        printDebug("✅ PiP controller setup complete - requiresLinearPlayback: \(pipController?.requiresLinearPlayback ?? false)")
    }
    
    private func prepareForVideoEnd() {
        guard !videoHasEnded else { return }
        printDebug("⏰ Video approaching end (0.5s left), stopping PiP...")
        
        if let pip = pipController, pip.isPictureInPictureActive {
            pip.stopPictureInPicture()
        }
    }
    
    @objc private func videoDidFinish() {
        printDebug("🎬 Video finished - AVPlayerItemDidPlayToEndTime")
        videoHasEnded = true
        
        // Check if PiP is active
        if let pip = pipController, pip.isPictureInPictureActive {
            printDebug("⚠️ PiP still active after video end, force stopping...")
            pip.stopPictureInPicture()
            // handle completion after PiP stops (delegate will call)
            return
        }
        
        // If not in PiP, handle completion immediately
        handleVideoCompletion()
        didVideoFinish = true
        player?.pause()
        
        // Capture last frame as UIImage (to restore later)
        if let image = captureCurrentFrame() {
            if lastFrameImageView == nil {
                lastFrameImageView = UIImageView(frame: videoPlayerView.bounds)
                lastFrameImageView?.contentMode = .scaleAspectFill
                lastFrameImageView?.clipsToBounds = true
                videoPlayerView.addSubview(lastFrameImageView!)
            }
            lastFrameImageView?.image = image
        }
    }
    
    private func handleVideoCompletion() {
        printDebug("✅ Handling video completion")
        
        // Ensure cleanup happens
        if isFromNowButtonTapped {
            cleanupPlayer()
            
            buttonsStack.isHidden = true
            let vc = PuurISelectionVC.instantiate(fromAppStoryboard: .PuurI)
            vc.puurData = setData()
            vc.puurID = puurID
            vc.isReceiver = isReciver
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            buttonsStack.isHidden = false
        }
    }
    
    private func cleanupPlayer() {
        printDebug("🧹 Cleaning up player and PiP")
        
        // Stop PiP first
        if let pip = pipController, pip.isPictureInPictureActive {
            pip.stopPictureInPicture()
        }
        
        // Remove boundary observer
        if let observer = boundaryObserver {
            player?.removeTimeObserver(observer)
            boundaryObserver = nil
        }
        
        // Pause player
        player?.pause()
        
        // Remove layer
        playerLayer?.removeFromSuperlayer()
        
        // Clear references
        pipController = nil
        playerLayer = nil
        player = nil
    }
    
    private func buildUserDetails(for user: PuurIUsers, isOnline: Bool = false, isLogout: Bool = false) -> [String: Any] {
        var userDetails: [String: Any] = [:]
        userDetails[DatabaseNode.Users.deviceId.rawValue] = DeviceDetail.deviceId
        userDetails[DatabaseNode.Users.deviceToken.rawValue] = isLogout ? "" : DeviceDetail.deviceToken
        userDetails[DatabaseNode.Users.name.rawValue] = "\(user.firstName) \(user.lastName)"
        userDetails[DatabaseNode.Users.email.rawValue] = ""
        userDetails[DatabaseNode.Users.profilePic.rawValue] = user.profilePicture
        userDetails[DatabaseNode.Users.userId.rawValue] = user.Id
        userDetails[DatabaseNode.Users.DeviceType.rawValue] = "2"
        userDetails[DatabaseNode.Users.mobile.rawValue] = ""
        userDetails[DatabaseNode.Users.isPUURi.rawValue] = true
        userDetails[DatabaseNode.Users.online.rawValue] = isOnline ? isOnline : ChatHelper.timestamp
        return userDetails
    }
    
    // MARK: - PiP Mode Lifecycle
    @objc private func appDidEnterBackground() {
        printDebug("📱 App entered background")
        // Attempt auto-PiP start if supported
        if let pip = pipController, pip.isPictureInPicturePossible {
            // small delay to ensure layout stabilized
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                if !pip.isPictureInPictureActive {
                    pip.startPictureInPicture()
                }
            }
        }
    }
    
    @objc private func appWillEnterForeground() {
        printDebug("📱 App entering foreground")
        // If PiP was active, stop PiP when returning to app
        if let pip = pipController, pip.isPictureInPictureActive {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                pip.stopPictureInPicture()
            }
        }
    }
    
    private func opnEmmaProfile(){
        let finalTime : Date = Date()
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        if environment == .dev{
            vc.userId = "68676b5f75ec77079e945016" //DEV
        }else if environment == .staging{
            vc.userId = "6891d5c01220c0706e177dcf" //QA
        }else{
            vc.userId = "6883cad38683dd6d047a85bb" //Prod
        }
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .OnlySlots
        vc.viewModel.isAI = true
        
        //vc.viewModel.slotsShift = self.selectedShift
        vc.viewModel.showChangeDate = true
        vc.viewModel.slotsShift = .Flexible
        vc.viewModel.date = finalTime
        vc.isFromVideoChat = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @objc func handleAudioRouteChanges(_ notification: Notification) {
        guard let info = notification.userInfo,
              let reasonValue = info[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }
        
        switch reason {
        case .oldDeviceUnavailable:
            printDebug("AirPods removed — resuming playback")
            player?.play()
            
        default:
            break
        }
    }
    
    @objc private func handleScreenLock() {
        printDebug("🔒 Screen locked — reactivating audio session")
        // attempt to keep session active; use delayed activation to avoid racing with system
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            guard let self = self else { return }
            do {
                try self.safeActivateAudioSession()
                self.player?.rate = 1.0
            } catch {
                printDebug("⚠️ Failed to keep session active at lock: \(error)")
            }
        }
    }
}

//MARK:- ButtonActions
extension PuurIVideoPlayer {
    @IBAction func endCallTap(_ sender: UIButton) {
        cleanupPlayer()
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        AppDelegate.shared.callManagers.endOutGoing(call: globalCallUUID ?? UUID())
        FlowManager.makeMainTabRoot(with: nil)
    }
    
    @IBAction func doItNowTap(_ sender: UIButton) {
        cleanupPlayer()
        if !AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: Date()){
            FlowManager.pushSubscriptionController()
            return
        }
        
        if !AppUserDefaults.value(forKey: .newCallreceived).boolValue{
            AppDelegate.shared.callManagers.startCall(handle: "Emma")
        }
        let vc = PuurISelectionVC.instantiate(fromAppStoryboard: .PuurI)
        vc.puurData = setData()
        vc.puurID = puurID
        vc.isReceiver = isReciver
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func DolaterTap(_ sender: UIButton) {
        cleanupPlayer()
        opnEmmaProfile()
    }
}

//MARK:- VIEWModel DELAGATE
extension PuurIVideoPlayer: ChoosePeronaDelegate {
    func usersList(list:[PuurIUsers]){
        for user in viewModel.userListData {
            let userDetails = buildUserDetails(for: user)
            ChatHelper.updateUserDetails(userId: user.Id, details: userDetails)
        }
    }
    
    func Failed(msg:String){
        CommonFunctions.showToastWithMessage(msg)
    }
}

extension PuurIVideoPlayer {
    func setData() -> PUURModel{
        var model = PUURModel()
        model.emotions = newEmotions
        model.puurId = puurID
        return model
    }
}

// MARK: - AVPictureInPictureControllerDelegate
extension PuurIVideoPlayer: AVPictureInPictureControllerDelegate {
    
    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        printDebug("🎬 PiP will start")
    }
    
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        printDebug("🎬 PiP did start")
        printDebug("   requiresLinearPlayback: \(pictureInPictureController.requiresLinearPlayback)")
    }
    
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        printDebug("🎬 PiP will stop")
    }
    
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        printDebug("🎬 PiP did stop")
        
        // If video ended while in PiP, handle completion now
        if videoHasEnded {
            printDebug("📺 Video ended in PiP, handling completion after PiP stopped")
            DispatchQueue.main.async { [weak self] in
                self?.handleVideoCompletion()
            }
        }
    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        printDebug("❌ PiP failed: \(error.localizedDescription)")
    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        printDebug("🔄 Restore UI from PiP")
        completionHandler(true)
    }
    
    
    // MARK: - Audio Interruption Handling
    @objc private func handleAudioSessionInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            printDebug("🔇 Interruption began — pausing video")
            player?.pause()
            
        case .ended:
            // Use a short delay and retry activation -- avoids racing the system
            let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            printDebug("🔊 Interruption ended with options: \(options)")
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
                guard let self = self else { return }
                self.reactivateAudioAndResumePlayback(shouldPlay: options.contains(.shouldResume))
            }
            
        @unknown default:
            break
        }
    }
    
    @objc private func appDidBecomeActiveAfterCall() {
        printDebug("📱 App became active again — ensuring video resumes")
        // Re-activate audio session in case system released it. Use robust reactivation.
        reactivateAudioAndResumePlayback(shouldPlay: true)
    }
    
    // Robust reactivation with retry + guard to avoid concurrent activations.
    private func reactivateAudioAndResumePlayback(shouldPlay: Bool = true) {
        // Avoid concurrent activations
        if isActivatingAudioSession {
            printDebug("ℹ️ Audio activation already in progress — skipping duplicate request")
            return
        }
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.isActivatingAudioSession = true
            self.audioActivationRetries = 0
            
            func attempt(retryCount: Int = 0) {
                do {
                    try AVAudioSession.sharedInstance().setActive(true, options: .notifyOthersOnDeactivation)
                    printDebug("✅ Audio session reactivated")
                    self.isActivatingAudioSession = false
                    self.audioActivationRetries = 0
                    
                    // Ensure player reference is attached to layer
                    if self.playerLayer?.player == nil {
                        self.playerLayer?.player = self.player
                    }
                    
                    if shouldPlay {
                        if let p = self.player, p.timeControlStatus != .playing {
                            p.play()
                            printDebug("▶️ Resumed video playback")
                        }
                    } else {
                        printDebug("ℹ️ Audio session active but not auto-resuming playback")
                    }
                    
                } catch {
                    if retryCount < self.maxAudioActivationRetries {
                        let nextRetry = retryCount + 1
                        printDebug("⚠️ Audio activation failed (retry \(nextRetry)), scheduling retry...")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            attempt(retryCount: nextRetry)
                        }
                    } else {
                        printDebug("❌ Audio activation ultimately failed: \(error)")
                        self.isActivatingAudioSession = false
                    }
                }
            }
            
            // slight initial delay to reduce race with system audio
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                attempt(retryCount: 0)
            }
        }
    }
    
    private func captureCurrentFrame() -> UIImage? {
        guard let player = player,
              let currentItem = player.currentItem else { return nil }

        // Use AVAssetImageGenerator for local file asset
        let asset = currentItem.asset
        let imageGenerator = AVAssetImageGenerator(asset: asset)
        imageGenerator.appliesPreferredTrackTransform = true

        let currentTime = player.currentTime()
        do {
            let cgImage = try imageGenerator.copyCGImage(at: currentTime, actualTime: nil)
            return UIImage(cgImage: cgImage)
        } catch {
            printDebug("⚠️ Could not capture current frame: \(error)")
            return nil
        }
    }

    @objc private func handleScreenUnlock() {
        printDebug("🔓 Screen unlocked")
        // If the video finished before lock, reapply last frame to avoid white flash
        guard isFromNowButtonTapped else { return }
        guard didVideoFinish else { return }

        if let imageView = lastFrameImageView, let image = imageView.image {
            imageView.isHidden = false
            imageView.image = image
            printDebug("🩹 Restored last video frame after unlock")
        } else {
            // fallback — try to regenerate if missing
            if let image = captureCurrentFrame() {
                if lastFrameImageView == nil {
                    lastFrameImageView = UIImageView(frame: videoPlayerView.bounds)
                    lastFrameImageView?.contentMode = .scaleAspectFill
                    videoPlayerView.addSubview(lastFrameImageView!)
                }
                lastFrameImageView?.image = image
            }
        }
    }
}
