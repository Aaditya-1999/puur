//
//  FirebaseController.swift
//  Puur
//
//  Created by Admin on 06/12/22.
//

import Foundation
import Firebase
import SwiftyJSON


class FirebaseCallsController {
    
    private init() { }
    static let shared = FirebaseCallsController()
    private let callNode = databaseReference.child(DatabaseNode.Calls.root.rawValue)
    private let callStateNode = databaseReference.child(DatabaseNode.Root.CallState.rawValue)
    private var databaseHandle: [String:UInt] = [:]
    
    
    func saveCall(channelId: String, dict: JSONDictionary) {
        callNode.child(channelId).setValue(dict)
    }
    
    
    func addCallListener(channelId: String, completion: @escaping ((String) -> ())) {
        let callRef = callNode.child(channelId)
        self.databaseHandle[ObserverKeys.callUpdated.rawValue] = callRef.observe(.childChanged, with: { [weak self](snapshot) in
            guard let self = self, let value = snapshot.value else { return }
            printDebug("valuee\n\(value)\(self)")
            
            if (JSON(value)) == "End"{
                completion("End")
            }else if (JSON(value)) ==  "killed"{
                completion("killed")
            }else if (JSON(value)) ==  "Accept"{
                completion("Accept")
            }else if (JSON(value)) == "NoAnswer"{
                completion("NoAnswer")
            }
        }) { (error) in
            printDebug(error.localizedDescription)
        }
    }
    
    func removeListener(channelId: String) {
        if let handle = self.databaseHandle[ObserverKeys.callUpdated.rawValue]{
            printDebug("removedObserver")
            let callRef = callNode.child(channelId)
            callRef.removeObserver(withHandle: handle)
        }
    }
    
    
    func saveCallState(channelId: String, dict: JSONDictionary) {
        printDebug("Eventnode==>>>>\(callStateNode.child(channelId))")
        printDebug("EventMsg==>>>> \(dict)")

        callStateNode.child(channelId).setValue(dict)
    }
    
    func removecallNode(channelId: String){
        printDebug("node==>>>>\(callNode.child(channelId))")
        callStateNode.child(channelId).removeValue()
    }
    
    func removeCallSateNode(channelId: String){
        printDebug("node==>>>>\(callNode.child(channelId))")
        callNode.child(channelId).removeValue()
    }
    
    
    func addCallstateListener(channelId: String, completion: @escaping ((CallListnerModel) -> ())) {
        let callRef = callStateNode
        callRef.child(channelId).observeSingleEvent(of: .value) { (snapshot, error) in
            printDebug("fullData==>\(snapshot)")
        }
        self.databaseHandle[ObserverKeys.CallState.rawValue] = callRef.observe(.childChanged, with: { [weak self](snapshot) in
            printDebug("snapppp\n-->\(snapshot)")
            guard let self = self, let value = snapshot.value else { return }
            printDebug("valuee\n\(value)\(self)")
            let message = CallListnerModel(JSON(value))
           // printDebug(message)
            completion(message)
        }) { (error) in
            printDebug(error.localizedDescription)
        }
    }
    
    func removeStateListener(channelId: String) {
        if let handle = self.databaseHandle[ObserverKeys.CallState.rawValue]{
            let callRef = callStateNode.child(channelId)
            callRef.removeObserver(withHandle: handle)
        }
    }
}

