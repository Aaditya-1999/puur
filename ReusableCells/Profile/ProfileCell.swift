//
//  ProfileCell.swift
//  Puur
//
//  Created by Admin on 30/12/20.
//

import UIKit
import Photos

class ProfileCell: UITableViewCell {

    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ratingPoints: UILabel!
    @IBOutlet weak var eircaPoints: UILabel!
    @IBOutlet weak var joiningLabel: UILabel!
    @IBOutlet weak var palsNumber: UILabel!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var activityIndicator: UIActivityIndicatorView!
    @IBOutlet weak var addImage: UIButton!
    
    
    @IBOutlet weak var eirsaLeftLabel: UILabel!
    @IBOutlet weak var ratingLeftLabel: UILabel!
    @IBOutlet weak var palsLeftLabel: UILabel!
    
    var didTap: (()->())?
    
    fileprivate lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MMMM yyyy"
        return formatter
    }()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupViews()
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        backView.round()
    }
    
    private func setupViews() {
        selectionStyle = .none
        profileImage.cornerRadius = profileImage.height / 2
        backView.isHidden = true
        backView.backgroundColor = AppColors.black.withAlphaComponent(0.20)
        activityIndicator.color = .white
        activityIndicator.style = .medium
        activityIndicator.hidesWhenStopped = true
    }
    
    func populateData(selectedImage: UIImage?, isUploading: Bool) {
        
        nameLabel.text = UserModel.main.firstName + " " + UserModel.main.lastName
        let date = CommonFunctions.utcToLocalDate(dateStr: UserModel.main.createdDate, format: .MMMdyyyy) ?? Date()
        let convertedDate = dateFormatter.string(from: date)
        joiningLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        joiningLabel.text = "Joined \(convertedDate)"
       
        eircaPoints.text = "\(UserModel.main.eircaPoints)"
        ratingPoints.text = UserModel.main.averageRating.count > 2 ? UserModel.main.averageRating.substring(to: 3) : UserModel.main.averageRating
        palsNumber.text = "\(UserModel.main.yourPuurPals)"
        
        eirsaLeftLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        ratingLeftLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        palsLeftLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        eircaPoints.font = AppFonts.SourceSansProSemiBold.withSize(18)
        ratingPoints.font = AppFonts.SourceSansProSemiBold.withSize(18)
        palsNumber.font = AppFonts.SourceSansProSemiBold.withSize(18)
        
        if let image = selectedImage {
            profileImage.image = image
        }else {
            var placeholderImage = UIImage()
            let fullName = "\(UserModel.main.firstName ) \(UserModel.main.lastName)"
            if fullName.isBlank{
                placeholderImage = AppImages.profilePlaceholder
            }else{
                placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
            }
            profileImage.setImage_kf(imageString: UserModel.main.profilepic,
                                     placeHolderImage: placeholderImage, loader: true)
        }
        
        addImage.isHidden = isUploading
        backView.isHidden = !isUploading
        isUploading ? activityIndicator.startAnimating() : activityIndicator.stopAnimating()
        
        }
    
    @IBAction func changeProfileTapped(_ sender: UIButton) {
        self.didTap?()
    }
}
