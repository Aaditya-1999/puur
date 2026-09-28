//
//  MainTabBarController.swift
//  NowCrowd
//
//  Created by Appinventiv on 30/07/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import UIKit

class MainTabBarController: UITabBarController,UITabBarControllerDelegate {
    
    weak var shouldPushVC: UIViewController?
    var showCalenderForDate:Date?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        delegate = self
        if let myTabbar = tabBar as? TabBar {
            DispatchQueue.main.async() {[weak self] in
                guard let self else {return}
                initialiseView(tabBar:myTabbar)
            }
        }
    }
    
    private func initialiseView(tabBar:UITabBar) {
        tabBar.tintColor = AppColors.rgb35_31_32
        tabBar.isTranslucent = true
        let appearance = UITabBarAppearance()
        appearance.backgroundColor = .white
        if #available(iOS 15.0, *) {
#if swift(>=5.5)
            tabBar.scrollEdgeAppearance = appearance
#endif
        }
        else {
            // Fallback on earlier versions
        }
        let listVc = PostListController.instantiate(fromAppStoryboard: .FeedPost)
        listVc.tabBarItem.image = #imageLiteral(resourceName: "unselHome")
        listVc.tabBarItem.selectedImage = #imageLiteral(resourceName: "selHome")
        
        let listVc1 = ChatInboxVC.instantiate(fromAppStoryboard: .PuurChat)
        listVc1.tabBarItem.image = #imageLiteral(resourceName: "unselEmail")
        listVc1.tabBarItem.selectedImage = #imageLiteral(resourceName: "selEmail")
        
        let listVc2 = CalendarVC.instantiate(fromAppStoryboard: .Calendar)
        listVc2.tabBarItem.image = #imageLiteral(resourceName: "unselCalendar")
        listVc2.tabBarItem.selectedImage = #imageLiteral(resourceName: "selCalendar")
        
        let listVc3 = ProfileVC.instantiate(fromAppStoryboard: .Profile)
        listVc3.tabBarItem.image = #imageLiteral(resourceName: "unselProfile")
        listVc3.tabBarItem.selectedImage = #imageLiteral(resourceName: "selProfile")
        
        let nav1VC = UINavigationController(rootViewController: listVc)
        nav1VC.isNavigationBarHidden = true
        
        let nav2VC = UINavigationController(rootViewController: listVc1)
        nav2VC.isNavigationBarHidden = true
        //        nav2VC.hidesBottomBarWhenPushed = true
        
        let nav3VC = UINavigationController(rootViewController: listVc2)
        nav3VC.isNavigationBarHidden = true
        //        nav3VC.hidesBottomBarWhenPushed = true
        
        let nav4VC = UINavigationController(rootViewController: listVc3)
        nav4VC.isNavigationBarHidden = true
        //        nav4VC.hidesBottomBarWhenPushed = true
        
        if let vcToBePushed = shouldPushVC {
            nav1VC.pushViewController(vcToBePushed, animated: true)
            shouldPushVC = nil
        }
        
        viewControllers = [nav1VC,nav2VC, nav3VC, nav4VC]
        
    }
    
    
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController) {
//        if selectedIndex == 2 && showCalenderForDate != nil{
//            if let nav = viewController as? UINavigationController,let calVC = nav.viewControllers.first as? CalendarVC{
//                
//            }
//        }
        if let navController = viewController as? UINavigationController,
           let homeVC = navController.viewControllers.first as? PostListController {
            //homeVC.getDatatop(loader: false)
        }
    
        
        if let nav = viewController as? UINavigationController{
            nav.popToRootViewController(animated: true)
        }
        
        
    }
}
