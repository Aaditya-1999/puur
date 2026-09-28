//
//  PickAPalCell.swift
//  Puur
//
//  Created by Admin on 21/11/20.
//

import UIKit

class PickAPalCell: UICollectionViewCell {

    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var pointsLabel: UILabel!
    @IBOutlet weak var eircaLabel: UILabel!
    @IBOutlet weak var plusPoints: UILabel!
    @IBOutlet weak var starPoints: UILabel!
    @IBOutlet weak var palsLabel: UILabel!
    @IBOutlet weak var lockImageView: UIImageView!
   
    
    @IBOutlet weak var palTappedBtn: UIButton!
    //MARK:- Varible
    //================
    var didTap : (()->())?
    var didProfileTap : (()->())?

    override func awakeFromNib() {
        super.awakeFromNib()
        profileImage.cornerRadius = profileImage.height / 2
        lockImageView.isHidden = true
        palTappedBtn.isHidden = true
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        outerView.drawShadow()
    }
    //MARK:- IBAction
    //=================
    @IBAction func palTapped(_ sender: UIButton) {
        self.didTap?()
    }
    
    @IBAction func profileBtnTap(_ sender: UIButton) {
        self.didProfileTap?()
    }
    func compareDateWithSubscription(startDate:String?){
        if AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: startDate){
            unlockCell()
        }else{
            lockCell()
        }
    }
    
    private func unlockCell() {
        lockImageView.isHidden = true
       // palTappedBtn.isEnabled = false
       // palTappedBtn.isHidden = true
    }
    
    private func lockCell() {
        lockImageView.isHidden = false
      //  palTappedBtn.isEnabled = true
      //  palTappedBtn.isHidden = false
    }
    
    func configureData(data :PUURPalModel, date: Date){
        nameLabel.text = data.firstName + "\n" + data.lastName
        
        let fullName = "\(data.firstName) \(data.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        profileImage.setImage_kf(imageString: data.profilePicture, placeHolderImage: placeholderImage)
        pointsLabel.text = "\(data.eircaPoints ?? 0)"
        
        if  data.averageRating?.count ?? 0 > 2 {
            starPoints.text = data.averageRating?.substring(to: 3)
        }else{
            starPoints.text = data.averageRating
        }
        
        //"\(data.averageRating ?? 0)"
        palsLabel.text = "\(data.yourPuurPals ?? 0)"
        compareDateWithSubscription(startDate: "\(date)")
    }
}

