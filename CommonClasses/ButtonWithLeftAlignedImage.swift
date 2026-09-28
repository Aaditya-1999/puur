//
//  ButtonWithLeftAlignedImage.swift
//  Puur
//
//  Created by Aashima Anand on 10/11/20.
//


import UIKit

class ButtonWithLeftAlignedImage: UIButton {
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        backgroundColor = AppColors.pureWhite
        setTitleColor(AppColors.rgb35_31_32, for: .normal)
        setTitleColor(AppColors.pureWhite, for: .selected)
        titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
    }
    
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if imageView != nil {
            imageEdgeInsets = UIEdgeInsets(top: 5, left: 10 , bottom: 5, right: 5)
            titleEdgeInsets = UIEdgeInsets(top: 0, left: 20, bottom: 0, right: 0)
            
        }
    }
    
    override var isSelected: Bool {
        didSet {
            UIView.animate(withDuration: 0.5, delay: 0.0, options: [], animations: { [weak self] in
                guard let self = self else { return }
                self.backgroundColor = self.isSelected ? AppColors.rgb35_31_32 : AppColors.appBasicBG
            }, completion: nil)
        }
    }
    
    func flash() {
        let flash = CABasicAnimation(keyPath: "opacity")
        flash.duration = 0.3
        flash.fromValue = 1
        flash.toValue = 0.1
        flash.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        flash.autoreverses = true
        flash.repeatCount = 2
        layer.add(flash, forKey: nil)
    }
    func pulsate() {
        let pulse = CASpringAnimation(keyPath: "transform.scale")
        pulse.duration = 0.4
        pulse.fromValue = 0.7
        pulse.toValue = 1.0
        pulse.autoreverses = false
        pulse.repeatCount = .zero
        pulse.initialVelocity = 0.5
        pulse.damping = 1.0
        layer.add(pulse, forKey: nil)
    }
}


class ButtonWithLeftAlignedImaged: UIButton {
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        backgroundColor = AppColors.pureWhite
        setTitleColor(AppColors.rgb35_31_32, for: .normal)
        setTitleColor(AppColors.pureWhite, for: .selected)
        titleLabel?.font = AppFonts.SourceSansProRegular.withSize(17)
        // pulsate()
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        if imageView != nil {
            imageEdgeInsets = UIEdgeInsets(top: 5, left: 5 , bottom: 5, right: bounds.width * 0.8 - (titleLabel?.width)!)
            titleEdgeInsets = UIEdgeInsets(top: 0, left: -(imageView?.frame.width)!, bottom: 0, right: 0)
        }
    }
    
    override var isSelected: Bool {
        didSet {
            UIView.animate(withDuration: 0.5, delay: 0.0, options: [], animations: { [weak self] in
                guard let self = self else { return }
                self.backgroundColor = self.isSelected ? AppColors.rgb35_31_32 : AppColors.appBasicBG
            }, completion: nil)
        }
    }
    
    func flash() {
        let flash = CABasicAnimation(keyPath: "opacity")
        flash.duration = 0.3
        flash.fromValue = 1
        flash.toValue = 0.1
        flash.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.easeInEaseOut)
        flash.autoreverses = true
        flash.repeatCount = 2
        layer.add(flash, forKey: nil)
    }
    
    func pulsate() {
        let pulse = CASpringAnimation(keyPath: "transform.scale")
        pulse.duration = 0.4
        pulse.fromValue = 0.7
        pulse.toValue = 1.0
        pulse.autoreverses = false
        pulse.repeatCount = .zero
        pulse.initialVelocity = 0.5
        pulse.damping = 1.0
        layer.add(pulse, forKey: nil)
    }
}
