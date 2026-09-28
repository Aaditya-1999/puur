//
//  RealmAsapModel.swift
//  Puur
//
//  Created by appinventiv on 31/10/21.
//

import Foundation
import RealmSwift



class RealmAsapModel:Object{
    
    @objc dynamic var acceptedDate:Date?
    @objc dynamic var palUserID:String?
    
    override class func primaryKey() -> String? {
        return "palUserID"
    }
    
}
