//
//  ReactionCVCell.swift
//  Puur
//
//  Created by Bikramjeet Singh  on 17/06/23.
//

import UIKit

class ReactionCVCell: UICollectionViewCell {
    
    //MARK: - IBOutlets
    
    @IBOutlet private weak var reactionCountLabel: UILabel!
    @IBOutlet private weak var reactionImageView: UIImageView!
    @IBOutlet private weak var underLineView: UIView!
    
    //MARK: - View Lifecycle Methods
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setIntialData()
    }
    
    //MARK: - Private Methods
    
    private func setIntialData() {
        reactionCountLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
        reactionCountLabel.textColor = AppColors.rgb35_31_32
    }
    
    //MARK: - Public Methods
    
    func setCellData(model: ReactionModel, index: Int) {
        underLineView.isHidden = !model.isSelected
        reactionImageView.isHidden = index == 0 ? true : false
        if index == 0 {
            reactionCountLabel.font = AppFonts.SourceSansProSemiBold.withSize(15.0)
            reactionCountLabel.text = "\(model.reactionTitle.capitalizedFirst) \(model.reactionCount)"
        }else {
            reactionCountLabel.font = AppFonts.SourceSansProRegular.withSize(14.0)
            reactionCountLabel.text = "\(model.reactionCount)"
            reactionImageView.image = UIImage(named: model.reactionImage)
        }
    }
    
}
