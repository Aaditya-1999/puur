//
//  UserInputModel.swift
//  NowCrowdApp
//
//  Created by Sankalp Kalra on 15/06/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import Foundation
import UIKit

struct UserInputModel {
    var userId: String = ""
	var firstName: String = ""
	var lastName: String = ""
    var email: String = ""
    var phone: String = ""
    var dob: String = ""
    var password: String = ""
    var imageURL: String = ""
    var dobTimestamp: Int64 = 0
    var image : UIImage?
    var socialID : String = ""
    var fullName : String = ""
    var userName : String = ""
    var mobileNumber : String = ""
    var countryCode : String = ""
    var confirmPassword : String = ""
    var socialType: String = ""
    var refralCode:String = ""
    var oldPassword:String = ""
    init() {}
    
    init(user : UserModel){
		firstName = user.firstName
        lastName = user.lastName
        email = user.email
        mobileNumber = user.mobileNumber 
    }
    
    init (fbUser: FacebookModel) {
        firstName = fbUser.first_name
        lastName = fbUser.last_name
        fullName = "\(fbUser.first_name) \(fbUser.last_name)"
        email = fbUser.email
        socialID = fbUser.id
        imageURL = fbUser.picture?.absoluteString ?? ""
    }
    init(withDictionary dict: [String:Any]) {
        
        self.socialID = "\(dict[ApiKey.id] ?? "")"
        self.firstName = "\(dict[ApiKey.first_name] ?? "")"
        self.email = "\(dict[ApiKey.email] ?? "")"
        self.lastName = "\(dict[ApiKey.last_name] ?? "")"
        self.fullName = "\(dict[ApiKey.first_name] ?? "") \(dict[ApiKey.last_name] ?? "")"
        
    }
}
