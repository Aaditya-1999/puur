//
//  TitleSubtitleHeaderView.swift
//  Puur
//
//  Created by Aashima Anand on 01/02/21.
//

import UIKit

class TitleSubtitleHeaderView: UITableViewHeaderFooterView {

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var subtitleLabel: UILabel!
    
    /*
    // Only override draw() if you perform custom drawing.
    // An empty implementation adversely affects performance during animation.
    override func draw(_ rect: CGRect) {
        // Drawing code
    }
    */
    func configure(type: NotificationSettingSwitchType) {
        titleLbl.text = type.title
        subtitleLabel.text = type.subTitle
        titleLbl.font =      AppFonts.SourceSansProSemiBold.withFixedSizeTwenty()
        subtitleLabel.font = AppFonts.SourceSansProRegular.withFixedSizeTwenty()//withSize(14)
    }
    
    
}
