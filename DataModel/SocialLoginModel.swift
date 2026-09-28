//
//  SocialLoginModel.swift
//  PUUR APP
//
//  Created by Appinventiv on 27/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import UIKit
import FirebaseAnalytics

protocol SocialLoginModelDelegate: AnyObject {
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
    var gender:Int = 0
    
    func callSocialLoginAPI(surveyData: [Survey]) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var requestParam: [String: Any] = SocialRequestModel(socialId: socialId, socialLoginType: socialLoginType, email: email, firstName: firstName.removeSpaces, lastName: lastName.removeSpaces, profilePicture: profilePicture, gender: gender).jsonDictionaryRepresentation
        requestParam[ApiKey.interestAspects] = surveyData.map({ Int($0.rawValue) })
        WebServices.socialLogin(parameters: requestParam, success: { [weak self] (loginResponseModel) in
            guard let self = self else { return }
            let user = UserModel(loginResponseModel[ApiKey.data])
            UserModel.main = user
            AppUserDefaults.save(value: user.masterclassUrl, forKey: .masterVideoURL)
            AnalyticsManager.shared.addUserProperty(userID: UserModel.main.uid)
            AnalyticsManager.shared.trackEvent(name: "SignUp", parameters: [
                "Userid": UserModel.main.uid,
            ])
            DispatchQueue.main.async {
                VideoDownloader.shared.download()
            }
            WebServices.saveAccessToken(token: loginResponseModel[ApiKey.data][ApiKey.token].stringValue)
            self.delegate?.getResult(responseModel: loginResponseModel)
            }, failure: { [weak self] (err, code) in
                guard let self = self else { return }
                self.delegate!.didReceiveError(errMessage: err.localizedDescription, errorCode: code.rawValue)
        })
    }
    


}
