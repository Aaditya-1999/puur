//
//  CommonClasses.swift
//  Created by Admin on 17/06/2020.
//

import UIKit
import MobileCoreServices
import Loaf
import Photos
import AVKit
import SwiftyJSON
import AVFoundation
import CryptoSwift
import Branch
import FBSDKShareKit


class CommonFunctions {
    
    /// Show Toast With Message
    static func showToastWithMessage(_ msg: String, icon: UIImage? = nil, completion: (() -> Swift.Void)? = nil) {
        DispatchQueue.mainQueueAsync {
            guard let window = AppDelegate.shared.window,
                  let vc = window.rootViewController else {
                return
            }
            Loaf(msg, state: .custom(.init(backgroundColor: AppColors.rgb35_31_32, textColor: AppColors.pureWhite, tintColor: AppColors.pureWhite, font: AppFonts.SourceSansProSemiBold.withSize(17), icon: icon, textAlignment: icon != nil ? .left : .center, iconAlignment: .left, width: .screenPercentage(0.85))), location: .top, presentingDirection: .vertical, dismissingDirection: .vertical, sender: vc).show(.average) { (dismiss) in
                completion?()
            }
        }
    }
    
    static func showToastWithMessageWithFourSec(_ msg: String, icon: UIImage? = nil, completion: (() -> Swift.Void)? = nil) {
        DispatchQueue.mainQueueAsync {
            guard let window = AppDelegate.shared.window,
                  let vc = window.rootViewController else {
                return
            }
            Loaf(msg, state: .custom(.init(backgroundColor: AppColors.rgb35_31_32, textColor: AppColors.pureWhite, tintColor: AppColors.pureWhite, font: AppFonts.SourceSansProSemiBold.withSize(17), icon: icon, textAlignment: icon != nil ? .left : .center, iconAlignment: .left, width: .screenPercentage(0.85))), location: .top, presentingDirection: .vertical, dismissingDirection: .vertical, sender: vc).show(.average) { (dismiss) in
                completion?()
            }
        }
    }
    
    static func showToastWithMessageWithTwoSec(_ msg: String, icon: UIImage? = nil, completion: (() -> Swift.Void)? = nil) {
        DispatchQueue.mainQueueAsync {
            guard let window = AppDelegate.shared.window,
                  let vc = window.rootViewController else {
                return
            }
            Loaf(msg, state: .custom(.init(backgroundColor: AppColors.rgb35_31_32, textColor: AppColors.pureWhite, tintColor: AppColors.pureWhite, font: AppFonts.SourceSansProSemiBold.withSize(17), icon: icon, textAlignment: icon != nil ? .left : .center, iconAlignment: .left, width: .screenPercentage(0.85))), location: .top, presentingDirection: .vertical, dismissingDirection: .vertical, sender: vc).show(.short) { (dismiss) in
                completion?()
            }
        }
    }
    
    /// Delay Functions
    class func delay(delay: Double, closure:@escaping () -> Void) {
        let when = DispatchTime.now() + delay
        DispatchQueue.main.asyncAfter(deadline: when) {
            closure()
        }
    }
    
    /// Show Action Sheet With Actions Array
    class func showActionSheetWithActionArray(_ title: String?, message: String?,
                                              viewController: UIViewController?,
                                              alertActionArray: [UIAlertAction],
                                              preferredStyle: UIAlertController.Style) {
        
        let alert = UIAlertController(title: title, message: message, preferredStyle: preferredStyle)
        
        alertActionArray.forEach { alert.addAction($0) }
        
        DispatchQueue.main.async {
            if let vc = viewController {
                vc.present(alert, animated: true, completion: nil)
            } else {
                let vc = AppDelegate.shared.window?.rootViewController
                vc?.present(alert, animated: true, completion: nil)
            }
        }
    }
    
    class func playVideo(url:URL){
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
        } catch let error {
            printDebug("Error setting audio session category: \(error.localizedDescription)")
            // Handle the error appropriately, such as showing an alert to the user.
        }
        
        let player = AVPlayer(url: url)
        player.automaticallyWaitsToMinimizeStalling = false
        let playerController = AVPlayerViewController()
        playerController.player = player
        playerController.allowsPictureInPicturePlayback = true
        playerController.exitsFullScreenWhenPlaybackEnds = true
        
        if let rootViewController = AppDelegate.shared.window?.rootViewController {
            rootViewController.present(playerController, animated: true, completion: {
                player.play()
            })
        } else {
            printDebug("Error: Root view controller is nil.")
            // Handle the error appropriately, such as showing an alert to the user.
        }
        
    }
    
    /// Show Activity Loader
    class func showActivityLoader(message:String="",backgroundColor:UIColor=UIColor.clear) {
        DispatchQueue.main.async {
            if let vc = AppDelegate.shared.window?.rootViewController {
                vc.startNYLoader(message: message,backgroundColor:backgroundColor)
            }
        }
    }
    
    static func getCurrentTimeZoneSec() -> Int{
        return Int (TimeZone.current.secondsFromGMT())
    }
    
    static func getCurrentTimeZoneString() -> String{
        return TimeZone.current.identifier
    }
    
    
    class func showActivityLoaderForCreatePost(text:String="Creating") {
        DispatchQueue.main.async {
            // Create the alert controller
            let alertController = UIAlertController(title: nil, message: "\(text) post...", preferredStyle: .alert)
            let loadingIndicator = UIActivityIndicatorView(frame: CGRect(x: 35, y: 17, width: 30, height: 30))
            loadingIndicator.hidesWhenStopped = true
            loadingIndicator.style = UIActivityIndicatorView.Style.large
            loadingIndicator.startAnimating()
            alertController.view.addSubview(loadingIndicator)
            AppDelegate.shared.window?.rootViewController?.present(alertController, animated: true, completion: nil)
        }
    }
    
    class func hideActivityLoaderCreatePost() {
        DispatchQueue.main.async {
            AppDelegate.shared.window?.rootViewController?.dismiss(animated: true, completion: nil)
        }
    }
    
    /// Hide Activity Loader
    class func hideActivityLoader() {
        DispatchQueue.main.async {
            if let vc = AppDelegate.shared.window?.rootViewController {
                vc.stopAnimating()
            }
        }
    }
    
    /// Show Action Sheet With Actions Array
    class func showActivityViewController(_ content: [Any],
                                          viewController: UIViewController) {
        let activityViewController = UIActivityViewController(activityItems: content, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = viewController.view
        
        DispatchQueue.main.async {
            viewController.present(activityViewController, animated: true, completion: nil)
        }
    }
    
    class func openMapForLocation(lat: String, long: String) {
        if UIApplication.shared.canOpenURL(URL(string: "comgooglemaps://")!) {
            let urlString = "comgooglemaps://?saddr=&daddr=\(lat),\(long)&directionsmode=driving"
            if let url = URL(string: urlString) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        } else {
            let urlString = "http://maps.apple.com/?daddr=\(lat),\(long)&saddr="
            if let url = URL(string: urlString) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
        }
    }
    
    class func verifyUrl (urlString: String?) -> Bool {
        if let urlString = urlString {
            if let url = NSURL(string: urlString) {
                return UIApplication.shared.canOpenURL(url as URL)
            }
        }
        return false
    }
    class func resizeImage(image: UIImage, newHeight: CGFloat) -> UIImage {
        
        let scale = newHeight / image.size.height
        let newWidth = image.size.width * scale
        UIGraphicsBeginImageContext(CGSize(width: newWidth, height: newHeight))
        image.draw(in: CGRect(x: 0, y: 0, width: newWidth, height: newHeight))
        let newImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        return newImage!
    }
    
    class func convertAssetToImage(asset:PHAsset,completion:@escaping((_ image:UIImage)->())){
        let manager = PHImageManager.default()
        let option = PHImageRequestOptions()
        option.isSynchronous = false
        option.isNetworkAccessAllowed = true
        manager.requestImageDataAndOrientation(for: asset, options: option) { (data, str, orientation, dictInfo) in
            guard let data = data, let image = UIImage(data: data) else{return completion(#imageLiteral(resourceName: "ic-play-button"))}
            completion(image)
        }
    }
    
    /*    class func importVideo(asset:PHAsset,completion:@escaping((_ filePath:URL)->())){
     PHImageManager.default().requestAVAsset(forVideo: asset, options: PHVideoRequestOptions()) { (avAsset, audio, dict) in
     guard let videoAssest = avAsset as? AVURLAsset else{return}
     print(videoAssest.url)
     completion(videoAssest.url)
     AWSS3Manager.encodeVideo(videoUrl: videoAssest.url) { (exportedPath) in
     printDebug("AWSEncoded:- \(exportedPath!)")
     completion(exportedPath!)
     }
     }
     }
     */
    class func importVideo(asset:PHAsset,completion:@escaping((_ filePath:URL)->())){
        PHImageManager.default().requestAVAsset(forVideo: asset, options: PHVideoRequestOptions()) { (avAsset, audio, dict) in
            guard let videoAssest = avAsset as? AVURLAsset else{return}
            AWSS3Manager.encodeVideo(videoUrl: videoAssest.url) { (exportedPath) in
                completion(exportedPath!)
            }
        }
    }
    
    
    
    
    class func createThumbnailOfVideoFromRemoteUrl(url: String,completion:@escaping((_ image:UIImage)->())) {
        
        do {
            let asset = AVURLAsset(url: URL(string: url)! , options: nil)
            let imgGenerator = AVAssetImageGenerator(asset: asset)
            imgGenerator.appliesPreferredTrackTransform = true
            let cgImage = try imgGenerator.copyCGImage(at: CMTimeMake(value: 0, timescale: 1), actualTime: nil)
            let thumbnail = UIImage(cgImage: cgImage)
            completion(thumbnail)
        } catch let error {
            printDebug("*** Error generating thumbnail: \(error.localizedDescription)")
            completion(UIImage())
        }
    }
    static func utcToLocal(dateStr: String, format: DateFormat) -> String? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        dateFormatter.timeZone = TimeZone(abbreviation: "UTC")
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        if let date = dateFormatter.date(from: dateStr) {
            dateFormatter.timeZone = AppDateFormatter.instance.customCurrentTimeZone
            dateFormatter.dateFormat = format.rawValue
            
            return dateFormatter.string(from: date)
        }
        return nil
    }
    static func utcToLocalDate(dateStr: String, format: DateFormat) -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        dateFormatter.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        if let date = dateFormatter.date(from: dateStr) {
            dateFormatter.timeZone = AppDateFormatter.instance.customCurrentTimeZone
            dateFormatter.dateFormat = format.rawValue
            
            return dateFormatter.string(from: date).toDate(dateFormat: format.rawValue)
        }
        return nil
    }
    
    
    static func localDate(dateStr: String, format: DateFormat) -> Date? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        dateFormatter.timeZone = TimeZone(secondsFromGMT: 0) //TimeZone(abbreviation: "UTC")//
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        if let date = dateFormatter.date(from: dateStr) {
            dateFormatter.dateFormat = format.rawValue
            
            return dateFormatter.string(from: date).toDateForCal(dateFormat: format.rawValue)
        }
        return nil
    }
    
    static func convertToUTC(dateToConvert:String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = DateFormat.yyyyMMddTHHmmssSSSZ.rawValue
        let convertedDate = formatter.date(from: dateToConvert)
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter.string(from: convertedDate!)
        
    }
    
    static func secondsToHoursMinutesSeconds (seconds : Int) -> (Int, Int, Int) {
        return (seconds / 3600, (seconds % 3600) / 60, (seconds % 3600) % 60)
    }
    
    // Native alert with one Button
    static func showAlert(_ title: String, _ msg : String, onVC: BaseVC, completion : (() -> Swift.Void)? = nil) {
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
        let okAction = UIAlertAction(title: "Yes", style: UIAlertAction.Style.default) { (action : UIAlertAction) -> Void in
            completion?()
            
            alertViewController.dismiss(animated: true, completion: nil)
        }
        let noAction =  UIAlertAction(title: "No", style: UIAlertAction.Style.default) { (action : UIAlertAction) -> Void in
            alertViewController.dismiss(animated: true, completion: nil)
        }
        alertViewController.addAction(okAction)
        alertViewController.addAction(noAction)
        onVC.present(alertViewController, animated: true, completion: nil)
    }
    
    
    static func showEmptyNameAlert(){
        if UserModel.main.firstName.isBlank{
            AppDelegate.shared.window?.rootViewController?.showAlert(title: "Name & Email Required",
                                                                     msg: "Please go to 👤 PROFILE to fill out your info before giving the reaction in the post."){
                return
            }
            return
        }
    }
    
    static func showAlarmAlert(_ title: String, _ msg : String, onVC: BaseVC, noBtnTapped: @escaping (Bool) -> (Void), yesBtnTapped: @escaping (Bool) -> (Void)) {
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
        let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) { (action : UIAlertAction) -> Void in
            yesBtnTapped(true)
            alertViewController.dismiss(animated: true, completion: nil)
        }
        let noAction =  UIAlertAction(title: LocalizedString.DontShow.localized, style: UIAlertAction.Style.default) { (action : UIAlertAction) -> Void in
            noBtnTapped(true)
            alertViewController.dismiss(animated: true, completion: nil)
        }
        alertViewController.addAction(okAction)
        alertViewController.addAction(noAction)
        onVC.present(alertViewController, animated: true, completion: nil)
    }
    
    
    static func showOkAlert(_ title: String, _ msg : String, onVC: BaseVC, completion : (() -> Swift.Void)? = nil) {
        let alertViewController = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
        let okAction = UIAlertAction(title: "Yes", style: UIAlertAction.Style.default) { (action : UIAlertAction) -> Void in
            completion?()
            
            alertViewController.dismiss(animated: true, completion: nil)
        }
        alertViewController.addAction(okAction)
        onVC.present(alertViewController, animated: true, completion: nil)
    }
    
    
    static func setAudioOutputSpeaker(enabled: Bool)
    {
        let session = AVAudioSession.sharedInstance()
        var _: Error?
        try? session.setCategory(AVAudioSession.Category.playAndRecord)
        try? session.setMode(AVAudioSession.Mode.voiceChat)
        if enabled {
            try? session.overrideOutputAudioPort(AVAudioSession.PortOverride.speaker)
        } else {
            try? session.overrideOutputAudioPort(AVAudioSession.PortOverride.none)
        }
        try? session.setActive(true)
    }
    
    static func startOfMonth(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = DateFormat.yyyyMMddTHHmmssSSSZ.rawValue
        let comp: DateComponents = Calendar.current.dateComponents([.year, .month], from: date)
        let startOfMonth = Calendar.current.date(from: comp)!
        return dateFormatter.string(from: startOfMonth)
    }
    
    static func endOfMonth(_ date: Date) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = DateFormat.yyyyMMddTHHmmssSSSZ.rawValue
        let comp: DateComponents = Calendar.current.dateComponents([.year, .month], from: date)
        let startOfMonth = Calendar.current.date(from: comp)!
        var comps2 = DateComponents()
        comps2.month = 1
        comps2.day = -1
        let endOfMonth = Calendar.current.date(byAdding: comps2, to: startOfMonth)
        return dateFormatter.string(from: endOfMonth!)
    }
    
    static func fetchDataForCalendarListing(){
        let now = Date()
        let calendar = Calendar.current
        var dateComponents = DateComponents.init()
        dateComponents.month = 12 // how many
        let endTime = calendar.date(byAdding: dateComponents, to: now) ?? Date()
        printDebug(endTime)
        let format = DateFormatter()
        format.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        let startDate = format.string(from: now)
        let endDate = format.string(from: endTime)
        //        let eventIds = CalendarInvitationVM().findEventId(stratDate: now, endDate: endTime)
        let params : JSONDictionary = [ApiKey.startDate : startDate, ApiKey.endDate: endDate, ApiKey.limit : 2000, ApiKey.pageNo: 1]
        var listEventId : [String] = []
        WebServices.getUpcomingPUURList(params: params, loader: false,success: { (json) in
            let list = json[ApiKey.data][ApiKey.requestList].arrayValue
            for listValue in list {
                //                listEventId.removeAll()
                if (listValue[ApiKey.status].stringValue == PUURStatus.canceled.rawValue || listValue[ApiKey.status].stringValue == PUURStatus.declined.rawValue){
                    listEventId.append(listValue[ApiKey.underScoreId].stringValue)
                }
            }
            CalendarInvitationVM.shared.removeEventUsingPuurId(purrID: listEventId, startDate: CommonFunctions.utcToLocalDate(dateStr: list.last?[ApiKey.startTime].stringValue ?? "", format: .yyyyMMddTHHmmssSSSZ) ?? Date(), endDate: CommonFunctions.utcToLocalDate(dateStr: list.first?[ApiKey.endTime].stringValue ?? "", format: .yyyyMMddTHHmmssSSSZ) ?? Date())
            // CommonFunctions.syncCalendar()
            CommonFunctions.syncCalendar(checkTime: true)
            
        }) { (error, code) in
            
        }
    }
    
    static func syncCalendar(checkTime:Bool = false){
        guard !UserModel.main.uid.isEmpty else{return}
        if checkTime{
            if let lastDate = UserDefaults.standard.value(forKey: "calLastSynced") as? Date{
                if Date().timeIntervalSince1970 - lastDate.timeIntervalSince1970 < 10{
                    UserDefaults.standard.set(Date(), forKey: "calLastSynced")
                    return
                }else{
                    UserDefaults.standard.set(Date(), forKey: "calLastSynced")
                }
            }else{
                UserDefaults.standard.set(Date(), forKey: "calLastSynced")
            }
        }
        let starteddate = CommonFunctions.startOfMonth(Date())
        let endDate = CommonFunctions.endOfMonth(Date())
        let startingDate = dateManager.date(from: starteddate, dateformat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue)
        let endingDate = dateManager.date(from: endDate, dateformat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue)
        let endOtherDate = endingDate?.plus(months: 12)
        CalendarInvitationVM().fetchOtherEvents(stratDate: startingDate ?? Date(), endDate: endOtherDate ?? Date()) { otherArray in
            //            WebServices.syncCalendar(params:[:] , success: { (json) in
            //            printDebug(json)
            //        }) { (error, code) in
            //            printDebug(error.localizedDescription)
            //        }
        }
    }
    
    static func bookSlotConfirmation(viewController: BaseVC, slot: TimeSlotsModel, isForEdit: Bool = false, message: ChatMessage? = nil,lastChatMessage:ChatMessage? = nil, startTime: Date = Date(),endTime: Date = Date(), pal: PUURPalModel, isSlotUnavailable: Bool = false, updateType: Int = 0, editType: EditType = .normal,id:String="",isOtherSubscribed:Bool=true) {
        let vc = SlotConfirmationVC.instantiate(fromAppStoryboard: .Congratulation)
        vc.selectedSlot = slot
        vc.isForEdit = isForEdit
        vc.message = message
        vc.startTime = startTime
        vc.endTime = endTime
        vc.pal = pal
        vc.delegate = viewController as? OnboardConciergeSelectSlotProtocol
        vc.isSlotUnavailable = isSlotUnavailable
        vc.updateType = updateType
        vc.editType = editType
        vc.lastMessage = lastChatMessage
        vc.id = id
        vc.isOtherSubscribed = isOtherSubscribed
//        vc.selection =
        viewController.navigationController?.pushViewController(vc, animated: true)
    }
    

    
    
    static func getReceipt() {
        IAPController.shared.fetchIAPReceipt(sharedSecrete: SHARED_SECRETE, success: {  (receipt) in

            printDebug("receipt------======------")
            printDebug(receipt)

//            guard let _ = self else { return }

            // Declare productID before the if-let
            var productID: String?

            if let latestReceiptInfo = receipt["latest_receipt_info"] as? NSArray,
               let lastReceipt = latestReceiptInfo.lastObject as? JSONDictionary,
               let transId = lastReceipt["original_transaction_id"] as? String,
               let prodID = lastReceipt["product_id"] as? String {

                printDebug(transId)
                productID = prodID
            }

            /// You can verify if any product with given product id is still valid
            if let latestReceiptValue = receipt[latest_Receipt] as? String,
               let productID = productID { // unwrap safely here
                AppUserDefaults.save(value: latestReceiptValue, forKey: .transactionReceipt)

                WebServices.purchaseSubscription(params: [
                    "receipt": latestReceiptValue,
                    "productId": productID
                ], success: {  (json) in
//                    guard self != nil else { return }
                    printDebug(json)
                    var model = UserModel.main
                    model.isSubscription = true
                    UserModel.main = model
                }, failure: {  (err, code) in
//                    guard self != nil else { return }
                   // CommonFunctions.showToastWithMessage(err.localizedDescription)
                })
            }

        }, failure: { (error) in
            DispatchQueue.main.async {
                CommonFunctions.hideActivityLoader()
            }
            printDebug(error?.localizedDescription ?? "")
        })
    }

    
    
    
    static func sendMessage(userId: String, repeatType: Int, selectedSlot: JSONDictionary, puurId: String) {
        
        let rcvId = userId
        let myId = UserModel.main.uid
        //main
        ChatHelper.checkifNewSingleChat(forUserId: "\(rcvId)", curUserId: myId) { (roomId) in
            DispatchQueue.global(qos: .background).async {
                if let roomId = roomId {
                    ChatHelper.getChatRoomDetails(roomId: roomId, completion: { (room) in
                        if let room = room{
                            printDebug("Room exists")
                            self.startChat(userId: "\(rcvId)", chatType: .old, room: room, repeatType: repeatType, selectedSlot: selectedSlot, puurId: puurId)
                        }else{
                            CommonFunctions.showToastWithMessage("Cannot have chat room details")
                        }
                    })
                } else {
                    printDebug("New chat")
                    self.startChat(userId: "\(rcvId)", chatType: .new, room: nil, repeatType: repeatType, selectedSlot: selectedSlot, puurId: puurId)
                }
            }
        }
    }
    
    
    static func startChat(userId: String ,chatType: ChatType, room: ChatRoom?, repeatType: Int, selectedSlot: JSONDictionary, puurId: String){
        
        ChatHelper.getUserDetails(userId: "\(userId)") {(member) in
            DispatchQueue.global(qos: .background).async {
                if let member = member {
                    let chatVc = SingleChatController()
                    chatVc.chatMember = member
                    switch chatType{
                    case .new:
                        chatVc.chatType = .new
                    case .old:
                        chatVc.chatType = .old
                        chatVc.chatRoom = room!
                    case .none:
                        CommonFunctions.showToastWithMessage("Cannot be none")
                    case .sharer:
                        break
                    case .listener:
                        break
                    }
                    let dateDict = selectedSlot
                    let repeatTypeStr = getRepeatType(type: repeatType)
                    chatVc.sendInviteMessage(text: "Invite Sent",date: "\(Double(dateDict[ApiKey.startTime] as? Int ?? 0))",time: "\(Double(dateDict[ApiKey.endTime] as? Int ?? 0))",repeatType: repeatTypeStr,puurId: puurId,puurStatus:PUURStatus.invited.rawValue)
                    
                    if repeatType > 0{
                        //checkForConflicts(chatVC: chatVc,receiverPuurId: userId)
                    }
                } else {
                    CommonFunctions.showToastWithMessage("Cannot fetch user details")
                }
            }
        }
    }
    
    private static func checkForConflicts(chatVC: SingleChatController,receiverPuurId:String){
        WebServices.getConflictList(withPuurId: receiverPuurId) { json in
            //    let conflictPuur = json[ApiKey.data][ApiKey.conflictPuur].arrayValue.map({PUURModel(json: $0)})
            //    for puur in conflictPuur{
            //      chatVC.sendConflictMessage(puurSessionID: puur.puurId, startTime: "\(puur.startTime?.timeIntervalSince1970 ?? 0)", endTime: "\(puur.endTime?.timeIntervalSince1970 ?? 0)")
            //     }
        } failure: { err in
            printDebug(err.localizedDescription)
        }
    }
    
    static func getLeadingNumbers(from input: String) -> String {
        let pattern = #"^\d+"#
        if let range = input.range(of: pattern, options: .regularExpression) {
            return String(input[range.lowerBound..<range.upperBound])
        }
        return input
    }
    
    static func removeLeadingNumbers(from input: String) -> String {
        let pattern = #"^\d+"#
        if let range = input.range(of: pattern, options: .regularExpression) {
            return String(input[range.upperBound...])
        }
        return input
    }
    
    static func getSupriseMsg(index:Int)-> String {
        if index >= 0 && index < AppConstants.surpriseMessage.count {
            let value = AppConstants.surpriseMessage[index]
            print("Value at index \(index) is: \(value)")
            return value
        } else {
            print("Index out of bounds")
        }
        return ""
    }
    
    static func getRepeatType(type:Int)->String {
        switch type {
        case 0: return "None"
        case 1: return "Daily"
        case 2: return "Weekly"
        case 3: return "Monthly"
        case 4: return "Bi-Weekly"
        default:
            return "None"
        }
    }
    
    
    static func makeAPuurASAPSessionAndCall(userId:String,completion:@escaping(_ puurModel:PUURModel)->()){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let currentDate = Date().currentTimeMillis()
        let stTime =  currentDate
        let bookingDict:JSONDictionary = [ApiKey.palId:userId,ApiKey.startTime:stTime,ApiKey.repeatPuur:0,ApiKey.directBook:true]
        
        WebServices.bookPUUR(params: bookingDict, paramsForChat: bookingDict,sendChatMessage: false) { json in
            getUpcomingPuur(userID: userId) { model in
                if model.to.isBlank{
                    let data = json[ApiKey.data]
                    var emptyModel = PUURModel()
                    if UserModel.main.uid == data["userId"].stringValue{
                        emptyModel.from = data["userId"].stringValue
                        emptyModel.to = data["palId"].stringValue
                    }else{
                        emptyModel.from = data["palId"].stringValue
                        emptyModel.to = data["userId"].stringValue
                    }
                    emptyModel.puurId = data["_id"].stringValue
                    emptyModel.startTime = CommonFunctions.utcToLocalDate(dateStr: data[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
                    completion(emptyModel)
                }else{
                    completion(model)
                }
            }
        } failure: { error, code in
            printDebug(error)
            var emptyModel = PUURModel()
            completion(emptyModel)
            CommonFunctions.showToastWithMessage(error.localizedDescription)
        }
    }
    
    static func getUpcomingPuur(userID:String="",completion:@escaping(_ puurModel:PUURModel)->()){
        var params: JSONDictionary = [ApiKey.limit : 5,
                                      ApiKey.pageNo: 1,
                                      ApiKey.requestFor: PUURType.upcoming.rawValue,
                                      "requestType": "call",
                                      ApiKey.isUpcomingTenMinutes: true]
        if !userID.isEmpty{
            params["callerId"] = userID
        }
        
        WebServices.getUpcomingPUURList(params: params, loader: true, success: { (json) in
            let puur = PUURModel(json: json["data"]["list"].arrayValue.first ?? JSON())
            completion(puur)
        }, failure: { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        })
    }
    
    
    static  func checkMicPermission(vc:UIViewController)  {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            print("Permission granted 602")
        case .denied:
            print("Permission denied")
            let alert = UIAlertController(title: "Alert!", message: "Please allow microphone usage from settings for PUUR Calls", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Open settings", style: .default, handler: { action in
                UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!)
            }))
            alert.addAction(UIAlertAction(title: "Cancel", style: .default, handler: nil))
            vc.present(alert, animated: true, completion: nil)
        case .undetermined:
            print("Request permission here")
            AVAudioSession.sharedInstance().requestRecordPermission({ granted in
            })
        @unknown default:
            print("Unknown case")
            break
        }
    }
    
    static  func checkMicForIncoming(vc:UIViewController)  {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            print("Permission granted 624")
        case .denied:
            print("Permission denied")
            
        case .undetermined:
            print("Request permission here")
            AVAudioSession.sharedInstance().requestRecordPermission({ granted in
            })
        @unknown default:
            print("Unknown case")
            break
        }
    }
    
    
    static func microphonePermission() -> Bool{
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            print("Permission granted 642")
            return true
        case .denied:
            print("Permission denied")
            return false
        case .undetermined:
            print("Request permission here")
            var permissionCheck = false
            AVAudioSession.sharedInstance().requestRecordPermission({ granted in
                // Handle granted
                if granted {
                    permissionCheck = true
                } else {
                    permissionCheck = false
                }
            })
            return permissionCheck
        @unknown default:
            print("Unknown case")
            return false
        }
    }
    
    static func compareDate(date1:Date, date2:Date) -> Bool {
        let order = NSCalendar.current.compare(date1, to: date2, toGranularity: .day)
        switch order {
        case .orderedSame:
            return true
        default:
            return false
        }
    }
    
    static func bluetoothAudioConnected() -> Bool{
        let session = PuurCallAudio.sharedHelper.audioSession
        let outputs = AVAudioSession.sharedInstance().currentRoute.outputs
        for output in outputs{
            if output.portType == AVAudioSession.Port.bluetoothA2DP || output.portType == AVAudioSession.Port.bluetoothHFP || output.portType == AVAudioSession.Port.bluetoothLE{
                return true
            }
        }
        return false
    }
    static  func convertJSONToNString(dict: JSONDictionary) -> String{
        do{
            let data =  try JSONSerialization.data(withJSONObject: dict, options: [])
            let JSONString = NSString(data: data, encoding: String.Encoding.utf8.rawValue)! as String
            return JSONString
        } catch{
            return error.localizedDescription
        }
    }
    
    
    static func encryptParams(data:String) -> String{
        var encryptedData = ""
        let keys = "102938#2@6^@1ERF"
        do {
            let aes = try AES(key: keys, iv: keys)
            let ciphertext = try aes.encrypt(Array(data.utf8))
            encryptedData = ciphertext.toBase64()
        } catch {
            print(error)
        }
        return encryptedData
    }
    
    static func randomizeAvailableLetters(tileArraySize: Int) -> Array<String> {
        let alphabet: [String] = ["A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"]
        var availableTiles = [String]()
        for _ in 0..<tileArraySize {
            let rand = Int(arc4random_uniform(26))
            availableTiles.append(alphabet[rand])
        }
        return(availableTiles)
    }
    
    static func randomizeCode(tileArraySize: Int) -> String {
        let characters = Array("ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890")
        guard tileArraySize <= characters.count else { return "" }

        return String(characters.shuffled().prefix(tileArraySize))
    }
    
    static func currentTimestampString() -> String {
        return String(Int(Date().timeIntervalSince1970))
    }

    
    
    ///*
    static func download() {
        let videoUrlString = AppUserDefaults.value(forKey: .masterVideoURL).stringValue
        let documentDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        let destinationUrl = documentDirectory.appendingPathComponent("video.mp4")
        
        // Check if the file already exists
        if FileManager.default.fileExists(atPath: destinationUrl.path) {
            let savedVideoUrlString = AppUserDefaults.value(forKey: .savedmasterVideoURL).stringValue
            // Compare the saved URL with the new URL
            if savedVideoUrlString != videoUrlString {
                // URLs are different, so delete the old video
                do {
                    AppUserDefaults.save(value: "", forKey: .LocalmasterVideoURL)
                    try FileManager.default.removeItem(at: destinationUrl)
                    print("Old video deleted.")
                } catch {
                    print("Failed to delete old video: \(error.localizedDescription)")
                }
            } else {
                print("Video already exists and URL has not changed.")
                return
            }
        }
        
        // Proceed with downloading the new video
        let urlString = URL(string:AppUserDefaults.value(forKey: .masterVideoURL).stringValue)
        URLSession.shared.downloadTask(with: urlString!) { location, response, error in
            if let location = location {
                do {
                    try FileManager.default.moveItem(at: location, to: destinationUrl)
                    print("New video downloaded to \(destinationUrl.path)")
                    AppUserDefaults.save(value: destinationUrl.absoluteString, forKey: .LocalmasterVideoURL)
                    AppUserDefaults.save(value: videoUrlString, forKey: .savedmasterVideoURL)
                } catch {
                    print("Failed to move file: \(error.localizedDescription)")
                }
            } else if let error = error {
                print("Download error: \(error.localizedDescription)")
            } else {
                print("Unknown error occurred")
            }
        }.resume()
    }
    //*/
    
    static func shuffleAndAddElements() -> [String] {
        var arr1 = AppConstants.surpriseData
        let arr2 = AppConstants.pickerData
        // Shuffle both arrays
        arr1.shuffle()
        var shuffledArr2 = arr2
        shuffledArr2.shuffle()
        
        // Pick a random number from 0 to 3
        let randomIndex = Int.random(in: 0...2)
        printDebug(randomIndex)
        // Initialize an array to store the modified elements
        var modifiedArr: [String] = []
        
        // Iterate over the shuffled arr2
        for i in 0..<shuffledArr2.count {
            // Add an element from arr1 at the chosen random index and every third position thereafter
            if (i - randomIndex) % 3 == 0 && i >= randomIndex {
                if !arr1.isEmpty {
                    modifiedArr.append(arr1.removeFirst())  // Pop from arr1 to add the next element
                }
            }
            modifiedArr.append(shuffledArr2[i])
        }
        
        // Add any remaining elements from arr1, if needed
        modifiedArr.append(contentsOf: arr1)
        printDebug("modifiedArr\(modifiedArr)")
        return modifiedArr
    }
    
    
    static func generateThumbnailWithPlayButton(from url: URL, completion: @escaping (UIImage?) -> Void) {
        // Download the image data
        URLSession.shared.dataTask(with: url) { data, response, error in
            guard let data = data, let thumbnail = UIImage(data: data) else {
                completion(nil)
                return
            }
            
            // Make sure we're on the main queue for UI work
            DispatchQueue.main.async {
                // Create graphics context
                let size = thumbnail.size
                UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
                
                // Draw the thumbnail as the background
                thumbnail.draw(in: CGRect(origin: .zero, size: size))
                
                // Create play icon (SF Symbol or custom image)
                if let playIcon = UIImage(systemName: "play.circle.fill")?.withTintColor(.white, renderingMode: .alwaysOriginal) {
                    let iconSize = CGSize(width: size.width / 4, height: size.width / 4)
                    let iconOrigin = CGPoint(x: (size.width - iconSize.width) / 2,
                                             y: (size.height - iconSize.height) / 2)
                    playIcon.draw(in: CGRect(origin: iconOrigin, size: iconSize))
                }
                
                // Get the final composited image
                let finalImage = UIGraphicsGetImageFromCurrentImageContext()
                UIGraphicsEndImageContext()
                
                completion(finalImage)
            }
        }.resume()
    }
}
