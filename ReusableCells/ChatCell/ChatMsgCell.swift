//
//  ChatMsgCell.swift
//  Charity Bussiness App
//
//  Created by Appinventiv on 20/06/19.
//  Copyright © 2019 Appinventiv. All rights reserved.
//

import UIKit

class ChatMsgCell: UITableViewCell {

    //MARK:- @IBOUTLETS
    //==================
    @IBOutlet weak var receivedMessageView: UIView!
    @IBOutlet weak var receivedMessageLabel: UILabel!
    @IBOutlet weak var messageTimeLabel: UILabel!
    @IBOutlet weak var memberNameLabel: UILabel!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var msgTextview: UITextView!
    
    //MARK:- PROPERTIES
    //=================
    
    //MARK:- CELL LIFE CYCLE
    //=======================
    override func awakeFromNib() {
        super.awakeFromNib()
        receivedMessageLabel.isHidden  = true
        msgTextview.isEditable = false
        msgTextview.linkTextAttributes = [.foregroundColor: UIColor.systemBlue]
        msgTextview.isSelectable = true
        msgTextview.isEditable = false
        msgTextview.isUserInteractionEnabled = true
        msgTextview.dataDetectorTypes = .link
        msgTextview.isScrollEnabled = false
        msgTextview.textContainerInset = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    
    }
    
    func populate(message: ChatMessage){
        msgTextview.font = AppFonts.SourceSansProRegular.withSize(16)
        memberNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(17)
        messageTimeLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        ChatHelper.getUserDetails(userId: message.senderId) { (userInfo) in
            DispatchQueue.main.async {
                self.memberNameLabel.text =  userInfo?.fullName
                self.contentView.layoutIfNeeded()///the UI gets set once the values are populated this will set the cell once again when `getUserDetails` fetches result from database reference which takes some extra time..
            }
        }
        if message.isDeleted {
            //                self.receivedMessageLabel.text = "This message has been deleted"
            self.msgTextview.text = "This message has been deleted"
        } else {
            //                self.receivedMessageLabel.text = message.messageText
            self.msgTextview.text = message.messageText
        }
        self.messageTimeLabel.text = dateManager.string(from: message.messageTimestamp, dateFormat: "hh:mm a", inMilliSeconds: true)
    }
}
