//
//  TaskModel.swift
//  ClearDrive
//
//  Created by  on 19/12/16.
//  Copyright © 2016. All rights reserved.
//

import SwiftyJSON

var globalCallUUID: UUID?

class Caller {
    
    var uuid                        = UUID()
    let name                        : String
    var jobTitle                    : String = ""
    var specilitiesName             : String = ""
    let callerImage                 : String
    let identifier                  : String
    var hasVideo                    : Bool
    let type                        : String
 
    required init?(json: JSON) {
        let type                    = json[UserInputKey.callerType].stringValue
        let callType                = json[UserInputKey.callerCallType].stringValue.localizedLowercase

        guard type == NotificationTypes.calling.rawValue else {
            return nil
        }
        
        self.name                   = json[UserInputKey.callerName].stringValue
        self.jobTitle               = json[UserInputKey.jobTitleName].stringValue
        self.identifier             = json[UserInputKey.callerId].stringValue
        self.type                   = type
        self.callerImage            = json[UserInputKey.callerImage].stringValue
        self.specilitiesName        = json[UserInputKey.specialitydetail].stringValue

        if callType == NotificationTypes.audio.rawValue.localizedLowercase {
            self.hasVideo = false
        } else {
            self.hasVideo = true
        }
    }
    
    init(uuid: UUID = UUID(), name: String, identifier: String, hasVideo: Bool, type: String,callerImage : String,jobTitle: String,specilitiesName: String) {
        self.uuid                   = uuid
        self.name                   = name
        self.identifier             = identifier
        self.hasVideo               = hasVideo
        self.type                   = type
        self.callerImage            = callerImage
        self.jobTitle               = jobTitle
        self.specilitiesName        = specilitiesName
        globalCallUUID              = uuid
    }
    
    class func models(from jsonArray: [JSON]) -> [Caller] {
        var models: [Caller] = []
        for json in jsonArray {
            if let caller = Caller(json: json) {
                models.append(caller)
            }
        }
        return models
    }
    
    var dictionaryObject: JSONDictionary {
        var dictionary                                          = JSONDictionary()
        dictionary[UserInputKey.Id]                             = self.identifier
        dictionary[UserInputKey.name]                           = self.name
        dictionary[UserInputKey.callerType]                     = self.type
        dictionary[UserInputKey.hasVideo]                       = self.hasVideo
        dictionary[UserInputKey.callerImage]                    = self.callerImage
        return dictionary
    }
}

