//
//  AmPmSelectionVC.swift
//  Puur
//
//  Created by Admin on 10/12/20.
//

import UIKit

class AmPmSelectionVC: BaseVC {

    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var amImageView: UIImageView!
    @IBOutlet weak var pmImageView: UIImageView!
    @IBOutlet weak var amView: UIView!
    @IBOutlet weak var amLabel: UILabel!
    @IBOutlet weak var amButton: UIButton!
    @IBOutlet weak var pmView: UIView!
    @IBOutlet weak var pmLabel: UILabel!
    @IBOutlet weak var pmButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    
    var selection: Meridian = .open
    
    //MARK:- View Life Cycle Methods
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBorderColor()
        setupColors()
        seupFonts()
        amButton.tag = 1
        pmButton.tag = 2
        
    }
    
    //MARK:- IBActions
    //==================
    @IBAction func backBtn(_ sender: UIButton) {
        self.pop()
    }
    
    @IBAction func timeSelectionAction(_ sender: UIButton) {
        let buttonArray = [amButton, pmButton]
        buttonArray.forEach{
            $0?.isSelected = false
        }
        sender.isSelected = true
        if sender.tag == 1{
            amLabel.textColor = AppColors.whiteLoaderBkgroundColor
            pmLabel.textColor = AppColors.pureBlack
            amImageView.image = AppImages.icAm
            pmImageView.image = AppImages.icPmUnselected
            UIView.animate(withDuration: 0.5, delay: 0.0, options:[], animations: {
                self.amView.backgroundColor = AppColors.pureBlack
                self.pmView.backgroundColor = AppColors.clear
            }, completion:nil)
            selection = .am
        } else {
            amLabel.textColor = AppColors.pureBlack
            pmLabel.textColor = AppColors.whiteLoaderBkgroundColor
            amImageView.image = AppImages.icAMUnSelected
            pmImageView.image = AppImages.icPm
            UIView.animate(withDuration: 0.5, delay: 0.0, options:[], animations: {
                self.amView.backgroundColor = AppColors.clear
                self.pmView.backgroundColor = AppColors.pureBlack
            }, completion:nil)
            selection = .pm
        }
        SecondProfileSettingVM.shared.setupDataForStep2(timeSelection: selection)
        let vc = TimeSelectionVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
        vc.selectedMeridian = selection
        navigationController?.pushViewController(vc, animated: true)
    }
    
    //MARK:- IBAction
    //================
    @IBAction func nextButtonTapped(_ sender: UIButton) {
        SecondProfileSettingVM.shared.setupDataForStep2(timeSelection: selection)
        let vc = TimeSelectionVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
        vc.selectedMeridian = selection
        navigationController?.pushViewController(vc, animated: true)
    }
    
}

extension AmPmSelectionVC {
    private func setupBorderColor() {
        amView.borderColor = AppColors.rgb35_31_32
        amView.borderWidth = 1
        pmView.borderWidth = 1
        pmView.borderColor = AppColors.rgb35_31_32
        nextButton.borderWidth = 1
        nextButton.borderColor = AppColors.rgb35_31_32
    }
    
    private func setupColors() {
        nextButton.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        amLabel.textColor = AppColors.rgb35_31_32
        pmLabel.textColor = AppColors.rgb35_31_32
    }
    
    private func seupFonts() {
        nextButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)
        amLabel.font = AppFonts.SourceSansProRegular.withSize(17)
        pmLabel.font = AppFonts.SourceSansProRegular.withSize(17)
    }
}
