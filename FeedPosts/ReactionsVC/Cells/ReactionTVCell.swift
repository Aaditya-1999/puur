//
//  ReactionTVCell.swift
//  Puur
//
//  Created by appinventiv on 08/06/23.
//

import UIKit

class ReactionTVCell: UITableViewCell {
    
    //MARK: - IBOutlets
    
    @IBOutlet private weak var userImage: UIImageView!
    @IBOutlet private weak var userNameLabel: UILabel!
    @IBOutlet private weak var buttonInvitePal: UIButton!
    @IBOutlet private weak var eircaPointsLabel: UILabel!
    @IBOutlet private weak var ratingLabel: UILabel!
    @IBOutlet private weak var palCountLabel: UILabel!
    @IBOutlet weak var palErisaLikesStack: UIStackView!
    
    //MARK: - Private Access Variables
    
    private var friendshipStatus: FriendShipStatus = .invite
    
    //MARK: - View Lifecycle Methods
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.initialSetup()
        self.setIntialFontAndColors()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    //MARK: - Private Mehods
    
    private func initialSetup() {
        self.selectionStyle = .none
        self.userImage.round()
        self.buttonInvitePal.cornerRadius = 4.0
    }
    
    private func setIntialFontAndColors() {
        userNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(16.0)
        userNameLabel.textColor = AppColors.rgb35_31_32
        
        eircaPointsLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
        eircaPointsLabel.textColor = AppColors.rgb35_31_32
        ratingLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
        ratingLabel.textColor = AppColors.rgb35_31_32
        
        palCountLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
        palCountLabel.textColor = AppColors.rgb35_31_32
        
        buttonInvitePal.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
    }
    
    //MARK: - Public Mehods
    
    func configCell(viewModel: ReactionTVCellVM) {
        self.userNameLabel.text = viewModel.userName
        
        var placeholderImage = UIImage()
        let fullName = "\(viewModel.firstName ?? "" ) \(viewModel.lastName ?? "")"
        if fullName.isBlank{
            placeholderImage = AppImages.profilePlaceholder
        }else{
            placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        }
        self.userImage.setImage_kf(imageString: viewModel.userImage ?? "", placeHolderImage: placeholderImage)

        
        self.eircaPointsLabel.text = "\(viewModel.eircaPoints)"
        self.ratingLabel.text = viewModel.rating == "0.0" ? "0" : viewModel.rating
        self.palCountLabel.text = "\(viewModel.palCount)"
        self.setButton(friendStatus: viewModel.friendShipStatus,
                       userID:viewModel.userID,
                       palCount: viewModel.palCount,
                       isSubscription: viewModel.isPermimumUser)
    }
    
    
    private func setButton(friendStatus: FriendShipStatus,userID:String,palCount:Int,isSubscription:Bool=false) {
        self.friendshipStatus = friendStatus
        self.buttonInvitePal.isUserInteractionEnabled = true
        if UserModel.main.uid == userID{
            buttonInvitePal.isHidden = true
        }else{
            buttonInvitePal.isHidden = false
        }
    
        switch friendStatus {
        case .puurPal:
            self.buttonInvitePal.alpha = 1
            self.buttonInvitePal.setTitle("PUUR Pal", for: .normal)
            self.buttonInvitePal.setTitleColor(AppColors.pureBlack, for: .normal)
            self.buttonInvitePal.backgroundColor = AppColors.white
            self.buttonInvitePal.borderWidth(borderWidth: 1.9, color: AppColors.rgb215_215_215)
       
        case .invite:
            if (!isSubscription && !UserModel.main.hasPurchasedSubscription){
                self.buttonInvitePal.alpha = 0.5
                self.buttonInvitePal.setTitle("", for: .normal)
                self.buttonInvitePal.setImage(AppImages.lockIcon, for: .normal)
                self.buttonInvitePal.setTitleColor(AppColors.pureWhite, for: .normal)

            }else if palCount < 3 && !UserModel.main.isCommunityCompleted{
                self.buttonInvitePal.alpha = 0.5
                self.buttonInvitePal.setTitle("", for: .normal)
                self.buttonInvitePal.setImage(AppImages.lockIcon, for: .normal)
                self.buttonInvitePal.setTitleColor(AppColors.pureWhite, for: .normal)
            } else{
                self.buttonInvitePal.alpha = 1
                self.buttonInvitePal.setTitle("Invite", for: .normal)
                self.buttonInvitePal.setTitleColor(AppColors.pureWhite, for: .normal)
            }
            self.buttonInvitePal.backgroundColor = .link
            self.buttonInvitePal.borderWidth(borderWidth: 0, color: AppColors.rgb215_215_215)
     
        case .invited:
//            if !UserModel.main.isCommunityCompleted {
//                self.buttonInvitePal.alpha = 0.5
//                self.buttonInvitePal.setTitle("", for: .normal)
//                self.buttonInvitePal.setImage(AppImages.lockIcon, for: .normal)
//                self.buttonInvitePal.setTitleColor(AppColors.pureWhite, for: .normal)
//                self.buttonInvitePal.backgroundColor = .link
//                self.buttonInvitePal.borderWidth(borderWidth: 0, color: AppColors.rgb215_215_215)
//
//            }else{
                self.buttonInvitePal.alpha = 1
                self.buttonInvitePal.setTitle("Invited", for: .normal)
                self.buttonInvitePal.setTitleColor(AppColors.pureBlack, for: .normal)
                self.buttonInvitePal.backgroundColor = AppColors.pureWhite
                self.buttonInvitePal.borderWidth(borderWidth: 1.9, color: AppColors.rgb215_215_215)
//            }
        case .blocked(let val):
            self.buttonInvitePal.alpha = 0.5
            self.buttonInvitePal.isUserInteractionEnabled = false
            if (val == "Locked") || (val == "Invite") {
                self.buttonInvitePal.setTitle(val, for: .normal)
                self.buttonInvitePal.setTitleColor(AppColors.pureWhite, for: .normal)
                self.buttonInvitePal.backgroundColor = .link//AppColors.midBlue
            } else {
                self.buttonInvitePal.setTitle(val, for: .normal)
                self.buttonInvitePal.setTitleColor(AppColors.pureBlack, for: .normal)
                self.buttonInvitePal.backgroundColor = AppColors.white
                self.buttonInvitePal.setBorder(width: 1.0, color: .gray)
            }
            
        case .none:
            self.buttonInvitePal.isHidden = true
        }
    }
}
