//
//  NoShowConciergeVC.swift
//  Puur
//
//  Created by Admin on 05/01/21.
//

import UIKit

class NoShowConciergeVC: BaseVC {

    var timer: Timer?

    override func viewDidLoad() {
        super.viewDidLoad()
        timer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: true) { timer in
            timer.invalidate()
            AppDelegate.shared.makeRootToTabBarVC()
        }
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
    }

}
