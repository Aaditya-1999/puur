//
//  UserProfile.swift
//  PUUR
//
//  Created by Admin on 17/03/21.
//

import UIKit

class UserProfile: UITableViewCell {
    
    @IBOutlet weak var holderView: UIView!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var joiningLabel: UILabel!
    @IBOutlet weak var eircaPointsLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var palsLabel: UILabel!
    @IBOutlet weak var helpScroreTextLabel: UILabel!
    @IBOutlet weak var empowerAndHealPointLabel: UILabel!
    @IBOutlet weak var bioLabel: UILabel!
    @IBOutlet weak var timesLabel: UILabel!
    @IBOutlet weak var bottomLine: UIView!
    @IBOutlet weak var bottomHeight: NSLayoutConstraint!
    @IBOutlet weak var ersa: UILabel!
    @IBOutlet weak var rtng: UILabel!
    @IBOutlet weak var plLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        profileImage.cornerRadius = profileImage.height / 2
        
        joiningLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        
        ersa.font = AppFonts.SourceSansProRegular.withSize(13)
        rtng.font = AppFonts.SourceSansProRegular.withSize(13)
        plLabel.font = AppFonts.SourceSansProRegular.withSize(13)
        bioLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        helpScroreTextLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        timesLabel.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    
    @IBOutlet weak var noteBottom: NSLayoutConstraint!
    override func layoutSubviews() {
        super.layoutSubviews()
        //      holderview.drawShadow(ofColor: .blue, radius: 3, offset: CGSize(width: 0, height: 3), opacity: 0.12, cornerRadius: nil)
       // holderView.drawShadow(radius: 3, offset: CGSize(width: 0, height: 3), opacity: 0.12, cornerRadius: nil)
    }
    
    
    func configureData(userData : PUURPalModel,isSlotvisible:Bool){
//        if UserModel.main.uid == userData.id{
//            bottomLine.isHidden = true
//        }else{
//            bottomLine.isHidden = false
//        }
        
        if  !isSlotvisible && UserModel.main.uid != userData.id{
            bottomLine.isHidden = true
            bottomHeight.constant = 0
            noteBottom.constant = 5
        }else{
            if !isSlotvisible || !UserModel.main.isMasterClassCompleted {
                bottomLine.isHidden = true
                bottomHeight.constant = 0
                noteBottom.constant = 5
            }else{
                bottomLine.isHidden = false
                bottomHeight.constant = 1
                noteBottom.constant = 21
            }
        }
        let fullName = "\(userData.firstName ) \(userData.lastName )"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        profileImage.setImage_kf(imageString: userData.profilePicture, placeHolderImage: placeholderImage)

        nameLabel.text = "Hi, I'm \(userData.firstName + " " + userData.lastName) "
        joiningLabel.text = "Joined in " + "\(CommonFunctions.utcToLocalDate(dateStr: userData.createdDate ?? "", format: .yyyyMMddTHHmmssSSSZ)?.yearMonthsOfDate() ?? "")"
        helpScroreTextLabel.text = "\(userData.firstName) has shown\ncompassion to others"
        eircaPointsLabel.text = "\(userData.compassionScore ?? 0)"
        let cc = ((userData.eircaPoints ?? 0)/2)
        if cc == 0 || cc > 1 {
            empowerAndHealPointLabel.text = "\(cc)"
            timesLabel.text = "times"
        }else{
            empowerAndHealPointLabel.text = "\(cc)"
            timesLabel.text = "time"
        }
        
        if  userData.averageRating?.count ?? 0 > 2 {
            ratingLabel.text = userData.averageRating?.substring(to: 3)
        }else{
            ratingLabel.text = userData.averageRating
        }
        palsLabel.text = "\(userData.yourPuurPals ?? 0)"
        bioLabel.text = userData.aboutMe
    }
    
}
