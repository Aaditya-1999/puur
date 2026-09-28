//
//  ChatInboxCell.swift
//  Puur
//
//  Created by Appinventiv on 05/01/21.
//

import UIKit

class ChatInboxCell: UITableViewCell {
    
    //MARK:- PROPERTIES
    //=================
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var bgView: UIView!
    @IBOutlet weak var userimageView: UIView!
    @IBOutlet weak var userInitialsLabel: UILabel!
    @IBOutlet weak var userImage: UIImageView!
    @IBOutlet weak var userNameLabel: UILabel!
    @IBOutlet weak var lastMessageLabel: UILabel!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var messageCountLabel: UILabel!
}

//MARK:- CELL LIFE CYCLE
//======================
extension ChatInboxCell {
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect) 
        userimageView.round()
        userImage.round()
        messageCountLabel.round()
        self.layoutIfNeeded()
    }
}

//MARK:- PRIVATE FUNCTIONS
//========================
extension ChatInboxCell {
    
    func populate(inbox: Inbox) {
        userNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(17)
        lastMessageLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        
        messageCountLabel.backgroundColor =  #colorLiteral(red: 0.2588235294, green: 0.5137254902, blue: 1, alpha: 1)
        self.populate(member: inbox.chatMember)
        if inbox.unreadCount == 0{
            messageCountLabel.isHidden = true
        }else{
            messageCountLabel.isHidden = false

        }
        if let time = inbox.lastMessage?.messageTimestamp{
//            let tt = Double("1746098356000")!
            timeLabel.text = dateManager.elapsedTime(from: time, inMilliSeconds: true)
            timeLabel.font = AppFonts.SourceSansProRegular.withSize(10)
        }
        
        guard let lastMsg = inbox.lastMessage else {return}
       // printDebug(lastMsg)
    
        if !lastMsg.puurStatus.isBlank {
            if inbox.lastMessage?.receiverId == UserModel.main.uid {
                lastMessageLabel.text = "You are invited"
            }else{
                lastMessageLabel.text = "Invite Sent"
            }
        }else{
            if lastMsg.isBlock && lastMsg.blockedUserId == UserModel.main.uid{
                let decoded = lastMsg.blockedUserMsg?.base64Decoded ?? ""
                lastMessageLabel.text = decoded
            }else{
                lastMessageLabel.text = "\(lastMsg.messageText)"
            }
        }
        
    }
    
    private func populate(member: ChatMember?){
        guard let member = member else{return}
        userNameLabel.text = member.fullName
        var placeholderImage = UIImage()
        let fullName = member.fullName
        if fullName.isBlank{
            placeholderImage = AppImages.profilePlaceholder
        }else{
            placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        }
        let url =  URL(string: member.userImage)
        userImage.kf.setImage(with: url, placeholder: placeholderImage , options: nil)
    }
}
