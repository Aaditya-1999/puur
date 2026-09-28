//
//  SlotConfirmationVC.swift
//  Puur
//
//  Created by Aashima Anand on 20/12/20.
//

import UIKit
import SwiftyJSON

protocol OnboardConciergeSelectSlotProtocol: NSObject{
    func refreshSlotData()
}


class SlotConfirmationVC: BaseVC {
    
    //MARK: IBOUTLETS
    //===============
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var nameLabell: UILabel!
    @IBOutlet weak var dateLAbel: UILabel!
    @IBOutlet weak var noneBtn: UIButton!
    @IBOutlet weak var weeklyBtn: UIButton!
    @IBOutlet weak var repeatLabel: UILabel!
    @IBOutlet weak var buttonstack: UIStackView!
    @IBOutlet weak var dateTitleLabel: UILabel!
    @IBOutlet weak var timeTitleLabel: UILabel!
    @IBOutlet weak var inviteBtn: UIButton!
    
    
    
    
    //MARK: PROPERTIES
    var selectedSlot: TimeSlotsModel = TimeSlotsModel()
    var pal: PUURPalModel = PUURPalModel()
    var isForEdit = false
    var startTime = Date()
    var endTime = Date()
    var message:ChatMessage!
    var lastMessage:ChatMessage?
    var editType: EditType = .normal
    weak var delegate: OnboardConciergeSelectSlotProtocol?
    var isSlotUnavailable = false
    var selection = 0
    var updateType = 0
    var id=""
    var isOtherSubscribed = false
    var isPuurIUser:Bool = false
    //MARK: LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setUp()
        setupButton()
    }
    
    
    //MARK: PRIVATE FUNCTIONS
    private func setUp() {
        
        dateTitleLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        timeTitleLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        inviteBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)
        
        nameLabell.font = AppFonts.PlayfairDisplay_Bold.withSize(21)
        
        noneBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(14)
        weeklyBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(14)
        
        dateLAbel.font = AppFonts.SourceSansProRegular.withSize(15)
        timeLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        repeatLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        
        if UserModel.main.isSubscription && !UserModel.main.isFreeTrialSubscription && !isForEdit && isOtherSubscribed{
            noneBtn.isHidden = false
            weeklyBtn.isHidden = false
            repeatLabel.isHidden = false
            
        }else{
            if !isForEdit && !UserModel.main.isFreeTrialSubscription && isOtherSubscribed{
                noneBtn.isHidden = false
                weeklyBtn.isHidden = false
                repeatLabel.isHidden = false
            }else{
                noneBtn.isHidden = true
                weeklyBtn.isHidden = true
                repeatLabel.isHidden = true
                self.selection = updateType
            }
            
        }
        userImage.setImage_kf(imageString: pal.profilePicture, placeHolderImage: AppImages.icUserImglaceholder, loader: true)
        nameLabell.text = pal.firstName + " " + pal.lastName
        let date = selectedSlot.startTime1 ?? Date()
        //.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) ?? Date()
        timeLabel.text = date.toLocalString(dateFormat: DateFormat.hhmmazzz.rawValue)
        dateLAbel.text = date.toLocalString(dateFormat: DateFormat.ddMM.rawValue)
//        let newEndTIme = date.addingTimeInterval(15 * 60)
//        self.selectedSlot.endTime = newEndTIme.toLocalString(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue)
        let startDate = self.selectedSlot.startTime.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue)
        let newEndTIme = startDate?.addingTimeInterval(15 * 60)
        self.selectedSlot.endTime = newEndTIme?.toPUURString(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) ?? ""

    }
    
    private func setupButton() {
        noneBtn.tag = 0
        weeklyBtn.tag = 2
        noneBtn.borderWidth = 1
        weeklyBtn.borderWidth = 1
        noneBtn.borderColor = AppColors.rgb35_31_32
        weeklyBtn.borderColor = AppColors.rgb35_31_32
        noneBtn.isSelected = true
        weeklyBtn.isSelected = false
        noneBtn.backgroundColor = AppColors.rgb35_31_32
        noneBtn.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
        weeklyBtn.backgroundColor = .clear
        weeklyBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
    }
    
    //MARK: IBACTIONS
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    @IBAction func nextTapped(_ sender: UIButton) {
        if isForEdit {
            var sel = Int()
            let puurid = id.isBlank ? message.puurId : id
            var param = JSONDictionary()
            param[ApiKey.puurId] = puurid
            param[ApiKey.startTime] = selectedSlot.startTime.toTimeStamp()
            param[ApiKey.endTime] = selectedSlot.endTime.toTimeStamp()
            //selectedSlot.endTime.toPuurHoursTimeStamp()//toTimeStamp()
            if selection != 0 {
                param[ApiKey.updateType] = selection
            }
            sel = updateType
            WebServices.updatePuurTime(params: param, loader: true, success: { [weak self] (json) in
                guard let self = self else { return }
                self.getAllSlots()
              
                if !self.message.messageId.isEmpty{
                    if self.message.messageType  == .conflict{
                        ChatHelper.deleteMessage(self.message)
                        if let chatLastMessage = self.lastMessage{
                            ChatHelper.setLastMessage(chatLastMessage)
                        }
                    }else{
                        if sel == 3{
                            if let chatLastMessage = self.message{
                                var lastMsg = chatLastMessage
                                lastMsg.receiverId = json[ApiKey.data][ApiKey.to].stringValue
                                lastMsg.senderId = json[ApiKey.data][ApiKey.from].stringValue
                                lastMsg.messageRoomId = self.message.messageRoomId
                                ChatHelper.setLastMessage(lastMsg)
                            }
                            ChatHelper.updatePuurSateOfMessage(roomId: self.message.messageRoomId, messageId: self.message.messageId, puurStatus: PUURStatus.invited.rawValue,updateMore: true,date: "\(self.selectedSlot.startTime.toTimeStamp())",time: "\(self.selectedSlot.endTime.toTimeStamp())",senderId: json[ApiKey.data][ApiKey.from].stringValue,receiverId: json[ApiKey.data][ApiKey.to].stringValue)
                            
                        }else if self.message.repeatType != "Weekly" && sel == 0{
                            if UserModel.main.uid == json[ApiKey.data][ApiKey.from].stringValue{
                                if let chatLastMessage = self.message{
                                    var lastMsg = chatLastMessage
                                    lastMsg.receiverId = json[ApiKey.data][ApiKey.to].stringValue
                                    lastMsg.senderId = json[ApiKey.data][ApiKey.from].stringValue
                                    lastMsg.messageRoomId = self.message.messageRoomId
                                    ChatHelper.setLastMessage(lastMsg)
                                }
                                ChatHelper.updatePuurSateOfMessage(roomId: self.message.messageRoomId, messageId: self.message.messageId, puurStatus: PUURStatus.invited.rawValue,updateMore: true,date: "\(self.selectedSlot.startTime.toTimeStamp())",time: "\(self.selectedSlot.endTime.toTimeStamp())",
                                                                   senderId: json[ApiKey.data][ApiKey.from].stringValue,
                                                                   receiverId: json[ApiKey.data][ApiKey.to].stringValue)
                            }
                        }else if sel == 0{
                            if let chatLastMessage = self.message{
                                var lastMsg = chatLastMessage
                                lastMsg.receiverId = json[ApiKey.data][ApiKey.to].stringValue
                                lastMsg.senderId = json[ApiKey.data][ApiKey.from].stringValue
                                lastMsg.messageRoomId = self.message.messageRoomId
                                ChatHelper.setLastMessage(lastMsg)
                            }
                            ChatHelper.updatePuurSateOfMessage(roomId: self.message.messageRoomId, messageId: self.message.messageId, puurStatus: PUURStatus.invited.rawValue,updateMore: true,date: "\(self.selectedSlot.startTime.toTimeStamp())",time: "\(self.selectedSlot.endTime.toTimeStamp())",senderId: json[ApiKey.data][ApiKey.from].stringValue,receiverId: json[ApiKey.data][ApiKey.to].stringValue)
                            
                        }else{}
                    }
                } else {
                    let roomId = [self.pal.id,UserModel.main.uid].sorted().joined(separator: "_")
                    let id = json[ApiKey.data][ApiKey.puurId].stringValue.isBlank ? self.message.puurId : json[ApiKey.data][ApiKey.puurId].stringValue
                    ChatHelper.getMessage(forPuurId: id, roomId:roomId , completion: { (msgId) in
                        let msgid = msgId ?? ""
                        if !msgid.isEmpty {
                            if sel == 3{
                                if let chatLastMessage = self.message{
                                    var lastMsg = chatLastMessage
                                    lastMsg.receiverId = json[ApiKey.data][ApiKey.to].stringValue
                                    lastMsg.senderId = json[ApiKey.data][ApiKey.from].stringValue
                                    lastMsg.messageRoomId = roomId
                                    ChatHelper.setLastMessage(lastMsg)
                                }
                                ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.invited.rawValue,updateMore: true,date: "\(self.selectedSlot.startTime.toTimeStamp())",time: "\(self.selectedSlot.endTime.toTimeStamp())",
                                                                   senderId: json[ApiKey.data][ApiKey.from].stringValue,
                                                                   receiverId: json[ApiKey.data][ApiKey.to].stringValue)
                                
                            }else if self.message.repeatType != "Weekly" && sel == 0{
                                if UserModel.main.uid == json[ApiKey.data][ApiKey.from].stringValue{
                                    if let chatLastMessage = self.message{
                                        var lastMsg = chatLastMessage
                                        lastMsg.receiverId = json[ApiKey.data][ApiKey.to].stringValue
                                        lastMsg.senderId = json[ApiKey.data][ApiKey.from].stringValue
                                        lastMsg.messageRoomId = roomId
                                        ChatHelper.setLastMessage(lastMsg)
                                    }
                                    ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.invited.rawValue,updateMore: true,date: "\(self.selectedSlot.startTime.toTimeStamp())",time: "\(self.selectedSlot.endTime.toTimeStamp())",senderId: json[ApiKey.data][ApiKey.from].stringValue,receiverId: json[ApiKey.data][ApiKey.to].stringValue)
                                }
                            }else if sel == 0{
                                if let chatLastMessage = self.message{
                                    var lastMsg = chatLastMessage
                                    lastMsg.receiverId = json[ApiKey.data][ApiKey.to].stringValue
                                    lastMsg.senderId = json[ApiKey.data][ApiKey.from].stringValue
                                    lastMsg.messageRoomId = roomId
                                    ChatHelper.setLastMessage(lastMsg)
                                }
                                ChatHelper.updatePuurSateOfMessage(roomId: self.message.messageRoomId, messageId: self.message.messageId, puurStatus: PUURStatus.invited.rawValue,updateMore: true,date: "\(self.selectedSlot.startTime.toTimeStamp())",time: "\(self.selectedSlot.endTime.toTimeStamp())",senderId: json[ApiKey.data][ApiKey.from].stringValue,receiverId: json[ApiKey.data][ApiKey.to].stringValue)
                                
                            }else{}
                        }
                    })
                }
                self.moveToCalendar()
            }, failure: {[weak self] (error, code) in
                CommonFunctions.showToastWithMessage(error.localizedDescription)
                self?.delegate?.refreshSlotData()
                self?.navigationController?.popViewController(animated: true)
            })
        } else {
            let selectedDate: JSONDictionary = [
                ApiKey.startTime: selectedSlot.startTime.toTimeStamp(),
                ApiKey.endTime: selectedSlot.endTime.toPuurHoursTimeStamp()
            ]
            var param: JSONDictionary = [
                ApiKey.palId: pal.id,
              //  ApiKey.selectedTimeSlot: selectedDate,
              //  ApiKey.repeatPuur: selection,
                ApiKey.startTime : selectedSlot.startTime.toTimeStamp(),
            ]
            if selection != 0 {
                param[ApiKey.repeatPuur] = selection

            }
            let paramForChat:JSONDictionary = [
                ApiKey.palId: pal.id,
                ApiKey.selectedTimeSlot: selectedDate,
                ApiKey.repeatPuur: selection,
                ApiKey.startTime : selectedSlot.startTime.toTimeStamp(),
            ]
            let isPUUrAIUser = pal.isPuurIUser ?? false
            if !isPUUrAIUser  {
                ProfileSettingVM.shared.setDataForPUURChat(dict: paramForChat)
            }
            ProfileSettingVM.shared.setDataForPUURBooking(dict: param)
            
            if !UserModel.main.firstName.isBlank{
                if UserModel.main.profilepic.isBlank{
                    let vc = ProfilePictureVC.instantiate(fromAppStoryboard: .ProfileSetting)
                    vc.isEmmaUser = pal.isPuurIUser ?? false
                    self.navigationController?.pushViewController(vc, animated: true)
                }else if UserModel.main.email.isBlank{
                    let vc = ProfileSettingEmailVC.instantiate(fromAppStoryboard: .ProfileSetting)
                    vc.onboardingEmailFlow = false
                    vc.isFromHome = false
                    vc.isEmmaUser = pal.isPuurIUser ?? false
                    self.navigationController?.pushViewController(vc, animated: true)
                }else{
                    ProfileSettingVM.shared.bookPUUR {[weak self] (status, msg,code) in
                        guard let self = self else {return}
                        SocketIOManager.shared.emitSendMessage(params: ["opponentId" :pal.id]) { status in }
                        if status {
                            AnalyticsManager.shared.trackEvent(name: "PUUR_Invitation_Booked", parameters: [
                                "Userid": UserModel.main.uid,
                                "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
                            ])
                            
                            if ProfileSettingVM.shared.bookPuurData.repeatPuurId.count > 0 {
                                let params : JSONDictionary = [ApiKey.pageNo: 1, ApiKey.limit: 500, ApiKey.repeatPuurId: ProfileSettingVM.shared.bookPuurData.repeatPuurId]
                                CalendarInvitationVM.shared.fetchParentChildList(params: params) { (json) in
                                    let list = json[ApiKey.data][ApiKey.requestList].arrayValue.filter({$0["status"] != "Conflict"})
                                    let fs = list.first
                                    let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                                                   format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                                    for value in list {
                                        let status = value["status"].stringValue
                                        var statusValue = ""
                                        if status == "Accepted" || status == "Initiated"{
                                            statusValue = "✅"
                                        }else if status == "Invited" {
                                            statusValue = "❓"
                                        }else if status == "Declined" || status == "Expired"{
                                            statusValue = "✖️"
                                        }else{
                                            statusValue = ""
                                        }
                                        CalendarInvitationVM.shared.createEventWithPuurId(status: statusValue, startDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), endDate: CommonFunctions.utcToLocalDate(dateStr: value[ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), puurId: value[ApiKey.underScoreId].stringValue, name: self.pal.firstName + " " + self.pal.lastName, firstDate: firstSlot, completion: nil)
                                    }
                                }
                            }else if ProfileSettingVM.shared.bookPuurData.repeatPuur > 0 {
                                let params : JSONDictionary = [ApiKey.pageNo: 1, ApiKey.limit: 500, ApiKey.repeatPuurId: ProfileSettingVM.shared.bookPuurData.puurId]
                                CalendarInvitationVM.shared.fetchParentChildList(params: params) { (json) in
                                    let list = json[ApiKey.data][ApiKey.requestList].arrayValue.filter({$0["status"] != "Conflict"})
                                    let fs = list.first
                                    let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                                                   format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                                    for i in 0..<list.count{
                                        let status = list[i]["status"].stringValue
                                        var statusValue = ""
                                        if status == "Accepted" || status == "Initiated"{
                                            statusValue = "✅"
                                        }else if status == "Invited" {
                                            statusValue = "❓"
                                        }else if status == "Declined" || status == "Expired"{
                                            statusValue = "✖️"
                                        }else{
                                            statusValue = ""
                                        }
                                        CalendarInvitationVM.shared.createEventWithPuurId(status: statusValue, startDate: CommonFunctions.utcToLocalDate(dateStr: list[i][ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), endDate: CommonFunctions.utcToLocalDate(dateStr: list[i][ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ) ?? Date(), puurId: list[i][ApiKey.underScoreId].stringValue, name: self.pal.firstName + " " + self.pal.lastName, firstDate: firstSlot, completion: nil)
                                    }
                                }
                            }else { //weekly book
                                getAllSlots()
                                let status = ProfileSettingVM.shared.bookPuurData.status
                                var statusValue = ""
                                if status == .accepted || status == .initiated{
                                    statusValue = "✅"
                                }else if status == .invited {
                                    statusValue = "❓"
                                }else if status == .declined || status == .expired{
                                    statusValue = "✖️"
                                }else{
                                    statusValue = ""
                                }
                                let newSt = CommonFunctions.utcToLocalDate(dateStr: ProfileSettingVM.shared.bookPuurData.startTime?.toString(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) ?? "",
                                                                           format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                                CalendarInvitationVM.shared.createEventWithPuurId(status: statusValue, startDate: ProfileSettingVM.shared.bookPuurData.startTime ?? Date(),
                                                                                  endDate: ProfileSettingVM.shared.bookPuurData.endTime ?? Date(),
                                                                                  puurId: ProfileSettingVM.shared.bookPuurData.puurId,
                                                                                  name: self.pal.firstName + " " + self.pal.lastName, firstDate: newSt,
                                                                                  completion: nil)
                                
                                
                                
                                
                            }
                            UserModel.main.isFirstPuurScheduled = true
                            if UserModel.main.isFirstPuurScheduled {
                                self.moveToCalendar()
                            } else {
                                let vc = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
                                vc.isEmma = pal.isPuurIUser ?? false
                                self.navigationController?.pushViewController(vc, animated: true)
                                
                            }
                        }else {
                            self.delegate?.refreshSlotData()
                            self.navigationController?.popViewController(animated: true)
                        }
                    }                }
            } else {
                if self.isSlotUnavailable {
                    if let vc = self.navigationController?.viewControllers.first(where: {$0.isKind(of: ProfilePictureVC.self)}){
                        self.navigationController?.popToViewController(vc, animated: true)
                    }
                }else {
                    let vc = ProfileSettingNameVC.instantiate(fromAppStoryboard: .ProfileSetting)
                    vc.isEmmaUser = pal.isPuurIUser ?? false
                    self.navigationController?.pushViewController(vc, animated: true)
                }
            }
            
        }
    }
    
    func getAllSlots(){
        WebServices.getAllCalendarSlots(params: [:], loader: false,success: { (json) in
            DispatchQueue.backgroundQueueSync {
                self.savePuurEventsFromJson(json: json[ApiKey.data].arrayValue, isRepeatPuurSaving: true)
            }
        }) { (error, code) in
            printDebug("error is\(error.localizedDescription)")
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
    
    @IBAction func selectRecurrence(_ sender: UIButton) {
        let buttonArray = [noneBtn, weeklyBtn]
        buttonArray.forEach{
            $0?.isSelected = false
        }
        sender.isSelected = true
        selection = sender.tag
        if sender.tag == 0{
            noneBtn.backgroundColor = AppColors.rgb35_31_32
            noneBtn.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
            weeklyBtn.backgroundColor = .clear
            weeklyBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        }else {
            weeklyBtn.backgroundColor = AppColors.rgb35_31_32
            weeklyBtn.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
            noneBtn.backgroundColor = .clear
            noneBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        }
    }
    
    
    private func moveToCalendar() {
        if self.tabBarController?.selectedIndex == 2 {
            self.navigationController?.popToRootViewController(animated: true)
            if let rootVC = self.tabBarController?.viewControllers?[2] as? UINavigationController{
                let vc = rootVC.children.last
                if vc is CalendarVC {
                    if let root = vc as? CalendarVC {
                        root.showAndRefreshDataForDate(date: self.selectedSlot.startTime.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) ?? Date())
                    }
                }
            }
        }
        else {
            AppUserDefaults.save(value: self.selectedSlot.startTime,
                                 forKey: .bookDate)
            AppUserDefaults.save(value: true, forKey: .isbookScreen)
            self.tabBarController?.selectedIndex = 2
        }
    }
    
    func weeklyDatesBetween(startDate: Date, endDate: Date) -> [Date] {
        let calendar = Calendar.current
        
        // Ensure endDate is after startDate
        guard endDate >= startDate else {
            return []
        }
        
        var weeklyDates: [Date] = []
        
        // Find the start of the week for the startDate
        guard let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: startDate)?.start else {
            return []
        }
        
        // Find the start of the week for the endDate
        guard let endOfWeek = calendar.dateInterval(of: .weekOfYear, for: endDate)?.start else {
            return []
        }
        
        // Iterate through weeks
        var currentWeekStart = startOfWeek
        while currentWeekStart <= endOfWeek {
            weeklyDates.append(currentWeekStart)
            guard let nextWeekStart = calendar.date(byAdding: .weekOfYear, value: 1, to: currentWeekStart) else {
                break
            }
            currentWeekStart = nextWeekStart
        }
        
        return weeklyDates
    }
}

extension SlotConfirmationVC{
    func savePuurEventsFromJson(json:[JSON],isRepeatPuurSaving:Bool = false){
        var copy = json
        copy.removeAll(where: {($0[ApiKey.status].stringValue == "Conflict")})
        if !isRepeatPuurSaving{
            copy.removeAll(where: {!($0[ApiKey.repeatPuurId].stringValue.isEmpty)})
        }
        let group = DispatchGroup()
        let fs = copy.first
        let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                       format: .yyyyMMddTHHmmssSSSZ) ?? Date()
        for each in copy{
            if each[ApiKey.repeatPuur].intValue == 2 && !isRepeatPuurSaving {
            }else{
                group.enter()
                let status = each["status"].stringValue
                var statusValue = ""
                if status == "Accepted" || status == "Initiated"{
                    statusValue = "✅"
                }else if status == "Invited" {
                    statusValue = "❓"
                }else if status == "Declined" || status == "Expired"{
                    statusValue = "✖️"
                }else{
                    statusValue = ""
                }
                let palName = each["from"].stringValue == UserModel.main.uid ? each["palName"].stringValue : each["userName"].stringValue
                
                PUURCalendar.instance.updateLocalCalendar(status:statusValue,startDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.startTime].stringValue,
                                                                                                                       format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                          endDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.endTime].stringValue,
                                                                                                  format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                          notes: each[ApiKey.underScoreId].stringValue,
                                                          title: palName,
                                                          puurID: each[ApiKey.underScoreId].stringValue,
                                                          reocurenceRule: nil, firstDate: firstSlot){
                    group.leave()
                }
            }
        }
        group.notify(queue: .main) {
            
            self.removeCancelledEvents(json: json,month: AppDateFormatter.instance.getMonth(date: json.first?[ApiKey.startTime].stringValue ?? ""))
        }
        printDebug("sucess_upcoming_savedd")
    }
    
    func removeCancelledEvents(json:[JSON],month:Int){
        let currentDate = Date()
        let currentMonth = Calendar.current.component(.month, from: currentDate)
        PUURCalendar.instance.deleteCancelledEvents(json: json, month: currentMonth)
    }
}
