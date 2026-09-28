//
//  PuurMatchesVC.swift
//  Puur
//
//  Created by Admin on 10/12/20.
//

import UIKit

class PuurMatchesVC: BaseVC {

    @IBOutlet weak var turnOnPushButton: ButtonSelection!
    @IBOutlet weak var skipButton: ButtonSelection!
    @IBOutlet weak var puurConLAbel: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        puurConLAbel.font = AppFonts.SourceSansProSemiBold.withSize(12)

    }
    

    @IBAction func turnOnPushTapped(_ sender: ButtonSelection) {
        sender.isSelected = true
        skipButton.isSelected = false
        
    }
    
    @IBAction func skipTapped(_ sender: ButtonSelection) {
        sender.isSelected = true
        turnOnPushButton.isSelected = false
    }
    
}
