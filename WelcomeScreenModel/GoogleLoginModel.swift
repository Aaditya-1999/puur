//
//  GoogleUserModel.swift
//  WomensCommunityApp
//
//  Created by Appinventiv on 19/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import UIKit
import GoogleSignIn

// MARK: - Model class to store the google user information...
//==============================================
class GoogleLoginModel {
    
    let id: String
    let firstName: String
    let lastName: String
    let email: String
    let image: String
    
    required init(_ googleUser: GIDGoogleUser) {
        
        id = googleUser.userID
        firstName = googleUser.profile.givenName
        lastName = googleUser.profile.familyName
        email = googleUser.profile.email
        image = googleUser.profile.imageURL(withDimension: 200)?.absoluteString ?? ""
    }
    
    var dictionaryObject: [String:Any] {
        var dictionary          = [String:Any]()
        dictionary[ApiKey.socialId]       = id
        dictionary[ApiKey.email]     = email
        dictionary[ApiKey.profile]     = image
        dictionary[ApiKey.firstName]      = firstName
        dictionary[ApiKey.lastName]      = lastName
        return dictionary
    }
}
