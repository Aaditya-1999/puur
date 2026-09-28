//
//  PersonaCell.swift
//  Puur
//
//  Created by Admin on 08/07/25.
//

import UIKit

class PersonaCell: UITableViewCell {

    @IBOutlet weak var peronaImage: UIImageView!
    @IBOutlet weak var peronsName: UILabel!
   
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func populateData(name:String, image:String = ""){
        peronsName.font = AppFonts.SourceSansProSemiBold.withSize(16)
        peronsName.text = name
        peronaImage.setImage_kf(imageString: image, placeHolderImage: AppImages.defaultUserImage)
    }
}
