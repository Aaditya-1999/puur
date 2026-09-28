//
//  AnalyticsManager.swift
//  Puur
//
//  Created by Admin on 22/04/23.
//

import Foundation
import FirebaseAnalytics

class AnalyticsManager {
   
    static let shared = AnalyticsManager()
    
    private init() {
        // Private initializer to prevent multiple instances
    }
    
    func trackEvent(name: String, parameters: [String: Any]?) {
        Analytics.logEvent(name, parameters: parameters)
    }
    
    func addUserProperty(userID:String){
        Analytics.setUserProperty(userID, forName: "User_id")

    }
}
