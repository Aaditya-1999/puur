//
//  ButtonSelection.swift
//  Puur
//
//  Created by Admin on 10/12/20.
//

import UIKit

class ButtonSelection: UIButton {
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        setTitleColor(AppColors.rgb35_31_32, for: .normal)
        setTitleColor(AppColors.pureWhite, for: .selected)
    }
    
    override var isSelected: Bool {
        didSet {
            self.tintColor = self.isSelected ? AppColors.rgb35_31_32 : AppColors.clear
            UIView.animate(withDuration: 1.0, delay: 0.0, options: [], animations: { [weak self] in
                    guard let self = self else { return }
                self.backgroundColor = self.isSelected ? AppColors.rgb35_31_32 : AppColors.appBasicBG
            }, completion: nil)
        }
    }
}
