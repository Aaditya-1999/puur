//
//  GetReadyToCallVC.swift
//  Puur
//
//  Created by Admin on 20/11/20.
//

import UIKit
import AVFoundation

struct User {
    let name: String
    let jwt: String
    let callPartnerName: String
}

class GetReadyToCallVC: BaseVC {
    
    //MARK:- IBOutlets
    //==================
    
    @IBOutlet weak var mainScrollView: UIScrollView!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var profileImageOfCaller: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var callLabel: UILabel!
    @IBOutlet weak var callBtn: UIButton!
    @IBOutlet weak var stackviewBottom: NSLayoutConstraint!
    @IBOutlet weak var callImg: UIImageView!
    
    @IBOutlet weak var subLabel: UILabel!
    @IBOutlet weak var getreadyToCallLabel: UILabel!
    //MARK:- Properties
    //==================
    var puurData : PUURModel = PUURModel()
    var timer: Timer?
    var noPalTimer: Timer?
    var isFromCalendar = false
    var isFromChat = false
    var isCallTapped=true
    var isPushedFromCommunityGuideline: Bool = false
    var newEmotions = [""]

    
    //MARK:- View Life Cycle methods
    //================================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        startNoPalTimer()
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        noPalTimer?.invalidate()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        scrollToBottom()
    }
    
    
    private func scrollToBottom(){
        let diff = mainScrollView.contentSize.height - self.view.bounds.height
        if diff > 25 {
            let bottomOffset = CGPoint(x: 0, y: mainScrollView.contentSize.height - mainScrollView.bounds.size.height)
            mainScrollView.setContentOffset(bottomOffset, animated: true)
        }
    }
    
    private func startNoPalTimer(){
        if let starttime = puurData.startTime {
            self.noPalTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
                let difference = starttime.timeIntervalSince1970 - Date().timeIntervalSince1970
                let hourminsec = CommonFunctions.secondsToHoursMinutesSeconds(seconds: Int(difference))
                if self.isFromCalendar{
                }else{
                    if hourminsec.1 <= -5 {
                        self.noPalTimer?.invalidate()
                        self.noPalTimer = nil
                    }
                }
            }
        }
    }
    
    //MARK:- IBAction
    
    @IBAction func backBtnTapped(_ sender: UIButton) {
        if isPushedFromCommunityGuideline {
            AppDelegate.shared.makeRootToTabBarVC()
        } else {
            self.pop()
        }
    }
    
    @IBAction func callTapped(_ sender: UIButton) {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .undetermined:
            askMicrophoneAuthorization()
        case .denied:
            let alert = UIAlertController(title: "Alert", message: "Please allow microphone usage from settings", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Open settings", style: .default, handler: { action in
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
            }))
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            present(alert, animated: true, completion: nil)
        case .granted:
//            self.AlramPopup()
            let anyOtherCall = AppUserDefaults.value(forKey: .newCallreceived).boolValue
            if isCallTapped{
                if puurData.isPuurISession && !anyOtherCall{
                    let vc = PuurICallingVC.instantiate(fromAppStoryboard: .PuurI)
                    vc.hidesBottomBarWhenPushed = true
                    self.navigationController?.pushViewController(vc, animated: true)
                }
                else{
                    self.tapOnCall()
                }
            }
        @unknown default:
            break
        }
        
    }
    private func askMicrophoneAuthorization () {
        
        AVAudioSession.sharedInstance().requestRecordPermission { (granted:Bool) in
            NSLog("Allow microphone use. Response: %d", granted)
            if granted {
                self.tapOnCall()
//                self.AlramPopup()
            } else {
                    DispatchQueue.main.async { [weak self] in
                        guard self != nil else { return }
                        CommonFunctions.showToastWithMessage("Please allow microphone usage.")
                        
                    }
                }
        }
    }
    private func moveToCall() {
    }
    private func AlramPopup(){
        if !UserModel.main.isAlarmPopUp{
            CommonFunctions.showAlarmAlert("Please Turn Off Alarm" ,LocalizedString.AlarmBody.localized, onVC: self) { Bool in
                self.tapOnCall()
                WebServices.updateUser(parameters: ["isAlarmPopUp":true], loader: false) { json in
                } failure: { error, code in
                    printDebug("\(code)\(error)")
                }
            } yesBtnTapped: { Bool in
                self.tapOnCall()
            }
        }else{
            self.tapOnCall()
        }
    }
    
    private func tapOnCall(){
        let to =  UserModel.main.uid == puurData.to ? puurData.from : puurData.to
        let from =  UserModel.main.uid == puurData.from ? puurData.from : puurData.to
        //        let isOngoing = AppUserDefaults.value(forKey: .isOngoingCallCame).boolValue
        //        if !isOngoing{
        self.paramsforAgora(to: to, puurId: puurData.puurId, startTime: puurData.startTime ?? Date(), from: from)
        //        }
        
    }
    
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        let _ = super.gestureRecognizerShouldBegin(gestureRecognizer)
        return false
    }
}

//MARK:- Private Functions
//===========================
extension GetReadyToCallVC {
    private func initialSetup() {
//        var emtion = insertSurprise(in: AppConstants.pickerData)
        let emtion = CommonFunctions.shuffleAndAddElements()
        setupImagesAndViews()
        setupFonts()
        setupColors()
        setupText()
        newEmotions = emtion
        self.timerLabel.text = ""
        self.callBtn.isEnabled = false
        self.callImg.image = UIImage(named: "ic_disablecall")
        printDebug("puurData \(puurData)")
        
        if isFromChat && puurData.startTime == nil{
            self.callBtn.isEnabled = true
            self.callImg.image = UIImage(named: "ic_call_gr")
            self.timerLabel.text =  "Start your PUUR now"
        }else{
            if let starttime = puurData.startTime {
                self.timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { timer in
                    let difference = starttime.timeIntervalSince1970 - Date().timeIntervalSince1970
                    if difference <= 0 {
                        timer.invalidate()
                        self.callBtn.isEnabled = true
                        self.callImg.image = UIImage(named: "ic_call_gr")
                        self.timerLabel.text =  "Start your PUUR now"
                    } else {
                        let hourminsec = CommonFunctions.secondsToHoursMinutesSeconds(seconds: Int(difference))
                        self.callBtn.isEnabled = hourminsec.1 < 1
                        if hourminsec.1 < 1 {
                            self.callImg.image = UIImage(named: "ic_call_gr")
                        } else {
                            self.callImg.image = UIImage(named: "ic_disablecall")
                        }
                        let time = String(format: "%02d:%02d", hourminsec.1, hourminsec.2)
                        self.timerLabel.text =  "PUUR starts in \(time)"
                    }
                }
            }
        }
    }
    private func setupFonts() {
        nameLabel.font = AppFonts.SourceSansProBold.withSize(15)
        timerLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        
        callLabel.font = AppFonts.SourceSansProSemiBold.withSize(15)
        getreadyToCallLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        subLabel.font = AppFonts.SourceSansProRegular.withSize(17)
        
        timerLabel.font = AppFonts.SourceSansProRegular.withSize(17)

        
    }
    
    private func setupImagesAndViews() {
        let imgStr = self.puurData.to == UserModel.main.uid ? self.puurData.userProfilePicture : self.puurData.palProfilePicture
        profileImageOfCaller.setImage_kf(imageString: imgStr, placeHolderImage: #imageLiteral(resourceName: "ic-placeholder"))
        profileImageOfCaller.cornerRadius = profileImageOfCaller.height / 2
        outerView.cornerRadius = 13
    }
    
    private func setupColors() {
        nameLabel.textColor = AppColors.rgb35_31_32
        timerLabel.textColor = AppColors.whiteLoaderBkgroundColor
        callLabel.textColor = AppColors.rgb35_31_32
    }
    
    private func setupText() {
        callLabel.text = LocalizedString.call.localized
        nameLabel.text = self.puurData.to == UserModel.main.uid ? self.puurData.userName : self.puurData.palName
    }
}

extension Notification.Name {
    static var callCompleted: Notification.Name {
        return .init(rawValue: "NXMClient.callCompleted")
    }
    static let callReceived = Notification.Name("callReceived")
}

extension GetReadyToCallVC{
    func paramsforAgora(to:String,puurId:String,startTime:Date,from:String){
        var param = JSONDictionary()
        if UserModel.main.uid == to {
            param["to"]         =   from
        }else{
            param["to"]         =   to
        }
        param["puurId"]     =   puurId
        param["startTime"]  =   "\(startTime.unixTimestamp)".replace(string: ".", withString: "") //toTimeStamp()
        getChannel(param: param,
                   to: to, puurID: puurId)
        
    }
    
    
    func getChannel(param:JSONDictionary,to:String,puurID:String){
        WebServices.getChannel(parameters: param,success: { (json) in
            printDebug(json)
            self.isCallTapped = false
            WebServices.sendVoipPushForCall(params: ["to":to,
                                                     "channelName":json["data"]["channelName"].stringValue,
                                                     "token":json["data"]["token"].stringValue,
                                                     "puurId":puurID]) { json in
                self.isCallTapped = false
                printDebug(json)
                let cNAme = json["data"]["channelName"].stringValue.replace(string: ".", withString: "")
                FirebaseCallsController.shared.saveCall(channelId: cNAme, dict: ["callStatus":"Initiated"])
                AppUserDefaults.save(value: cNAme, forKey: .channelName)
                AppUserDefaults.save(value: json["data"]["token"].stringValue, forKey: .channelToken)
                let data = self.setData(data:PuurVoipModel(json["data"]),id:puurID)
                let vc = CallScreenVC.instantiate(fromAppStoryboard: .Call)
                vc.channelNAme = cNAme
                vc.channelToken = json["data"]["token"].stringValue
                vc.puurData = data
                vc.callType = .send
                vc.hidesBottomBarWhenPushed = true
                self.navigationController?.pushViewController(vc, animated: true)
            } failure: { (err, code) in
                self.isCallTapped = true
                CommonFunctions.showToastWithMessage(err.localizedDescription )
            }
        }, failure: {  (err, code) in
            self.isCallTapped = true
        })
    }
    
    func setData(data:PuurVoipModel,id:String) -> PUURModel{
        var model = PUURModel()
        model.puurId = id
        if UserModel.main.uid == data.puur.from {
            model.from = data.puur.from
            model.to = data.puur.to
        }else{
            model.from = data.puur.to
            model.to = data.puur.from
        }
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
        
//        model.emotions = AppConstants.pickerData//data.emotion
//        newEmotions.removeLast()
        
        model.emotions = newEmotions //.shuffled()
        
        model.receiverFirstName = data.receiverFirstName
        model.senderFirstName = data.senderFirstName
        return model
    }
}


extension GetReadyToCallVC{
    
    //INSERTION ADDING SURPRISE
//    func insertSurprise(in array: [String]) -> [String] {
//        var result = [String]()
//        let totalElements = array.count
//        var surpriseCount = 0
//        
//        for i in stride(from: 0, to: totalElements, by: 3) {
//            result.append(contentsOf: array[i..<min(i+3, totalElements)])
//            result.append("\(surpriseCount)surprise")
//            surpriseCount += 1
//        }
//        
//        return result
//    }
    
    func insertSurprises(into array: [String]) -> [String] {
        let randomNumber = Int.random(in: 0...9)
        var result = [String]()
        var count = 0
        for (index, value) in array.enumerated() {
            result.append(value)
            if (randomNumber < 4 && index == randomNumber) || ((index - (randomNumber < 4 ? randomNumber : -1)) % 3 == 2) {
                result.append("\(count)surprise")
                count += 1
            }
        }
        
        return result
    }
    

    
    func reshuffleArray(_ arr: [String]) -> [String] {
        // Create a new array for the reshuffled result
        var reshuffled: [String] = []
        
        // Collect surprise elements while iterating through the input array
        var surpriseElements: [String] = []
        var nonSurpriseElements: [String] = []
        
        for element in arr {
            if element.contains("surprise") {
                surpriseElements.append(element)
            } else {
                nonSurpriseElements.append(element)
            }
        }
        
        // Shuffle both arrays
        nonSurpriseElements.shuffle()
        surpriseElements.shuffle()
        
        var surpriseIndex = 0
        // Iterate through the non-surprise elements and add surprise elements every 3rd position
        for i in 0..<nonSurpriseElements.count {
            reshuffled.append(nonSurpriseElements[i])
            
            // Add a surprise element every third non-surprise element
            if (i + 1) % 3 == 0 && surpriseIndex < surpriseElements.count {
                reshuffled.append(surpriseElements[surpriseIndex])
                surpriseIndex += 1
            }
        }
        
        // Add any remaining surprise elements at the end of the reshuffled array
        while surpriseIndex < surpriseElements.count {
            reshuffled.append(surpriseElements[surpriseIndex])
            surpriseIndex += 1
        }
        
        return reshuffled
    }
}
