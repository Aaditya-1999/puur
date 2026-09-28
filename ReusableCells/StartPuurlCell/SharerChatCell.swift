//
//  SharerChatCell.swift
//  Puur
//
//  Created by Admin on 17/12/20.
//

import UIKit

class SharerChatCell: UITableViewCell {
    
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var chatMsgLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var topHeight: NSLayoutConstraint!
    @IBOutlet weak var bottomHeight: NSLayoutConstraint!
    @IBOutlet weak var desTopHeight: NSLayoutConstraint!
   
    
    override func awakeFromNib() {
        super.awakeFromNib()
        outerView.backgroundColor = AppColors.greyWhite
        outerView.cornerRadius = 20
        setupColors()
        chatMsgLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
        descriptionLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    private func setupColors() {
//        descriptionLabel.textColor = AppColors.rgb96_96_96.withAlphaComponent(0.7)
    }
    
}
