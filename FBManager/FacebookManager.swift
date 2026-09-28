//
//  FacebookManager.swift
//

import UIKit
import FBSDKCoreKit
import FBSDKLoginKit


struct SocialDetail {
    var name: String?
    var email: String?
    var userId: String?
    var errorMsg: String?
    var idToken: String?
    
    init() { }
    init(errorMsg: String) {
        self.errorMsg = errorMsg
    }
}

typealias FacebookCallBack = (_ success:Bool, _ result: SocialDetail?) -> Void

class FacebookManager: NSObject {
    
    static let sharedInstance = FacebookManager()
    
    
    // Check whether session is valid or not based on FBSDKAccessToken
    func isFacebookSessionValid() -> Bool {
        var isAccessTokenValid : Bool
        if(AccessToken.current != nil) {
            isAccessTokenValid = true
        } else {
            isAccessTokenValid = false
        }
        return isAccessTokenValid
    }
    
    func facebookAccessToken() -> String? {
        return AccessToken.current?.tokenString
    }
    
    func loginFBFromViewController(_ parentViewControler : UIViewController!, handler:@escaping FacebookCallBack) {
        
        printDebug("SDK version \(String(describing: Settings.sdkVersion))")

        
        let loginManager = LoginManager()
        let facebookReadPermissions = ["public_profile", "email"]
        
        loginManager.logIn(permissions: facebookReadPermissions, from: parentViewControler) { (result: LoginManagerLoginResult?, error: Error?) in
            if let _error = error {
                printDebug("Process error")
                handler(false, SocialDetail(errorMsg: _error.localizedDescription))
            } else if (result?.isCancelled)! {
                handler(false, nil)
                printDebug("Cancelled");
            } else {
                
                if let fbResult = result, let fbUserID = fbResult.token?.userID {
                 
                    printDebug("UserID \(String(describing: fbUserID))")
                    let graphRequest : GraphRequest = GraphRequest(graphPath:  "\(String(describing: fbUserID))?fields=id,name,email,gender")
                    
                    graphRequest.start(completionHandler: { (connection, resultForUserDetail, error) -> Void in
                        
                        if let _error = error {
                            // Process error
                            printDebug("Error: \(String(describing: _error.localizedDescription))")
                            handler(false, SocialDetail(errorMsg: _error.localizedDescription))
                        }
                        else
                        {
                            
                            if let resultForUserDetailDict = resultForUserDetail as? NSDictionary {
                                
                                var socialDetailDict = SocialDetail()
                                
                                if let name = resultForUserDetailDict.value(forKey: "name") as? String {
                                    socialDetailDict.name = name
                                }
                                
                                if let email = resultForUserDetailDict.value(forKey: "email") as? String {
                                    socialDetailDict.email = email
                                }
                                
                                socialDetailDict.userId = fbUserID
//                                socialDetailDict.userId = fbResult.token.tokenString
                                
                                handler(true, socialDetailDict)
                            }
                            else {
                                handler(false, nil)
                                
                            }
                            
                        }
                    })
                }
                else {
                    handler(false, nil)
                }
            }
        }
    }
    
    // Log out Facebook
    func logoutFacebook() {
        let loginManager = LoginManager()
        loginManager.logOut();
    }
    
    //Facebook activate app
    func facebookActivateApp() {
        AppEvents.activateApp()
    }
    
    //Facebook application launching options
    func facebookApplicationLaunchingOptions(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [AnyHashable: Any]?) -> Bool {
        return ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions as? [UIApplication.LaunchOptionsKey : Any])
    }
    
    //Facebook Deeplinking
    func facebookApplicationOpenUrl(_ application: UIApplication, openURL url: URL, sourceApplication: String?, annotation: AnyObject) -> Bool {
        return ApplicationDelegate.shared.application(application, open: url, sourceApplication: sourceApplication, annotation: annotation)
    }
    
}
