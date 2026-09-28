//
//  BlockListCell.swift
//  Puur
//
//  Created by Admin on 28/11/23.
//

import UIKit

class BlockListCell: UITableViewCell {
    
    
    @IBOutlet private weak var userImage: UIImageView!
    @IBOutlet private weak var userNameLabel: UILabel!
    @IBOutlet private weak var buttonInvitePal: UIButton!
    @IBOutlet private weak var eircaPointsLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!
    @IBOutlet private weak var palCountLabel: UILabel!
    
    var unblockTap:(()->Void)?

    override func awakeFromNib() {
        super.awakeFromNib()
        setIntialFontAndColors()
    }
    
    private func setIntialFontAndColors() {
        buttonInvitePal.isUserInteractionEnabled = true
        userNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
        userNameLabel.textColor = AppColors.rgb35_31_32
        
        eircaPointsLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
        eircaPointsLabel.textColor = AppColors.rgb35_31_32
       
        ratingLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
        ratingLabel.textColor = AppColors.rgb35_31_32
        
        palCountLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
        palCountLabel.textColor = AppColors.rgb35_31_32
        
        buttonInvitePal.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
        buttonInvitePal.layer.cornerRadius = 5
    }
    
    func populateBlockData(userData: BlockUsers){
        self.userNameLabel.text = userData.fullName
        
        let placeholderImage = UIImage.getCharImage(with: userData.fullName.capitalized)
        
        self.userImage.setImage_kf(imageString: userData.profilePicture, placeHolderImage: placeholderImage)
        self.eircaPointsLabel.text = "\(userData.eircaPoints)"
        if userData.rating.isZero{
            self.ratingLabel.text = "0"
        }else{
            self.ratingLabel.text = "\(userData.rating.rounded(toPlaces: 1))"
        }
        self.palCountLabel.text =   "\(userData.palCount)"
        
        self.buttonInvitePal.setTitle("Unblock", for: .normal)
        self.buttonInvitePal.setTitleColor(AppColors.pureWhite, for: .normal)
        self.buttonInvitePal.backgroundColor = .link
        
    }
    
    @IBAction func blockTap(_ sender: UIButton) {
        guard let unblockTapp = unblockTap else{return}
            unblockTapp()
    }
    
}

extension Double {
    /// Rounds the double to decimal places value
    func rounded(toPlaces places:Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}
