
class Utils {
    
    /**
     Get top most view controller in app hierarchy.
     */
    static var topMostViewController: UIViewController? {
        guard let rootViewController = UIApplication.shared.windows.filter({$0.isKeyWindow}).first?.rootViewController else {
            return nil
        }
        func getTopViewController(fromContainerViewController containerViewController: UIViewController?)-> UIViewController? {
            if let navigationController = containerViewController as? UINavigationController {
                return getTopViewController(fromContainerViewController: navigationController.topViewController)
            } else if let tabBarController = containerViewController as? UITabBarController {
                return getTopViewController(fromContainerViewController: tabBarController.selectedViewController)
            } else if let presentedViewController = containerViewController?.presentedViewController {
                if presentedViewController is UIAlertController {
                    return containerViewController
                }
                return getTopViewController(fromContainerViewController: presentedViewController)
            } else {
                return containerViewController
            }
        }
        return getTopViewController(fromContainerViewController: rootViewController)
    }
    
    static func topViewController(base: UIViewController? = UIApplication.shared.windows.filter({$0.isKeyWindow}).first?.rootViewController) -> UIViewController? {
        if let nav = base as? UINavigationController {
            return topViewController(base: nav.visibleViewController)
        }
        if let tab = base as? UITabBarController {
            if let selected = tab.selectedViewController {
                return topViewController(base: selected)
            }
        }
        if let presented = base?.presentedViewController {
            return topViewController(base: presented)
        }
        return base
    }
    
}
