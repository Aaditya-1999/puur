//
//  UIButtonExtension.swift
//  Created by Admin on 17/06/2020.
// 

import UIKit

// UIButton Extension
extension UIButton {

    func addRightImage(image: UIImage, offset: CGFloat) {
        self.setImage(image, for: .normal)
        self.imageView?.translatesAutoresizingMaskIntoConstraints = false
        self.imageView?.centerYAnchor.constraint(equalTo: self.centerYAnchor, constant: 0.0).isActive = true
        self.imageView?.trailingAnchor.constraint(equalTo: self.trailingAnchor, constant: -offset).isActive = true
    }
    
    func adjustLeftImage(image: UIImage) {
        self.tintColor = .white
        self.setImage(image, for: .normal)
        self.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 10)
        self.titleEdgeInsets = UIEdgeInsets(top: 0, left: (self.center.x/4)-10, bottom: 0, right: 0)
        self.contentHorizontalAlignment = .center
    }
    
    
    
//    override open var isSelected: Bool {
//        didSet {
//            UIView.animate(withDuration: 0.5, delay: 0.0, options: [], animations: { [weak self] in
//                    guard let self = self else { return }
//                self.layer.backgroundColor = self.isSelected ? AppColors.rgb35_31_32.cgColor : AppColors.appBasicBG.cgColor
//            }, completion: nil)
//        }
//    }
}
