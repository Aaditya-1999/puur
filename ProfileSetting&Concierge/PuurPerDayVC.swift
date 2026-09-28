//
//  PuurPerDayVC.swift
//  Puur
//
//  Created by Admin on 10/12/20.
//

import UIKit

class PuurPerDayVC: BaseVC {
    
    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var mentalFitnessButton: UIButton!
    @IBOutlet weak var superPowerButton: UIButton!
    @IBOutlet weak var firstLabel: UILabel!
    @IBOutlet weak var secondLabel: UILabel!
    @IBOutlet weak var mentalFitnessLabel: UILabel!
    @IBOutlet weak var superPowerLabel: UILabel!
    @IBOutlet weak var superPowerView: UIView!
    @IBOutlet weak var mentalFitnessView: UIView!
    @IBOutlet weak var nextButton: UIButton!
    
    var selection : Int?
    
    //MARK:- View Life Cycle Methods
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBorderColor()
        setupColors()
        seupFonts()
        mentalFitnessButton.tag = 1
        superPowerButton.tag = 2
    }
    
   
    //MARK:- IBActions
    //==================
    @IBAction func backBtn(_ sender: UIButton) {
        self.pop()
    }
    @IBAction func mentalFitnessTapped(_ sender: UIButton) {
        let buttonArray = [mentalFitnessButton, superPowerButton]
        buttonArray.forEach{
            $0?.isSelected = false
        }
        sender.isSelected = true
        selection = sender.tag
        SecondProfileSettingVM.shared.setupDataForStep1(puurPerDay: sender.tag)
        if sender.tag == 1{
            mentalFitnessLabel.textColor = AppColors.whiteLoaderBkgroundColor
            firstLabel.textColor = AppColors.whiteLoaderBkgroundColor
            superPowerLabel.textColor = AppColors.pureBlack
            secondLabel.textColor = AppColors.pureBlack
            UIView.animate(withDuration: 0.5, delay: 0.0, options:[], animations: {
                self.mentalFitnessView.backgroundColor = AppColors.pureBlack
                self.superPowerView.backgroundColor = AppColors.clear
            }, completion:nil)
            let vc = AmPmSelectionVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
            navigationController?.pushViewController(vc, animated: true)
        } else {
            mentalFitnessLabel.textColor = AppColors.pureBlack
            firstLabel.textColor = AppColors.pureBlack
            superPowerLabel.textColor = AppColors.whiteLoaderBkgroundColor
            secondLabel.textColor = AppColors.whiteLoaderBkgroundColor
            UIView.animate(withDuration: 0.5, delay: 0.0, options:[], animations: {
                self.mentalFitnessView.backgroundColor = AppColors.clear
                self.superPowerView.backgroundColor = AppColors.pureBlack
            }, completion:nil)
            let vc = TimeSelectionVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
            vc.Twoselection = "2"
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    
    @IBAction func nextButtonTapped(_ sender: UIButton) {
        guard let puurPerDay = selection else {return}
        SecondProfileSettingVM.shared.setupDataForStep1(puurPerDay: puurPerDay)
        if puurPerDay == 1 {
            let vc = AmPmSelectionVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
            navigationController?.pushViewController(vc, animated: true)
        } else {
            let vc = TimeSelectionVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
}

//MARK:- Private functions
//==========================
extension PuurPerDayVC {
    private func setupBorderColor() {
        superPowerView.borderColor = AppColors.rgb35_31_32
        superPowerView.borderWidth = 1
        mentalFitnessView.borderWidth = 1
        mentalFitnessView.borderColor = AppColors.rgb35_31_32
        nextButton.borderWidth = 1
        nextButton.borderColor = AppColors.rgb35_31_32
    }
    
    private func setupColors() {
        nextButton.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        mentalFitnessLabel.textColor = AppColors.rgb49_50_53
        superPowerLabel.textColor = AppColors.rgb49_50_53
    }
    
    private func seupFonts() {
        nextButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)
        mentalFitnessLabel.font = AppFonts.SourceSansProRegular.withSize(17)
        superPowerLabel.font = AppFonts.SourceSansProRegular.withSize(17)
    }
}
