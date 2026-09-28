//
//  UserProfileCell.swift
//  Puur
//
//  Created by Admin on 11/12/20.
//

import UIKit

class UserProfileCell: UITableViewCell {

    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var joinedDateLabel: UILabel!
    @IBOutlet weak var eircaRatingPointLabel: UILabel!
    @IBOutlet weak var ratingPointsLabel: UILabel!
    @IBOutlet weak var puurPalPointLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var eircaLabel: UILabel!
    @IBOutlet weak var puurPalLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var ratingView: UIView!
    
    fileprivate lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy"
        return formatter
    }()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        initialSetup()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
}

//MARK:- Private functions
//=========================
extension UserProfileCell {
    private func initialSetup() {
        profileImage.cornerRadius = profileImage.height / 2
        setupFonts()
        setupColors()
    }
    
    private func setupFonts() {
        nameLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(25)
        joinedDateLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        eircaRatingPointLabel.font = AppFonts.SourceSansProSemiBold.withSize(20)
        ratingPointsLabel.font = AppFonts.SourceSansProSemiBold.withSize(20)
        puurPalPointLabel.font = AppFonts.SourceSansProSemiBold.withSize(20)
        descriptionLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        eircaLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        ratingLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        puurPalLabel.font = AppFonts.SourceSansProRegular.withSize(12)
    }
    
    private func setupColors() {
        nameLabel.textColor = AppColors.rgb35_31_32
        joinedDateLabel.textColor = AppColors.rgb35_31_32.withAlphaComponent(0.7)
        eircaRatingPointLabel.textColor = AppColors.greyishBrown
        ratingPointsLabel.textColor = AppColors.greyishBrown
        puurPalPointLabel.textColor = AppColors.greyishBrown
        descriptionLabel.textColor = AppColors.rgb35_31_32.withAlphaComponent(0.8)
        eircaLabel.textColor = AppColors.rgb49_50_53
        ratingLabel.textColor = AppColors.rgb49_50_53
        puurPalLabel.textColor = AppColors.rgb49_50_53
    }
    
    func configureData(userData : UserProfileModel){
        profileImage.setImage_kf(imageString: userData.profilePicture, placeHolderImage: #imageLiteral(resourceName: "icProfile"))
        nameLabel.text = "Hi, I'm \(userData.firstName.capitalized + " " + userData.lastName.capitalized) "
        joinedDateLabel.text = "Joined in \(dateFormatter.string(from: userData.created_date ?? Date()))"
        eircaRatingPointLabel.text = "\(userData.eircaPoints)"
        if userData.averageRating == "" {
            ratingView.isHidden = true
        }else {
            ratingView.isHidden = false
            ratingPointsLabel.text = userData.averageRating.count > 3 ? userData.averageRating.substring(to: 3) : userData.averageRating
        }
        puurPalPointLabel.text = "\(userData.yourPuurPals)"
        descriptionLabel.text = userData.aboutMe
    }
}

