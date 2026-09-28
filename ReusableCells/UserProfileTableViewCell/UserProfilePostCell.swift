//
//  UserPostCell.swift
//  Puur
//
//  Created by Admin on 11/12/20.
//

import UIKit

class UserProfilePostCell: UITableViewCell {

    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var detailImage: UIImageView!
    @IBOutlet weak var likeButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        initialSetup()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    //MARK:- IBActions
    //===================
    @IBAction func likeButtonTapped(_ sender: UIButton) {
        
    }
    
}

//MARK:- Private Functions
//==========================
extension UserProfilePostCell {
    private func initialSetup() {
        profileImage.cornerRadius = profileImage.height / 2
        setupFonts()
        setupColors()
    }
    
    private func setupFonts() {
        nameLabel.font = AppFonts.SourceSansProSemiBold.withSize(17)
        timeLabel.font = AppFonts.SourceSansProRegular.withSize(12)
    }
    
    private func setupColors() {
        nameLabel.textColor = AppColors.rgb35_31_32
        timeLabel.textColor = AppColors.rgb35_31_32.withAlphaComponent(0.5)
    }
}
