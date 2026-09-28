//
//  MasterClassVC.swift
//  Puur
//
//  Created by Appinventiv on 19/11/20.
//

import UIKit
import WebKit
import AVFoundation

class MasterClassVC: BaseVC {
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var videoPlayerView: VideoPlayerView!
    @IBOutlet weak var slider: UIProgressView!
    @IBOutlet weak var playPauseBtn: UIButton!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var thumbnailImgView: UIImageView!
    @IBOutlet weak var watchLaterStackView: UIStackView!
    @IBOutlet weak var watchLaterButton: UIButton!
    
    //MARK:_ PROPERTIES
    //=================
    var player: AVPlayer?
    var timer:Timer?
    var toggleState = 2
    var totalSecondsOfVideoSeen = 0.0
    var isVideoShiftedToPreviuosSeekTime = false
    private var isSkip = false
    //MARK:- VIEW LIFE CYCLE
    //=====================
    override func viewDidLoad() {
        super.viewDidLoad()
        thumbnailImgView.isHidden = false
        callMasterClassApi()
        setupPlayNotificationItems()
        thumbnailImgView.setImage_kf(imageString: UserModel.main.masterclassThumbnailUrl, placeHolderImage: nil)
//        AppDelegate.shared.myOrientation = .landscape
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        isVideoShiftedToPreviuosSeekTime = false
        watchLaterStackView.isHidden = false
        watchLaterButton.isHidden = false
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
        timer = nil
        player?.pause()
        player = nil
        videoPlayerView.player = nil
        if !isSkip{
            AppUserDefaults.save(value: totalSecondsOfVideoSeen, forKey: .masterClassSeenTime)
        }
//        AppDelegate.shared.myOrientation = .portrait

    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    //MARK:- PRIVATE FUNCTION
    //=======================
    private func makeFullScreen(){
        self.view.layer.addSublayer(videoPlayerView.playerLayer)
        videoPlayerView.playerLayer.frame = self.view.bounds
        videoPlayerView.playerLayer.videoGravity = .resize
    }
    
    private func callMasterClassApi() {
        slider.progress = 0
        durationLabel.text = "00:00"
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        WebServices.getMasterClassVideo(params: [:],success: { [weak self] (json) in
            guard let self  else { return }
            printDebug(json)
            self.thumbnailImgView.isHidden = false
            self.thumbnailImgView.setImage_kf(imageString: json[ApiKey.data][ApiKey.masterclassThumbnailUrl].stringValue,
                                              placeHolderImage: nil)
            let url = URL(string:json[ApiKey.data][ApiKey.masterclassUrl].stringValue)
            AppUserDefaults.save(value: json[ApiKey.data][ApiKey.puurMapUrl].stringValue, forKey: .puurMapurl)
            guard let videoUrl = url else {
                CommonFunctions.showToastWithMessage("Master class cannot be played.")
                return }
            self.player = AVPlayer.init(url: videoUrl)
            self.videoPlayerView.player = self.player
            self.videoPlayerView.playerLayer.videoGravity = .resizeAspectFill
            self.player?.automaticallyWaitsToMinimizeStalling = true
            self.videoPlayerView.player?.play()
            do {
                try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            }
            catch {
                printDebug("Setting category to AVAudioSessionCategoryPlayback failed.")
            }
            self.timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.updateSlider), userInfo: nil, repeats: true)
            //            }
            
        }, failure: { [weak self] (err, code) in
            guard self != nil else { return }
            CommonFunctions.showToastWithMessage(err.localizedDescription)
        })
    }
    @objc func updateSlider() {
        let duration = player?.currentItem?.duration.seconds ?? 0
        printDebug(duration)
        if duration > 5 {
            printDebug("117-\(duration)")
            thumbnailImgView.isHidden = true
            if AppUserDefaults.value(forKey: .masterClassSeenTime).doubleValue != 0.0 && !isVideoShiftedToPreviuosSeekTime {
                isVideoShiftedToPreviuosSeekTime = true
                let myTime = CMTime(seconds: AppUserDefaults.value(forKey: .masterClassSeenTime).doubleValue, preferredTimescale: 60000)
                player?.seek(to: myTime, toleranceBefore: .zero, toleranceAfter: .zero)
                totalSecondsOfVideoSeen = AppUserDefaults.value(forKey: .masterClassSeenTime).doubleValue
            }
            if totalSecondsOfVideoSeen > duration {
                timer?.invalidate()
                timer = nil
                totalSecondsOfVideoSeen = 0.0
                AppUserDefaults.save(value: 0.0, forKey: .masterClassSeenTime)
                return
            }else{
                totalSecondsOfVideoSeen = totalSecondsOfVideoSeen + 1.0
                let remainDuration = self.formatTime(seconds: duration-totalSecondsOfVideoSeen)
                durationLabel.text = "\(remainDuration)"
                let percentage = (totalSecondsOfVideoSeen/duration)
                slider.progress = Float(percentage)
                playPauseBtn.isEnabled = true
                toggleState = 2
                playPauseBtn.setImage(UIImage(named:"ic-pause"),for:.normal)
                
            }
        } else {
            thumbnailImgView.isHidden = false
            slider.progress = 0
            durationLabel.text = "00:00"
            playPauseBtn.isEnabled = false
            toggleState = 1
            playPauseBtn.setImage(UIImage(named:"ic-play-video"),for:.normal)
        }
    }
    private func setupPlayNotificationItems() {
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(restartPlayerItem),
                                               name: NSNotification.Name.AVPlayerItemDidPlayToEndTime,
                                               object: player?.currentItem)
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(applicationWillEnterForeground),
                                               name: UIApplication.willEnterForegroundNotification,
                                               object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(applicationDidEnterBackground), name: UIApplication.didEnterBackgroundNotification, object: nil)
        
    }
    //App enter in forground.
    @objc func applicationDidEnterBackground(_ notification: Notification) {
        timer?.invalidate()
        timer = nil
        videoPlayerView.player?.pause()
        toggleState = 1
        playPauseBtn.setImage(UIImage(named:"ic-play-video"),for:.normal)
    }
    @objc private func applicationWillEnterForeground() {
        timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateSlider), userInfo: nil, repeats: true)
        videoPlayerView.player?.play()
        toggleState = 2
        playPauseBtn.setImage(UIImage(named:"ic-pause"),for:.normal)
    }
    
    @objc func restartPlayerItem() {
        player?.seek(to: CMTime.zero)
        self.totalSecondsOfVideoSeen = 0.0
        AppUserDefaults.save(value: 0.0, forKey: .masterClassSeenTime)
        var user = UserModel.main
        user.isMasterClassCompleted = true
        UserModel.main = user
        let vc = CongratulationsVC.instantiate(fromAppStoryboard: .Congratulation)
        vc.viewModel = CongratulationViewModel(delegate: vc)
        self.navigationController?.pushViewController(vc, animated: true)
        WebServices.updateUser(parameters: [ApiKey.isMasterClassCompleted: true], loader: false, success: { [weak self] (json) in
            UserModel.main.isMasterClassCompleted = true
            AnalyticsManager.shared.trackEvent(name: "Master_Class_Watched", parameters: [
                "Userid": UserModel.main.uid,
            ])
            guard self != nil else { return }
        }) { (err, code) in
            CommonFunctions.showToastWithMessage(err.localizedDescription)
        }
    }
    
    // MARK: - IBActions
    //============================
    @IBAction func watchLaterBtnClick(_ sender: UIButton) {
        
        AnalyticsManager.shared.trackEvent(name: "Watched_Later", parameters: [
            "Userid": UserModel.main.uid,
        ])

        isSkip = true
        player?.pause()
        CommonFunctions.showToastWithMessage("Okay, no problem", icon: AppImages.icOkEmoticons, completion: nil)
        self.totalSecondsOfVideoSeen = 0.0
        AppUserDefaults.save(value: 0.0, forKey: .masterClassSeenTime)
        DispatchQueue.delay(2.0) {[weak self] in
            guard let self = self else {return}
            self.player?.seek(to: CMTime.zero)
            AppUserDefaults.save(value: 0.0, forKey: .masterClassSeenTime)
            FlowManager.makeMainTabRoot(with: nil)
        }
    }
    @IBAction func playPauseButton(sender: UIButton) {
        if toggleState == 1 {
            timer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(updateSlider), userInfo: nil, repeats: true)
            videoPlayerView.player?.play()
            toggleState = 2
            playPauseBtn.setImage(UIImage(named:"ic-pause"),for:.normal)
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(AVAudioSession.Category.playback, mode: AVAudioSession.Mode.default, options: .mixWithOthers)
                //For playing volume when phone is on silent
                try session.overrideOutputAudioPort(AVAudioSession.PortOverride.speaker)
                try session.setActive(true)
            } catch {
                printDebug(error.localizedDescription)
            }
        } else {
            timer?.invalidate()
            timer = nil
            videoPlayerView.player?.pause()
            toggleState = 1
            playPauseBtn.setImage(UIImage(named:"ic-play-video"),for:.normal)
        }
    }
    @IBAction func proceedTapped(_ sender: UIButton) {
        let vc = CongratulationsVC.instantiate(fromAppStoryboard: .Congratulation)
        vc.viewModel = CongratulationViewModel(delegate: vc)
        navigationController?.pushViewController(vc, animated: true)
    }
    func formatTime(seconds: Double) -> String {
        let result = timeDivider(seconds: seconds)
        let hoursString = "\(result.hours)"
        var minutesString = "\(result.minutes)"
        var secondsString = "\(result.seconds)"
        
        if minutesString.count == 1 {
            minutesString = "0\(result.minutes)"
        }
        if secondsString.count == 1 {
            secondsString = "0\(result.seconds)"
        }
        
        var time = "\(hoursString):"
        if result.hours >= 1 {
            time.append("\(minutesString):\(secondsString)")
        }
        else {
            time = "\(minutesString):\(secondsString)"
        }
        return time
    }
    func timeDivider(seconds: Double) -> (hours: Int, minutes: Int, seconds: Int) {
        guard !(seconds.isNaN || seconds.isInfinite) else {
            return (0,0,0)
        }
        let secs: Int = Int(seconds)
        let hours = secs / 3600
        let minutes = (secs % 3600) / 60
        let seconds = (secs % 3600) % 60
        return (hours, minutes, seconds)
    }
}
extension MasterClassVC{
    
}
