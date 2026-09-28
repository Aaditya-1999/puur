//
//  ConciergeVC.swift
//  Puur
//
//  Created by Admin on 11/12/20.
//

import UIKit

class ConciergeVC: BaseVC {
    
    //MARK:- IBOutlets
    //===================
    @IBOutlet weak var headerLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    
    //MARK:- Varibles
    //=====================
    var typeOfVC : TypeOfScreen = .Concierge2
    
    //MARK:- View Life Cycle methods
    //==================================
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTitle()
        setupFonts()
        setupColors()
    }
    
}

//MARK:- Private functions
//===========================
extension ConciergeVC {
    private func setupTitle() {
        switch typeOfVC {
        case .Concierge1:
            headerLabel.text = LocalizedString.puurConcierge.localized
            titleLabel.text = LocalizedString.extraMilesForYou.localized
            subTitleLabel.text = LocalizedString.notifiedWhenMacthesAreReady.localized
            
        case .Concierge2:
            headerLabel.text = LocalizedString.puurConcierge.localized
            titleLabel.text = LocalizedString.workingOnMatches.localized
            subTitleLabel.text = LocalizedString.matchedWithSeniorPals.localized
        }
    }
    
    private func setupFonts() {
        headerLabel.font = AppFonts.SourceSansProBold.withSize(12)
        titleLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        subTitleLabel.font = AppFonts.SourceSansProRegular.withSize(17)
    }
    
    private func setupColors() {
        headerLabel.textColor = AppColors.rgb49_50_53
        titleLabel.textColor = AppColors.rgb35_31_32
        subTitleLabel.textColor = AppColors.rgb49_50_53
    }
}
