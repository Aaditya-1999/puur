//
//  UIApplicationExtension.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import UIKit

extension UIApplication {

    ///Opens Settings app
    @nonobjc class var openSettingsApp: Void {

        guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
            return
        }
        
        if UIApplication.shared.canOpenURL(settingsUrl) {
            if #available(iOS 10.0, *) {
                UIApplication.shared.open(settingsUrl, completionHandler: nil)
            } else {
                UIApplication.shared.openURL(settingsUrl)
            }
        }
    }

    ///Disables the ideal timer of the application
    @nonobjc class var disableApplicationIdleTimer: Void {
        self.shared.isIdleTimerDisabled = true
    }

    ///Enables the ideal timer of the application
    @nonobjc class var enableApplicationIdleTimer: Void {
        self.shared.isIdleTimerDisabled = false
    }

    ///Can get & set application icon badge number
    @nonobjc class var appIconBadgeNumber: Int {
        get {
          return UIApplication.shared.applicationIconBadgeNumber
        }
        set {
            UIApplication.shared.applicationIconBadgeNumber = newValue
        }
    }
    
    /// Returns the current window's rootViewController in a thread-safe and multi-scene compatible way
    static var currentRootViewController: UIViewController? {
        var rootVC: UIViewController?
        let block = {
            // Prefer the foregroundActive scene's key window
            if let windowScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive }) {
                rootVC = windowScene.windows.first(where: { $0.isKeyWindow })?.rootViewController
            }
            
            // If not found, fall back to any connected scene's key window
            if rootVC == nil, let anyScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first {
                rootVC = anyScene.windows.first(where: { $0.isKeyWindow })?.rootViewController
            }
            
            // As a final fallback, use the first available window's rootViewController from any scene
            if rootVC == nil, let anyScene = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first, let anyWindow = anyScene.windows.first {
                rootVC = anyWindow.rootViewController
            }
        }
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.sync { block() }
        }
        return rootVC
    }
    
    public class func topViewController() -> UIViewController? {
        return topViewController(UIApplication.currentRootViewController)
    }
    
    public class func topViewController(_ base: UIViewController?) -> UIViewController? {
      //  DispatchQueue.main.async {
            if let nav = base as? UINavigationController {
                return topViewController(nav.visibleViewController)
            }
            if let tab = base as? UITabBarController {
                if let selected = tab.selectedViewController {
                    return topViewController(selected)
                }
            }
            if let presented = base?.presentedViewController {
                return topViewController(presented)
            }
      //  }
        return base
    }
}

