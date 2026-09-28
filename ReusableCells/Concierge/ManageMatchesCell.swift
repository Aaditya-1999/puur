//
//  ManageMatchesCell.swift
//  Puur
//
//  Created by Admin on 08/02/21.
//

import UIKit

class ManageMatchesCell: UITableViewCell {

    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var acceptBtn: UIButton!
    @IBOutlet weak var acceptStackView: UIStackView!
    @IBOutlet weak var editBtn: UIButton!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var eircaLabel: UILabel!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var lockImageView: UIImageView!
    @IBOutlet weak var palsLabel: UILabel!
    @IBOutlet weak var openSubscriptionBtn: UIButton!
    var didTapOnButton: ((UIButton)->())?
    var didTapOnLockBtn: (()->Void)?
    var didTapOnImage: (()->Void)?

   
    fileprivate lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        return formatter
    }()
    
    fileprivate lazy var dateFormatter2: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        formatter.dateFormat = DateFormat.MMMd.rawValue
        return formatter
    }()
    
    fileprivate lazy var dateFormatter3: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = DateFormat.yyyyMMddTHHmmssSSSZ.rawValue
        return formatter
    }()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.backgroundColor = .clear
//        outerView.backgroundColor = .clear
        profileImage.cornerRadius = profileImage.height / 2
        acceptBtn.cornerRadius = acceptBtn.height / 2
        editBtn.cornerRadius = editBtn.height / 2
//        outerView.borderWidth = 1
//        outerView.borderColor = AppColors.rgb35_31_32
        self.selectionStyle = .none
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        outerView.drawShadow(ofColor: AppColors.rgb177_180_194_opacity_3, radius: 5, offset: .zero, opacity: 0.3, cornerRadius: 1)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    @IBAction func acceptTapped(_ sender: UIButton) {
        self.didTapOnButton?(sender)
    }
    
  
    @IBAction func opensubscriptionTap(_ sender: UIButton) {
        guard let didTapOnLockBtn = didTapOnLockBtn else {return}
        didTapOnLockBtn()
    
    }
    
    @IBAction func openProfile(_ sender: UIButton) {
        guard let didTapOnImage = didTapOnImage else {return}
        didTapOnImage()
        
    }
    
    func populateDate(data: PUURPalModel) {
        
        let fullName = "\(data.firstName) \(data.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        
        profileImage.setImage_kf(imageString: data.profilePicture, placeHolderImage: placeholderImage)
        
        let startTime = CommonFunctions.utcToLocalDate(dateStr: data.startTime ?? "", format: .yyyyMMddTHHmmssSSSZ)
        let finalTime = dateFormatter2.string(from: startTime ?? Date()) + " · " + dateFormatter.string(from: startTime ?? Date()).lowercased()
 
        if AppDateFormatter.instance.getDateFromString(date: UserModel.main.subscriptionEndDate) ?? Date() < startTime ?? Date() {
            lockCell()
            openSubscriptionBtn.isHidden = false
        }else {
            unlockCell()
            openSubscriptionBtn.isHidden = true
        }
        
        timeLabel.text = data.firstName +  " " + (data.lastName.isEmpty ? "" : data.lastName.substring(to: 1)) + "  |  " + finalTime
        eircaLabel.text = "\(data.eircaPoints ?? 0)"
        if  data.averageRating?.count ?? 0 > 2 {
            ratingLabel.text = data.averageRating?.substring(to: 3)
        }else{
            ratingLabel.text = data.averageRating
        }
        
        palsLabel.text = "\(data.yourPuurPals ?? 0)"
        compareDateWithSubscription(startDate: data.startTime)
    }
    
    func compareDateWithSubscription(startDate:String?){
        if AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: startDate){
            unlockCell()
            openSubscriptionBtn.isHidden = true
        }else{
            lockCell()
            openSubscriptionBtn.isHidden = false
        }
    }
    
    private func lockCell(){
        acceptBtn.isEnabled = false
        editBtn.isEnabled = false
        lockImageView.isHidden = false
    }
    
    private func unlockCell(){
        acceptBtn.isEnabled = true
        editBtn.isEnabled = true
        lockImageView.isHidden = true
    }
}
