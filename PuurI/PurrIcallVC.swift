////
////  PurrIcallVC.swift
////  Puur
////
////  Created by Admin on 04/09/25.
////
//
import UIKit
import AVFoundation
import AVKit

enum VideoSource {
    case local(name: String)
    case remote(url: String)
}

class PurrIcallVC: UIViewController {
    
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var endCallButton: UIButton!
    @IBOutlet weak var micButton: UIButton!
    @IBOutlet weak var speakerButton: UIButton!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var userNameLAbel: UILabel!
    @IBOutlet weak var sharerLabel: UILabel!
    @IBOutlet weak var videoPlayerView: UIView!
    @IBOutlet weak var timerIcon: UIImageView!
    
    // MARK: - Properties
    private var bgMusicPlayer: AVAudioPlayer?
    var playerLayer: AVPlayerLayer?
    var queuePlayer: AVQueuePlayer?
    var pipController: AVPictureInPictureController?
    private var wasPiPActiveInBackground = false
    var isInstrupped: Bool = false
    
    
    private var currentIndex = 0
    private var totalVideosCount: Int = 0
    private var countdownTimer: Timer?
    private var remainingTime: Int = 0
    private var isCallCompleted: Bool = false
    private var videoURLs: [URL] = []
    private var boundaryObserver: Any?
    
    private var isTimerPaused: Bool = false
    var pointss:Int=0
    
    private var EFFECT_ID = Int32()
    var dynamicRemoteURL: String = ""
    var puurID: String = ""
    var palID: String = ""
    var isReceiver = false
    var isCallBack: Bool = false
    var isMuted = false {
        didSet {
            micButton.setImage(isMuted ? UIImage(named: "icDisabledMute") : UIImage(named: "icUnmute"), for: .normal)
        }
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        // Don't deactivate audio session when view disappears if we're in PiP
        if !(pipController?.isPictureInPictureActive ?? false) {
            do {
                try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            } catch {
                printDebug("⚠️ Failed to deactivate audio session: \(error)")
            }
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        setupAudioSession()
        // Re-bind playback to audio session (fixes no audio when returning from alarm during emotion wheel)
        rebindPlaybackToAudioSession()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = videoPlayerView.bounds
    }
    
    
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .portrait
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        countdownTimer?.invalidate()
        countdownTimer = nil
        cleanupPlayer()
        stopBackgroundMusic()
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }
    
    // MARK: - Initial Setup
    private func initialSetup(){
        userImage.setImage_kf(imageString: "https://video.puur.com/1754997601613.png", placeHolderImage: nil)
        // Set up audio session before any playback so Emma's video has audio (especially after alarm during emotion wheel)
        setupAudioSession()
        DispatchQueue.global(qos: .userInteractive).async {
            self.playBackgroungMusic()
        }
        playAllVideos()
        updateStatus()

        timerIcon.image = UIImage(systemName:"clock")
        timerIcon.tintColor = AppColors.rgb187_180_180

        
        if environment == .dev{
            palID = "68676b5f75ec77079e945016" //DEV
        }else if environment == .staging{
            palID = "6891d5c01220c0706e177dcf" //QA
        }else{
            palID = "6883cad38683dd6d047a85bb" //Prod
        }
        // Observe app lifecycle changes for PiP mode
        NotificationCenter.default.addObserver(self, selector: #selector(appDidEnterBackground), name: UIApplication.willResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(appWillEnterForeground), name: UIApplication.didBecomeActiveNotification, object: nil)
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioSessionInterruption),
            name: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance()
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(appDidBecomeActiveAfterCall),
            name: UIApplication.didBecomeActiveNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioRouteChangess),
            name: AVAudioSession.routeChangeNotification,
            object: nil
        )
        
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScreenLocks),
            name: UIApplication.protectedDataWillBecomeUnavailableNotification,
            object: nil
        )
        userNameLAbel.font = AppFonts.SourceSansProSemiBold.withSize(16)
        sharerLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        timerLabel.font = AppFonts.SourceSansProRegular.withSize(26)
    }
    
    // MARK: - Audio Session Setup
    private func setupAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            // Use .duckOthers to lower volume of other audio (like alarms) instead of stopping it
            try session.setCategory(.playback, mode: .default, options: [.mixWithOthers, .duckOthers, .allowAirPlay, .allowBluetoothHFP])
            try safeActivateAudioSession()
            
            // Add observer for audio session interruptions
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(handleAudioSessionInterruption),
                name: AVAudioSession.interruptionNotification,
                object: session
            )
            
            // Add observer for media services reset
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(handleMediaServicesReset),
                name: AVAudioSession.mediaServicesWereResetNotification,
                object: session
            )
            
            printDebug("✅ Audio session setup complete")
        } catch {
            printDebug("❌ Failed to set up audio session: \(error)")
        }
    }

    /// Re-binds video and background music to the active audio session (e.g. after alarm ended during emotion wheel).
    private func rebindPlaybackToAudioSession() {
        guard !isCallCompleted else { return }
        queuePlayer?.volume = 1
        if let player = queuePlayer {
            player.play()
            printDebug("▶️ Re-bound video playback to audio session")
        }
        if bgMusicPlayer != nil, bgMusicPlayer?.isPlaying != true {
            playBackgroungMusic()
        }
    }
    
    func updateStatus(){
        WebServices.updatePuurStatus(params: [ApiKey.puurId: puurID, ApiKey.status: PUURStatus.initiated.rawValue], loader: false, success: { (json) in
        }, failure: { (error, code) in
        })
    }
    
    func emmaCallBack(){
        WebServices.getCallbackFormEmma(parameters: [ApiKey.puurId: puurID, ApiKey.palId:palID], success: { (json) in
        }, failure: { (error, code) in
        })
    }
    
    // MARK: - Video Sequence Builder
    private func playAllVideos() {
        // Build video sequence: static1, dynamic, static3, static4, static5
        if let static1 = getVideoURL(name: "Opening_breath", fromFolder: "StaticVideos") {
            videoURLs.append(static1)
        }
        
        if let dynamic = getVideoURL(name: "\(dynamicRemoteURL)", fromFolder: "DynamicVideos") {
            videoURLs.append(dynamic)
        }
        
        if let static3 = getVideoURL(name: "2minSilence", fromFolder: "StaticVideos") {
            videoURLs.append(static3)
        }
        
        if let static4 = getVideoURL(name: "fourthvideo", fromFolder: "StaticVideos") {
            videoURLs.append(static4)
        }
        
        if let static5 = getVideoURL(name: "2ndquestion", fromFolder: "StaticVideos") {
            videoURLs.append(static5)
        }
        
        if let static6 = getVideoURL(name: "5thVideo", fromFolder: "StaticVideos") {
            videoURLs.append(static6)
        }
        
        if let static7 = getVideoURL(name: "sixthVideo", fromFolder: "StaticVideos") {
            videoURLs.append(static7)
        }
        
        if let static8 = getVideoURL(name: "Closing_breath", fromFolder: "StaticVideos") {
            videoURLs.append(static8)
        }
        
        // Start playing the sequence
        playVideosSequentially(videoURLs: videoURLs)
    }
    
    
    // MARK: - Background Music
    func playBackgroungMusic() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            guard let path = Bundle.main.path(forResource: "PUURMusic50", ofType: "mp3") else {
                printDebug("⚠️ Background music file not found")
                return
            }
            
            let url = URL(fileURLWithPath: path)
            
            do {
                self.bgMusicPlayer = try AVAudioPlayer(contentsOf: url)
                self.bgMusicPlayer?.numberOfLoops = -1
                self.bgMusicPlayer?.volume = 0.5 // Slightly lower volume to not compete with video
                self.bgMusicPlayer?.delegate = self // Add AVAudioPlayerDelegate
                self.bgMusicPlayer?.prepareToPlay()
                self.bgMusicPlayer?.play()
                printDebug("🎶 Background music started")
            } catch {
                printDebug("❌ Failed to start background music: \(error)")
            }
        }
    }
    
    func stopBackgroundMusic() {
        bgMusicPlayer?.stop()
        bgMusicPlayer = nil
    }
    
    
    deinit {
        NotificationCenter.default.removeObserver(self)
        PuurCallAudio.sharedHelper.stopAllAudioSession()
        countdownTimer?.invalidate()
        countdownTimer = nil
        stopBackgroundMusic()
    }
    
    private func cleanupPlayer() {
        printDebug("🧹 Cleaning up player and PiP")
        
        // Stop PiP first
        if let pip = pipController, pip.isPictureInPictureActive {
            pip.stopPictureInPicture()
        }
        
        // Remove boundary observer
        if let observer = boundaryObserver {
            queuePlayer?.removeTimeObserver(observer)
            boundaryObserver = nil
        }
        
        // Pause player
        queuePlayer?.pause()
        
        // Remove layer
        playerLayer?.removeFromSuperlayer()
        
        // Clear references
        pipController = nil
        playerLayer = nil
        queuePlayer = nil
    }
}

//VideoPlayerSetup
//================
extension PurrIcallVC {
    
    func getVideoURL(name: String, fromFolder folder: String) -> URL? {
        return Bundle.main.url(forResource: name, withExtension: "mp4")
    }
    
    // IMPORTANT: register per-item end observers and avoid global nil observer
    func playVideosSequentially(videoURLs: [URL]) {
        // Remove any prior per-item observers (we remove all observers in deinit as well)
        // Prepare player items
        var playerItems: [AVPlayerItem] = []
        
        for url in videoURLs {
            let playerItem = AVPlayerItem(url: url)
            playerItems.append(playerItem)
            
            // Observe each item end so we get a reference to which item finished
            NotificationCenter.default.addObserver(self,
                                                   selector: #selector(playerItemDidFinishPlaying(_:)),
                                                   name: .AVPlayerItemDidPlayToEndTime,
                                                   object: playerItem)
        }
        
        totalVideosCount = playerItems.count
        currentIndex = 0
        
        queuePlayer = AVQueuePlayer(items: playerItems)
        // Create and add the player layer
        playerLayer = AVPlayerLayer(player: queuePlayer)
        playerLayer?.frame = videoPlayerView.bounds
        playerLayer?.videoGravity = .resizeAspectFill
        playerLayer?.player?.volume = 1
        if let playerLayer = playerLayer {
            videoPlayerView.layer.addSublayer(playerLayer)
        }
        
        // Setup PiP controller
        if let playerLayer = playerLayer, AVPictureInPictureController.isPictureInPictureSupported() {
            pipController = AVPictureInPictureController(playerLayer: playerLayer)
            pipController?.delegate = self
            pipController?.requiresLinearPlayback = true
            pipController?.setValue(1, forKey: "controlsStyle")
        }
        
        // Play all the videos sequentially
        queuePlayer?.play()
        queuePlayer?.volume = 1
    }
    
    @objc private func playerItemDidFinishPlaying(_ notification: Notification) {
        // Advance queue player to next item (AVQueuePlayer usually does this itself, but do explicitly to be safe)
        queuePlayer?.advanceToNextItem()
        currentIndex += 1
        
        printDebug("▶️ Finished item; advanced to index \(currentIndex)")
        
        // existing logic for timers / completion
        if currentIndex == videoURLs.count - 1 {
            WebServices.updatePuurStatus(params: [ApiKey.puurId: puurID, ApiKey.status: PUURStatus.completed.rawValue], loader: false, success: {[weak self] (json) in
                guard let self = self else { return }
                self.pointss = json["data"]["eircaPoints"].intValue
            }, failure: { (error, code) in })
        }
        
        guard currentIndex < videoURLs.count else {
            // finish flow (same as original)
            printDebug("✅ All videos finished.")
            stopBackgroundMusic()
            AppUserDefaults.save(value: false, forKey: .ongoingCall)
            AppUserDefaults.save(value: false, forKey: .newCallreceived)
            AppDelegate.shared.callManagers.endOutGoing(call: globalCallUUID ?? UUID())
            self.countdownTimer?.invalidate()
            self.countdownTimer = nil
            let point = (self.pointss == 0) ? (UserModel.main.eircaPoints + 1) : self.pointss
            self.goToCheersVC(points: point)
            self.cleanupPlayer()
            return
        }
        
        let nextURL = videoURLs[currentIndex]
        printDebug("▶️ Switched to video \(currentIndex): \(nextURL.lastPathComponent)")
        
        if  nextURL.lastPathComponent == ("2minSilence.mp4"){ //currentIndex == 2 ||
            timerLabel.textColor = AppColors.pureBlack
            timerIcon.tintColor = AppColors.pureBlack
            startTimer(for: 120)  // 2 minutes for the 3rd video
        } else if currentIndex == 4 {
            timerLabel.text = "03:00"
            timerLabel.textColor = AppColors.disabledTimercolor
            timerIcon.tintColor = AppColors.disabledTimercolor
        }else if  nextURL.lastPathComponent == ("5thVideo.mp4"){ //currentIndex == 5 ||
            timerLabel.textColor = AppColors.pureBlack
            timerIcon.tintColor = AppColors.pureBlack
            startTimer(for: 180)  // 3 minutes for the 5th video
        }else if currentIndex == 6{
            timerLabel.text = "00:00"
            timerLabel.textColor = AppColors.disabledTimercolor
            timerIcon.tintColor = AppColors.disabledTimercolor
            isCallCompleted = true
        }
        
        // Stop timer if the current video isn't the 3rd or 5th one
        if currentIndex != 2 && currentIndex != 5 {
            countdownTimer?.invalidate()
            countdownTimer = nil
        }
    }
    
    private func goToCheersVC(points:Int){
        DispatchQueue.main.async {
            let vc = CheersVC.instantiate(fromAppStoryboard: .Calendar)
            vc.ericaCount = points
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    // MARK: - PiP Mode Lifecycle
    // To trigger PiP when going to background or switching apps
    @objc private func appDidEnterBackground() {
        // Start PiP when entering background
        if pipController?.isPictureInPicturePossible == true {
            pipController?.startPictureInPicture()
            wasPiPActiveInBackground = true
        }
    }
    
    // To make sure PiP stops when the app comes back to the foreground
    @objc private func appWillEnterForeground() {
        // Add a small delay to ensure the view hierarchy is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 0) { [weak self] in
            guard let self = self else { return }
            
            if self.wasPiPActiveInBackground && self.pipController?.isPictureInPictureActive == true {
                self.pipController?.stopPictureInPicture()
            }
            self.wasPiPActiveInBackground = false
            
        }
    }
}


// MARK: - Actions
extension PurrIcallVC {
    @IBAction func micTap(_ sender: UIButton) {
        isMuted = !isMuted
    }
    
    @IBAction func endCallTap(_ sender: UIButton) {
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        AppDelegate.shared.callManagers.endOutGoing(call: globalCallUUID ?? UUID())
        if isCallCompleted {
            FlowManager.makeMainTabRoot(with: nil)
        }else{
            emmaCallBack()
            FlowManager.makeMainTabRoot(with: nil)
        }
        PuurCallAudio.sharedHelper.stopAllAudioSession()
        countdownTimer?.invalidate()
        countdownTimer = nil
    }
    
    @IBAction func speakerBtnTap(_ sender: UIButton) {
        PuurCallAudio.sharedHelper.changeAudioRoute()
    }
}

// MARK: - Timer Management
extension PurrIcallVC {
    
    private func startTimer(for duration: Int, reset: Bool = true) {
        guard !isCallCompleted && !isTimerPaused else { return } // ✅ only start if allowed
        
        if reset {
            remainingTime = duration
        }
        
        timerLabel.text = formatTime(remainingTime)
        timerLabel.isHidden = false
        timerIcon.isHidden = false
        
        countdownTimer?.invalidate()
        countdownTimer = Timer.scheduledTimer(
            timeInterval: 1.0,
            target: self,
            selector: #selector(updateTimer),
            userInfo: nil,
            repeats: true
        )
    }
    
    
    
    @objc private func updateTimer() {
        remainingTime -= 1
        printDebug("Remain==>\(remainingTime)")
        if remainingTime <= 0 {
            countdownTimer?.invalidate()
            countdownTimer = nil
            //timerLabel.isHidden = true
            //timerIcon.isHidden = true
            timerLabel.textColor = AppColors.disabledTimercolor
            timerIcon.tintColor = AppColors.disabledTimercolor
            PuurCallAudio.sharedHelper.playDingSound(stopMusic: false)
        }
        timerLabel.text = formatTime(remainingTime)
    }
    
    private func formatTime(_ time: Int) -> String {
        let minutes = time / 60
        let seconds = time % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
}

// MARK: - AVAudioPlayerDelegate
extension PurrIcallVC: AVAudioPlayerDelegate {
    func audioPlayerBeginInterruption(_ player: AVAudioPlayer) {
        printDebug("🔇 Background music interrupted")
    }
    
    func audioPlayerEndInterruption(_ player: AVAudioPlayer, withOptions flags: Int) {
        printDebug("🔊 Background music interruption ended")
        player.play()
    }
}

// MARK: - AVPictureInPictureControllerDelegate & Audio Handling
extension PurrIcallVC: AVPictureInPictureControllerDelegate {
    
    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        printDebug("🎬 PiP will start")
    }
    
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        printDebug("🎬 PiP did start")
    }
    
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        printDebug("🎬 PiP will stop")
    }
    
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        printDebug("🎬 PiP did stop")
        wasPiPActiveInBackground = false
    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        printDebug("❌ PiP failed to start: \(error.localizedDescription)")
        wasPiPActiveInBackground = false
    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        // Called when user taps the PiP window to return to app
        completionHandler(true)
    }
    
    // MARK: - Audio Session Helpers
    private func safeActivateAudioSession(options: AVAudioSession.SetActiveOptions = []) throws {
        do {
            if Thread.isMainThread {
                try AVAudioSession.sharedInstance().setActive(true, options: options)
            } else {
                DispatchQueue.main.sync {
                    try? AVAudioSession.sharedInstance().setActive(true, options: options)
                }
            }
        } catch {
            printDebug("⚠️ Audio activation warning: \(error)")
            // Don't throw - just log warning
        }
    }
    
    @objc private func handleAudioSessionInterruption(notification: Notification) {
        guard let userInfo = notification.userInfo,
              let typeValue = userInfo[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
            return
        }
        
        switch type {
        case .began:
            printDebug("🔇 Interruption began — pausing playback")
            pauseVideoAndTimer()
            
        case .ended:
            // Check if we should resume playback
            let optionsValue = userInfo[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: optionsValue)
            
            printDebug("🔊 Interruption ended with options: \(options)")
            
            if options.contains(.shouldResume) {
                // System suggests we should resume
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.reactivateAudioAndResumePlayback(shouldPlay: true)
                }
            } else {
                // System doesn't auto-resume, but we can still try
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    self?.reactivateAudioAndResumePlayback(shouldPlay: true)
                }
            }
            
        @unknown default:
            break
        }
    }
    
    @objc private func appDidBecomeActiveAfterCall() {
        printDebug("📱 App became active again — ensuring video resumes")
        
        // Re-activate audio session in case system released it
        reactivateAudioAndResumePlayback()
    }
    
    @objc private func handleMediaServicesReset() {
        printDebug("🔄 Media services were reset — reinitializing audio")
        // Media services reset requires complete reconfiguration
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            self?.setupAudioSession()
            self?.rebindPlaybackToAudioSession()
        }
    }
    
    private func reactivateAudioAndResumePlayback(shouldPlay: Bool = true, retryCount: Int = 0) {
        let maxRetries = 3
        let session = AVAudioSession.sharedInstance()
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            // First, check if we're already active
            if session.secondaryAudioShouldBeSilencedHint {
                printDebug("⚠️ Secondary audio should be silenced - waiting")
                if retryCount < maxRetries {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        self.reactivateAudioAndResumePlayback(shouldPlay: shouldPlay, retryCount: retryCount + 1)
                    }
                    return
                }
            }
            
            do {
                // Try to activate with .notifyOthersOnDeactivation
                try session.setActive(true, options: .notifyOthersOnDeactivation)
                printDebug("✅ Audio session reactivated successfully")
                
                self.isTimerPaused = false
                
                // Ensure player layer is still connected
                if self.playerLayer?.player == nil {
                    self.playerLayer?.player = self.queuePlayer
                }
                
                // Resume video playback if needed
                if shouldPlay {
                    if let player = self.queuePlayer, player.rate == 0 {
                        // Small delay to ensure audio session is fully ready
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            player.play()
                            printDebug("▶️ Resumed video playback")
                        }
                    }
                    
                    // Resume background music if it was playing
                    if self.bgMusicPlayer?.isPlaying == false {
                        self.playBackgroungMusic()
                    }
                }
                
                // Resume timer if needed
                if self.remainingTime > 0 && self.isTimerPaused {
                    self.resumeTimerFromRemainingTime()
                }
                
            } catch {
                printDebug("❌ Failed to reactivate audio session: \(error)")
                
                if retryCount < maxRetries {
                    // Exponential backoff for retries
                    let delay = pow(2.0, Double(retryCount)) * 0.5
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        self.reactivateAudioAndResumePlayback(shouldPlay: shouldPlay, retryCount: retryCount + 1)
                    }
                } else {
                    printDebug("❌ Max retries reached for audio reactivation")
                    // Show alert to user?
                }
            }
        }
    }
    
    
    
    private func pauseVideoAndTimer() {
        // Pause video
        queuePlayer?.pause()
        
        // Pause background music
        bgMusicPlayer?.pause()
        
        // Pause timer if active
        if remainingTime > 0 && countdownTimer != nil {
            countdownTimer?.invalidate()
            countdownTimer = nil
            isTimerPaused = true
            printDebug("⏸ Timer paused at \(formatTime(remainingTime))")
        }
    }
    
    
    
    
    private func resumeTimerFromRemainingTime() {
        guard remainingTime > 0 && countdownTimer == nil && isTimerPaused else { return }
        countdownTimer = Timer.scheduledTimer(
            timeInterval: 1.0,
            target: self,
            selector: #selector(updateTimer),
            userInfo: nil,
            repeats: true
        )
        isTimerPaused = false
        printDebug("▶️ Timer resumed from \(formatTime(remainingTime))")
    }
    
    @objc func handleAudioRouteChangess(_ notification: Notification) {
        guard let info = notification.userInfo,
              let reasonValue = info[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: reasonValue) else {
            return
        }
        
        switch reason {
        case .oldDeviceUnavailable:
            printDebug("AirPods removed — resuming playback")
            queuePlayer?.play()
            
        default:
            break
        }
    }
    
    @objc private func handleScreenLocks() {
        printDebug("🔒 Screen locked — keeping session alive")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            do {
                try AVAudioSession.sharedInstance().setActive(true)
                self.queuePlayer?.rate = 1.0
            } catch {
                printDebug("⚠️ Failed to keep session active after lock: \(error)")
            }
        }
    }
}
