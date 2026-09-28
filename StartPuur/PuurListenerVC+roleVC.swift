//
//  PuurListenerVC+roleVC.swift
//  Puur
//
//  Created by Appinventi  on 19/04/23.
//

import Foundation

extension PuurListenerVC {
    
    // need to chnage according new PUUR
    func changeMessage(data:CallListnerModel) {
        printDebug("Stateee-\n:- \(data)")
        if data.state == 101{
            isOtherUserPhoneUnlocked = true
            return
        }
        if isNewPuur{ //NEW PUUR FLOW
            puurType = "puur"
            self.changingUserState = false
            if data.state == -1 {//show Two buttons
                newsharerRows = -1
                self.listenerTableView.reloadData()
                return
            }else if data.state == -2 && !data.isNewPuur{
                isNewPuur = false
                self.timerLabel.text = "07:00"
                sharerRows = -1
                DispatchQueue.global(qos: .userInteractive).async { [weak self] in
                    guard let self else {return}
                    self.playBackgroungMusic()
                }
                self.listenerTableView.reloadData()
                return
                
            }else if data.state == -2 && data.isNewPuur{
                self.callNewPuurScreen2(isNewPuur: true,vale: "",emotionArray: data.shuffled ?? [""])
                
            }else if data.state == -3{//Show breathe guide
                DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                    self.newsharerRows = -3
                    self.listenerTableView.reloadData()
                }
                return
                
            }else if data.state == 2 && self.changingTosharer{
                newsharerRows = -3
                self.listenerTableView.reloadData()
                return
            }
            if ((self.sharerTimeStart && data.state < 2 && !self.changingTosharer) || (self.changingTosharer && self.sharerTimeStart && data.state > 2) || (self.sharerTimeStart && (data.state > 2 && data.state < 5))){
                if data.state == -1 || data.state == -2{ } else{
                    self.sharerTimeStart = false
                    self.timeCount =  5 * 60
                    self.timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.runTimeCode), userInfo: nil, repeats: true)
                    RunLoop.current.add(timer ?? Timer(), forMode: .common)
                }
            }
            if (data.state == 5){
                DispatchQueue.main.async {
                    
                    printDebug("\(self.switchTimeCount)<-->calledFrom55 timerValue\(self.switchTimeCount)")
                    printDebug(self.switchTimeCount <= 2 ? true : false)
                    if self.switchTimeCount <= 5 || self.showNewPuurQuesonding{
                        self.newsharerRows = 1
                        self.showNewPuurQuesonding = false
                    }
                    if self.switchTimeCount == 0{
                        self.doneTapped(playDing: false, hitNextState: false,stopMusic: true)
                    }else{
                        self.doneTapped(playDing: self.switchTimeCount <= 2 ? true : false, hitNextState: false,stopMusic: true)
                    }
                }
                return
            }
            if data.state == 3{
                self.newsharerRows = 0
            }else{
                self.newsharerRows = data.state
            }
            if self.newsharerRows == 2 && !self.changingTosharer{
                AppConstants.switchChatRole = .listener
                self.chatType = .listener
                self.newsharerRows = -1
                self.onSwitchTimer = true
                self.messageChagetimer?.invalidate()
                self.messageChagetimer = nil
                if self.switchTimeCount <= 1{
                    if !self.dingPlayed{
                        PuurCallAudio.sharedHelper.playDingSound(stopMusic: false) //1st ding
                        self.dingPlayed = false
                        printDebug("line91")
                    }
                }
            }
            
            if (self.newsharerRows == 2 && self.changingTosharer){
                self.newsharerRows = -1
            }
            if (self.newsharerRows > 2 && self.newsharerRows <= 4){
                self.newsharerRows = self.newsharerRows - 3
            }
            if self.newsharerRows == 1{
                newsharerRows = 2
            }
            DispatchQueue.main.async {
                self.listenerTableView.reloadData()
            }
        }else{//OLD PUUR FLOW
            self.changingUserState = false
            puurType = "puur+"
            shrState = data.state
            if ((self.sharerTimeStart && data.state < 5 && !self.changingTosharer) || (self.changingTosharer && self.sharerTimeStart && data.state > 5) || (self.sharerTimeStart && (data.state > 5 && data.state < 11))){
                if data.state == -1 || data.state == -2{
                    sharerRows = -1
                    listenerTableView.reloadData()
                    return
                } else{
                    self.sharerTimeStart = false
                    self.timeCount = 7 * 60
                    self.timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.runTimeCode), userInfo: nil, repeats: true)
                    RunLoop.current.add(timer ?? Timer(), forMode: .common)
                }
            }
            if (data.state == 11){
                DispatchQueue.main.async {
                    printDebug("calledFrom114 timerValue\(self.switchTimeCount)")
                    printDebug(self.switchTimeCount <= 5 ? true : false)
                    if self.switchTimeCount == 0{
                        self.doneTapped(playDing: false, hitNextState: false,stopMusic: true)
                    }else{
                        self.doneTapped(playDing: self.switchTimeCount <= 5 ? true : false, hitNextState: false,stopMusic: true)
                    }
                }
                return
            }
            if data.state == 6{
                self.sharerRows = 0
            }else{
                self.sharerRows = data.state
            }
            if self.sharerRows == 5 && !self.changingTosharer{
                self.isSharer = true
                AppConstants.switchChatRole = .listener
                self.chatType = .listener
                self.sharerRows = -1
                self.onSwitchTimer = true
                self.messageChagetimer?.invalidate()
                self.messageChagetimer = nil
                if self.switchTimeCount <= 1{
                    if !self.dingPlayed{
                        PuurCallAudio.sharedHelper.playDingSound(stopMusic: false) //1st ding
                        self.dingPlayed = false
                        printDebug("line150")
                    }
                }
            }
            
            if (self.sharerRows == 5 && self.changingTosharer){
                self.sharerRows = -1
            }
            if (self.sharerRows > 5 && self.sharerRows <= 10){
                self.sharerRows = self.sharerRows - 6
            }
            DispatchQueue.main.async {
                self.listenerTableView.reloadData()
            }
        }
    }
    
    
    // need to chnage according new PUUR
    @objc func runExtraTimer() {
        printDebug("countValue->\(AppConstants.switchCount)\nState==>\(self.state)\nRole==>>\(chatType)\nconstantType->\(AppConstants.switchChatRole)")
        switchTimeCount -= 1
        timerLabel.text = NSString(format: "%02d:%02d",(switchTimeCount/60)%60,switchTimeCount%60) as String
     
        //MARK:- NEW PUUR FLOW
        //====================
        if isNewPuur{//New PUUR FLOW
            if (AppConstants.switchCount == 1) && (shrState < 2){
                self.toastMsgView.isHidden = false
            }
            if switchTimeCount == 0 && AppConstants.switchCount >= 2 {
                extraTiming?.invalidate()
                extraTiming = nil
                if AppConstants.switchChatRole == .listener{
                    doneTapped(playDing: true,hitNextState: true)
                    printDebug(">>>>> line 185 doneTapped Func")
                }else{
                    PuurCallAudio.sharedHelper.playDingSound(stopMusic: true,isForSharer: true) //ding
                    switchDingPlayed = true
                    showNewPuurQuesonding = true
                    printDebug(">>>>> line190")
                }
            }
            
            if switchTimeCount == 0 && AppConstants.switchCount == 1 {
                toastMsgView.isHidden = true
                if (AppConstants.switchChatRole == .listener){
                    let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                        printDebug("vvvvvvv")
                        let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                 
                        FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"2","opponentId" :opponentId,"autoSwitchDone":true])

                        SocketIOManager.shared.emitCallState(params: [ApiKey.state : 2, "opponentId" :opponentId,"autoSwitchDone":true]) { status in

                        }
                        // write here for auto
                       // DispatchQueue.main.async {
                            self.changingUserState = true
                            self.state = 1
                            self.changingTosharer = true
                            self.onSwitchTimer = true
                            AppConstants.switchChatRole = .sharer
                            self.chatType = .sharer
                            self.sharerRows = -1
                            PuurCallAudio.sharedHelper.playDingSound(stopMusic: false) //ding
                            printDebug("line216")
                            DispatchQueue.main.async {
                                self.listenerTableView.reloadData()
                            }
                            DispatchQueue.global(qos: .userInteractive).async { [weak self] in
                                guard let self else {return}
//                                agoraKit?.stopEffect(EFFECT_ID)
//                                agoraKit?.stopAllEffects()
                               
//                                self.playBackgroungMusic()
                            }
                      //  }
                        // autooooo
                    }
                }else {
                    PuurCallAudio.sharedHelper.playDingSound(stopMusic: false) //ding
                    printDebug("line233")
                    dingPlayed = true
                }
                extraTiming?.invalidate()
                extraTiming = nil
            }
        }else{
            //MARK:- NORMAL FLOW
            //===================
            // printDebug("\(count)---===")
            if (shrState < 5){
                self.toastMsgView.isHidden = false
            }
            if switchTimeCount == 0 && AppConstants.switchCount >= 2 {
                printDebug("---T===")
                extraTiming?.invalidate()
                extraTiming = nil
                if AppConstants.switchChatRole == .listener{
                    doneTapped(playDing: true,hitNextState: true)
                    printDebug(">>>>> line-252-DoneFunc")
                }else{
                    PuurCallAudio.sharedHelper.playDingSound(stopMusic: true) //ding
                    printDebug(">>>>> ding sonud line230")
                }
                
            }
            
            if switchTimeCount == 0  && AppConstants.switchCount == 1 {
                toastMsgView.isHidden = true
                if (AppConstants.switchChatRole == .listener){
                    let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                        printDebug("TTTTTT")

                         let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                        FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"5","opponentId" :opponentId,"autoSwitchDone":true])

                        SocketIOManager.shared.emitCallState(params: [ApiKey.state : 5, "opponentId" :opponentId,"autoSwitchDone":true]) { status in
                        }
                        // auto
                       // DispatchQueue.main.async {
                            self.changingUserState = true
                            self.state = 6
                            self.changingTosharer = true
                            self.onSwitchTimer = true
                            AppConstants.switchChatRole = .sharer
                            self.chatType = .sharer
                            PuurCallAudio.sharedHelper.playDingSound(stopMusic: false) //ding
                            printDebug("line280")
                            DispatchQueue.main.async {
                                self.listenerTableView.reloadData()
                            }
                            DispatchQueue.global(qos: .userInteractive).async { [weak self] in
                                guard let self else {return}

//                                agoraKit?.stopEffect(EFFECT_ID)
//                                agoraKit?.stopAllEffects()
//                                agoraKit?.stopAudioMixing()
//                                self.playBackgroungMusic()
                            }
                      //  }
                        // autoo
                    }
                }else {
                    PuurCallAudio.sharedHelper.playDingSound(stopMusic: false) //ding
                    printDebug("line297")
                    dingPlayed = true
                }
                extraTiming?.invalidate()
                extraTiming = nil
            }
        }
    }
    
    
    @objc func runTimeCode() {
        timeCount -= 1
        clockImage.image = UIImage(systemName:"clock")
        clockImage.tintColor = AppColors.rgb35_31_32
        timerLabel.textColor = AppColors.rgb35_31_32
        timerLabel.text = NSString(format: "%02d:%02d",(timeCount/60)%60,timeCount%60) as String
        
        if timeCount == 0 {
            timer?.invalidate()
            timer = nil
            clockImage.image = UIImage(systemName:"clock")
            clockImage.tintColor = .red
            timerLabel.textColor = AppColors.rgb252_76_76
            if isNewPuur{
                timerLabel.text = "01:00"
                switchTimeCount = 1 * 60
            }else{
                timerLabel.text = "01:00" // "03:00"
                switchTimeCount = 1 * 60
            }
            extraTiming = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(runExtraTimer), userInfo: nil, repeats: true)
        }else{
            //printDebug("nothing")
        }
    }
    
    
    func stopAudioMixingWithFadeOut(fadeDuration: TimeInterval) {
            guard let agoraKit = self.agoraKit else {
                return
            }

            // Calculate the volume decrement step
            var currentVolume = 30
            // Schedule a timer to decrease the audio mixing volume gradually
            Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { timer in
                printDebug("curr==>>\(currentVolume)")
                let adjustedVolume = currentVolume - (1)
                printDebug("add==>>\(adjustedVolume)")
                currentVolume = adjustedVolume

                if currentVolume > 0 {
                    printDebug("value Upadteddddd")
                    agoraKit.adjustAudioMixingPlayoutVolume(Int(adjustedVolume))
                } else {
                    agoraKit.stopAudioMixing()
                    agoraKit.stopEffect(self.EFFECT_ID)
                    agoraKit.stopAllEffects()
                    timer.invalidate()

                }
            }
        }
    
    // done for new puur
    func doneTapped(playDing:Bool,hitNextState:Bool,stopMusic:Bool = true){
        if isNewPuur{
            if self.state != 5{
                self.state = 5
            }
            if hitNextState{
                let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
             
                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":playDing])

                SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":playDing]) { status in
                }
            }
            if playDing{
                if !switchDingPlayed{
                    PuurCallAudio.sharedHelper.playDingSound(stopMusic: stopMusic) //ding
                    printDebug("line4306")
                    switchDingPlayed = false
                }
                if stopMusic{
                    stopAudioMixingWithFadeOut(fadeDuration: 5)
                }
            }else{
                stopAudioMixingWithFadeOut(fadeDuration: 5)
                PuurCallAudio.sharedHelper.stopBackgroundMusic()
            }
            self.isDoneTapped = true
            AppUserDefaults.save(value: true, forKey: .callCompleted)
            if self.newsharerRows < 4 {
                self.newsharerRows = 2
                self.showSharerEndMessage = true
            }
            self.listenerTableView.reloadData()
            self.listenerTableView.scrollToBottomm()
            invalidateAllTimers()
            extraTiming?.invalidate()
            extraTiming = nil
        }else{
            if self.state != 11{
                self.state = 11
            }
            if hitNextState{
                let opponentId =  UserModel.main.uid == self.puurData.from ? self.puurData.to : self.puurData.from
                let idd = AppUserDefaults.value(forKey: .channelName).stringValue
              
                FirebaseCallsController.shared.saveCallState(channelId: idd, dict: ["state":"\(self.state)","opponentId" :opponentId,"autoSwitchDone":playDing])

                SocketIOManager.shared.emitCallState(params: [ApiKey.state : self.state, "opponentId" :opponentId,"autoSwitchDone":playDing]) { status in
                }
            }
            if playDing{
                if !switchDingPlayed{
                    PuurCallAudio.sharedHelper.playDingSound(stopMusic: stopMusic) //ding
                    printDebug("line339")
                    switchDingPlayed = false
                }
                if stopMusic{
                    stopAudioMixingWithFadeOut(fadeDuration: 5)
                }
            }else{
                stopAudioMixingWithFadeOut(fadeDuration: 5)
                PuurCallAudio.sharedHelper.stopBackgroundMusic()
            }
            self.isDoneTapped = true
            AppUserDefaults.save(value: true, forKey: .callCompleted)
            if self.sharerRows < 4 {
                self.showSharerEndMessage = true
            }
            self.listenerTableView.reloadData()
            self.listenerTableView.scrollToBottomm()
            invalidateAllTimers()
            extraTiming?.invalidate()
            extraTiming = nil
        }
    }
}
