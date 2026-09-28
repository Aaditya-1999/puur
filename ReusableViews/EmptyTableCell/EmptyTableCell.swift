//
//  EmptyTableCell.swift
//  Puur
//
//  Created by Admin on 21/03/23.
//

import UIKit

class EmptyTableCell: UITableViewCell {

    @IBOutlet weak var emptyLabel: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        emptyLabel.textColor = AppColors.rgb35_31_32_opacity
        emptyLabel.numberOfLines = 0
        emptyLabel.textAlignment = .center
        emptyLabel.font = AppFonts.SourceSansProSemiBold.withSize(15)

    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
