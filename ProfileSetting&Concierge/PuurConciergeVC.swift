//
//  PuurConciergeVC.swift
//  Puur
//
//  Created by Admin on 08/02/21.
//

import UIKit

class PuurConciergeVC: BaseVC {
    
    //MARK:- IBOUTLETS
    //=============
    
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var subHeadingLabel: UILabel!
    @IBOutlet weak var puurConLabel: UILabel!
    
    //MARK:- PROPERTIES
    //================
    var timer: Timer?
    var timeCount:Int = 10
    var hitApi = false
    var secondTimer: Timer?
    var counter = 5
    var currentScreenState: ScreenType = .conciergeFlow
    var isEmmaUser: Bool = false

    
    enum ScreenType {
        case homeScreen
        case conciergeFlow
        case asap
        case puurAI
    }
    //MARK:- VIEW LIFE CYCLE
    //======================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    //MARK:- private func
    //==================
    private func initialSetup() {
        puurConLabel.font = AppFonts.SourceSansProSemiBold.withSize(12)
        if currentScreenState == .conciergeFlow {
            headingLabel.text = LocalizedString.weAreWorkingOnYourMatches.localized
            subHeadingLabel.text = LocalizedString.ForTheNext5PuurYouWillBeMatchedWithSeniorPals.localized
            self.timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.runTimeCode), userInfo: nil, repeats: true)
        } else if currentScreenState == .asap {
            AnalyticsManager.shared.trackEvent(name: "PUUR_ASP_Requested", parameters: [
                "Userid": UserModel.main.uid,
                "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
            ])
            counter = 3
     
            if isEmmaUser{
                puurConLabel.text = "CONGRATULATIONS"//"INVITE SENT"
                headingLabel.text =  "Your PUUR with Emma is set. She’ll call you at the scheduled time."
                subHeadingLabel.text = ""
            }else{
                headingLabel.text = "We'll notify you when a PUUR pal is matched."
                subHeadingLabel.text = ""
                
            }
            secondTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.rumTimerCode), userInfo: nil, repeats: true)
        } else {
            headingLabel.text = LocalizedString.weAreStillWorkingOnIt.localized
            subHeadingLabel.text = LocalizedString.youWillNotifyWhenMatchesAreReady.localized
            secondTimer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.rumTimerCode), userInfo: nil, repeats: true)
        }
        
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
    }
    
    @objc func runTimeCode() {
        timeCount -= 1
        if hitApi{
            timer?.invalidate()
        }else if timeCount == 0 && !hitApi{
            timeCount = 5
            headingLabel.text = LocalizedString.weAreStillWorkingOnIt.localized
            subHeadingLabel.text = LocalizedString.youWillNotifyWhenMatchesAreReady.localized
            self.timer = Timer.scheduledTimer(timeInterval: 1, target: self, selector: #selector(self.runTimeCode), userInfo: nil, repeats: true)
        }else {
            WebServices.getMatchesList(params: [:], success: { [weak self] (json) in
                guard let _self = self else { return }
                printDebug(json)
                _self.hitApi = true
//                let match = PuurPalDetailModel(json[ApiKey.data])
                let match = MatchesPalModel(json)
                if match.pals.isEmpty {
                    _self.headingLabel.text = LocalizedString.weAreStillWorkingOnIt.localized
                    _self.subHeadingLabel.text = LocalizedString.youWillNotifyWhenMatchesAreReady.localized
                    _self.secondTimer = Timer.scheduledTimer(timeInterval: 1, target: _self, selector: #selector(_self.rumTimerCode), userInfo: nil, repeats: true)
                }else {
                    let vc = ViewAndManageMatchesVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
//                    vc.matchesList = PuurPalDetailModel(json[ApiKey.data])
                    vc.matchesList = MatchesPalModel(json)
                    _self.navigationController?.pushViewController(vc, animated: true)
                    _self.timer?.invalidate()
                }
            }) { (error, code) in
                WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
                self.timer?.invalidate()
            }
        }
    }
    
    @objc func rumTimerCode() {
        counter -= 1
        if counter == 0 {
            self.secondTimer?.invalidate()
            self.timer?.invalidate()
            AppDelegate.shared.makeRootToTabBarVC()
        }
    }
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }
    
}
