//
//  SurveyViewController.swift
//  Puur
//
//  Created by Aashima Anand on 11/11/20.
//

import UIKit
class SurveyViewController: BaseVC {

        //MARK: IBOUTLETS
    @IBOutlet weak var headingLbl: UILabel!
    @IBOutlet weak var subtitleLbl: UILabel!
    @IBOutlet weak var mainStackVIew: UIStackView!
    @IBOutlet weak var reduceAnxietyBtn: ButtonWithRightAlignedImage!
    @IBOutlet weak var boostEQBtn: ButtonWithRightAlignedImage!
    @IBOutlet weak var betterSleepBtn: ButtonWithRightAlignedImage!
    @IBOutlet weak var sharpenFocusBtn: ButtonWithRightAlignedImage!
    @IBOutlet weak var increaseHappinessBtn: ButtonWithRightAlignedImage!
    @IBOutlet weak var buildResilienceBtn: ButtonWithRightAlignedImage!
    @IBOutlet weak var improveRelationBtn: ButtonWithRightAlignedImage!
    @IBOutlet weak var nextBtn: UIButton!
    
        //MARK: PROPERTIES
    var isCameFromSocialLogin: Bool = false
    private var whyPUUR: [Survey] = [] {
        didSet {
            updateAppearance()
        }
    }
        //MARK: LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpColors()
        setUpFonts()
        setUpText()
        beautifyUI()
        whyPUUR = []
    }
    
    
        //MARK: PRIVATE FUNCTIONS
    private func setUpColors() {
        headingLbl.textColor = AppColors.rgb35_31_32
        subtitleLbl.textColor = .black
        //AppColors.rgb109_114_120_opacity_9
        reduceAnxietyBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        boostEQBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        betterSleepBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        sharpenFocusBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        increaseHappinessBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        buildResilienceBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        improveRelationBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        nextBtn.titleLabel?.textColor = AppColors.rgb35_31_32
    }
    private func setUpFonts() {
        headingLbl.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        subtitleLbl.font = AppFonts.SourceSansProRegular.withSize(16)
        reduceAnxietyBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        boostEQBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        betterSleepBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        sharpenFocusBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        increaseHappinessBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        buildResilienceBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        improveRelationBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        nextBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
    }
    private func setUpText() {
        headingLbl.text = LocalizedString.whatBringsYouToPUUR.localized
        subtitleLbl.text = LocalizedString.chooseAllThatApply.localized
        reduceAnxietyBtn.setTitle(LocalizedString.sharperAndSmarterBrain.localized, for: .normal)
        boostEQBtn.setTitle(LocalizedString.BetterRelationships.localized, for: .normal)
        betterSleepBtn.setTitle(LocalizedString.HigherResilience.localized, for: .normal)
        sharpenFocusBtn.setTitle(LocalizedString.HealthierMindAndbody.localized, for: .normal)
        increaseHappinessBtn.setTitle(LocalizedString.HigherSuccessAndEQ.localized, for: .normal)
        buildResilienceBtn.setTitle(LocalizedString.MoreConfidenceAndCourage.localized, for: .normal)
        improveRelationBtn.setTitle(LocalizedString.BetterSleepAndEnergy.localized, for: .normal)
        nextBtn.setTitle(LocalizedString.next.localized, for: .normal)
        reduceAnxietyBtn.setCustomImage(normal: AppImages.icBrain, selected: AppImages.icBrainWhite)
        boostEQBtn.setCustomImage(normal: AppImages.icRelationship, selected: AppImages.icRelationshipWhite)
        betterSleepBtn.setCustomImage(normal: AppImages.icResiliance, selected: AppImages.icResilianceWhite)
        sharpenFocusBtn.setCustomImage(normal: AppImages.icHealthy, selected: AppImages.icHealthyWhite)
        increaseHappinessBtn.setCustomImage(normal: AppImages.icSuccess, selected: AppImages.icSuccessWhite)
        buildResilienceBtn.setCustomImage(normal: AppImages.icConfidence, selected: AppImages.icConfidenceWhite)
        improveRelationBtn.setCustomImage(normal: AppImages.icSleep, selected: AppImages.icSleepWhite)
    }
    private func updateAppearance() {
        nextBtn.isEnabled = !whyPUUR.isEmpty
        nextBtn.alpha = !whyPUUR.isEmpty ? 1.0 : 0.5
        reduceAnxietyBtn.isSelected = whyPUUR.contains(.reduceAnxietyStress)
        boostEQBtn.isSelected = whyPUUR.contains(.boostEQSuccess)
        betterSleepBtn.isSelected = whyPUUR.contains(.betterSleep)
        sharpenFocusBtn.isSelected = whyPUUR.contains(.sharpenFocusMemory)
        increaseHappinessBtn.isSelected = whyPUUR.contains(.increaseHappiness)
        buildResilienceBtn.isSelected = whyPUUR.contains(.buildResilienceGrit)
        improveRelationBtn.isSelected = whyPUUR.contains(.improveRelationship)
    }
    private func beautifyUI() {
//        UIView.animate(withDuration: 1.0, animations: { [weak self] in
//            guard let self = self else { return }
            self.headingLbl.alpha = 1.0
            self.subtitleLbl.alpha = 1.0
            self.mainStackVIew.alpha = 1.0
//        }, completion: nil)
    }
        //MARK: IBACTIONS
  
    @IBAction func reduceAnxietyTapped(_ sender: ButtonWithRightAlignedImage) {
        sender.isSelected ? whyPUUR.removeObject(.reduceAnxietyStress) :
            whyPUUR.append(.reduceAnxietyStress)
    }
    @IBAction func boostEQTapped(_ sender: ButtonWithRightAlignedImage) {
        sender.isSelected ? whyPUUR.removeObject(.boostEQSuccess) :
            whyPUUR.append(.boostEQSuccess)
    }
    @IBAction func betterSleepTapped(_ sender: ButtonWithRightAlignedImage) {
        sender.isSelected ? whyPUUR.removeObject(.betterSleep) :
            whyPUUR.append(.betterSleep)
    }
    @IBAction func sharpenFocusTapped(_ sender: ButtonWithRightAlignedImage) {
        sender.isSelected ? whyPUUR.removeObject(.sharpenFocusMemory) :
            whyPUUR.append(.sharpenFocusMemory)
    }
    @IBAction func increaseHappinessTapped(_ sender: ButtonWithRightAlignedImage) {
        sender.isSelected ? whyPUUR.removeObject(.increaseHappiness) :
            whyPUUR.append(.increaseHappiness)
    }
    @IBAction func improveRelationTapped(_ sender: ButtonWithRightAlignedImage) {
        sender.isSelected ? whyPUUR.removeObject(.improveRelationship) :
            whyPUUR.append(.improveRelationship)
    }
    @IBAction func buildResilienceTapped(_ sender: ButtonWithRightAlignedImage) {
        sender.isSelected ? whyPUUR.removeObject(.buildResilienceGrit) :
            whyPUUR.append(.buildResilienceGrit)
    }
    @IBAction func nextTapped(_ sender: UIButton) {
        if isCameFromSocialLogin {
            WebServices.updateUser(parameters: [ApiKey.interestAspects: whyPUUR.map({ Int($0.rawValue) })], loader: true, success: { (json) in
                let vc = WelcomeVC.instantiate(fromAppStoryboard: .ProfileSetting)
                self.navigationController?.pushViewController(vc, animated: true)
            }) { (error, code) in
                WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
            }

        } else {
            let vc = SignUpLoginInitialViewController.instantiate(fromAppStoryboard: .PreLogin)
            vc.viewModel = SignUpLoginInitialViewModel(initiatedBy: .signup, delegate: vc, survey: whyPUUR)
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    
}
