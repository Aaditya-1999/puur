//
//  FacebookController.swift
//  NowCrowdApp
//
//  Created by Sankalp Kalra on 15/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import Foundation
import FBSDKLoginKit
import FBSDKCoreKit
import Social
import Accounts

class FacebookController {
    
    // MARK:- VARIABLES
    //==================
    static let shared = FacebookController()
    var facebookAccount: ACAccount?
    
    private init() {}
    
    // MARK:- FACEBOOK LOGIN
    //=========================
    func loginWithFacebook(fromViewController viewController: UIViewController,isSilentLogin : Bool = false, completion: @escaping LoginManagerLoginResultBlock) {
        
        if let _ = AccessToken.current , !isSilentLogin {
            facebookLogout()
        }
        
        let permissions = [ "email", "public_profile" ]
        
        let login = LoginManager()
        //login.loginBehavior = LoginBehavior.browser
        
        login.logIn(permissions: permissions, from: viewController, handler: {
            result, error in
            
            if let res = result,res.isCancelled {
                completion(nil,error)
            }else{
                completion(result,error)
            }
            
        })
    }
    
    // MARK:- GET FACEBOOK USER INFO
    //================================
    func getFacebookUserInfo(fromViewController viewController: UIViewController,
                             isSilentLogin : Bool = false,
                             success: @escaping ((FacebookModel) -> Void),
                             failure: @escaping ((Error?) -> Void)) {
        
        self.loginWithFacebook(fromViewController: viewController,isSilentLogin: isSilentLogin, completion: { (result, error) in
            
            if error == nil,let _ = result?.token {
                self.getInfo(success: { (result) in
                    success(result)
                }, failure: { (e) in
                    failure(e)
                })
                
            }
        })
    }
    
    private func getInfo(success: @escaping ((FacebookModel) -> Void),
                         failure: @escaping ((Error?) -> Void)){
        // FOR MORE PARAMETERS:- https://developers.facebook.com/docs/graph-api/reference/user
        let params = ["fields": "email, name, gender, first_name, last_name, birthday, cover, currency, devices, education, hometown, is_verified, link, locale, location, relationship_status, website, work, picture.type(large)"]
        
        let request = GraphRequest(graphPath: "me", parameters: params)
        request.start(completionHandler: {
            connection, result, error in
            if let result = result as? [String : Any] {
                success(FacebookModel(withDictionary: result))
            } else {
                failure(error)
            }
        })
        
    }
    
    // MARK:- GET IMAGE FROM FACEBOOK
    //=================================
    func getProfilePicFromFacebook(userId:String,_ completionBlock:@escaping (UIImage?)->Void){
        
        guard let url = URL(string:"https://graph.facebook.com/\(userId)/picture?type=large") else {
            return
        }
        let request = SLRequest(forServiceType: SLServiceTypeFacebook, requestMethod: SLRequestMethod.GET, url: url, parameters: nil)
        request?.account = self.facebookAccount
        
        request?.perform(handler: { (responseData: Data?, _, error: Error?) in
            if let data = responseData{
                let userImage=UIImage(data: data)
                completionBlock(userImage)
            }
        })
    }
    
    
    func shareImageVideoWithCaptionOnFacebook(withViewController vc : UIViewController,
                                         _ imageUrl: [String],
                                         _ captionText: String,
                                         success: @escaping (([String:Any]) -> Void),
                                         failure: @escaping ((Error?) -> Void)) {
        
        self.loginWithFacebook(fromViewController: vc, isSilentLogin: false) { (result, error) in
            if error == nil,let token = result?.token,let tokenString = token.tokenString as? String {
                let images = imageUrl.joined(separator: ",")
                let param: [String:Any] = [ "url" : images, "caption" : captionText, "access_token" : tokenString]
                
                GraphRequest(graphPath: "me/photos", parameters: param, httpMethod: HTTPMethod(rawValue: "POST")).start(completionHandler: { (connection, result, error) -> Void in
                    if let error = error {
                        failure(error)
                    } else {
                        if let result = result as? [String : Any] {
                            success(result)
                        }else{
                            let err = NSError(domain: "", code: 1, userInfo: [NSLocalizedDescriptionKey : "Something went wrong"])
                            failure(err)
                        }
                    }
                })
            }else{
                failure(error)
            }
        }
    }

    
    // MARK:- FACEBOOK LOGOUT
    //=========================
    func facebookLogout(){
        LoginManager().logOut()
        let cooki  : HTTPCookieStorage! = HTTPCookieStorage.shared
        if let strorage = HTTPCookieStorage.shared.cookies{
            for cookie in strorage{
                cooki.deleteCookie(cookie)
            }
        }
    }
    
}

// MARK: FACEBOOK MODEL
//=======================
struct FacebookModel {
    var dictionary : [String:Any]!
    var id = ""
    var email = ""
    var name = ""
    var first_name = ""
    var last_name = ""
    var currency = ""
    var link = ""
    var gender = ""
    var verified = ""
    var cover: URL?
    var picture: URL?
    var is_verified : Bool
    
    init(withDictionary dict: [String:Any]) {
        
        self.dictionary = dict
        
        self.id = "\(dict["id"] ?? "")"
        self.name = "\(dict["name"] ?? "")"
        self.first_name = "\(dict["first_name"] ?? "")"
        self.email = "\(dict["email"] ?? "")"
        self.gender = "\(dict["gender"] ?? "")"
        
        if let currencyDict = dict["currency"] as? [String:Any] {
            
            self.currency = "\(currencyDict["user_currency"] ?? "")"
            
        }
        if let picture = dict["picture"] as? [String:Any],let data = picture["data"] as? [String:Any] {
            
            self.picture = URL(string: "\(data["url"] ?? "")")
            
        }
        if let cover = dict["cover"] as? [String:Any] {
            
            self.picture = URL(string: "\(cover["source"] ?? "")")
            
        }
        self.link = "\(dict["link"] ?? "")"
        self.last_name = "\(dict["last_name"] ?? "")"
        self.is_verified = "\(dict["is_verified"] ?? "")" == "0" ? false : true
        
    }
    
}
