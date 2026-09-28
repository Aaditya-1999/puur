//
//  ButtonWithRightAlignedImage.swift
//  Puur
//
//  Created by Aashima Anand on 11/11/20.
//

import UIKit

class ButtonWithRightAlignedImage: UIButton {
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        setTitleColor(AppColors.rgb35_31_32, for: .normal)
        setTitleColor(AppColors.pureWhite, for: .selected)
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        if imageView != nil {
            if titleLabel?.text == LocalizedString.HigherResilience.localized{
                if self.isSelected {
                    imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: (titleLabel?.width)! - bounds.width * 0.8)
                    titleEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: bounds.width * 0.8 - (titleLabel?.width)!)
                }
                else {
                    imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: (titleLabel?.width)! - bounds.width * 0.8)
                    titleEdgeInsets = UIEdgeInsets(top: 0, left: -12, bottom: 0, right: bounds.width * 0.8 - (titleLabel?.width)!)
                }
            }else if titleLabel?.text == LocalizedString.HealthierMindAndbody.localized{
                imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: (titleLabel?.width)! - bounds.width * 0.8)
                titleEdgeInsets = UIEdgeInsets(top: 0, left: -21, bottom: 0, right: bounds.width * 0.8 - (titleLabel?.width)!)
            }
            else if titleLabel?.text == LocalizedString.HigherSuccessAndEQ.localized{
                imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: (titleLabel?.width)! - bounds.width * 0.8)
                titleEdgeInsets = UIEdgeInsets(top: 0, left: 3, bottom: 0, right: bounds.width * 0.8 - (titleLabel?.width)!)
            }else if titleLabel?.text == LocalizedString.BetterSleepAndEnergy.localized {
                imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: (titleLabel?.width)! - bounds.width * 0.8)
                titleEdgeInsets = UIEdgeInsets(top: 0, left: -17, bottom: 0, right: bounds.width * 0.8 - (titleLabel?.width)!)
            }else if titleLabel?.text == LocalizedString.MoreConfidenceAndCourage.localized {
                imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: (titleLabel?.width)! - bounds.width * 0.8)
                titleEdgeInsets = UIEdgeInsets(top: 0, left: -23, bottom: 0, right: bounds.width * 0.8 - (titleLabel?.width)!)
            }
            else {
                imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: (titleLabel?.width)! - bounds.width * 0.8)
                titleEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: bounds.width * 0.8 - (titleLabel?.width)!)
            }
        }
    }
    override var isSelected: Bool {
        didSet {
            UIView.animate(withDuration: 0.5, delay: 0.0, options: [], animations: { [weak self] in
                guard let self = self else { return }
                self.layer.backgroundColor = self.isSelected ? AppColors.rgb35_31_32.cgColor : AppColors.whiteLoaderBkgroundColor.cgColor
                //AppColors.appBasicBG.cgColor
            }, completion: nil)
        }
    }
    func setCustomImage(normal: UIImage?, selected: UIImage?) {
        setImage(normal, for: .normal)
        setImage(selected, for: .selected)
    }
    
}
