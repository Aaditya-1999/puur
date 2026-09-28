//
import AVFoundation
import AVKit
import MediaPlayer
import BSImagePicker


class PuurCallAudio:NSObject {
    
    static let sharedHelper = PuurCallAudio()
    
    
    var audioPlayer: AVAudioPlayer?
    private var thirdAudioPlayer: AVAudioPlayer?
    private var secondAudioPlayer:AVAudioPlayer?
    private var fourthAudioPlayer: AVAudioPlayer?
    private var ringtoneAudioPlayer: AVAudioPlayer?
    private let routePicker : AVRoutePickerView = AVRoutePickerView()
    let audioSession = AVAudioSession.sharedInstance()
    private var topWindow:UIViewController? = {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        return (appDelegate.window?.topMostController())
    }()
    
    var isMicDisabled:Bool = false
    var isBackgroundMusicPlaying = false
    
    func configureAudio(){
        //manageAudioConfiguration()
    }
    
    private func manageAudioConfiguration(){
        do{
            try audioSession.setCategory(AVAudioSession.Category.playAndRecord, options: AVAudioSession.CategoryOptions.defaultToSpeaker)
            try audioSession.overrideOutputAudioPort(.speaker)
            if let BLinput = audioSession.availableInputs?.filter({$0.portType == .bluetoothHFP}).first{
                try audioSession.setPreferredInput(BLinput)
            }else{
                try audioSession.overrideOutputAudioPort(.speaker)
                printDebug("bydefautSpekaerrr")
            }
            try audioSession.setActive(true)
        }catch let err{
            printDebug(err.localizedDescription)
        }
    }
    
    func changeAudioRoute(){
        routePicker.present()
    }
    
    func stopDingSound() {
        let aSound = NSURL(fileURLWithPath: Bundle.main.path(forResource: "DingBowl", ofType: "mp3")!)
        do {
            secondAudioPlayer = try AVAudioPlayer(contentsOf:aSound as URL)
            secondAudioPlayer!.stop()
            
        }
        catch {
            print("Cannot play the file")
        }
    }
    
    func playDingSound(stopMusic:Bool = true,isForSharer:Bool=false){
        let session = audioSession
        do{
            if self.secondAudioPlayer == nil{
                printDebug(">>>>> secondAudioPlayer is nil")
                self.secondAudioPlayer = AVAudioPlayer()
            }
            if let path = Bundle.main.path(forResource: "DingBowl", ofType: "mp3") {
                let filePath = NSURL(fileURLWithPath:path)
                secondAudioPlayer = try! AVAudioPlayer.init(contentsOf: filePath as URL)
                secondAudioPlayer?.numberOfLoops = 0 //logic for infinite loop
                secondAudioPlayer?.prepareToPlay()
                if let BLinput = session.availableInputs?.filter({$0.portType == .bluetoothHFP || $0.portType == .bluetoothLE || $0.portType == .bluetoothA2DP || $0.portType == .headphones}).first{
                    printDebug(BLinput)
                    secondAudioPlayer?.volume = 0.3
                }else{
                    secondAudioPlayer?.volume = 0.3 //1
                }
                secondAudioPlayer?.play()
            }
//            do {
//                try audioSession.setCategory(.playback, mode: .default, options: .mixWithOthers)
//                //Causes audio from other sessions to be ducked (reduced in volume) while audio from this session plays
//                try audioSession.setActive(true)
//            } catch let error as NSError {
//                print(error.localizedDescription)
//                return
//            }
            
            printDebug(">>>>> success to dingPlay to switch roles.")
        }
    }
    
    func stopSwitchDingSound() {
        let aSound = NSURL(fileURLWithPath: Bundle.main.path(forResource: "DingBowl", ofType: "mp3")!)
        do {
            secondAudioPlayer = try AVAudioPlayer(contentsOf:aSound as URL)
            secondAudioPlayer!.stop()
            
        }
        catch {
            printDebug("Cannot play the file")
        }
    }
    
    
    func playRingTone(){
        do{//
            let filePath = NSURL(fileURLWithPath: Bundle.main.path(forResource: "basic_caller_tune", ofType: "mp3")!)
            audioPlayer = try AVAudioPlayer(contentsOf: filePath as URL)
            audioPlayer?.numberOfLoops = -1
            audioPlayer?.play()
        }catch let err{
            printDebug(err.localizedDescription)
        }
        do {
            try audioSession.setCategory(.playback, mode: .default, options: .mixWithOthers)
            //Causes audio from other sessions to be ducked (reduced in volume) while audio from this session plays
            try audioSession.setActive(true)
        } catch let error as NSError {
            print(error.localizedDescription)
            return
        }
    }
    
    func stopRingTone() {
        let aSound = NSURL(fileURLWithPath: Bundle.main.path(forResource: "basic_caller_tune", ofType: "mp3")!)
        do {
            audioPlayer = try AVAudioPlayer(contentsOf:aSound as URL)
            audioPlayer!.stop()
            
        }
        catch {
            printDebug("Cannot play the file")
        }
    }
    
    
    
    func playspinnSound(){
        let session = audioSession
        do{//
            let filePath = NSURL(fileURLWithPath: Bundle.main.path(forResource: "newSpin", ofType: "wav")!)
            thirdAudioPlayer = try AVAudioPlayer(contentsOf: filePath as URL)
            thirdAudioPlayer?.numberOfLoops = 0
            if let BLinput = session.availableInputs?.filter({$0.portType == .bluetoothHFP || $0.portType == .bluetoothLE || $0.portType == .bluetoothA2DP || $0.portType == .headphones}).first{
                thirdAudioPlayer?.volume = 0.6
            }else{
                thirdAudioPlayer?.volume = 1
            }
            thirdAudioPlayer?.play()
        }catch let err{
            printDebug(err.localizedDescription)
        }
        do {
            try audioSession.setCategory(.playback, mode: .default, options: .duckOthers)
            //Causes audio from other sessions to be ducked (reduced in volume) while audio from this session plays
            try audioSession.setActive(true)
        } catch let error as NSError {
            print(error.localizedDescription)
            return
        }
    }
    
    func clearLastAirPlayRoute() {
        do {
            let session = audioSession
            
            // Store the current category and mode
            let currentCategory = session.category
            let currentMode = session.mode
            
            // Set the category to playback and options to allowAirPlay
            try session.setCategory(.playback, options: .allowAirPlay)
            try session.setActive(true)
            
            // Set the desired category and mode
            try session.setCategory(currentCategory, mode: currentMode)
            
            // Activate the audio session again
            try session.setActive(true)
        } catch {
            print("Error clearing last AirPlay route: \(error)")
        }
    }
    
    func playspinnDingSound(){
        let session = audioSession
        do{
            let filePath = NSURL(fileURLWithPath: Bundle.main.path(forResource: "SpinDing", ofType: "wav")!)
            fourthAudioPlayer = try AVAudioPlayer(contentsOf: filePath as URL)
            fourthAudioPlayer?.numberOfLoops = 0
            if let BLinput = session.availableInputs?.filter({$0.portType == .bluetoothHFP || $0.portType == .bluetoothLE || $0.portType == .bluetoothA2DP || $0.portType == .headphones}).first{
                fourthAudioPlayer?.volume = 0.6
            }else{
                fourthAudioPlayer?.volume = 1
            }
            fourthAudioPlayer?.play()
        }catch let err{
            printDebug(err.localizedDescription)
        }
        
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, options: .duckOthers)
            //Causes audio from other sessions to be ducked (reduced in volume) while audio from this session plays
            try audioSession.setActive(true)
        } catch let error as NSError {
            print(error.localizedDescription)
            return
        }
    }
    
    func stopSpinnerding() {
        let aSound = NSURL(fileURLWithPath: Bundle.main.path(forResource: "SpinDing", ofType: "wav")!)
        do {
            fourthAudioPlayer = try AVAudioPlayer(contentsOf:aSound as URL)
            fourthAudioPlayer!.stop()
            
        }
        catch {
            print("Cannot play the file")
        }
    }
    
    func stopBackgroundMusic() {
        audioPlayer?.stop()
    }
    
    func stopAllAudioSession(){
        self.stopBackgroundMusic()
        do{
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        }catch let err{
            printDebug(err.localizedDescription)
        }
    }
}

extension PuurCallAudio:AVRoutePickerViewDelegate{
    func routePickerViewWillBeginPresentingRoutes(_ routePickerView: AVRoutePickerView){
        
    }
    func routePickerViewDidEndPresentingRoutes(_ routePickerView: AVRoutePickerView){
        
    }
}

fileprivate extension AVRoutePickerView {
    func present() {
        let routePickerButton = subviews.first(where: { $0 is UIButton }) as? UIButton
        routePickerButton?.sendActions(for: .touchUpInside)
    }
}


class PuurOutBoundRinger:NSObject {
    static let sharedHelper = PuurOutBoundRinger()
    var isSpeakerEnabled = false
    private var audioPlayer: AVAudioPlayer?
    private let audioSession = AVAudioSession.sharedInstance()
    
    func playRingtoneThroughOutput(speakerEnabled: Bool = true) {
        try? audioSession.setCategory(.playAndRecord, mode: .default, options: [])
        try? audioSession.setActive(true)
        
        
        let ringtoneURL = Bundle.main.url(forResource: "basic_caller_tune", withExtension: "mp3") // Replace "your_ringtone" with the actual name of your ringtone file
        guard let url = ringtoneURL else { return }
        
        do {
            // Configure audio session to play through speaker if enabled
            if speakerEnabled {
                try audioSession.overrideOutputAudioPort(.speaker)
            } else {
                try audioSession.overrideOutputAudioPort(.none)
            }
            
            // Initialize audio player
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.numberOfLoops = -1 // Play ringtone indefinitely
            audioPlayer?.play()
        } catch {
            print("Error playing ringtone: \(error.localizedDescription)")
        }
    }
    
    func stopOutBoundTone() {
        let aSound = NSURL(fileURLWithPath: Bundle.main.path(forResource: "basic_caller_tune", ofType: "mp3")!)
        do {
            audioPlayer = try AVAudioPlayer(contentsOf:aSound as URL)
            audioPlayer!.stop()
            
        }
        catch {
            printDebug("Cannot play the file")
        }
    }
}

/*
 
 
   func startPlayRing() {
       let path = Bundle.main.path(forResource: "ring", ofType: "mp3")
       let url = URL.init(fileURLWithPath: path!)
       AudioServicesCreateSystemSoundID(url as CFURL, &soundId)
       
       AudioServicesAddSystemSoundCompletion(soundId,
                                             CFRunLoopGetMain(),
                                             nil, { (soundId, context) in
                                               AudioServicesPlaySystemSound(soundId)
       }, nil)
       
       AudioServicesPlaySystemSound(soundId)
   }
   
   func stopPlayRing() {
       AudioServicesDisposeSystemSoundID(soundId)
       AudioServicesRemoveSystemSoundCompletion(soundId)
   }
 
 */
