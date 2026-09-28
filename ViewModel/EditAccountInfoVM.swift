//
//  EditAccountInfoVM.swift
//  Puur
//
//  Created by Admin on 12/01/21.
//

import Foundation

class EditAccountInfoVM {
    
    func editAccount(params : JSONDictionary, complition : @escaping (Bool)->()) {
        WebServices.updateUser(parameters: params, loader: true, success: { (json) in
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            complition(true)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: LocalizedString.sorryWeCouldntUpdateYourProfile.localized)
            complition(false)
        }
    }
    
}
