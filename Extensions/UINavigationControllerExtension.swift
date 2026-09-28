//
//  UINavigationControllerExtension.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import UIKit

// Navigation Controller extension
extension UINavigationController {
    
    override open var childForStatusBarStyle: UIViewController? {
        return self.topViewController
    }
    
    open override var prefersStatusBarHidden: Bool {
        return false
    }
}
extension UIApplication {
    class func getTopViewController(base: UIViewController? = UIApplication.shared.keyWindow?.rootViewController) -> UIViewController? {
        
        if let nav = base as? UINavigationController {
            return getTopViewController(base: nav.visibleViewController)
            
        } else if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
            return getTopViewController(base: selected)
            
        } else if let presented = base?.presentedViewController {
            return getTopViewController(base: presented)
        }
        return base ?? AppDelegate.shared.window?.rootViewController
    }
}
