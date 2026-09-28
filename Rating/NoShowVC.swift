//
//  NoShowVC.swift
//  Puur
//
//  Created by Appinventiv on 29/12/20.
//

import UIKit

class NoShowVC: BaseVC {
    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var yesBtn: UIButton!
    @IBOutlet weak var noBtn: UIButton!
    
    var viewModel = NoShowViewModel()
    
    //MARK:- View Life Cycle
    //==================
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }
    
    //MARK:- IBAction
    //==================
    @IBAction func btnAction(_ sender: UIButton) {
        if sender == noBtn {
            AppDelegate.shared.makeRootToTabBarVC()
        } else {
            viewModel.scheduleAsap(isScheduleAsap: true) { (json) in
                let vc = NoShowConciergeVC.instantiate(fromAppStoryboard: .NoShowAndLessRating)
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
        }
    }

}
