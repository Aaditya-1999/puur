//
//  ConciergeCell.swift
//  Puur
//
//  Created by Admin on 08/02/21.
//

import UIKit

class ConciergeCell: UITableViewCell {

    @IBOutlet weak var profileImage: UIImageView!
    override func awakeFromNib() {
        super.awakeFromNib()
        profileImage.cornerRadius = profileImage.height / 2
        self.backgroundColor = .clear
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }

}
