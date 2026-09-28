//
//  NoShowViewModel.swift
//  Puur
//
//  Created by Admin on 05/01/21.
//

import Foundation
class NoShowViewModel {

    func scheduleAsap(isScheduleAsap : Bool, sucess : @escaping SuccessResponse){
        let params : JSONDictionary = [ApiKey.isScheduleAsap : isScheduleAsap]
        //DEEPAK: XCODE: 11.3.1
        WebServices.postScheduleAsap(params: params, success: { [weak self] (json) in
            guard self != nil else { return }
            sucess(json)
        }) { (error, _) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)
        }
        
//        WebServices.postScheduleAsap(params: params) { [weak self] (json) in
//            guard self != nil else { return }
//            sucess(json)
//        } failure: { (error, statusCode) in
//            CommonFunctions.showToastWithMessage(error.localizedDescription)
//        }

    }
}
