
//  GoogleLoginModel.swift
//  GoogleLogin
//
//  Created by Appinventiv on 10/09/17.
//  Copyright © 2020 Appinventiv. All rights reserved.

import GoogleSignIn
import UIKit

class GoogleLoginViewModel : NSObject {
    
    
    
    
    // MARK: Variables and properties...
    static let shared = GoogleLoginViewModel()
    fileprivate(set) var currentGoogleUser: GoogleLoginModel?
    var success : ((_ googleUser : GoogleLoginModel) -> ())?
    var failure : ((_ error : Error) -> ())?
    
    private override init() {}
    
    func configure(withClientId clientId:String){
        
        GIDSignIn.sharedInstance().clientID = clientId
        GIDSignIn.sharedInstance().delegate = self 
    }
    
    func handleUrl(_ url: URL)->Bool{
        return GIDSignIn.sharedInstance()?.handle(url) ?? false
    }
    // MARK: - Method for google login...
    // MARK: ============================
    func login(fromViewController viewController : UIViewController,
               success : @escaping(_ googleUser : GoogleLoginModel) -> (),
               failure : @escaping(_ error : Error) -> ()) {
        
        logout()
        GIDSignIn.sharedInstance()?.presentingViewController = viewController
        
        // Automatically sign in the user.
        GIDSignIn.sharedInstance()?.restorePreviousSignIn()
        
        GIDSignIn.sharedInstance().signIn()
        self.success = success
        self.failure = failure
    }
    
    func logout(){
        GIDSignIn.sharedInstance().signOut()
    }
}

// MARK: - GIDSignInUIDelegate and GIDSignInDelegate delegare methods...
// MARK: ===============================================================
extension GoogleLoginViewModel : GIDSignInDelegate {
    
    // MARK: To get user details like name, email etc.
    func sign(_ signIn: GIDSignIn!, didSignInFor user: GIDGoogleUser!, withError error: Error!) {
        
        if (error == nil) {
            
            let googleUser = GoogleLoginModel(user)
            currentGoogleUser = googleUser
            success?(googleUser)
            
        } else {
            failure?(error)
        }
        success = nil
        failure = nil
    }
}

