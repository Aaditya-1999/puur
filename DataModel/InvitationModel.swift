//
//  CalendarModel.swift
//  Puur
//
//  Created by Admin on 19/01/21.
//

import Foundation
import SwiftyJSON

struct InvitationModel {
    var from: String
    var to: String
    var fromEventId: String
    var toEventId: String
    var startTime: Date?
    var endTime: Date?
    var repeatPuur: Int
    var status: String
    var repeatPuurId: String
    var isAsapPuur: Bool
    
    init(){
        from = ""
        to = ""
        fromEventId = ""
        toEventId = ""
        startTime = nil
        endTime = nil
        repeatPuur = 0
        status = ""
        repeatPuurId = ""
        isAsapPuur = false
    }
    init(_ json: JSON = JSON()) {
        from = json[ApiKey.from].stringValue
        to = json[ApiKey.to].stringValue
        fromEventId = json[ApiKey.fromEventId].stringValue
        toEventId = json[ApiKey.toEventId].stringValue
        startTime = CommonFunctions.utcToLocalDate(dateStr: json[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        endTime = CommonFunctions.utcToLocalDate(dateStr: json[ApiKey.endTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)
        repeatPuur = json[ApiKey.repeatPuur].intValue
        status = json[ApiKey.status].stringValue
        repeatPuurId = json[ApiKey.repeatPuurId].stringValue
        isAsapPuur = json[ApiKey.isAsapPuur].boolValue
    }
    
}
