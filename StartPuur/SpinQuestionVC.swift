//
//  SpinQuestionVC.swift
//  Puur
//
//  Created by Admin on 30/03/23.
//

import UIKit
import AgoraRtcKit

protocol SpinnerDelegate :AnyObject{
    func selectedValue(value:String)
    func playMusic()
}

class SpinQuestionVC: BaseVC {
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var selectionIndiator: UIView!
    @IBOutlet weak var myPicker: UIPickerView!
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var rightTriangle: UIView!
    @IBOutlet weak var leftTriangle: UIView!
    @IBOutlet weak var winnerImage: UIImageView!
    @IBOutlet weak var goldenSurpriseImage: UIImageView!
    
    @IBAction func closeBtn(_ sender: UIButton) {
        self.pop()
    }
    
    //MARK:- PROPERTIES
    //=================
    var questionTimer = Timer()
    var pickerSelValue = 0
    var puurID=""
    private var spinTime = 0.0
    weak var delegate:SpinnerDelegate?
    private let pickerViewRows = 10000
    var puurData : PUURModel = PUURModel()
    var isForSharer=false
    var sharerValue=""
    var agoraKit = AgoraRtcEngineKit()
    var EFFECT_ID = Int32()
    var isReceiver=false
    private var sparkleImage = UIImage()
    var isPuurAI = false
    
    //MARK:- VIEW LIFE CYCLE
    //======================
    override func viewDidLoad() {
        super.viewDidLoad()
        initailSetUp()
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        endTimer()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
    }
    
    
    //MARK:- PRIVATE FUNCTIONS
    //=======================
    private func initailSetUp(){
        if isPuurAI{
            agoraSetup()
        }
        sparkleImage = createSparkleImage() ?? UIImage()
        goldenSurpriseImage.isHidden = true
        spinnerSetup()
        winnerImage.isHidden = true
        let imagee = "https://s3.us-east-1.amazonaws.com/puur-prod/1683294946_IMG_0007.GIF"
        self.winnerImage.setImage_kf(imageString: imagee , placeHolderImage: nil)
    }
    
    private func agoraSetup(){
        let config = AgoraRtcEngineConfig()
        config.appId = AppConstants.AgoraAppId
        agoraKit = AgoraRtcEngineKit.sharedEngine(with: config, delegate: self)
    }
    
    private func spinnerSetup(){
        backgroundViewShadow()
        selectionIndiator.backgroundColor = .clear
        myPicker.delegate = self
        myPicker.dataSource = self
        
        myPicker.selectRow((puurData.emotions.count-3), inComponent: 0, animated: true)
        activateTimer()
    }
    
    private func activateTimer(timer:Double=0.08,Play:Bool=false){
        questionTimer = Timer.scheduledTimer(timeInterval: timer, target: self, selector: #selector(movePicker), userInfo: nil, repeats: true)
        if !Play{
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.playSpinningMusic()
            }
        }
    }
    
    private func endTimer() {
        questionTimer.invalidate()
    }
    
    private func backgroundViewShadow() {
        backgroundView.layer.cornerRadius = 5.0;
        backgroundView.layer.masksToBounds = false
        backgroundView.layer.shadowOffset = CGSize.init(width: 0, height: 3)
        backgroundView.layer.shadowColor = UIColor.gray.cgColor
        backgroundView.layer.shadowRadius = 3
        backgroundView.layer.shadowOpacity = 0.4
    }
    
    private func valueForRow(row: Int) -> String {
        let index = puurData.emotions[row % puurData.emotions.count]
        return index
    }
}

//MARK:- IBACTIONS
//=================
extension SpinQuestionVC {
    
}


//MARK:- PICKERVIEW DELEGATE DATASOURCE
//=====================================
extension SpinQuestionVC:UIPickerViewDataSource,UIPickerViewDelegate {
    func numberOfComponentsInPickerView(pickerView: UIPickerView) -> Int {
        return 1
    }
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        pickerViewRows
    }
    
    //MARK: Delegates
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return  puurData.emotions[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        DispatchQueue.main.async {
            pickerView.reloadAllComponents()
        }
    }
    
    
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        
        let newTitleData = "\(valueForRow(row: row))"
        let titleData = removeLeadingNumbers(from: newTitleData)
        printDebug(titleData)
        // Increase the height of the container for better image display
        
        if #available(iOS 14.0, *) {
            let height: CGFloat = 0.5
            for subview in pickerView.subviews {
                if subview.frame.size.height < 60 {
                    if subview.subviews.isEmpty {
                        let topLineView = UIView(frame: CGRect(x: 0, y: 0, width: subview.frame.size.width, height: height))
                        topLineView.backgroundColor = .clear
                        subview.addSubview(topLineView)
                        let bottomLineView = UIView(frame: CGRect(x: 0, y: subview.frame.size.height - height, width: subview.frame.size.width, height: height))
                        bottomLineView.backgroundColor = .clear
                        subview.addSubview(bottomLineView)
                    }
                }
                subview.backgroundColor = .clear
            }
        }
        let containerView = UIView(frame: CGRect(x: 0, y: 0, width: pickerView.frame.width, height: 150))
        containerView.backgroundColor = .clear
        let value = titleData
        //printDebug("valueee-\(value)")
        if value.lowercased() == "surprise" {
            // Add a larger surprise image
            let imageView = UIImageView(image: UIImage(named: "surprise_icon")) // Use the correct image name
            imageView.contentMode = .scaleAspectFit
            imageView.translatesAutoresizingMaskIntoConstraints = false
            containerView.addSubview(imageView)
            imageView.backgroundColor = .clear
            containerView.backgroundColor = .clear
            NSLayoutConstraint.activate([
                imageView.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                imageView.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
                imageView.widthAnchor.constraint(equalToConstant: 280),  // Increased size
                imageView.heightAnchor.constraint(equalToConstant: 280)  // Increased size
            ])
        } else {
            // Show normal text for other values
            let label = UILabel()
            label.textAlignment = .center
            label.font = AppFonts.SourceSansProBold.withSize(36)
            label.translatesAutoresizingMaskIntoConstraints = false
            label.text = titleData.lowercased()
            label.textColor = .black
            label.backgroundColor = .clear
            label.translatesAutoresizingMaskIntoConstraints = false
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.5
            label.numberOfLines = 1
            
            containerView.addSubview(label)
            
            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: containerView.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: containerView.centerYAnchor),
                label.widthAnchor.constraint(lessThanOrEqualTo: containerView.widthAnchor, multiplier: 0.7) // Prevents overflow
            ])
            
        }
        
        // Ensure the selection highlight appears
        pickerView.subviews[0].subviews[0].subviews[2].backgroundColor = AppColors.pickerSelection
        return containerView
    }
    
    func pickerView(_ pickerView: UIPickerView, rowHeightForComponent component: Int) -> CGFloat {
        return 80
    }
    
    func pickerView(_ pickerView: UIPickerView, widthForComponent component: Int) -> CGFloat {
        return (self.view.frame.width - 140)
    }
    
    func addSparkle(to containerView: UIView, around label: UILabel) {
        let starImage = sparkleImage
        
        let star1 = createStarImageView(image: starImage)
        let star2 = createStarImageView(image: starImage)
        let star3 = createStarImageView(image: starImage)
        
        containerView.addSubview(star1)
        containerView.addSubview(star2)
        containerView.addSubview(star3)
        
        NSLayoutConstraint.activate([
            // Star 1 (Bottom Left of 'S')
            star1.widthAnchor.constraint(equalToConstant: 20),
            star1.heightAnchor.constraint(equalToConstant: 20),
            star1.trailingAnchor.constraint(equalTo: label.leadingAnchor, constant: 8),
            star1.centerYAnchor.constraint(equalTo: label.centerYAnchor, constant: 8),
            
            // Star 2 (Above Center 'P')
            star2.widthAnchor.constraint(equalToConstant: 20),
            star2.heightAnchor.constraint(equalToConstant: 20),
            star2.centerXAnchor.constraint(equalTo: label.centerXAnchor,constant: -2),
            star2.bottomAnchor.constraint(equalTo: label.topAnchor, constant: 22),
            
            // Star 3 (Top Right of '!')
            star3.widthAnchor.constraint(equalToConstant: 20),
            star3.heightAnchor.constraint(equalToConstant: 20),
            star3.leadingAnchor.constraint(equalTo: label.trailingAnchor, constant: -8),
            star3.bottomAnchor.constraint(equalTo: label.topAnchor, constant: 15)
        ])
    }
    
    func getVideoURL(for emotion: String) -> String? {
        let isSurprise = emotion.uppercased().contains("SURPRISE")
        
        if isSurprise {
            // Extract leading number from the string
            let numberString = emotion.prefix { $0.isNumber }
            
            if let index = Int(numberString) {
                if let url = AppConstants.surpriseVideoLinks[index] {
                    printDebug(url)
                    return "Q\(index + 1)"//url
                } else {
                    printDebug("No video URL found in surpriseVideoLinks for index \(index)")
                    return nil
                }
            } else {
                printDebug("Failed to extract index from surprise emotion '\(emotion)'")
                return nil
            }
        } else {
            // Match emotion case-insensitively in pickerData
            guard let index = AppConstants.pickerData.firstIndex(where: { $0.lowercased() == emotion.lowercased() }) else {
                printDebug("Emotion '\(emotion)' not found in pickerData.")
                return nil
            }
            
            if let url = AppConstants.emotionVideos[index] {
                printDebug(url)
                return "\(index + 1)"//url
            } else {
                printDebug("No video URL found in emotionVideos for index \(index)")
                return nil
            }
        }
    }
    
    
    
}

//MARK:- Move Pickers
//===================
extension SpinQuestionVC{
    @objc func movePicker()  {
        self.spinTime += 0.1
        pickerSelValue += 1
        printDebug(spinTime)
        
        myPicker.selectRow((puurData.emotions.count)-pickerSelValue, inComponent: 0, animated: true)
        if (self.spinTime > 3 && self.spinTime <= 3.3) {
            endTimer()
            activateTimer(timer: 0.15,Play: true)
        }else if (self.spinTime > 3.3 && self.spinTime <= 3.6){
            endTimer()
            activateTimer(timer: 0.2,Play: true)
        }else if (self.spinTime > 3.6 && self.spinTime <= 3.8){
            endTimer()
            activateTimer(timer: 0.25,Play: true)
        }else if (self.spinTime > 3.9 && self.spinTime <= 4.0){
            endTimer()
            activateTimer(timer: 0.26,Play: true)
        }else if (self.spinTime > 4.0) {
            questionTimer.invalidate()
            myPicker.selectRow((puurData.emotions.count)-pickerSelValue, inComponent: 0, animated: true)
            printDebug((puurData.emotions.count)-pickerSelValue)
            
            let value = puurData.emotions[myPicker.selectedRow(inComponent: 0)].lowercased()
            printDebug("==>\(value)")
            let videoURL =  getVideoURL(for: value)
            let final = CommonFunctions.removeLeadingNumbers(from: value)
            if final.lowercased() == "surprise"{
                goldenSurpriseImage.isHidden = true
                goldenSurpriseImage.image = AppImages.goldenSurprise
            }
            agoraKit.stopEffect(EFFECT_ID)
            agoraKit.stopAllEffects()
            playSpinningDingMusic()
            let imagee = "https://s3.us-east-1.amazonaws.com/puur-prod/1683294946_IMG_0007.GIF"
            self.winnerImage.setImage_kf(imageString: imagee , placeHolderImage: nil)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                    self.winnerImage.isHidden = false
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                        self.winnerImage.isHidden = true
                        self.agoraKit.stopEffect(self.EFFECT_ID)
                        self.agoraKit.stopAllEffects()
                        if !self.isPuurAI{
                            let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                            let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                            if !self.isReceiver{
                                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"-3","spinnerValue":value.lowercased(),"opponentId" :opponentId])
                                SocketIOManager.shared.emitCallState(params: [ApiKey.state : -3,"opponentId" :opponentId, "spinnerValue":value.lowercased()]) { status in
                                }
                            }
                        }
                        if self.isReceiver{
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                if self.isPuurAI{
                                    self.delegate?.selectedValue(value: videoURL ?? "")
                                }else{
                                    self.delegate?.selectedValue(value: value.lowercased())
                                }
                            }
                        }else{
                            if self.isPuurAI{
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                                    self.delegate?.selectedValue(value: videoURL ?? "")
                                }
                            }else{
                                self.delegate?.selectedValue(value: value.lowercased())
                            }
                        }
                        if self.isReceiver{
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
                                self.agoraKit.stopEffect(self.EFFECT_ID)
                                self.agoraKit.stopAllEffects()
                                self.delegate?.playMusic()
                                self.dismiss(animated: true)
                                
                            }
                            
                        }else{
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                                self.agoraKit.stopEffect(self.EFFECT_ID)
                                self.agoraKit.stopAllEffects()
                                self.delegate?.playMusic()
                                self.dismiss(animated: true)
                                
                            }
                        }
                    }
                }
            }
        }
    }
}



extension SpinQuestionVC{
    func playSpinningMusic(){
        let path = NSURL(fileURLWithPath: Bundle.main.path(forResource: "newSpin", ofType: "wav")!)
        let filePath:String = path.path ?? ""
        agoraKit.playEffect(EFFECT_ID, filePath: filePath,
                            loopCount: 0,
                            pitch: Double(AppConstants.pitch), pan: Double(AppConstants.pan),
                            gain: AppConstants.gain, publish: AppConstants.publish, startPos: Int32(AppConstants.startPos))
        agoraKit.setEffectsVolume(30)
        agoraKit.setVolumeOfEffect(EFFECT_ID, withVolume: Int32(30))
        agoraKit.adjustPlaybackSignalVolume(30)
        agoraKit.adjustUserPlaybackSignalVolume(UInt(EFFECT_ID), volume: 30)
    }
    
    func playSpinningDingMusic(){
        let path = NSURL(fileURLWithPath: Bundle.main.path(forResource: "SpinDing", ofType: "wav")!)
        let filePath:String = path.path ?? ""
        agoraKit.playEffect(EFFECT_ID, filePath: filePath,
                            loopCount: 0,
                            pitch: Double(AppConstants.pitch),
                            pan: Double(AppConstants.pan),
                            gain: AppConstants.gain, publish: AppConstants.publish, startPos: Int32(AppConstants.startPos))
        agoraKit.setEffectsVolume(20)
        agoraKit.setVolumeOfEffect(EFFECT_ID, withVolume: Int32(20))
        agoraKit.adjustPlaybackSignalVolume(20)
        agoraKit.adjustUserPlaybackSignalVolume(UInt(EFFECT_ID), volume: 20)
    }
    
    
    
    //REMOVE INT VALUE From SURPRISE
    func removeLeadingNumbers(from input: String) -> String {
        let pattern = #"^\d+"#
        if let range = input.range(of: pattern, options: .regularExpression) {
            return String(input[range.upperBound...])
        }
        return input
    }
}


extension SpinQuestionVC {
    // Function to create a UIImageView for a glowing star
    func createStarImageView(image: UIImage?) -> UIImageView {
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        return imageView
    }
    
    func goldColor() -> UIColor {
        return UIColor(red: 212/255, green: 175/255, blue: 55/255, alpha: 1.0)
    }
    
    func createSparkleImage() -> UIImage? {
        let label = UILabel()
        label.text = "✨"
        label.font = UIFont.systemFont(ofSize: 30)
        label.sizeToFit()
        UIGraphicsBeginImageContextWithOptions(label.bounds.size, false, 0.0)
        defer { UIGraphicsEndImageContext() }
        if let context = UIGraphicsGetCurrentContext() {
            label.layer.render(in: context)
            return UIGraphicsGetImageFromCurrentImageContext()
        }
        return nil
    }
}

extension SpinQuestionVC: AgoraRtcEngineDelegate{}
