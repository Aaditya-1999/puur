//
//  LandingViewController.swift
//  Puur
//
//  Created by Aashima Anand on 10/11/20.
//

import UIKit

//LandingViewController
class LandingViewController: BaseVC {
    //MARK: IBOUTLETS
    @IBOutlet private weak var bgImageView: UIImageView!
    @IBOutlet private weak var appTitleLabel: UILabel!
    @IBOutlet private weak var tagLineLabel: UILabel!
    @IBOutlet private weak var getStartedButton: UIButton!
    @IBOutlet private weak var logInButton: UIButton!
    @IBOutlet private weak var loginBtnBottom: NSLayoutConstraint!
    
    //MARK: PROPERTIES
    //===============
    
    
    
    
    //MARK: LIFE CYCLE
    //================
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpView()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        DispatchQueue.backgroundQueueSync {
            if UserModel.main.uid.isEmpty{
                Task {
                    await PUURCalendar.instance.deleteAllEventsFromCalendar()
                }
                PUURCalendar.instance.deleteRealmFile()
            }
        }
    }
    //MARK: PRIVATE FUNCTIONS
    //========================
    private func setUpView() {
        setUpColors()
        setUpFonts()
        setUpText()
        bgImageView.contentMode = .scaleToFill
        animateUI()
    }
    
    private func setUpColors() {
        appTitleLabel.textColor = AppColors.rgb35_31_32
        tagLineLabel.textColor = AppColors.rgb35_31_32
        getStartedButton.titleLabel?.textColor = AppColors.pureWhite
        getStartedButton.backgroundColor = AppColors.rgb35_31_32
        logInButton.titleLabel?.textColor = AppColors.rgb49_50_53
        let screenRect = UIScreen.main.bounds
        let screenHeight = screenRect.size.height
       
        
        WebServices.updateSessions(params: [ApiKey.deviceId: DeviceDetail.deviceId], loader: false, success: { (json) in
        }, failure: { (error, code) in
        })
    }
  
    private func setUpFonts() {
        appTitleLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
     
        tagLineLabel.font = AppFonts.SourceSansProRegular.withSize(14)
        getStartedButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
        logInButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
    }
    
    private func setUpText() {
        appTitleLabel.text = LocalizedString.puur.localized
        tagLineLabel.text = LocalizedString.minDyadMeditation.localized
        getStartedButton.setTitle(LocalizedString.getStarted.localized.uppercased(), for: .normal)
        logInButton.setTitle(LocalizedString.login.localized.uppercased(), for: .normal)
    }
    
    private func beautifyUI() {
        logInButton.setBorder(width: 0.5, color: AppColors.rgb35_31_32)
    }
   
    private func animateUI() {
            self.loginBtnBottom.constant = 20
    }
    
  
    //MARK: IBACTIONS
    //===============
    @IBAction func getStartedTapped(_ sender: UIButton) {
        let vc = SurveyViewController.instantiate(fromAppStoryboard: .PreLogin)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func loginTapped(_ sender: UIButton) {
        let vc = SignUpLoginInitialViewController.instantiate(fromAppStoryboard: .PreLogin)
        vc.viewModel = SignUpLoginInitialViewModel(initiatedBy: .login, delegate: vc)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
}
