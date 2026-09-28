//
//  ChatConflictCell.swift
//  Puur
//
//  Created by Admin on 06/05/21.
//

import UIKit

class ChatConflictCell: UITableViewCell {

    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var conflictLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        outerView.layer.cornerRadius = outerView.frame.height / 2
    }
    
    func populateData(message: ChatMessage) {
        let newMsg = "One or more bookings failed due to time conflicts. You'll need to pick a new time on those dates."
        
        let attributedString = NSMutableAttributedString(string: "One or more bookings failed due to conflict. Goto app calender, select date then pick a new time." + dateManager.string(from: (message.startTime as NSString).doubleValue,dateFormat: "MM/dd hh:mm a",inMilliSeconds: false) + ". Please book another PUUR. ")
        let tapString = NSAttributedString(string: "Tap to select another slot ➜", attributes: [NSAttributedString.Key.font:UIFont.systemFont(ofSize: 15, weight: .bold)])
        attributedString.append(tapString)
//        self.conflictLabel.attributedText = attributedString
        self.conflictLabel.text = newMsg
    }
    
}
