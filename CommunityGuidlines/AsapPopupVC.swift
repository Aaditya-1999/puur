//
//  AsapPopupVC.swift
//  Puur
//
//  Created by Admin on 07/01/21.
//

import UIKit

class AsapPopupVC: BaseVC {
    
    //MARK:- Varibles
    //=================
    var timer : Timer?
    var type : AsapPopType = .asap
    var isPuurIInvite : Bool = false
    
    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var subheadingLabel: UILabel!
    @IBOutlet weak var homeBtn: UIButton!
    
    
    //MARK:- View Life Cycle Method
    //=================================
    override func viewDidLoad() {
        super.viewDidLoad()
        headingLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        subheadingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(24)
        homeBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(18)
        switch type{
        case .asap:
            headingLabel.text = "HOME"
            subheadingLabel.text = "We’ll notify you when a PUUR pal is matched."
     
        case .invite:
            if isPuurIInvite{
                headingLabel.text = "CONGRATULATIONS"//"INVITE SENT"
                subheadingLabel.text =  "Your PUUR with Emma is set. She’ll call you at the scheduled time."
                //"Congratulations! Your PUUR with Emma is booked. She’ll call you at your scheduled time."
            }else{
                headingLabel.text = "INVITE SENT"
                subheadingLabel.text = "We’ll notify you when you receive a response."
//                "Congratulations! Your PUUR with Emma is booked. She’ll call you at your scheduled time."
                //
            }
        }
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { [weak self] timer in
            self?.popVC()
        }
    }
    
    //MARK:- IBAction
    //================
    @IBAction func homeTapped(_ sender: UIButton) {
        popVC()
    }
    
    private func popVC() {
        timer?.invalidate()
        FlowManager.makeMainTabRoot(with: nil)
    }
    
}
