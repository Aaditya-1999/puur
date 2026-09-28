//
//  ButtonCell.swift
//  Puur
//
//  Created by Admin on 14/12/20.
//

import UIKit

class ButtonCell: UITableViewCell {

    @IBOutlet weak var nextBtn: UIButton!
    var didTap: (()->())?
    override func awakeFromNib() {
        super.awakeFromNib()
        setupButton()
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        // Reset or release resources here
    }
    
    @IBAction func btnAction(_ sender: UIButton) {
        self.didTap?()
    }
    
    private func setupButton() {
        nextBtn.backgroundColor = AppColors.rgb49_50_53
        nextBtn.setTitleColor(AppColors.pureWhite, for: .normal)
        nextBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(16)
        nextBtn.cornerRadius = nextBtn.height / 2
    }
}
