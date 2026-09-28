//
//  CommunityGuidelinesVC.swift
//  Puur
//
//  Created by Aashima Anand on 09/12/20.
//

import UIKit

//CommunityGuidelinesVC
class CommunityGuidelinesVC: BaseVC {
    
    //MARK: IBOUTLETS
    //===============
    @IBOutlet weak var puurLabel: UILabel!
    @IBOutlet weak var communityGuidelinesLabel: UILabel!
    @IBOutlet weak var guidelinesLabel: UILabel!
    @IBOutlet weak var iagreeBtn: UIButton!
    @IBOutlet weak var readGuidelinesBtn: UIButton!
    
    
    //MARK: PROPERTIES
    //================
    var puurData : PUURModel = PUURModel()
    
    
    //MARK: LIFE CYCLE
    //================
    override func viewDidLoad() {
        super.viewDidLoad()
        setFonts()
        setColors()
        setTexts()
        readGuidelinesBtn.isHidden = true
    }
    
    
    //MARK: PRIVATE FUNCTIONS
    //=======================
    private func setFonts() {
        puurLabel.font = AppFonts.SourceSansProBold.withSize(13)
        communityGuidelinesLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        guidelinesLabel.font = AppFonts.SourceSansProRegular.withSize(18)
        iagreeBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(16)
        readGuidelinesBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    
    private func setColors() {
        puurLabel.textColor = AppColors.rgb49_50_53
        communityGuidelinesLabel.textColor = AppColors.rgb35_31_32
        guidelinesLabel.textColor = AppColors.rgb49_50_53
        iagreeBtn.setTitleColor(AppColors.pureWhite, for: .normal)
        readGuidelinesBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
    }
    
    private func setTexts() {
        puurLabel.text = LocalizedString.puur.localized
        communityGuidelinesLabel.text = LocalizedString.communityguidelines.localized
        guidelinesLabel.text = LocalizedString.guidelines.localized
        iagreeBtn.setTitle(LocalizedString.iAgree.localized.uppercased(), for: .normal)
        readGuidelinesBtn.setTitle(LocalizedString.readCommunityGuidelines.localized, for: .normal)
    }
    
    //MARK: IBACTIONS
    //===============
    @IBAction func readGuidelinesTapped(_ sender: UIButton) {
        
        
    }
    
    @IBAction func iAgreeTapped(_ sender: UIButton) {
        AppUserDefaults.save(value: false, forKey: .isFirstPUUR)
        let vc = GetReadyToCallVC.instantiate(fromAppStoryboard: .Community)
        vc.puurData = self.puurData
        vc.isPushedFromCommunityGuideline = true
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
