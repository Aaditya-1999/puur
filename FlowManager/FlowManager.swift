//
//  FlowManager.swift
//  PUUR
//
//  Created by PUUR on 05/06/19.
//

import SwiftyJSON
import SwiftKeychainWrapper

class FlowManager {
    
    private init() {}
    
    static func pushChatVC(receiverID: String, notificationType: NotificationType,notificationID:String="",asapId:String="") {
        AppUserDefaults.save(value: true, forKey: .newInvite)
        CommonFunctions.showActivityLoader()
        sendMessage(to: receiverID, notificationType: notificationType, notificationId: notificationID, asapId: asapId)
    }
    
    private static func sendMessage(to receiverID: String, notificationType: NotificationType,notificationId:String,asapId:String) {
        ChatHelper.checkifNewSingleChat(forUserId: receiverID, curUserId: UserModel.main.uid) { (roomId) in
            if let roomId = roomId {
               // CommonFunctions.showToastWithMessageWithTwoSec("checkSingleNEw")
                ChatHelper.getChatRoomDetails(roomId: roomId, completion: { (room) in
                    if let room = room {
                        printDebug("Room exists")
                        startChat(userId: receiverID, chatType: .old, room: room, notificationType: notificationType, notificationId: notificationId, asapId: asapId)
                    } else{
                        CommonFunctions.showToastWithMessage("Cannot have chat room details")
                    }
                })
            } else {
                printDebug("New chat")
                startChat(userId: receiverID, chatType: .new, room: nil, notificationType: notificationType, notificationId: notificationId, asapId: asapId)
            }
        }
    }
    
    private static func startChat(userId: String ,chatType: ChatType, room: ChatRoom?, notificationType: NotificationType,notificationId:String,asapId:String){
       // CommonFunctions.showToastWithMessageWithTwoSec("StartChatfunc")
        ChatHelper.getUserDetails(userId: userId) { (member) in
            if let member = member {
                if chatType == .old{
                    //CommonFunctions.showToastWithMessageWithTwoSec("itsOld")
                    pushToChatVC(room: room, type: chatType, memberDetail: member, notificationType: notificationType, notificationId: notificationId, asapId: asapId)
                }else{
                    createRoom(receiver: member, receiverId: userId, chatType: chatType, notificationType: notificationType, notificationId: notificationId, asapId: asapId)
                }
            } else {
                CommonFunctions.showToastWithMessage("Cannot fetch user details")
            }
        }
    }
    
    private static func createRoom(receiver: ChatMember, receiverId: String, chatType: ChatType, notificationType: NotificationType,notificationId:String,asapId:String) {
        let user = UserModel.main
        let dictionary: [String:Any] = ["name":user.firstName,
                                        "email": user.email,
                                        "userId": user.uid]
        let sender: ChatMember = ChatMember(with: JSON(dictionary))
        let room = ChatHelper.createRoom(forUserId: receiverId, curUserId: UserModel.main.uid, type: .single, members: [sender,receiver])
        pushChatVC(room: room, type: chatType, memberDetail: receiver, notificationType: notificationType, notificationId: notificationId, asapId: asapId)
    }
    
    private static func pushChatVC(room: ChatRoom?, type: ChatType, memberDetail: ChatMember, notificationType: NotificationType,notificationId:String,asapId:String) {
                
//        DispatchQueue.global(qos: .background).async {
            DispatchQueue.main.async {           // CommonFunctions.showToastWithMessageWithTwoSec("pushh")
                CommonFunctions.hideActivityLoader()
                AppUserDefaults.save(value: false, forKey: .newInvite)
                let singleChatVc = ChatMsgVC.instantiate(fromAppStoryboard: .PuurChat)
                singleChatVc.chatController.chatRoom = room
                singleChatVc.chatController.chatMember = memberDetail
                singleChatVc.chatController.chatType = type
                singleChatVc.notificationType = notificationType
                singleChatVc.notificationID = notificationId
                singleChatVc.asapPuurID = asapId
                if let navVC = AppDelegate.shared.getNavigationController {
                    //CommonFunctions.showToastWithMessageWithTwoSec("pushhNAvvv")
                    navVC.pushViewController(singleChatVc, animated: false)
                } else {
                    makeRootVC(vc: singleChatVc)
                }
            }
//        }
    }
    
    static func openEmmaProfile() {
            DispatchQueue.main.async {
                CommonFunctions.hideActivityLoader()
                AppUserDefaults.save(value: false, forKey: .newInvite)
                let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
                if environment == .dev{
                  vc.userId = "68676b5f75ec77079e945016" //DEV
                }else if environment == .staging{
                    vc.userId = "6891d5c01220c0706e177dcf" //QA
                }else{
                    vc.userId = "6883cad38683dd6d047a85bb" //Prod
                }
                vc.isShowInviteButton = true
                vc.viewModel.viewType = .OnlySlots
                vc.viewModel.isAI = true
                vc.viewModel.showChangeDate = false
                if let navVC = AppDelegate.shared.getNavigationController {
                    navVC.pushViewController(vc, animated: false)
                } else {
                    makeRootVC(vc: vc)
                }
            }
    }
    
    

                
    static func pushToChatVC(room: ChatRoom?, type: ChatType, memberDetail: ChatMember, notificationType: NotificationType,notificationId:String,asapId:String) {
//        DispatchQueue.global(qos: .background).async {
            DispatchQueue.main.async {            // CommonFunctions.showToastWithMessageWithTwoSec("pushhCht")
                CommonFunctions.hideActivityLoader()
                AppUserDefaults.save(value: false, forKey: .newInvite)
                let singleChatVc = ChatMsgVC.instantiate(fromAppStoryboard: .PuurChat)
                singleChatVc.chatController.chatRoom = room
                singleChatVc.chatController.chatMember = memberDetail
                singleChatVc.chatController.chatType = type
                singleChatVc.notificationType = notificationType
                singleChatVc.notificationID = notificationId
                singleChatVc.asapPuurID = asapId
                if let navVC = AppDelegate.shared.getNavigationController {
                    // CommonFunctions.showToastWithMessageWithTwoSec("pushhChtNav")
                    navVC.pushViewController(singleChatVc, animated: false)
                } else {
                    makeRootVC(vc: singleChatVc)
                }
            }
//        }
    }
    
    static func pushPurTimeVC() {
        let vc = PuurTimeVC.instantiate(fromAppStoryboard: .Community)
        if let navVC = AppDelegate.shared.getNavigationController {
            navVC.pushViewController(vc, animated: true)
        } else {
            makeRootVC(vc: vc)
        }
    }
    
    static func pushPuurPerDayVC() {
        let vc = PuurPerDayVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
        if let navVC = AppDelegate.shared.getNavigationController {
            navVC.pushViewController(vc, animated: true)
        } else {
            makeRootVC(vc: vc)
        }
    }
    
    static func pushMasterClassVC() {
        let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
        if let navVC = AppDelegate.shared.getNavigationController {
            navVC.pushViewController(vc, animated: true)
        } else {
            makeRootVC(vc: vc)
        }
    }
    
    static func  pushPostDetails(postID: String) {
        let vc = PuurCommentDetailsVC.instantiate(fromAppStoryboard: .CommentDetails)
        vc.postID = postID
        vc.isFromNotification = true
        
        if let navVC = AppDelegate.shared.getNavigationController {
            navVC.navigationBar.isHidden = true
            navVC.pushViewController(vc, animated: true)
        } else {
            if postID.isEmpty {
                makeRootVC(vc: vc)
            }else {
                let homeVc = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
                homeVc.selectedIndex = 0
                let navigationVC = UINavigationController(rootViewController: homeVc)
                let vc = PuurCommentDetailsVC.instantiate(fromAppStoryboard: .CommentDetails)
                vc.postID = postID
                vc.isFromNotification = true
                let viewControllers = [homeVc,vc]
                navigationVC.setViewControllers(viewControllers, animated: false)
                navigationVC.navigationBar.isHidden = true
                AppDelegate.shared.window?.rootViewController = navigationVC
            }
        }
    }
    
    
    static func pushSubscriptionController() {
        let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
        //        let subscriptionVC = SubscriptionVC.instantiate(fromAppStoryboard: .Subscription)
        if let navVC = AppDelegate.shared.getNavigationController {
            navVC.pushViewController(subscriptionVC, animated: true)
        } else {
            makeRootVC(vc: subscriptionVC)
        }
    }
    
    static func pushRecommendationController() {
        let recommendationVC = RecommendationVC.instantiate(fromAppStoryboard: .Profile)
        recommendationVC.hidesBottomBarWhenPushed = true
        if let navVC = AppDelegate.shared.getNavigationController {
            navVC.pushViewController(recommendationVC, animated: true)
        } else {
//            makeRootVC(vc: recommendationVC)
            let homeVc = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
            homeVc.selectedIndex = 0
            let navigationVC = UINavigationController(rootViewController: homeVc)
            let vc = RecommendationVC.instantiate(fromAppStoryboard: .Profile)
            let viewControllers = [homeVc,vc]
            navigationVC.setViewControllers(viewControllers, animated: false)
            navigationVC.navigationBar.isHidden = true
            AppDelegate.shared.window?.rootViewController = navigationVC
        }
    }
    
    static func openUserProfile(userId:String,profileMode:ProfileMode){
        let userProfileVC = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        userProfileVC.userId = userId
        userProfileVC.isShowInviteButton = true
        userProfileVC.viewModel.viewType = profileMode
        userProfileVC.hidesBottomBarWhenPushed = true
        DispatchQueue.main.async {
            if let navVC = AppDelegate.shared.getNavigationController {
                navVC.pushViewController(userProfileVC, animated: true)
            } else {
                //makeRootVC(vc: userProfileVC)
                let homeVc = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
                homeVc.selectedIndex = 0
                let navigationVC = UINavigationController(rootViewController: homeVc)
                let userProfileVC = UserProfileVC.instantiate(fromAppStoryboard: .Share)
                userProfileVC.userId = userId
                userProfileVC.isShowInviteButton = true
                userProfileVC.viewModel.viewType = profileMode
                userProfileVC.hidesBottomBarWhenPushed = true
                let viewControllers = [homeVc,userProfileVC]
                navigationVC.setViewControllers(viewControllers, animated: false)
                navigationVC.navigationBar.isHidden = true
                AppDelegate.shared.window?.rootViewController = navigationVC
            }
        }
    }
   
    
    static func postDetails(postID:String){
        let userProfileVC = PuurCommentDetailsVC.instantiate(fromAppStoryboard: .CommentDetails)
        userProfileVC.postID = postID
        userProfileVC.hidesBottomBarWhenPushed = true
        DispatchQueue.main.async {
            if let navVC = AppDelegate.shared.getNavigationController {
                navVC.pushViewController(userProfileVC, animated: true)
            } else {
                //makeRootVC(vc: userProfileVC)
                let homeVc = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
                homeVc.selectedIndex = 0
                let navigationVC = UINavigationController(rootViewController: homeVc)
                let userProfileVC = PuurCommentDetailsVC.instantiate(fromAppStoryboard: .CommentDetails)
                userProfileVC.postID = postID
                userProfileVC.hidesBottomBarWhenPushed = true
                let viewControllers = [homeVc,userProfileVC]
                navigationVC.setViewControllers(viewControllers, animated: false)
                navigationVC.navigationBar.isHidden = true
                AppDelegate.shared.window?.rootViewController = navigationVC
            }
        }
    }
    
    
    static func pushCongratulationsVC() {
        let vc = CongratulationsVC.instantiate(fromAppStoryboard: .Congratulation)
        vc.viewModel = CongratulationViewModel(delegate: vc)
        if let navVC = AppDelegate.shared.getNavigationController {
            navVC.pushViewController(vc, animated: true)
        } else {
            makeRootVC(vc: vc)
        }
    }
    
    static func makeRootVC(vc: UIViewController) {
        if AppDelegate.shared.window ==  nil {
            AppDelegate.shared.window = UIWindow(frame: UIScreen.main.bounds)
        }
        
        if UserModel.main.uid.isEmpty {
            // User is not logged in
            AppDelegate.shared.makeRootVCOnWindow(to: LandingViewController.instantiate(fromAppStoryboard: .Main))
            return
        } else {
            if ((vc as? MainTabBarController) != nil) {
                // means this is tab bar VC , which is gong to make root view controller.. so we will not be pushing it on Nav...
                if let navVC = AppDelegate.shared.getNavigationController {
                    navVC.popToRootViewController(animated: true)
                    return
                } else {
                    makeMainTabRoot(with: vc)
                }
            } else {
                if let navVC = AppDelegate.shared.getNavigationController {
                    navVC.pushViewController(vc, animated: true)
                    return
                } else {
                    makeMainTabRoot(with: vc)
                }
            }
        }
        
    }
    
    static func makeMainTabRoot(with  rootVC: UIViewController?) {
        let tabBarVC = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
        tabBarVC.shouldPushVC = rootVC
        AppDelegate.shared.window?.rootViewController = tabBarVC
    }
    
    
    static func makeCalendarTabRoot(invitationDate:String) {
        if let tabBarVC = AppDelegate.shared.window?.rootViewController as? MainTabBarController {
            AppUserDefaults.save(value: invitationDate,
                                 forKey: .bookDate)
            AppUserDefaults.save(value: true, forKey: .isbookScreen)
            tabBarVC.selectedIndex = 2
        } else {
            makeMainTabRoot(with: nil)
        }
    }
}

// MARK: - UInavigationViewController Extension
//======================================================
extension UINavigationController {
    public func hasViewController(ofKind kind: AnyClass) -> UIViewController? {
        return self.viewControllers.first(where: {$0.isKind(of: kind)})
    }
}

// MARK: - To get to top most VC
//===========================================
extension UIApplication {
    func topMostViewController() -> UIViewController? {
        let window = UIApplication.shared.connectedScenes
            .filter({$0.activationState == .foregroundActive})
            .map({$0 as? UIWindowScene})
            .compactMap({$0})
            .first?.windows
            .filter({$0.isKeyWindow}).first
        return window?.rootViewController?.topMostViewController()
    }
}
