//
//  HomeViewController.swift
//  Puur
//
//  Created by Aashima Anand on 19/11/20.
//

import UIKit
//import NexmoClient
import Firebase
import FBSDKLoginKit
import GoogleSignIn
import FirebaseAuth
class HomeViewController: BaseVC {

    override func viewDidLoad() {
        super.viewDidLoad()
        
    }
    
    @IBAction func logout(_ sender: UIButton) {
        AppUserDefaults.removeAllValues()
        let vc = LandingViewController.instantiate(fromAppStoryboard: .Main)
        let nav = UINavigationController(rootViewController: vc)
        AppDelegate.shared.window?.rootViewController = nav
        AppUserDefaults.save(value: false, forKey: .isNexmoUserConnected) 
    }
}
