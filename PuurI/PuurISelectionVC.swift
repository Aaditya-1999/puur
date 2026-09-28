//
//  PuurISelectionVC.swift
//  Puur
//
//  Created by Admin on 03/09/25.
//

import UIKit

class PuurISelectionVC: UIViewController {
    
    //MARK:- IBOUTLETS
    //=================
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var endCallButton: UIButton!
    @IBOutlet weak var micButton: UIButton!
    @IBOutlet weak var speakerButton: UIButton!
    @IBOutlet weak var shadowView: UIView!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var timerLabel: UILabel!
    @IBOutlet weak var userNameLAbel: UILabel!
    @IBOutlet weak var sharerLabel: UILabel!
    @IBOutlet weak var puurOneLabel: UILabel!
    @IBOutlet weak var puurTwoLabel: UILabel!
    @IBOutlet weak var puur3Label: UILabel!
    @IBOutlet weak var iLabel: UILabel!
    @IBOutlet weak var plsLabel: UILabel!
    @IBOutlet weak var sub1Label: UILabel!
    @IBOutlet weak var sub2Label: UILabel!
    @IBOutlet weak var sub3LAbel: UILabel!
    @IBOutlet weak var activeListnerLAbel: UILabel!
    @IBOutlet weak var headerView: UIView!
    @IBOutlet weak var topView: UIView!
    
    //MARK:- Properties
    //==============
    var EFFECT_ID = Int32()
    var puurData : PUURModel = PUURModel()
    var puurID : String = ""
    var isReceiver = false
    var isMuted = false {
        didSet {
            micButton.setImage(isMuted ? UIImage(named: "icDisabledMute") : UIImage(named: "icUnmute"), for: .normal)
        }
    }
    
    //Veiew Cycle
    //============
    override func viewDidLoad() {
        super.viewDidLoad()
        fontSetup()
        
        // Do any additional setup after loading the view.
    }
    
    private func fontSetup(){
        headerView.drawShadow(ofColor: #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.5), radius: 5, offset: .zero, opacity: 0.5, cornerRadius:0)
        topView.drawShadow(ofColor: #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.5), radius: 5, offset: .zero, opacity: 0.5, cornerRadius:0)
        userImage.setImage_kf(imageString: "https://video.puur.com/1754997601613.png", placeHolderImage: nil)
        puurOneLabel.font = AppFonts.SourceSansProBold.withSize(30)
       
        iLabel.font = AppFonts.SourceSansProBold.withSize(30)
        puurTwoLabel.font = AppFonts.SourceSansProBold.withSize(30)
        puur3Label.font = AppFonts.SourceSansProBold.withSize(30)
        plsLabel.font = AppFonts.SourceSansProBold.withSize(30)
        
        sub1Label.font = AppFonts.SourceSansProRegular.withSize(20)
        sub2Label.font = AppFonts.SourceSansProRegular.withSize(20)
        sub3LAbel.font = AppFonts.SourceSansProRegular.withSize(20)
        
        activeListnerLAbel.font = AppFonts.SourceSansProRegular.withSize(12)
        userNameLAbel.font = AppFonts.SourceSansProSemiBold.withSize(16)
        sharerLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        timerLabel.font = AppFonts.SourceSansProRegular.withSize(26)
        
        largeTextSetup()
    }
    
    private func largeTextSetup(){
        if sub1Label.font.pointSize > 20{
            sub1Label.font = AppFonts.SourceSansProRegular.withFixedLargeSize(22)
            sub2Label.font = AppFonts.SourceSansProRegular.withFixedLargeSize(22)
            sub3LAbel.font = AppFonts.SourceSansProRegular.withFixedLargeSize(22)
        }else{
            sub1Label.font = AppFonts.SourceSansProRegular.withSize(20)
            sub2Label.font = AppFonts.SourceSansProRegular.withSize(20)
            sub3LAbel.font = AppFonts.SourceSansProRegular.withSize(20)
        }
    }
    
    
    private func gotoSpinner(){
        let vc = SpinQuestionVC.instantiate(fromAppStoryboard: .StartPuur)
        vc.EFFECT_ID = EFFECT_ID
        vc.puurData = puurData
        vc.isPuurAI = true
        vc.delegate = self
        vc.modalPresentationStyle = .overCurrentContext
        self.present(vc, animated: true)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = false

    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.navigationController?.interactivePopGestureRecognizer?.isEnabled = true
    }
    
}


extension PuurISelectionVC{
    @IBAction func openSpinnerTap(_ sender: UIButton) {
        gotoSpinner()
    }
    
    @IBAction func micTap(_ sender: UIButton) {
        isMuted = !isMuted
    }
    
    @IBAction func endCallTap(_ sender: UIButton) {
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        AppDelegate.shared.callManagers.endOutGoing(call: globalCallUUID ?? UUID())
        FlowManager.makeMainTabRoot(with: nil)
    }
    
    @IBAction func speakerBtnTap(_ sender: UIButton) {
        //PuurCallAudio.sharedHelper.changeAudioRoute()
    }
}


//MARK:- Spinner DELEGATE
//=======================

extension PuurISelectionVC:SpinnerDelegate{
    func selectedValue(value:String){
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            guard let  self else {return}
            let nextvc = PurrIcallVC.instantiate(fromAppStoryboard: .PuurI)
            nextvc.dynamicRemoteURL = value
            nextvc.puurID = puurID
            nextvc.isCallBack = puurData.isCallBack
            nextvc.isReceiver = isReceiver
            self.navigationController?.pushViewController(nextvc, animated: true)
        }
    }
    
    func playMusic(){
    }
}
