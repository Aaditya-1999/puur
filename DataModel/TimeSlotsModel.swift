//
//  TimeSlotsModel.swift
//  Puur
//
//  Created by Aashima Anand on 16/12/20.
//

import Foundation
import SwiftyJSON
// MARK: - TimeSlotsModel
struct TimeSlotsModel {
    var startTime: String
    let startTime1: Date?
    var endTime: String
    
    init() {
        startTime = ""
        startTime1 = nil
        endTime = ""
    }
    
    init(json: JSON) {
        startTime = json[ApiKey.startTime].stringValue
        startTime1 = CommonFunctions.localDate(dateStr: json["startTime1"].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        endTime = json[ApiKey.endTime].stringValue
    }
}
