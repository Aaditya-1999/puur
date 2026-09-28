//
//  UIDeviceExtension.swift
//  Created by Admin on 17/06/2020.
//

import AVFoundation
import UIKit

// MARK: - UIDEVICE
//==================
extension UIDevice {

    static var size: CGSize {
        return UIScreen.main.bounds.size
    }

    static var height: CGFloat {
        return UIScreen.main.bounds.height
    }

    static var width: CGFloat {
        return UIScreen.main.bounds.width
    }

    @available(iOS 11.0, *)
    static var bottomSafeArea = UIApplication.shared.keyWindow!.safeAreaInsets.bottom

    @available(iOS 11.0, *)
    static let topSafeArea = UIApplication.shared.keyWindow!.safeAreaInsets.top

    static func vibrate() {
        let feedback = UIImpactFeedbackGenerator.init(style: UIImpactFeedbackGenerator.FeedbackStyle.heavy)
        feedback.prepare()
        feedback.impactOccurred()
    }
}


extension UIWindow {
    static var key: UIWindow? {
        if #available(iOS 13, *) {
            return UIApplication.shared.windows.first { $0.isKeyWindow }
        } else {
            return UIApplication.shared.keyWindow
        }
    }
}
