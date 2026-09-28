//
//  RecommendationCell.swift
//  Puur
//
//  Created by Admin on 17/03/25.
//

import UIKit

class RecommendationCell: UICollectionViewCell {
    
    //MARK:- IBOUTLETS
    //=================
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var userName: UILabel!
    @IBOutlet weak var erisaPoints: UILabel!
    @IBOutlet weak var userRating: UILabel!
    @IBOutlet weak var totalPals: UILabel!
    @IBOutlet weak var userBio: UILabel!
    @IBOutlet weak var inviteButton: UIButton!
    @IBOutlet weak var lockImage: UIImageView!
    @IBOutlet weak var cellWidth: NSLayoutConstraint!
    
    
    //MARK:- PROPERTIES
    //=================
    var didTap : (()->())?

    
    //MARK:- CELL CYCLE
    //=================
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    func populateData(userData: RecommendationList) {
        userName.font = AppFonts.SourceSansProBold.withSize(16)
        userBio.font = AppFonts.SourceSansProRegular.withSize(15)
        inviteButton.titleLabel?.font =  AppFonts.SourceSansProSemiBold.withSize(18)

        //backView.drawShadow(ofColor: AppColors.rgb177_180_194_opacity_3, radius: 5, offset: .zero, opacity: 0.3, cornerRadius: 1)
        lockImage.isHidden = true
        userImage.setImage_kf_loader(imageString: userData.profilePicture, placeHolderImage: nil)
        let firstName = userData.firstName
        let lastName = userData.lastName
        userName.text = "\(firstName) \(lastName)"
        erisaPoints.text = "\(userData.eircaPoints)"
        userRating.text = "\(userData.rating)"
        totalPals.text = "\(userData.palCount)"
        userBio.text = userData.aboutMe
    }
   
    
}

//MARK:- IBACTIONS
//================
extension RecommendationCell {
    @IBAction func openUserDetails(_ sender: Any) {
        self.didTap?()
    }
}
