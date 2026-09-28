//
//  StartChatLabelCell.swift
//  Puur
//
//  Created by Admin on 14/12/20.
//

import UIKit

class StartChatLabelCell: UITableViewCell {

    @IBOutlet weak var descriptionLabel: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        setupColors()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    private func setupColors() {
        self.descriptionLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
    }
}
