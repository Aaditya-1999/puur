//
//  TabBar.swift
//  PUUR
//
//  Created by Appinventiv on 30/07/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import UIKit

class TabBar: UITabBar {
    
    private var middleButton = UIButton()
    var centerButtonActionHandler: (()->())?
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if self.isHidden {
            return super.hitTest(point, with: event)
        }
        
        let from = point
        let to = middleButton.center
        
        return sqrt((from.x - to.x) * (from.x - to.x) + (from.y - to.y) * (from.y - to.y)) <= 39 ? middleButton : super.hitTest(point, with: event)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
    }
    
    func setupMiddleButton() {
        middleButton.frame.size = CGSize(width: 70, height: 70)
        middleButton.backgroundColor = .clear
        middleButton.layer.cornerRadius = 35
        middleButton.layer.masksToBounds = true
        middleButton.center = CGPoint(x: UIScreen.main.bounds.width / 2, y: 0)
        middleButton.addTarget(self, action: #selector(test), for: .touchUpInside)
        middleButton.setImage(UIImage(named: "ic_contribute_map"), for: .normal)
        addSubview(middleButton)
    }
    
    @objc func test() {
        centerButtonActionHandler?()
    }
}

fileprivate let tabBarItemTag: Int = 10090
extension UITabBar {
    public func addItemBadge(atIndex index: Int) {
        guard let itemCount = self.items?.count, itemCount > 0 else {
            return
        }
        guard index < itemCount else {
            return
        }
        removeItemBadge(atIndex: index)
        
        let badgeView = UIView()
        badgeView.tag = tabBarItemTag + Int(index)
        badgeView.layer.cornerRadius = 5
        badgeView.backgroundColor = UIColor.red
        
        let tabFrame = self.frame
        let percentX = (CGFloat(index) + 0.58) / CGFloat(itemCount)
        let x = (percentX * tabFrame.size.width).rounded(.up)
        let y = (CGFloat(0.05) * tabFrame.size.height).rounded(.up)
    
        if #available(iOS 26, *) {
            badgeView.frame = CGRect(x: x+9, y: y+10, width: 8, height: 8)
        }else{
            badgeView.frame = CGRect(x: x, y: y, width: 8, height: 8)
        }
        badgeView.layer.cornerRadius = 4
        addSubview(badgeView)
    }

    
    //return true if removed success.
    @discardableResult
    public func removeItemBadge(atIndex index: Int) -> Bool {
        for subView in self.subviews {
            if subView.tag == (tabBarItemTag + index) {
                subView.removeFromSuperview()
                return true
            }
        }
        return false
    }
}
