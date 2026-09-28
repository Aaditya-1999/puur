//
//  PuurTimeViewModel.swift
//  Puur
//
//  Created by Admin on 07/01/21.
//

import Foundation
class PuurTimeViewModel {
    
    

    func getPalsForTime(selectedDate:Date,selectedShift:DayState,sucess : @escaping SuccessResponse){
//        let params : JSONDictionary = [ApiKey.currentDate : selectedDate.timeIntervalSince1970 * 1000 ,ApiKey.selectedOption : selectedShift.rawValue]
        let shift = selectedShift.rawValue
        let params : JSONDictionary = ["selectedDate" : selectedDate.timeIntervalSince1970 * 1000 ,ApiKey.selectedOption : (shift-1)]
                
        WebServices.getPalsForTime(params: params, success: { (json) in
            sucess(json)
        }) { (error, statusCode) in
            WebServices.showErrorMessage(code: statusCode, defaultMsg: error.localizedDescription)
        }
    }
}
