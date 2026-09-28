//
//  RatingConfirmationVC.swift
//  Puur
//
//  Created by Admin on 08/12/20.
//

import UIKit

class RatingConfirmationVC: BaseVC {
    
    @IBOutlet weak var thankyouLabel: UILabel!
    
    var timer: Timer?
    var count: Int?
    var ericaCount:Int = 0
    var puurData : PUURModel = PUURModel()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        thankyouLabel.font = AppFonts.SourceSansProSemiBold.withSize(12)

        timer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { timer in
            timer.invalidate()
            let vc = CheersVC.instantiate(fromAppStoryboard: .Calendar)
            vc.ericaCount = self.ericaCount
            vc.puurData = self.puurData
            self.navigationController?.pushViewController(vc, animated: true)
            
        }
    }
    override func viewWillDisappear(_ animated: Bool) {
        timer?.invalidate()
    }
    
}
