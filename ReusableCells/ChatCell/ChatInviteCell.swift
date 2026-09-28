//
//  ChatInviteCell.swift
//  Puur
//
//  Created by Appinventiv on 12/01/21.
//

import UIKit

class ChatInviteCell: UITableViewCell {
    
    //MARK:- @IBOUTLETS
    //==================
    @IBOutlet weak var inviteToLbl: UILabel!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var timeLbl: UILabel!
    @IBOutlet weak var repeatLbl: UILabel!
    @IBOutlet weak var inviteResultLbl: UILabel!
    @IBOutlet weak var inviteAcceptBtn: UIButton!
    @IBOutlet weak var inviteEditBtn: UIButton!
    @IBOutlet weak var inviteCancelBtn: UIButton!
    @IBOutlet weak var resultHeightConstraint: NSLayoutConstraint!
    
    @IBOutlet weak var dte: UILabel!
    @IBOutlet weak var tme: UILabel!
    @IBOutlet weak var repeatt: UILabel!
    //MARK:- PROPERTIES
    //=================
    var didTap: ((UIButton)->())?
    //MARK:- CELL LIFE CYCLE
    //=======================
    override func awakeFromNib() {
        super.awakeFromNib()
        
        dateLbl.font = AppFonts.SourceSansProRegular.withSize(15)
        timeLbl.font = AppFonts.SourceSansProRegular.withSize(15)
        repeatLbl.font = AppFonts.SourceSansProRegular.withSize(15)

        dte.font = AppFonts.SourceSansProRegular.withSize(13)
        tme.font = AppFonts.SourceSansProRegular.withSize(13)
        repeatt.font = AppFonts.SourceSansProRegular.withSize(13)

        
        inviteResultLbl.font = AppFonts.SourceSansProRegular.withSize(15)

    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        self.inviteToLbl.text = ""
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
    }
    @IBAction func btnAction(_ sender: UIButton) {
        self.didTap?(sender)
    }
        
    func populateForReciver(message: ChatMessage) {
        self.inviteToLbl.text = "You are invited".uppercased()
        let now = Date().toLocalTime()
        let timestamp = (message.date as NSString).doubleValue
        let inviteTime =  NSDate(timeIntervalSince1970: timestamp/1000) as Date
        let inviteTimetoLocal = inviteTime.toLocalTime()
        switch message.puurStatus {
        case PUURStatus.invited.rawValue:
            // printDebug(now)
            // printDebug(inviteTimetoLocal)
            if now > inviteTimetoLocal.plus(minutes: 30){
                inviteResultLbl.text = "Invitation Expired"
                inviteAcceptBtn.isHidden = true
                inviteEditBtn.isHidden = true
                inviteCancelBtn.isHidden = true
                inviteCancelBtn.isEnabled = false
                inviteResultLbl.isHidden = false
            }else{
                inviteResultLbl.text = ""
                inviteResultLbl.isHidden = true
                inviteAcceptBtn.isHidden = false
                inviteEditBtn.isHidden = false
                inviteCancelBtn.isHidden = false
                inviteCancelBtn.isEnabled = true
                inviteCancelBtn.setImage(#imageLiteral(resourceName: "icCross2") , for: .normal)
            }
            break
            
        case PUURStatus.accepted.rawValue:
            if now > inviteTimetoLocal.plus(hours: 8){
                inviteResultLbl.text = "Invitation Expired"
                inviteAcceptBtn.isHidden = true
                inviteEditBtn.isHidden = true
                inviteCancelBtn.isHidden = true
                inviteCancelBtn.isEnabled = false
                inviteResultLbl.isHidden = false
            }else{
                inviteResultLbl.text = "Invitation Accepted"
                inviteAcceptBtn.isHidden = true
                inviteEditBtn.isHidden = false
                inviteCancelBtn.isHidden = false
                inviteResultLbl.isHidden = false
                inviteCancelBtn.isEnabled = true
                inviteCancelBtn.setImage(#imageLiteral(resourceName: "icCross2") , for: .normal)

            }
            break
            
        case PUURStatus.canceled.rawValue:
            inviteResultLbl.text = "Invitation Canceled"
            inviteAcceptBtn.isHidden = true
            inviteEditBtn.isHidden = true
            inviteCancelBtn.isHidden = false
            inviteCancelBtn.isEnabled = false
            inviteCancelBtn.setImage(nil , for: .normal)
            break
            
        case PUURStatus.declined.rawValue:
            inviteResultLbl.text = "Invitation Declined"
            inviteAcceptBtn.isHidden = true
            inviteEditBtn.isHidden = true
            inviteCancelBtn.isHidden = false
            inviteCancelBtn.isEnabled = false
            inviteCancelBtn.isEnabled = true
            inviteCancelBtn.setImage(nil , for: .normal)
            break
            
        default:
            inviteResultLbl.text = "PUUR Completed"
            inviteAcceptBtn.isHidden = true
            inviteCancelBtn.isHidden = true
            inviteEditBtn.isHidden = true
            break
        }
        self.inviteToLbl.text = "You are invited".uppercased()
        self.dateLbl.text = dateManager.string(from: (message.date as NSString).doubleValue,
                                               dateFormat: "MM/dd",
                                               inMilliSeconds: true)
        self.timeLbl.text = dateManager.string(from: (message.date as NSString).doubleValue,
                                               dateFormat: "hh:mm a",
                                               inMilliSeconds: true)
        self.repeatLbl.text = message.repeatType
        self.setNeedsDisplay()
        
    }
    
    
    func populateForSender(message: ChatMessage,receiverName:String="") {
        //printDebug(message)
        self.inviteAcceptBtn.isHidden = true
        let now = Date().toLocalTime()
        let timestamp = (message.date as NSString).doubleValue
        let inviteTime =  NSDate(timeIntervalSince1970: timestamp/1000) as Date
        let inviteTimetoLocal = inviteTime.toLocalTime()
        
        var Username = ""
        Username = receiverName
        var components = Username.components(separatedBy: " ")
        if components.count > 0 {
            Username = components.removeFirst()
        }
        if  message.senderId == UserModel.main.uid {
            self.inviteToLbl.text = "Invitation to \(Username)".uppercased()
            
        }else{
            self.inviteToLbl.text = "You are invited".uppercased()
        }
        
        switch message.puurStatus {
        case PUURStatus.invited.rawValue:
            //                printDebug(now)
            //                printDebug(inviteTimetoLocal)
            
            if now > inviteTimetoLocal.plus(minutes: 30){
                inviteResultLbl.text = "Invitation Expired"
                inviteAcceptBtn.isHidden = true
                inviteEditBtn.isHidden = true
                inviteCancelBtn.isHidden = true
                inviteCancelBtn.isEnabled = true
            }else{
                if  message.senderId != UserModel.main.uid {
                    inviteResultLbl.text = ""
                    inviteResultLbl.isHidden = true
                    inviteAcceptBtn.isHidden = false
                    inviteEditBtn.isHidden = false
                    inviteCancelBtn.isHidden = false
                    inviteCancelBtn.isEnabled = true
                    inviteCancelBtn.setImage(#imageLiteral(resourceName: "icCross2") , for: .normal)
                }else{
                    inviteResultLbl.text = ""//"Invitation Sent"
                    inviteEditBtn.isHidden = false
                    inviteCancelBtn.isHidden = false
                    inviteCancelBtn.isEnabled = true
                    inviteCancelBtn.setImage(#imageLiteral(resourceName: "icCross2") , for: .normal)
                }
            }
            
            break
            
        case PUURStatus.accepted.rawValue:
            if now > inviteTimetoLocal.plus(hours: 8){
                inviteResultLbl.text = "Invitation Expired"
                inviteAcceptBtn.isHidden = true
                inviteEditBtn.isHidden = true
                inviteCancelBtn.isHidden = true
                inviteResultLbl.isHidden = false
            }else{
                inviteResultLbl.text = "Invitation Accepted"
                inviteResultLbl.isHidden = false
                inviteAcceptBtn.isHidden = true
                inviteEditBtn.isHidden = false
                inviteCancelBtn.isHidden = false
                inviteCancelBtn.isEnabled = true
                inviteCancelBtn.setImage(#imageLiteral(resourceName: "icCross2") , for: .normal)
            }
            break
            
        case PUURStatus.canceled.rawValue:
            inviteResultLbl.text = "Invitation Canceled"
            inviteResultLbl.isHidden = false
            inviteEditBtn.isHidden = true
            inviteCancelBtn.isHidden = true
            inviteCancelBtn.isEnabled = false
            inviteCancelBtn.setImage(nil , for: .normal)
            break
            
        case PUURStatus.declined.rawValue:
            inviteResultLbl.text = "Invitation Declined"
            inviteAcceptBtn.isHidden = true
            inviteEditBtn.isHidden = true
            inviteCancelBtn.isHidden = false
            inviteCancelBtn.isEnabled = false
            inviteCancelBtn.setImage(nil , for: .normal)
            break
            
        default:
            inviteResultLbl.text = "PUUR Completed"
            inviteAcceptBtn.isHidden = true
            inviteCancelBtn.isHidden = true
            inviteEditBtn.isHidden = true
            break
        }
       //self.inviteToLbl.text = "Invitation to \(Username)".uppercased()
        self.dateLbl.text = dateManager.string(from: (message.date as NSString).doubleValue,
                                               dateFormat: "MM/dd",
                                               inMilliSeconds: true)
        self.timeLbl.text = dateManager.string(from: (message.date as NSString).doubleValue,
                                               dateFormat: "hh:mm a",
                                               inMilliSeconds: true)
        self.repeatLbl.text = message.repeatType
        if  message.senderId == UserModel.main.uid {
            self.inviteToLbl.text = "Invitation to \(Username)".uppercased()

        }else{
            self.inviteToLbl.text = "You are invited".uppercased()
        }
        self.setNeedsDisplay()
        
    }
    
    //    func getDateStr(timeStamp:Double)->(String,String,String) {
    //        let dateFromServer = NSDate(timeIntervalSince1970:timeStamp/1000)
    //        let dateFormater : DateFormatter = DateFormatter()
    //        dateFormater.dateFormat = "MM/dd hh:mm a"
    //        let dateStr = dateFormater.string(from: dateFromServer as Date)
    //        let dateInString = dateStr.split(separator: " ")
    //        return (String(dateInString.first ?? ""),String(dateInString[1] ?? ""),String(dateInString.last ?? ""))
    //    }
}
