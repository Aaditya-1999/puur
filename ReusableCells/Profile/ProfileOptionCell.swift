//
//  ProfileOptionCell.swift
//  Puur
//
//  Created by Admin on 30/12/20.
//

import UIKit

class ProfileOptionCell: UITableViewCell {
    
    @IBOutlet weak var optionLabel: UILabel!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var alrmReminder: UISwitch!

    override func awakeFromNib() {
        super.awakeFromNib()
        nextButton.isUserInteractionEnabled = false
        optionLabel.font = AppFonts.SourceSansProRegular.withSize(17)
        optionLabel.adjustsFontForContentSizeCategory = true
        self.selectionStyle = .none
        alrmReminder.isHidden = true
    }
    
    func populateData(indexPath : IndexPath,isOn:Bool=false,title:String) {
        optionLabel.text = title
        let version = "\nVersion \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")"
        if title == "Log Out" || title == "Delete My Account" || title == version{
            nextButton.isHidden = true
        }else{
            nextButton.isHidden = false
        }
        
        if title == version{
            optionLabel.font = AppFonts.SourceSansProLight.withSize(15)
        }else{
            optionLabel.font = AppFonts.SourceSansProRegular.withSize(17)

        }
    }
}
