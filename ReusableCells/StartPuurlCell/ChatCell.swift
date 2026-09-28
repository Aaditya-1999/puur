//
//  ChatCell.swift
//  Puur
//
//  Created by Admin on 14/12/20.
//

import UIKit

class ChatCell: UITableViewCell {

    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var msgLabel: UILabel!
    @IBOutlet weak var bottomHintLabel: UILabel!
    
    @IBOutlet weak var bottomHintTop: NSLayoutConstraint!
    @IBOutlet weak var topHeight: NSLayoutConstraint!
    @IBOutlet weak var bottmHintHeight: NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        outerView.backgroundColor = AppColors.chatMsgView
        outerView.cornerRadius = 20
        bottomHintLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        msgLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        topHeight.constant = 10   // default value
    }
    
}
