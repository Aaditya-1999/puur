//
//  SocialLoginModel.swift
//  WomensCommunityApp
//
//  Created by Appinventiv on 27/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import UIKit

protocol SocialLoginModelDelegate: class {
    func getResult(responseModel: Any)
    func didReceiveError(errMessage: String,errorCode:Int)
}

class SocialLoginModel: NSObject {
    // Properties
    weak var delegate: SocialLoginModelDelegate?
    var socialId: String = ""
    var socialLoginType: SocialLoginType = .apple
    var email:String = ""
    var firstName:String = ""
    var lastName:String = ""
    var profilePicture:String = ""
    var gender:Int = 1
    
    func callSocialLoginAPI() {
        CommonFunctions.showActivityLoader()
        let requestParam = SocialRequestModel(socialId: socialId, socialLoginType: socialLoginType, email: email, firstName: firstName, lastName: lastName, profilePicture: profilePicture, gender: gender)
        let headers = [ApiKey.platform: "2"]
        WebServices.socialLogin(header:headers, parameters: requestParam.jsonDictionaryRepresentation, success: { [weak self] (loginResponseModel) in
            guard let `self` = self else { return }
            print(loginResponseModel)
            let user = UserModel(loginResponseModel[ApiKey.data])
            UserModel.main = user
            self.delegate!.getResult(responseModel: loginResponseModel)
            }, failure: { [weak self] (err, code) in
                print(err.localizedDescription)
                guard let `self` = self else { return }
                self.delegate!.didReceiveError(errMessage: err.localizedDescription, errorCode: code.rawValue)
        })
    }
}
