//
//  CheersVC.swift
//  Puur
//
//  Created by Admin on 08/12/20.
//

import UIKit

class CheersVC: BaseVC {
    var puurData : PUURModel = PUURModel()
    var timer: Timer?
    var showLabel : Bool = false
    var ericaCount:Int = 0
    
    @IBOutlet weak var upperViewLabel: UIView!
    @IBOutlet weak var erisaCounterLbl: UILabel!
    @IBOutlet weak var bottomPoints: UILabel!
    
    @IBOutlet weak var cheers: UILabel!
    @IBOutlet weak var subLabeInfo: UILabel!
    
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        cheers.font = AppFonts.SourceSansProSemiBold.withSize(12)
        subLabeInfo.font = AppFonts.SourceSansProRegular.withSize(17)
        
        printDebug("ERICCAAAAAAAAAAAAAAA VC")
        erisaCounterLbl.text = "\(ericaCount)"
        if ericaCount == 0 || ericaCount == 1{
            bottomPoints.text = "Point"
        }else{
            bottomPoints.text = "Points"
        }
        
        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { timer in
            timer.invalidate()
            let vc = ShareVC.instantiate(fromAppStoryboard: .Share)
            self.navigationController?.pushViewController(vc, animated: true)
        }
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self

        
    }
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }
    
    @IBAction func infoAction(_ sender: UIButton) {
        showLabel = !showLabel
        upperViewLabel.isHidden = showLabel
    }
    
}
