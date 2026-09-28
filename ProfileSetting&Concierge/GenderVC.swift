//
//  GenderVC.swift
//  Puur
//
//  Created by Admin on 09/12/20.
//

import UIKit

class GenderVC: BaseVC {
    
    //MARK:- IBOutlets
    //===================
    @IBOutlet weak var otherButton: ButtonSelection!
    @IBOutlet weak var femaleButton: ButtonSelection!
    @IBOutlet weak var maleButton: ButtonSelection!
    
    //MARK:- View Life Cycle methods
    //================================
    override func viewDidLoad() {
        super.viewDidLoad()
        setupFonts()
        setupText()
    }
    
    //MARK:- IBActions
    //================
    @IBAction func selectGenderAction(_ sender: ButtonSelection) {
        let buttonArray = [femaleButton,maleButton,otherButton]
        buttonArray.forEach{
            $0?.isSelected = false
        }
        sender.isSelected = true
    }
}

//MARK:- Private functions
//==========================
extension GenderVC {
    private func setupFonts() {
        maleButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        femaleButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        otherButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    
    private func setupText() {
        maleButton.titleLabel?.text = LocalizedString.male.localized
        femaleButton.titleLabel?.text = LocalizedString.female.localized
        otherButton.titleLabel?.text = LocalizedString.coolWithAnyOne.localized
    }
}

