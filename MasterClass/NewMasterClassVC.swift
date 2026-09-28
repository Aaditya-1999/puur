//
//  NewMasterClassVC.swift
//  Puur
//
//  Created by Admin on 08/01/23.
//

import UIKit
import AVKit

//class NewMasterClassVC: BaseVC {
//    
//    //MARK:- IBOUTLETS
//    //==================
//    @IBOutlet weak var welcomeLabel: UILabel!
//    @IBOutlet weak var howtoPUURLable: UILabel!
//    @IBOutlet weak var videoView: UIView!
//    @IBOutlet weak var watchLaterLAbel: UILabel!
//    @IBOutlet weak var thumbnailURL: UIImageView!
//    
//    
//    //MARK:- PROPERTIES
//    //=================
//    private var playerViewController: AVPlayerViewController!
//    var videoUrl = URL(string:AppUserDefaults.value(forKey: .masterVideoURL).stringValue)
//    
//    //MARK:- VIEW CYCLE
//    //==================
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        let videoo =  (AppUserDefaults.value(forKey: .LocalmasterVideoURL).stringValue)
//        if videoo.isEmpty{
//            videoUrl =  URL(string:AppUserDefaults.value(forKey: .masterVideoURL).stringValue)
//        }else{
//            videoUrl = URL(string:AppUserDefaults.value(forKey: .LocalmasterVideoURL).stringValue)
//        }
//        thumbnailURL.isHidden = true
//        fontSetup()
//    }
//    
//    deinit {
//        NotificationCenter.default.removeObserver(self)
//    }
//    
//    
//    //MARK:- PRIVATE FUNCTIONS
//    //=======================
//    private func fontSetup(){
//        playerViewController = AVPlayerViewController()
//        playerViewController.delegate = self
////        callMasterClassApi()
//        videoSetup()
//        do {
//            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
//        }
//        catch {
//            printDebug("Setting category to AVAudioSessionCategoryPlayback failed.")
//        }
//        
//        welcomeLabel.font = AppFonts.BrandonText_Bold.withSize(13)
//        howtoPUURLable.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
//        watchLaterLAbel.font = AppFonts.BrandonText_Regular.withSize(16)
//    }
//    
//    private func videoSetup(){
//        if let videoURL = videoUrl {
//            let player = AVPlayer(url: videoURL)
//            playerViewController.player = player
//            printDebug(videoURL)
//        }
//        addChild(playerViewController)
//        videoView.addSubview(playerViewController.view)
//        playerViewController.view.frame = videoView.bounds
//        playerViewController.videoGravity = .resizeAspect
//        playerViewController.view.backgroundColor = .clear//AppColors.appBasicBG
//        playerViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
//        playerViewController.view.translatesAutoresizingMaskIntoConstraints = false
//        playerViewController.didMove(toParent: self)
//        playerViewController.allowsPictureInPicturePlayback = false
//        playerViewController.player?.play()
//        thumbnailURL.isHidden = true
//        NotificationCenter.default.addObserver(self, selector:#selector(self.playerDidFinishPlaying(note:)),name: NSNotification.Name.AVPlayerItemDidPlayToEndTime, object: playerViewController.player?.currentItem)
//        
//        }
//}
//
//
//
//
////MARK:- IBACTIONS
////================
//extension NewMasterClassVC{
//    @IBAction func watchLaterBtn(_ sender: UIButton) {
//        CommonFunctions.showToastWithMessage("Okay, no problem", icon: AppImages.icOkEmoticons, completion: nil)
//        AppUserDefaults.save(value: 0.0, forKey: .masterClassSeenTime)
//        DispatchQueue.delay(2.0) {[weak self] in
//            guard let self = self else {return}
//            AppUserDefaults.save(value: 0.0, forKey: .masterClassSeenTime)
//            FlowManager.makeMainTabRoot(with: nil)
//        }
//    }
//}
//
////MARK:- API DELEGATES
////====================
//extension NewMasterClassVC{
//    
//    private func callMasterClassApi() {
//        if !AppNetworking.isConnected() {
//            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
//            return
//        }
//        WebServices.getMasterClassVideo(params: [:],success: { [weak self] (json) in
//            guard let self  else { return }
//            printDebug(json)
//            videoUrl = URL(string:json[ApiKey.data][ApiKey.masterclassUrl].stringValue)
//            AppUserDefaults.save(value: json[ApiKey.data][ApiKey.puurMapUrl].stringValue, forKey: .puurMapurl)
////            videoSetup()
////            do {
////                try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
////            }
////            catch {
////                printDebug("Setting category to AVAudioSessionCategoryPlayback failed.")
////            }
//            
//        }, failure: { [weak self] (err, code) in
//            guard self != nil else { return }
//            CommonFunctions.showToastWithMessage(err.localizedDescription)
//        })
//    }
//    
//}
//
//
////MARK:- AVKIT DELEGATES
////====================
//extension NewMasterClassVC : AVPlayerViewControllerDelegate{
//    @objc func deviceRotated() {
//        if UIDevice.current.orientation.isLandscape {
//            enterFullscreen()
//        } else {
//            exitFullscreen()
//        }
//    }
//    
//    func enterFullscreen() {
//        playerViewController.view.removeFromSuperview()
//        playerViewController.willMove(toParent: nil)
//        addChild(playerViewController)
//        view.addSubview(playerViewController.view)
//        playerViewController.view.frame = view.bounds
//        playerViewController.didMove(toParent: self)
//    }
//    
//    func exitFullscreen() {
//        playerViewController.view.removeFromSuperview()
//        playerViewController.willMove(toParent: nil)
//        addChild(playerViewController)
//        videoView.addSubview(playerViewController.view)
//        playerViewController.view.frame = videoView.bounds
//        playerViewController.didMove(toParent: self)
//        
//    }
//    
//    @objc func playerDidFinishPlaying(note: NSNotification){
//        printDebug("Video Finished")
//        var user = UserModel.main
//        user.isMasterClassCompleted = true
//        UserModel.main = user
////        let vc = CongratulationsVC.instantiate(fromAppStoryboard: .Congratulation)
////        vc.viewModel = CongratulationViewModel(delegate: vc)
//                let vc = PuurIVideoPlayer.instantiate(fromAppStoryboard: .PuurI)
//                self.navigationController?.pushViewController(vc, animated: true)
//        WebServices.updateUser(parameters: [ApiKey.isMasterClassCompleted: true], loader: false, success: { [weak self] (json) in
//            UserModel.main.isMasterClassCompleted = true
//            guard self != nil else { return }
//        }) { (err, code) in
//            CommonFunctions.showToastWithMessage(err.localizedDescription)
//        }
//    }
//    
//}


// MARK: - NewMasterClassVC.swift
import UIKit
import AVKit
import AVFoundation

class NewMasterClassVC: BaseVC {
    
    // MARK: - IBOutlets
    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var howtoPUURLable: UILabel!
    @IBOutlet weak var videoView: UIView!
    @IBOutlet weak var watchLaterLAbel: UILabel!
    @IBOutlet weak var thumbnailURL: UIImageView!
    
    // MARK: - Properties
    private var playerViewController: AVPlayerViewController!
    private var player: AVPlayer?
    
    private var videoUrl: URL? {
        let localURL = AppUserDefaults.value(forKey: .LocalmasterVideoURL).stringValue
        let remoteURL = AppUserDefaults.value(forKey: .masterVideoURL).stringValue
        return URL(string: localURL.isEmpty ? remoteURL : localURL)
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        thumbnailURL.isHidden = true
        fontSetup()
        setupVideoPlayer()
        configureAudioSession()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        printDebug("⚠️ View will disappear - cleaning up")
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = true

    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    // MARK: - Setup
    private func fontSetup() {
        welcomeLabel.textColor = AppColors.rgb35_31_32
        welcomeLabel.font = AppFonts.SourceSansProBold.withSize(12)
        howtoPUURLable.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        watchLaterLAbel.font = AppFonts.SourceSansProRegular.withSize(16)
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
        } catch {
            printDebug("Setting category to playback failed: \(error)")
        }
    }

    private func setupVideoPlayer() {
        playerViewController = AVPlayerViewController()
        playerViewController.delegate = self

        // Same setup as original
        addChild(playerViewController)
        videoView.addSubview(playerViewController.view)
        playerViewController.view.frame = videoView.bounds
        playerViewController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        playerViewController.didMove(toParent: self)
        playerViewController.videoGravity = .resizeAspect
        playerViewController.view.backgroundColor = .clear
        playerViewController.allowsPictureInPicturePlayback = false

        // Reuse preloaded player if available
        if let cachedPlayer = VideoCache.shared.getPreloadedPlayer() {
            player = cachedPlayer
        } else if let url = videoUrl {
            player = AVPlayer(url: url)
        }

        playerViewController.player = player
        thumbnailURL.isHidden = true

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(playerDidFinishPlaying),
            name: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem
        )

        player?.play()
    }

    // MARK: - Playback End
    @objc private func playerDidFinishPlaying() {
        printDebug("Video Finished")
        VideoCache.shared.clear()
        var user = UserModel.main
        user.isMasterClassCompleted = true
        UserModel.main = user

        let vc = PuurIVideoPlayer.instantiate(fromAppStoryboard: .PuurI)
        navigationController?.pushViewController(vc, animated: true)

        WebServices.updateUser(
            parameters: [ApiKey.isMasterClassCompleted: true],
            loader: false,
            success: { _ in UserModel.main.isMasterClassCompleted = true },
            failure: { err, _ in CommonFunctions.showToastWithMessage(err.localizedDescription) }
        )
    }
}

// MARK: - Actions
extension NewMasterClassVC {
    @IBAction func watchLaterBtn(_ sender: UIButton) {
        CommonFunctions.showToastWithMessage("Okay, no problem", icon: AppImages.icOkEmoticons, completion: nil)
        AppUserDefaults.save(value: 0.0, forKey: .masterClassSeenTime)
        DispatchQueue.delay(2.0) { [weak self] in
            AppUserDefaults.save(value: 0.0, forKey: .masterClassSeenTime)
            FlowManager.makeMainTabRoot(with: nil)
            self?.player?.pause()
        }
    }
}

// MARK: - AVKit Delegate
extension NewMasterClassVC: AVPlayerViewControllerDelegate {
    @objc func deviceRotated() {
        if UIDevice.current.orientation.isLandscape {
            enterFullscreen()
        } else {
            exitFullscreen()
        }
    }

    func enterFullscreen() {
        playerViewController.view.removeFromSuperview()
        playerViewController.willMove(toParent: nil)
        addChild(playerViewController)
        view.addSubview(playerViewController.view)
        playerViewController.view.frame = view.bounds
        playerViewController.didMove(toParent: self)
    }

    func exitFullscreen() {
        playerViewController.view.removeFromSuperview()
        playerViewController.willMove(toParent: nil)
        addChild(playerViewController)
        videoView.addSubview(playerViewController.view)
        playerViewController.view.frame = videoView.bounds
        playerViewController.didMove(toParent: self)
    }
}
