//
//  MultipleInviteModel.swift
//  Puur
//
//  Created by Rhytam Gulati on 30/04/21.
//

import Foundation
import SwiftyJSON

struct MultipleInviteModel{
    var data:TimeSlotsDetails?
    var msg:String?
    
    init(json: JSON){
        data = TimeSlotsDetails(json: json[ApiKey.data])
        msg = json[ApiKey.message].string
    }
}

struct TimeSlotsDetails {
    var invalidTimeSlotsDetails:[InvalidTimeSlotsDetailModel] = []
    var validTimeSlotsDetails:[PUURModel] = []
    
    init(json: JSON){
        invalidTimeSlotsDetails = json["invalidTimeSlotsDetails"].array?.map({InvalidTimeSlotsDetailModel(json: $0)}) ?? [InvalidTimeSlotsDetailModel]()
        validTimeSlotsDetails = json["validTimeSlotsDetails"].array?.map({PUURModel(json: $0)}) ?? [PUURModel]()
    }
}

struct InvalidTimeSlotsDetailModel {
    var palId:String?
    var selectedTimeSlot:SelectedTimeSlotModel?
    
    init(json: JSON){
        palId = json[ApiKey.palId].string
        selectedTimeSlot = SelectedTimeSlotModel(json: json["selectedTimeSlot"])
    }
}

struct SelectedTimeSlotModel {
    var startTime:Int?
    var endTime:Int?
    
    init(json: JSON){
        startTime = json[ApiKey.startTime].int
        endTime = json[ApiKey.endTime].int
    }
}
