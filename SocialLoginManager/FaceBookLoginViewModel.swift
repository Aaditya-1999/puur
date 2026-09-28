//
//  FbLoginModel.swift
//  FacebookLogin
//  Created by Appinventiv on 18/06/2020.
//

import UIKit
import FBSDKLoginKit
import Social
import Accounts

class FaceBookLoginViewModel {
    
    // MARK:- VARIABLES
    //==================
    static let shared = FaceBookLoginViewModel()
    var facebookAccount: ACAccount?
    
    private init() {}
    
    // MARK:- FACEBOOK LOGIN
    //=========================
    
    // MARK:- GET FACEBOOK USER INFO
    //================================
    func getFacebookUserInfo(fromViewController viewController: UIViewController,
                             success: @escaping ((FacebookLoginModel) -> Void),
                             failure: @escaping ((Error?) -> Void)) {
        
        if let _ = AccessToken.current {
            facebookLogout()
        }
        let loginManager = LoginManager()
        loginManager.logIn(permissions:[ .email,.publicProfile ], viewController: viewController) { loginResult in
            switch loginResult {
            case .failed(let error):
                printDebug(error)
                failure(error)
            case .success( _, _, _):
                self.getInfo(success: { (result) in
                    success(result)
                }, failure: { (e) in
                    failure(e)
                })
            case .cancelled:
                failure(nil)
            }
        } 
    }
    
    private func getInfo(success: @escaping ((FacebookLoginModel) -> Void),
                         failure: @escaping ((Error?) -> Void)){
        // FOR MORE PARAMETERS:- https://developers.facebook.com/docs/graph-api/reference/user
        let params = [ApiKey.fields: "\(ApiKey.email), \(ApiKey.name), \(ApiKey.gender), \(ApiKey.first_name), \(ApiKey.last_name), \(ApiKey.birthday), \(ApiKey.largePictureType)"]
        let request = GraphRequest(graphPath: ApiKey.me, parameters: params)
        request.start(completionHandler: {
            connection, result, error in
            if let result = result as? [String : Any] {
                success(FacebookLoginModel(withDictionary: result))
            } else {
                failure(error)
            }
        })
    }
     
    // MARK:- FACEBOOK LOGOUT
    //=========================
    func facebookLogout(){
        AccessToken.current = nil
        LoginManager().logOut()

        let cooki  : HTTPCookieStorage! = HTTPCookieStorage.shared
        
        if let strorage = HTTPCookieStorage.shared.cookies{
            for cookie in strorage{
                cooki.deleteCookie(cookie)
            }
        }
    }
    
}

