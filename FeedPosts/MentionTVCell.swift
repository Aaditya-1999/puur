//
//  MentionTVCell.swift
//  Puur
//
//  Created by appinventiv on 06/06/23.
//

import UIKit
import SwiftyJSON

class MentionTVCell: MJAutoCompleteCell {
    
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var userName: UILabel!
    

override func autoCompleteItem(_ autoCompleteItem: MJAutoCompleteItem!) {
    guard let userData = autoCompleteItem.context as? [String: Any] else{return}
    self.displayUserData(MentionList(JSON(userData)))
}



func displayUserData(_ userData: MentionList){
    let fullName = userData.fullName ?? ""
    var  boldText = fullName.before(first: " ")
    var  normalText  = fullName.after(first: " ")
    userName.font = AppFonts.SourceSansProRegular.withSize(17)
    var attributedString = NSMutableAttributedString(string:normalText)
    var spacing = NSMutableAttributedString(string:" ")
    
    var attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(17)]
    var boldString = NSMutableAttributedString(string: boldText, attributes:attrs)

    boldString.append(spacing)
    boldString.append(attributedString)
    self.userName.attributedText = boldString
    
//    self.userName.text = userData.fullName
    var placeholderImage = UIImage()
    let name = userData.fullName?.components(separatedBy: " ").first ?? ""
    let lastname = userData.fullName?.components(separatedBy: " ").last ?? ""
   
    let fullNamee = "\(name) \(lastname)"
    
    if fullNamee.isBlank{
        placeholderImage = AppImages.profilePlaceholder
    }else{
        placeholderImage = UIImage.getCharImage(with: fullNamee.capitalized)
    }
    self.userImage.setImage_kf(imageString: userData.profilePicture ?? "", placeHolderImage: placeholderImage)
}
}
