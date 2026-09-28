//
//  PuurListinerVC+TwoQuesFlow.swift
//  Puur
//
//  Created by Admin on 30/03/23.
//

import UIKit

//MARK:- Table View Delegate and Date source methods
//======================================================
extension PuurListenerVC : UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch AppConstants.switchChatRole{
            
        case .listener:
            if !isNewPuur{
                return PuurListenerViewModel.shared.startMsges ? 4 : rows
            }else{
                //need to write cases for new puur listiner
                if !PuurListenerViewModel.shared.isNewPuurSelection{
                    return 2 //For showing only msg and mode of selection
                }else{
                    return PuurListenerViewModel.shared.startMsges ? 4 : newPuurrows
                }
            }
            
        case .sharer:
            if !isNewPuur{
                if sharerRows == -1 {
                    return 1
                }else {
                    if sharerRows < 4 && showSharerEndMessage{
                        return (sharerRows + 1) + 2
                    }else{
                        return sharerRows == 4 ? (sharerRows + 1) + 2 : sharerRows + 2
                    }
                    
                }
            }else{
                //need to write cases for new puur sharer
                if newsharerRows == -1 {
                    return 2
                }else if newsharerRows == -3 {
                    return 1
                }else {
                    if newsharerRows < 4 && showSharerEndMessage{
                        return (newsharerRows + 1) + 1
                    }else{
                        return newsharerRows == 3 ? (newsharerRows + 1) + 2 : newsharerRows + 2
                    }
                    
                }
            }
        case .new,.old,.none: return 0
        }
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        let footerView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.size.width, height: 50))
        return footerView
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 50
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch AppConstants.switchChatRole{
        case .listener:
            if !isNewPuur{
                if PuurListenerViewModel.shared.startMsges{
                    if indexPath.row == 0 || indexPath.row == 2 {
                        let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                        if (indexPath.row == 2){
                            cell.descriptionLabel.font =  AppFonts.SourceSansProRegular.withSize(16)
                            cell.descriptionLabel.attributedText = setupBeginAttributedText(optionsText: listenerStartMsg)
                        }else {
                            cell.descriptionLabel.font =  AppFonts.SourceSansProSemiBold.withSize(16)
                            cell.descriptionLabel.text = "\nLet’s begin!\nYou will lead PUUR breath."
                            cell.descriptionLabel.setLineSpacing(lineSpacing: 0)
                        }
                        return cell
                    } else if (indexPath.row == 3){
                        let cell = tableView.dequeueCell(with: ButtonCell.self)
                        cell.nextBtn.setTitle("BEGIN", for: .normal)
                        cell.nextBtn.isEnabled = false
                        cell.nextBtn.backgroundColor = AppColors.BeginDisabled
                        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
                            cell.nextBtn.isEnabled = true
                            cell.nextBtn.backgroundColor = AppColors.rgb49_50_53
                        }
                        
                        if callbackCount < 2 {
                            callbackCount += 1
                            tableView.scrollToTopp()
                        }else{
                            printDebug(callbackCount)
                        }
                        
                        cell.didTap = { [weak self] in
                            guard let self else {return}
                            PuurListenerViewModel.shared.startMsges = false
                            self.rows = 3
                            let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                            
                            let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                            FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":false])
                            
                            SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId]) { status in
                            }
                            if self.isNewPuur{
                                self.timeCount = 5 * 60
                            }else{
                                self.timeCount = 7 * 60
                            }
                            self.timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.runTimeCode), userInfo: nil, repeats: true)
                            RunLoop.current.add(timer ?? Timer(), forMode: .common)
                            
                            self.state += 1
                            RunLoop.current.add(timer ?? Timer(), forMode: .common)
                        }
                        return cell
                    } else {
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        if (self.state >= 5){
                            cell.msgLabel.text = messages2
                        }else{
                            cell.msgLabel.text = messages
                        }
                        cell.bottmHintHeight.constant = 0
                        cell.bottomHintLabel.text = ""
                        return cell
                    }
                }else {
                    if indexPath.row == rows - 1 && rows <= 7  && !isDoneTapped{
                        let cell = tableView.dequeueCell(with: ButtonCell.self)
                        if self.rows == 7 {
                            if (self.state > 6){
                                cell.nextBtn.setTitle("DONE", for: .normal)
                            }else{
                                cell.nextBtn.setTitle("SWITCH", for: .normal)
                                printDebug("1-1")
                            }
                        }else {
                            cell.nextBtn.setTitle("NEXT", for: .normal)
                        }
                        cell.didTap = { [weak self] in
                            guard let self else {return}
                            if cell.nextBtn.currentTitle == "DONE" {
                                printDebug("self.state \(self.state)")
                                self.doneTapped(playDing: false, hitNextState: true)
                                return
                            }
                            if self.rows == 7 {
                                printDebug("switch state \(self.state)")
                                if (self.state > 10){
                                    let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                  
                                    let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                    FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":false])
                                    
                                    SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":false]) { status in
                                    }
                                }else {
                               
                                    let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                    let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                    FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":false])
                                    
                                    SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":false]) { status in
                                        DispatchQueue.main.async {
                                            self.newsharerRows = 0
                                            self.changingUserState = true
                                            self.state += 1
                                            self.changingTosharer = true
                                            self.onSwitchTimer = true
                                            AppConstants.switchChatRole = .sharer
                                            self.chatType = .sharer
                                            self.listenerTableView.reloadData()
                                        }
                                    }
                                    //write here for autoSwitch
                                }
                            }
                            if (self.rows < 7){
                                self.rows = self.rows + 1
                                printDebug("state is \(self.state)")
                               
                                let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":false])
                                
                                SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":false]) { status in
                                }
                                self.state += 1
                            }
                        }
                        return cell
                    }
                    else if indexPath.row == rows - 1 && rows <= 7  && isDoneTapped{
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        cell.topHeight.constant = 10
                        cell.msgLabel.text = "\(self.otherName), let’s take a gentle breath in; hold it for 4. Wiggle our wonderfully made toes and fingers, and slowly exhale: 3, 2, 1."
                        let textFont = AppFonts.SourceSansProSemiBold.withSize(16)
                        cell.bottomHintLabel.font = textFont
                        let normalText = "After PUUR session, feel free to hang out to enjoy 'locker room time.'"
                        let paragraphStyle = NSMutableParagraphStyle()
                        paragraphStyle.alignment = .center
                        paragraphStyle.lineSpacing = 0
                        let attributes = [NSAttributedString.Key.font: textFont as Any, NSAttributedString.Key.paragraphStyle: paragraphStyle]
                        let attrText = NSAttributedString(string: normalText, attributes: attributes)
                        cell.bottomHintLabel.attributedText = attrText
                        cell.bottmHintHeight.constant = 70
                        return cell
                    }
                    else if indexPath.row == rows - 2{
                        let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                        if (self.rows == 7){
                            if (state > 6)
                            {
                                if self.isDoneTapped {
                                    cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                                } else {
                                    cell.descriptionLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
                                }
                                printDebug("closing229")
                                cell.descriptionLabel.attributedText = setupAttributedText(optionsText: self.isDoneTapped ? "\(UserModel.main.firstName), please lead closing PUUR breath." : labelDoneMsg)
                            }else{
                                cell.descriptionLabel.attributedText = setupAttributedText(optionsText: labelSwitchMsg)
                            }
                        }else{
                            if self.isDoneTapped {
                                cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                                cell.descriptionLabel.attributedText =  setupAttributedEndText()
                            }else{
                                cell.descriptionLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
                                cell.descriptionLabel.attributedText = setupAttributedText(optionsText: labelMsg)
                            }
                        }
                        return cell
                    } else {
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        let Lmsges = ["\(self.otherName), \(LocalizedString.msg1.localized)", LocalizedString.msg2.localized,LocalizedString.msg5.localized, LocalizedString.msg6.localized, LocalizedString.msg7.localized]
                        cell.msgLabel.text = Lmsges[indexPath.row]
                      
                        if indexPath.row == 0 && !isHeightUpadted{
                            isHeightUpadted = true
                            cell.topHeight.constant = 20 //need to fix
                        }else{
                            cell.topHeight.constant = 10 // blue msgsssssssss
                        }
                        cell.layoutIfNeeded()
                        return cell
                    }
                }
            }else{
                ///FOR showing mode of puur
                if !PuurListenerViewModel.shared.isNewPuurSelection {
                    if indexPath.row == 0  {
                        let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                        cell.descriptionLabel.attributedText = sharerStartMsg
                        return cell
                    }else if !PuurListenerViewModel.shared.isSwitchTap {
                        let cell = tableView.dequeueCell(with: QuestionSelCells.self)
                        
                        return cell
                    }else{
                        return UITableViewCell()
                    }
                }else if PuurListenerViewModel.shared.startMsges{ ///FOR showing PUUR breathe Begin Button
                    if indexPath.row == 0 || indexPath.row == 2 {
                        let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                        if (indexPath.row == 2){
                            cell.descriptionLabel.font =  AppFonts.SourceSansProRegular.withSize(16)
                            cell.descriptionLabel.attributedText = setupBeginAttributedText(optionsText: listenerStartMsg)
                        }else {
                            cell.descriptionLabel.font =  AppFonts.SourceSansProSemiBold.withSize(16)
                            cell.descriptionLabel.text = "\nLet’s begin!\nYou will lead PUUR breath."
                            cell.descriptionLabel.setLineSpacing(lineSpacing: 0)
                        }
                        return cell
                    } else if (indexPath.row == 3){
                        let cell = tableView.dequeueCell(with: ButtonCell.self)
                        cell.nextBtn.setTitle("BEGIN", for: .normal)
                        cell.nextBtn.isEnabled = false
                        cell.nextBtn.backgroundColor = AppColors.BeginDisabled
                        DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
                            cell.nextBtn.isEnabled = true
                            cell.nextBtn.backgroundColor = AppColors.rgb49_50_53
                        }
                   
                        if callbackCount < 2 {
                            callbackCount += 1
                            tableView.scrollToTopp()
                        }
                        
                        cell.didTap = { [weak self] in
                            guard let self else {return}
                            let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                            PuurListenerViewModel.shared.startMsges = false
                            self.newPuurrows = 3
                            if self.state == 2{
                           
                                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"3","opponentId" :opponentId,"autoSwitchDone":false])
                                
                                let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                SocketIOManager.shared.emitCallState(params: [ApiKey.state : 3, "opponentId" :opponentId,"autoSwitchDone":false]) { status in
                                }
                                self.state += 2
                            }else{
                               
                                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":false])
                                
                                SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":false]) { status in
                                }
                                self.state += 1
                            }
                            if self.isNewPuur{
                                self.timeCount = 5 * 60
                            }else{
                                self.timeCount = 7 * 60
                            }
                            self.timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.runTimeCode), userInfo: nil, repeats: true)
                            RunLoop.current.add(timer ?? Timer(), forMode: .common)
                            
                        }
                        return cell
                    } else {
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        if (self.state >= 2){
                            cell.msgLabel.text = messages2
                        }else{
                            cell.msgLabel.text = messages
                        }
                        cell.bottmHintHeight.constant = 0
                        cell.bottomHintLabel.text = ""
                        return cell
                    }
                }//FOR TWO questionss in new PUUR
                else{
                    if indexPath.row == newPuurrows - 1 && newPuurrows <= 5  && !isDoneTapped{
                        let cell = tableView.dequeueCell(with: ButtonCell.self)
                        if self.newPuurrows == 4 {
                            if (self.state > 3){
                                cell.nextBtn.setTitle("DONE", for: .normal)
                            }else{
                                cell.nextBtn.setTitle("SWITCH", for: .normal)
                                printDebug("2-2") //newPUUR
                                newPuurrows = 4
                                
                            }
                        }else {
                            cell.nextBtn.setTitle("NEXT", for: .normal)
                        }
                        cell.didTap = { [weak self] in
                            guard let self else {return}
                            if cell.nextBtn.currentTitle == "DONE" {
                                printDebug("self.state \(self.state)")
                                self.doneTapped(playDing: false, hitNextState: true)
                                return
                            }
                            if self.newPuurrows == 4 {
                                printDebug("switch state \(self.state)")
                                if (self.state > 3){
                                    let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                    let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                 
                                    FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":false])
                                    
                                    SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":false]) { status in
                                    }
                                }else {
                                  
                                    let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                    let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                    FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":false])
                                    
                                    SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":false]) { status in
                                        DispatchQueue.main.async {
                                            self.changingUserState = true
                                            self.state += 1
                                            self.changingTosharer = true
                                            self.onSwitchTimer = true
                                            AppConstants.switchChatRole = .sharer
                                            self.chatType = .sharer
                                            self.newsharerRows = -3
                                            self.listenerTableView.reloadData()
                                        }
                                    }
                                }
                            }
                            if (self.newPuurrows < 4){
                                let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                self.newPuurrows = self.newPuurrows + 1
                                printDebug("state is--> \(self.state)")
                      
                                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":false])
                                
                                SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":false]) { status in
                                }
                                self.state += 1
                            }
                        }
                        return cell
                    }
                    else if indexPath.row == newPuurrows - 1 && newPuurrows <= 4  && isDoneTapped{
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        cell.topHeight.constant = 10
                        cell.msgLabel.text = "\(self.otherName), let’s take a gentle breath in; hold it for 4. Wiggle our wonderfully made toes and fingers, and slowly exhale: 3, 2, 1."
                        let textFont = AppFonts.SourceSansProSemiBold.withSize(16)
                        cell.bottomHintLabel.font = textFont
                        let normalText = "After PUUR session, feel free to hang out to enjoy 'locker room time.'"
                        let paragraphStyle = NSMutableParagraphStyle()
                        paragraphStyle.alignment = .center
                        paragraphStyle.lineSpacing = 0
                        let attributes = [NSAttributedString.Key.font: textFont as Any, NSAttributedString.Key.paragraphStyle: paragraphStyle]
                        let attrText = NSAttributedString(string: normalText, attributes: attributes)
                        cell.bottomHintLabel.attributedText = attrText
                        cell.bottmHintHeight.constant = 70
                        return cell
                    }
                    else if indexPath.row == newPuurrows - 2{
                        let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                        if (self.newPuurrows == 4){
                            if (state > 3)
                            {
                                if self.isDoneTapped {
                                    cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                                } else {
                                    cell.descriptionLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
                                }
                                printDebug("closing431")
                                cell.descriptionLabel.attributedText = setupAttributedText(optionsText: self.isDoneTapped ? "\(UserModel.main.firstName), please lead closing PUUR breath." : labelDoneMsg)
                            }else{
                                cell.descriptionLabel.attributedText = setupAttributedText(optionsText: labelSwitchMsg)
                            }
                        }else{
                            if self.isDoneTapped {
                                cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                                cell.descriptionLabel.attributedText = setupAttributedEndText()
                            }else{
                                cell.descriptionLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
                                cell.descriptionLabel.attributedText = setupAttributedText(optionsText: labelMsg)
                            }
                        }
                        return cell
                    } else {
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        let value = PuurListenerViewModel.shared.spinningValue
                        let finalValue = CommonFunctions.removeLeadingNumbers(from: value)
                        var msg = ""
                        if finalValue.lowercased() == "surprise" {
                            let indexValue = CommonFunctions.getLeadingNumbers(from: value)
                            let supriseMsg = CommonFunctions.getSupriseMsg(index: Int(indexValue) ?? 0)
                            msg = supriseMsg
                        }else{
                            msg = "When was the last time you felt \(value), and how did it feel in your body?"
                        }
                        
                        //NEW suprise condition
                        let Lmsgs = [ msg,
                                     "Now that you’ve been heard with empathy, what does love, joy and gratitude feel like in your body?"]
                        
                        cell.msgLabel.text = Lmsgs[indexPath.row]
                        cell.bottmHintHeight.constant = 0
                        if indexPath.row == 0{
                            cell.topHeight.constant = 20
                        }else{
                            cell.topHeight.constant = 10
                        }
                        cell.layoutIfNeeded()
                        return cell
                    }
                }
            }
            
        case .sharer:
            if !isNewPuur{
                if sharerRows == -1 {
                    let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                    if changingUserState && (self.state >= 5){
                        let normalText = "\nLet’s begin! \(otherName) will lead PUUR breath.\n\nAfter listener says, “Please let me know when you are ready,” say:\n\n"
                        let boldText  = "“Thank you, \(otherName), for being my PUUR Pal and for your kindness to listen to my PUUR story. I'm ready.”"
                        let paragraphStyle = NSMutableParagraphStyle()
                        paragraphStyle.alignment = .center
                        paragraphStyle.lineSpacing = 0
                        
                        let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                      NSAttributedString.Key.paragraphStyle: paragraphStyle
                        ]
                        let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                        let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                     NSAttributedString.Key.paragraphStyle: paragraphStyle
                        ]
                        let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                        attributedString.append(boldString)
                        cell.descriptionLabel.attributedText = attributedString
                    }else{
                        //cell.descriptionLabel.attributedText = sharerStartMsg
                        let normalText = "\nLet’s begin! \(otherName) will lead PUUR breath.\n\nAfter listener says, “Please let me know when you are ready,” say:\n\n"
                        let boldText  = "“Thank you, \(otherName), for being my PUUR Pal and for your kindness to listen to my PUUR story. I'm ready.”"
                        let paragraphStyle = NSMutableParagraphStyle()
                        paragraphStyle.alignment = .center
                        paragraphStyle.lineSpacing = 0
                        let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                      NSAttributedString.Key.paragraphStyle: paragraphStyle
                        ]
                        let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                        let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                     NSAttributedString.Key.paragraphStyle: paragraphStyle
                        ]
                        let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                        attributedString.append(boldString)
                        cell.descriptionLabel.attributedText = attributedString
                    }
                    return cell
                } else {
                    if indexPath.row == (sharerRows + 2) && showSharerEndMessage {
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        cell.msgLabel.text = endLitsnerMessage
                        cell.bottmHintHeight.constant = 0
                        cell.bottomHintLabel.text = ""
                        cell.bottomHintLabel.textAlignment = .center
                        if self.isDoneTapped{
                            let textFont = AppFonts.SourceSansProRegular.withSize(16)
                            cell.bottomHintLabel.font = textFont
                            let normalText = "\(self.otherName) will lead closing PUUR breath.\n\n"
                            printDebug("closing529")
                            let boldText  = "After PUUR session, feel free to hang out to enjoy 'locker room time.'"
                            let paragraphStyle = NSMutableParagraphStyle()
                            paragraphStyle.alignment = .center
                            paragraphStyle.lineSpacing = 0
                            let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                          NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                            let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                         NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                            attributedString.append(boldString)
                            cell.bottomHintLabel.attributedText = attributedString
                            cell.bottmHintHeight.constant = 70
                        }
                        return cell
                    }
                    if indexPath.row == 0 {
                        let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                        let normalText = "\nLet’s begin! \(otherName) will lead PUUR breath.\n\nAfter listener says, “Please let me know when you are ready,” say:\n\n"
                        let boldText  = "“Thank you, \(otherName), for being my PUUR Pal and for your kindness to listen to my PUUR story. I'm ready.”"
                        let paragraphStyle = NSMutableParagraphStyle()
                        paragraphStyle.alignment = .center
                        paragraphStyle.lineSpacing = 0
                        
                        let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                      NSAttributedString.Key.paragraphStyle: paragraphStyle
                        ]
                        let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                        let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                     NSAttributedString.Key.paragraphStyle: paragraphStyle
                        ]
                        let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                        attributedString.append(boldString)
                        cell.descriptionLabel.attributedText = attributedString
                        //sharerStartMsg
                        return cell
                    }
                    else if indexPath.row == 6{
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        cell.msgLabel.text = endLitsnerMessage
                        cell.bottmHintHeight.constant = 0
                        cell.bottomHintLabel.text = ""
                        cell.bottomHintLabel.textAlignment = .center
                        if self.isDoneTapped{
//                            cell.topHeight.constant = 12
//                            cell.bottomHintTop.constant = -10
                            let textFont = AppFonts.SourceSansProRegular.withSize(16)
                            cell.bottomHintLabel.font = textFont
                            printDebug("closing582")
                            let normalText = "\(self.otherName) will lead closing PUUR breath.\n\n"
                            let boldText  = "After PUUR session, feel free to hang out to enjoy 'locker room time.'"
                            let paragraphStyle = NSMutableParagraphStyle()
                            paragraphStyle.alignment = .center
                            paragraphStyle.lineSpacing = 0
                            
                            let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                          NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                            let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                         NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                            attributedString.append(boldString)
                            cell.bottomHintLabel.attributedText = attributedString
                            cell.bottmHintHeight.constant = 70
                        }
                        return cell
                    }
                    else {
                        let cell = tableView.dequeueCell(with: SharerChatCell.self)
                        cell.chatMsgLabel.text = msges[indexPath.row - 1]
                        let data = sharerArray.first ?? ""
                        if indexPath.row == 1{
                            if sharerRows > 0{
                                cell.descriptionLabel.text = ""
                            }else{
                                if isDoneTapped{
                                    cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                                    cell.descriptionLabel.text = "Here's how to wrap up your share"
                                }else{
                                    printDebug("1111")
                                    cell.descriptionLabel.attributedText = setupThankyouAttributedText(optionsText: data)
                                }
                            }
                        }
                        else if indexPath.row == 5{
                            cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                            cell.descriptionLabel.text = "Here's how to wrap up your share" //CallerSide first Switch
                        }
                        else{
                            let noOfRows = sharerRows == 4 ? (sharerRows + 1) + 2 : sharerRows + 2
                            if (noOfRows - 1) == indexPath.row {
                                if isDoneTapped{
                                    cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                                    cell.descriptionLabel.text = "Here's how to wrap up your share"
                                }else{
                                    printDebug("111122222")
                                    cell.descriptionLabel.attributedText = setupThankyouAttributedText(optionsText: LocalizedString.msg9.localized)
                                }
                            } else {
                                cell.descriptionLabel.text = nil
                            }
                        }
                        return cell
                    }
                }
            }else{
                if newsharerRows == -1{
                    var newTap = false
                    if indexPath.row == 0{
                        let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                        cell.descriptionLabel.attributedText = sharerStartMsg
                        return cell
                    }else{
                        let cell = tableView.dequeueCell(with: QuestionSelCells.self)
                        cell.newQuesTap = {[weak self] in
                            if newTap {
                                return
                            }else{
                                newTap = true
                            }
                            guard let self else {return}
                            cell.oldQuesBtn.isEnabled = false
                            if isOtherUserPhoneUnlocked{
                                cell.newPuurBack.backgroundColor = AppColors.pickerSelection
                                let generator = UINotificationFeedbackGenerator()
                                generator.notificationOccurred(.success)
                                self.countIncrease = true
                                let arr = self.puurData.emotions//.shuffled()
                                let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                                FirebaseCallsController.shared.saveCallState(channelId: idd,
                                                                             dict: ["state":"-2",
                                                                                    "newPuur":true,
                                                                                    "shuffled":arr,"opponentId" :opponentId])
                                
                                SocketIOManager.shared.emitCallStatee(params: [ApiKey.state : -2,"opponentId" :opponentId, "newPuur":true,"shuffled":arr]) { status in
                                    //self.callNewPuurAPI(isNewPuur: true,emotionArray: arr)
                                }
                                self.callNewPuurAPI(isNewPuur: true,emotionArray: arr)
                                self.saveCallRecord(callType: "puur")
                                puurType = "puur"
                            }else{
                                self.showUserJoinedAlert(PuurType: "PUUR")
                                newTap = false
                                cell.oldQuesBtn.isEnabled = true
                            }
                        }
                        cell.oldQuesTap = {[weak self] in
                            if newTap {
                                return
                            }else{
                                newTap = true
                            }
                            guard let self else {return}
                            if isOtherUserPhoneUnlocked{
                                self.saveCallRecord(callType: "puur+")
                                puurType = "puur+"
                                cell.oldPuurBAck.backgroundColor = AppColors.pickerSelection
                                let generator = UINotificationFeedbackGenerator()
                                generator.notificationOccurred(.success)
                                let arr = self.puurData.emotions//.shuffled()
                                self.callNewPuurAPI(isNewPuur: false, emotionArray: arr)
                                self.isNewPuur = false
                                self.countIncrease = false
                               
                                let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                               
                                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"-2","newPuur":false,"opponentId" :opponentId])
                                
                                SocketIOManager.shared.emitCallState(params: [ApiKey.state : -2, "opponentId" :opponentId,"newPuur":false]) { status in
                                }
                                if self.puurData.sharer == UserModel.main.uid {
                                    AppConstants.switchChatRole = .sharer
                                    self.chatType = .sharer
                                }else{
                                    AppConstants.switchChatRole = .listener
                                    self.chatType = .listener
                                }
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                    self.listenerTableView.reloadData()
                                }
                            }else{
                                self.showUserJoinedAlert(PuurType: "PUUR+")
                                newTap = false
                            }
                        }
                        return cell
                    }
                }else if newsharerRows == -3 {
                    let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                    let normalText = "\nLet’s begin! \(otherName) will lead PUUR breath.\n\nAfter listener says, “Please let me know when you are ready,” say:\n\n"
                    let boldText  = "“Thank you, \(otherName), for being my PUUR Pal and for your kindness to listen to my PUUR story. I'm ready.”"
                    
                    let paragraphStyle = NSMutableParagraphStyle()
                    paragraphStyle.alignment = .center
                    paragraphStyle.lineSpacing = 0
                    let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                  NSAttributedString.Key.paragraphStyle: paragraphStyle]
                    let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                    let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                 NSAttributedString.Key.paragraphStyle: paragraphStyle
                    ]
                    let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                    attributedString.append(boldString)
                    cell.descriptionLabel.attributedText = attributedString
                    return cell
                }else{///SHARER SIDE MSGS
                    if indexPath.row == (newsharerRows + 1) && showSharerEndMessage {
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        cell.msgLabel.text = endLitsnerMessage
                        cell.bottmHintHeight.constant = 0
                        cell.bottomHintLabel.text = ""
                        cell.bottomHintLabel.textAlignment = .center
                        if self.isDoneTapped{
//                            cell.topHeight.constant = 12
//                            cell.bottomHintTop.constant = 10
                            let textFont = AppFonts.SourceSansProRegular.withSize(16)
                            cell.bottomHintLabel.font = textFont
                            let normalText = "\(self.otherName) will lead closing PUUR breath.\n\n"
                            printDebug("closing760")
                            let boldText  = "After PUUR session, feel free to hang out to enjoy 'locker room time.'"
                            let paragraphStyle = NSMutableParagraphStyle()
                            paragraphStyle.alignment = .center
                            paragraphStyle.lineSpacing = 0
                            
                            let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                          NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                            let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                         NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                            attributedString.append(boldString)
                            cell.bottomHintLabel.attributedText = attributedString
                            cell.bottmHintHeight.constant = 70
                        }
                        return cell
                    }
                    if indexPath.row == 0 {
                        let cell = tableView.dequeueCell(with: StartChatLabelCell.self)
                        if (self.state >= 1){
                            let normalText = "\nLet’s begin! \(otherName) will lead PUUR breath.\n\nAfter listener says, “Please let me know when you are ready,” say:\n\n"
                            let boldText  = "“Thank you, \(otherName), for being my PUUR Pal and for your kindness to listen to my PUUR story. I'm ready.”"
                            let paragraphStyle = NSMutableParagraphStyle()
                            paragraphStyle.alignment = .center
                            paragraphStyle.lineSpacing = 0
                            
                            let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                          NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                            let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                         NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                            attributedString.append(boldString)
                            cell.descriptionLabel.attributedText = attributedString
                        }else{
                            cell.descriptionLabel.attributedText = sharerStartMsg
                        }
                        return cell
                    }
                    else if indexPath.row == 3{
                        let cell = tableView.dequeueCell(with: ChatCell.self)
                        cell.topHeight.constant = 10
                        cell.msgLabel.text = endLitsnerMessage
                        cell.bottmHintHeight.constant = 0
                        cell.bottomHintLabel.text = ""
                        cell.bottomHintLabel.textAlignment = .center
                        if self.isDoneTapped{
                            let textFont = AppFonts.SourceSansProRegular.withSize(16)
                            cell.bottomHintLabel.font = textFont
                            let normalText = "\(self.otherName) will lead closing PUUR breath.\n\n"
                            printDebug("closing815")
                            let boldText  = "After PUUR session, feel free to hang out to enjoy 'locker room time.'"
                            let paragraphStyle = NSMutableParagraphStyle()
                            paragraphStyle.alignment = .center
                            paragraphStyle.lineSpacing = 0
                            
                            let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(16),
                                          NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let attributedString = NSMutableAttributedString(string:normalText,attributes: attrs1)
                            let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(16),
                                         NSAttributedString.Key.paragraphStyle: paragraphStyle
                            ]
                            let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                            attributedString.append(boldString)
                            cell.bottomHintLabel.attributedText = attributedString
                            cell.bottmHintHeight.constant = 70
                        }
                        return cell
                    }
                    else {
                        let cell = tableView.dequeueCell(with: SharerChatCell.self)
                        //NEW suprise condition
                        let value = PuurListenerViewModel.shared.spinningValue
                        let finalValue = CommonFunctions.removeLeadingNumbers(from: value)
                        var msgV = ""
                        if finalValue.lowercased() == "surprise" {
                            let indexValue = CommonFunctions.getLeadingNumbers(from: value)
                            let supriseMsg = CommonFunctions.getSupriseMsg(index: Int(indexValue) ?? 0)
                            msgV = supriseMsg
                        }else{
                            msgV = "When was the last time you felt \(value), and how did it feel in your body?"
                        }
                        
                        let msg = [ msgV,
                                     "Now that you’ve been heard with empathy, what does love, joy and gratitude feel like in your body?"]

                        cell.chatMsgLabel.text = msg[indexPath.row - 1]
                        if indexPath.row == 1{
                            let msgg =  NewPuurSharerArray.first ?? ""
                            printDebug("11113333333")
                            cell.descriptionLabel.attributedText = setupThankyouAttributedText(optionsText: msgg)
                            if newsharerRows > 0{
                                if newsharerRows == 1 && isDoneTapped{
                                    cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                                    cell.descriptionLabel.text = "Here's how to wrap up your share"
                                }else{
                                    cell.descriptionLabel.text = ""
                                }
                            }else{
                                printDebug("1111444444")
                                cell.descriptionLabel.attributedText = setupThankyouAttributedText(optionsText: msgg)
                            }
                        }
                        else if indexPath.row == 2{
                            cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                            cell.descriptionLabel.text = "Here's how to wrap up your share"
                        }
                        else{
                            let noOfRows = newsharerRows == 4 ? (newsharerRows + 1) + 2 : newsharerRows + 2
                            if (noOfRows - 1) == indexPath.row {
                                printDebug("11115555555")
                                cell.descriptionLabel.attributedText = setupThankyouAttributedText(optionsText: LocalizedString.msg9.localized)
                            } else {
                                if isDoneTapped{
                                    cell.descriptionLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
                                    cell.descriptionLabel.text = "Here's how to wrap up your share"
                                }else{
                                    cell.descriptionLabel.text = nil
                                }
                            }
                        }
                        return cell
                    }
                }
            }
        case .new,.old,.none: return UITableViewCell()
        }
    }
}

extension PuurListenerVC {
    func setupAttributedText(optionsText: String) -> NSAttributedString {

        let attributedString = NSMutableAttributedString(string: optionsText)

        let fontSize: CGFloat = 16.0
        let boldFont = AppFonts.SourceSansProSemiBold.withSize(fontSize - 1)

        let boldWords = [
            "Courageous Share",
            "NEXT",
            "SWITCH",
            "DONE"
        ]

        for word in boldWords {
            let range = (optionsText as NSString).range(of: word)
            if range.location != NSNotFound {
                attributedString.addAttribute(.font, value: boldFont, range: range)
                attributedString.addAttribute(.foregroundColor, value: UIColor.black, range: range)
            }
        }

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        paragraphStyle.lineSpacing = 0

        attributedString.addAttribute(
            .paragraphStyle,
            value: paragraphStyle,
            range: NSRange(location: 0, length: attributedString.length)
        )

        return attributedString
    }


    
    func setupThankyouAttributedText(optionsText: String) -> NSAttributedString{
        let underlineAttriString = NSMutableAttributedString(string: optionsText)
        let fontSize =  16.0
        let range1 = (optionsText as NSString).range(of: "Thank You")
        let boldFontSize = fontSize - 1
        let fontName  = AppFonts.SourceSansProSemiBold.withSize(boldFontSize)
        underlineAttriString.addAttribute(NSAttributedString.Key.font, value: fontName, range: range1)
        underlineAttriString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.black, range: range1)
        ///`Added equal  line spacig to the bold text
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .center
        paragraphStyle.lineSpacing = 0
        underlineAttriString.addAttribute(.paragraphStyle, value: paragraphStyle, range: NSMakeRange(0, underlineAttriString.length))
        
        return underlineAttriString
    }
    
    
    func setupAttributedEndText() -> NSAttributedString{
        
        let paragraphStyle1 = NSMutableParagraphStyle()
        paragraphStyle1.alignment = .center
        paragraphStyle1.lineSpacing = 0
        let fontSize =  16.0//UIFont.preferredFont(forTextStyle: .body).pointSize

        let yourAttributes = [NSAttributedString.Key.font: UIFont.init(name: AppFonts.SourceSansProRegular.rawValue, size: fontSize),
                              NSAttributedString.Key.paragraphStyle: paragraphStyle1]
        
        let yourOtherAttributes = [NSAttributedString.Key.font: UIFont.init(name: AppFonts.SourceSansProSemiBold.rawValue, size: (fontSize - 1)),
                                   NSAttributedString.Key.paragraphStyle: paragraphStyle1]
        
        let partOne = NSMutableAttributedString(string: "When \(otherName)'s done, say ",
                                                attributes: yourAttributes as [NSAttributedString.Key : Any])
        let partTwo = NSMutableAttributedString(string: "“Courageous Share”.\n", attributes: yourOtherAttributes as [NSAttributedString.Key : Any])
        let partThree = NSMutableAttributedString(string: "\(UserModel.main.firstName), please lead closing PUUR breath.", attributes: yourOtherAttributes as [NSAttributedString.Key : Any])
        let combination = NSMutableAttributedString()
        
        combination.append(partOne)
        combination.append(partTwo)
        combination.append(partThree)
        
        
        
        return combination
    }
    
    
    
    
    func setupBeginAttributedText(optionsText: String) -> NSAttributedString{
        let underlineAttriString = NSMutableAttributedString(string: optionsText)
        let range1 = (optionsText as NSString).range(of: "BEGIN")
        let fontSize =  UIFont.preferredFont(forTextStyle: .body)
        underlineAttriString.addAttribute(NSAttributedString.Key.font, value: UIFont.init(name: AppFonts.SourceSansProSemiBold.rawValue, size: fontSize.pointSize)!, range: range1)
        underlineAttriString.addAttribute(NSAttributedString.Key.foregroundColor, value: UIColor.black, range: range1)
        return underlineAttriString
    }
}
