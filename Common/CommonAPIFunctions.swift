//
//  CommonFunctions.swift
//  PUUR
//
//  Created by Rhytam Gulati on 17/03/21.
//

import Foundation
import UIKit
import SwiftyJSON

class UserSlotsModel{
    var data: UserSlotsModelData
    
    init(json:JSON){
        data = UserSlotsModelData(json: json[ApiKey.data])
    }
}
class UserSlotsModelData{
    var palTimeSlots:[TimeSlotsModel]
    var isSubscriptionEnded:Bool
    
    init(json:JSON) {
        isSubscriptionEnded = json[ApiKey.isSubscriptionEnded].boolValue
        palTimeSlots = json[ApiKey.palTimeSlots].arrayValue.map({TimeSlotsModel(json: $0)})
    }
}

class CommonAPIFunctions{
    
    class func getPalTimeSlots(palID:String,time:Int,selectedDayShift:DayState,completion:@escaping((_ result:Result<UserSlotsModel,Error>)->())){
        let dict: [String: Any] = [ ApiKey.palId: palID,
                                    ApiKey.selectedDate: time,
                                    ApiKey.selectedOption:selectedDayShift.rawValue
        ]
        WebServices.getPalTimeSlotsnew(params: dict, loader: true, success: {  (slots) in
            completion(.success(slots))
        }) { (error, code) in
            completion(.failure(error))
        }
    }
}
