//
//  NotificationList+Controller.swift
//  Puur
//
//  Created by Admin on 09/02/21.
//

import SwiftyJSON

//MARK:- NotificationListDelegate
protocol NotificationListDelegate: AnyObject {
    func listSuccess()
    func listFailure()
    
    func setEmptyDataSet(title: String)
    func removeBackView()
    
    func reloadRow(at indexPath: IndexPath)
    
    func gotoCalendar(startTime:String)
}

class NotificationListController {
    
    weak var delegate: NotificationListDelegate?
    
    var data: NotificationListData = NotificationListData()
    
    /// Call this only on pull to refresh...
    func handleRefresh() {
        // This is done so that will display didn't call next page data on pull to refresh
        data.nextHit = 0
        data.pageIndex = 1
        
        getNotificationList(showLoader: false)
    }
    
    /// Call this function to handle the notification list tap.. this function basically deals with the redirection methods on notification tap
    /// - Parameter row: row tapped on
    func didSelect(indexPath: IndexPath,vc:UIViewController) {
        
        // updating read count here....
        data.notificationList[indexPath.row].hasRead = true
        delegate?.reloadRow(at: indexPath)
        
        // below we are managing the redirection based on NotificationType
        switch data.notificationList[indexPath.row].notificationType {
            
        case .waitingReminder, .waitingForAcceptInvite, .puurInviteNotification:
            if data.notificationList[indexPath.row].isPuurISession || (data.notificationList[indexPath.row].firstName == "Emma" && data.notificationList[indexPath.row].lastName == " "){
                FlowManager.openEmmaProfile()
            }else if data.notificationList[indexPath.row].startTime.isEmpty{
                FlowManager.pushChatVC(receiverID: data.notificationList[indexPath.row].from, notificationType: data.notificationList[indexPath.row].notificationType,notificationID: data.notificationList[indexPath.row].id, asapId: data.notificationList[indexPath.row].asapUserId)
                
            }else{
                delegate?.gotoCalendar(startTime: data.notificationList[indexPath.row].startTime)
            }
            
        case  .puurMissedNotification: //waitingForAcceptInvite
            if data.notificationList[indexPath.row].isPuurISession || (data.notificationList[indexPath.row].firstName == "Emma" && data.notificationList[indexPath.row].lastName == " "){
                FlowManager.openEmmaProfile()
                
            }else{
                FlowManager.pushChatVC(receiverID: data.notificationList[indexPath.row].from, notificationType: data.notificationList[indexPath.row].notificationType,notificationID: data.notificationList[indexPath.row].id, asapId: data.notificationList[indexPath.row].asapUserId)

            }
                        
        case .puurAsapNotification, .puurAsapMatchNotification,.puurSessionReminder:
            if data.notificationList[indexPath.row].isCallCompleted{
                CommonFunctions.showToastWithMessage("PUUR ASAP already completed")
            }else if data.notificationList[indexPath.row].isPuurISession || (data.notificationList[indexPath.row].firstName == "Emma" && data.notificationList[indexPath.row].lastName == " "){
                FlowManager.openEmmaProfile()
            }else{
                FlowManager.pushChatVC(receiverID: data.notificationList[indexPath.row].from, notificationType: data.notificationList[indexPath.row].notificationType,notificationID: data.notificationList[indexPath.row].id, asapId: data.notificationList[indexPath.row].asapUserId)
            }
            
        case .missedPending:
            if data.notificationList[indexPath.row].isPuurISession || (data.notificationList[indexPath.row].isPuurINow){
                FlowManager.openEmmaProfile()
                
            }else{
                removeView(vc: vc)
            }
            
        case .missedVoipCall:
            //            let to = UserModel.main.uid == data.notificationList[indexPath.row].from ? data.notificationList[indexPath.row].from : data.notificationList[indexPath.row].to
            //            printDebug(to)
            let too = UserModel.main.uid == data.notificationList[indexPath.row].to ? data.notificationList[indexPath.row].from : data.notificationList[indexPath.row].to
            printDebug(too)
            
            FlowManager.pushChatVC(receiverID: too, notificationType: data.notificationList[indexPath.row].notificationType,notificationID: data.notificationList[indexPath.row].id, asapId: data.notificationList[indexPath.row].asapUserId)
            
            //        case .puurSessionReminder:
            //            break
        case .puurCancelNotification:
            if UserModel.main.is14DayTrialCompleted {
                if UserModel.main.isSubscription {
                    if UserModel.main.isProfileSetting2Complete {
                        // book puur
                        FlowManager.pushPurTimeVC()
                        return
                    } else {
                        // show profile setting
                        FlowManager.pushPuurPerDayVC()
                    }
                } else {
                    FlowManager.pushSubscriptionController()
                    return
                }
            } else {
                if UserModel.main.isFirstPuurScheduled {
                    if UserModel.main.isProfileSetting2Complete {
                        // book puur
                        if UserModel.main.isFirstWeek{
                            FlowManager.pushCongratulationsVC()
                        }else {
                            FlowManager.pushPurTimeVC()
                        }
                        return
                    } else {
                        // show profile setting
                        FlowManager.pushPuurPerDayVC()
                    }
                } else {
                    if UserModel.main.isMasterClassCompleted {
                        // book PUUR
                        if UserModel.main.isFirstWeek{
                            FlowManager.pushCongratulationsVC()
                        }else {
                            FlowManager.pushPurTimeVC()
                        }
                        return
                    } else {
                        // show masterclass
                        FlowManager.pushMasterClassVC()
                    }
                }
                
            }
            break
        case .freeTrialEndNotification:
            FlowManager.pushSubscriptionController()
        case .reactionOnPost, .reactionOnYourComment, .postedCommentOnYourPost, .repliedToYourComment, .mentionedYouInPost, .mentionedYouInComment, .mentionedYouInReply, .postedNewPost, .reactedOnYourReply:
            FlowManager.pushPostDetails(postID: data.notificationList[indexPath.row].postID)
            
        case .adminDailyPost:
            if !data.notificationList[indexPath.row].postID.isEmpty{
                FlowManager.pushPostDetails(postID: data.notificationList[indexPath.row].postID)
            }
            
        case .recommendedPuur:
            FlowManager.pushRecommendationController()
            
        case .other:
            break
        default :
            break
        }
    }
    
    private func pushCommentDetailsVC(postID: String) {
        guard let rootViewController = appDelegate.topViewController() else {
            return
        }
        let postDetailsVC = PuurCommentDetailsVC.instantiate(fromAppStoryboard: .CommentDetails)
        postDetailsVC.postID = postID
        rootViewController.navigationController?.pushViewController(postDetailsVC, animated: true)
    }
    
    func removeView(vc:UIViewController){
        guard let navigationController = vc.navigationController else { return }
        var navigationArray = navigationController.viewControllers
        let temp = navigationArray.first
        navigationArray.removeAll()
        navigationArray.append(temp!)
        let currentDate = Date().unixTimestamp
        AppUserDefaults.save(value: currentDate,forKey: .bookDate)
        AppUserDefaults.save(value: true, forKey: .isbookScreen)
        vc.tabBarController?.selectedIndex = 2
        vc.navigationController?.viewControllers = navigationArray
        
    }
    
    
    
    
    /// Call this function for getting notification listing
    /// - Parameter showLoader: set this to false when called for pagination and pullToRefresh
    func getNotificationList(showLoader: Bool = true) {
        
        WebServices.getNotificationList(params: [ApiKey.limit: data.pageSize, ApiKey.pageNo : data.pageIndex], loader: showLoader, success: { [weak self] (json) in
            
            guard let _self = self else { return }
            
            if _self.data.pageIndex == 1 {
                // This means first page data ...
                _self.data = json
            } else {
                _self.data.nextHit = json.nextHit
                _self.data.notificationList += json.notificationList
            }
            
            _self.data.pageIndex += json.pageIndex
            _self.delegate?.listSuccess()
            
            if _self.data.notificationList.isEmpty {
                _self.delegate?.setEmptyDataSet(title: LocalizedString.noNewNotifications.localized)
            } else {
                _self.delegate?.removeBackView()
            }
            
        }) { [weak self] (error, code) in
            guard let _self = self else { return }
            _self.data.nextHit = 0//false
            if (error as NSError).code == -1009 {
                // means internet connection is offline
                _self.delegate?.setEmptyDataSet(title: error.localizedDescription)
            } else {
                WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
                _self.delegate?.listFailure()
            }
        }
    }
}

