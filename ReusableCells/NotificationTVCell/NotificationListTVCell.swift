//
//  NotificationListTVCell.swift
//  Puur
//
//  Created by Deepak on 09/02/21.
//

import UIKit

// This enum contains all types of notification app will receive
enum NotificationType: Int {
    case adminDailyPost             =   1
    case puurAsapNotification       =   2
    case puurSessionReminder        =   3
    case puurInviteNotification     =   4
    case puurCancelNotification     =   5
    case puurMissedNotification     =   6
    case puurAsapMatchNotification  =   7
    case freeTrialEndNotification   =   8
    case syncCalendar               =   9
    case callIsRejected             =   10
    case calls                      =   21
    case missedPending              =   14
    case waitingReminder            =   15
    case reactionOnPost             =   16
    case reactionOnYourComment      =   17
    case postedCommentOnYourPost    =   18
    case repliedToYourComment       =   19
    case mentionedYouInPost         =   22
    case mentionedYouInComment      =   23
    case mentionedYouInReply        =   24
    case postedNewPost              =   25
    case reactedOnYourReply         =   26
    case missedPuurCall             =   30
    case waitingForAcceptInvite     =   31 //second part of 15 type
    case missedVoipCall             =   34
    case recommendedPuur            =   35
    case other
    
    var getImage: UIImage? {
        get {
            switch self {
            case .puurInviteNotification, .puurAsapNotification,.missedVoipCall:
                return AppImages.call_request
         
            case  .puurCancelNotification, .freeTrialEndNotification:
                return AppImages.notificationMail
            
            case .puurMissedNotification:
                return UIImage(systemName: "exclamationmark.circle")
            
            case .puurAsapMatchNotification:
                return AppImages.notificationHeart
            case .puurSessionReminder:
                return AppImages.notificationTime
            case .reactionOnPost,.reactedOnYourReply,.reactionOnYourComment:
                return AppImages.reactionOnPost
                
            case .repliedToYourComment,.postedCommentOnYourPost:
                return AppImages.reactOnComment
                
            case .postedNewPost:
                return AppImages.createdOnPost
                
            case .mentionedYouInPost, .mentionedYouInReply, .mentionedYouInComment:
                return AppImages.mentionOnPost
                
                
            default:
                return AppImages.notificationMail
            }
        }
    }
    
}

class NotificationListTVCell: UITableViewCell {
    
    //MARK:- IBOUTLETS =========================================================
    @IBOutlet private weak var timeLabel: UILabel!
    @IBOutlet private weak var notificationLabel: UILabel!
    @IBOutlet private weak var notificationImage: UIImageView!
    @IBOutlet private weak var backView: UIView!
    @IBOutlet private weak var underLineView: UIView!
    @IBOutlet private weak var notificationbody: UILabel!
    @IBOutlet weak var labelTop: NSLayoutConstraint!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        initialSetups()
    }
    
    private func initialSetups() {
        
        //        selectionStyle = .gray
        
        notificationLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        notificationLabel.textColor = AppColors.navTitleColor
        notificationbody.font = AppFonts.SourceSansProRegular.withSize(14)
        
        timeLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        timeLabel.textColor = AppColors.battleshipGrey
        notificationbody.textColor = AppColors.textfieldText
        //        underLineView.backgroundColor = AppColors.rgb197_197_197
    }
    
    func populateData(data: NotificationList) {
        if data.body.isEmpty {
            notificationLabel.text = data.title
            notificationbody.isHidden = true
            labelTop.constant = 0
        } else {
            notificationbody.isHidden = false
            setAttributtedText(title: data.title, body: data.body)
            labelTop.constant = 2
        }
        timeLabel.text = data.timeStamp
        notificationImage.image = data.notificationType.getImage
        backView.backgroundColor = data.hasRead ? .white : AppColors.themeColor
    }
    
    private func setAttributtedText(title: String, body: String) {
        
        let completeString = NSMutableAttributedString(string: "\(title)\n\(body)", attributes: [
            NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(15),
            NSAttributedString.Key.foregroundColor : AppColors.navTitleColor
        ])
        
        completeString.addAttributes([
            NSAttributedString.Key.font : AppFonts.SourceSansProRegular.withSize(14),
            NSAttributedString.Key.foregroundColor : AppColors.textfieldText
        ], range: NSRange(location: "\(title)\n".count, length: body.count))
        
//        notificationLabel.attributedText = completeString
        notificationLabel.text = title
        notificationbody.text = body
    }
}
