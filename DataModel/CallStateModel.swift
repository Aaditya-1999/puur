//
//  CallStateModel.swift
//  Puur
//
//  Created by Admin on 16/12/20.
//

import Foundation
import SwiftyJSON

class CallStateModel : Codable {
    var data:CallStateModelData?
    var statusCode:Int?
    var msg:String?
}

class CallStateModelData : Codable {
    var state : Int
    var isNewPuur:Bool=true
    var spinnerValue:String?
    var shuffled: [String]?
}

class DeleteCallStateData : Codable {
    var statusCode: Int?
    var msg:String?
}


struct CallListnerModel {
    
    let opponentId: String?
    var state: Int = -2
    let shuffled: [String]?
    var isNewPuur: Bool=false
    var spinnerValue: String?
    var autoSwitchDone: Bool = false
    init() {
        opponentId = ""
        state = -2
        shuffled = nil
        isNewPuur = true
        spinnerValue = ""
        autoSwitchDone = false
    }
    init(_ json: JSON) {
        opponentId = json["opponentId"].stringValue
        state = json["state"].intValue
        shuffled = json["shuffled"].arrayValue.map { $0.stringValue }
        isNewPuur = json["newPuur"].boolValue
        spinnerValue = json["spinnerValue"].stringValue
        autoSwitchDone = json["autoSwitchDone"].boolValue
    }
    
}
