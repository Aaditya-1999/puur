//
//  ProfileSettingGenderVC.swift
//  Puur
//
//  Created by Admin on 11/11/20.
//

import UIKit

class ProfileSettingGenderVC: BaseVC {
    
    //MARK:- Varibles
    //=================
    var selection : String?

    //MARK:- Outlets
    //================
    @IBOutlet weak var femaleButton: UIButton!
    @IBOutlet weak var maleButton: UIButton!
    @IBOutlet weak var otherButton: UIButton!
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var backBtn: UIButton!
    
    //MARK:- View Life Cycle Methods
    //==============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        femaleButton.tag = Gender.female.rawValue
        maleButton.tag = Gender.male.rawValue
        otherButton.tag = Gender.other.rawValue
        
    }
    
    //MARK:- IBAction
    //===============
    @IBAction func selectGenderAction(_ sender: UIButton) {
        let buttonArray = [femaleButton,maleButton,otherButton]
         buttonArray.forEach{
               $0?.isSelected = false
               $0?.backgroundColor = AppColors.appBasicBG
           }
        selection = (sender.title(for: .selected)!)
        sender.isSelected = true
        sender.tintColor = .clear
        sender.backgroundColor = .black
       
    }
    
    @IBAction func nextTapped(_ sender: UIButton) {
        if selection == nil {
            CommonFunctions.showToastWithMessage(LocalizedString.selectGender.localized)
            return
        }
        ProfileSettingVM.shared.setDataforSettingStep3(gender: Gender(rawValue: sender.tag) ?? .female)
        ProfileSettingVM.shared.updateUserData(success: { [weak self] (json) in
            guard let self = self else { return }
            if UserModel.main.email.isEmpty {
                let vc = ProfileSettingEmailVC.instantiate(fromAppStoryboard: .ProfileSetting)
                self.navigationController?.pushViewController(vc, animated: true)
            } else {
                let vc = OnboardConciergeSelectSlotVC.instantiate(fromAppStoryboard: .Congratulation)
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }) { (error) in
            
        }
    }
    
    
    @IBAction func backTapped(_ sender: UIButton) {
       // self.pop()
    }
    
}

//MARK:- Private Functions
//==========================
extension ProfileSettingGenderVC {
    private func initialSetup() {
        setupColors()
        setupBorders()
        setupFonts()
    }
    
    private func setupColors() {
        femaleButton.titleLabel?.textColor = AppColors.rgb35_31_32
        maleButton.titleLabel?.textColor = AppColors.rgb35_31_32
        otherButton.titleLabel?.textColor = AppColors.rgb35_31_32
        femaleButton.borderColor =  AppColors.rgb35_31_32
        maleButton.borderColor = AppColors.rgb35_31_32
        otherButton.borderColor = AppColors.rgb35_31_32
        nextBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
    }
    
    private func setupBorders() {
        femaleButton.borderWidth = 0.8
        maleButton.borderWidth = 0.8
        otherButton.borderWidth = 0.8
    }
    
    private func setupFonts() {
        femaleButton.titleLabel?.font = AppFonts.PlayfairDisplay_Medium.withSize(15)
        maleButton.titleLabel?.font = AppFonts.PlayfairDisplay_Medium.withSize(15)
        otherButton.titleLabel?.font = AppFonts.PlayfairDisplay_Medium.withSize(15)
        nextBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(18)
    }
    
}
