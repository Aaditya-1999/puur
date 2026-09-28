//
//  ConnectionManager.swift
//  Puur
//
//  Created by Appinventiv on 03/01/21.
//

import Foundation
class ConnectionManager {

static let sharedInstance = ConnectionManager()
private var reachability : Reachability!

    func observeReachability(){
        do {
            try self.reachability = Reachability()
        }
        catch {
            printDebug(error)
        }
        NotificationCenter.default.addObserver(self, selector:#selector(self.reachabilityChanged), name: NSNotification.Name.reachabilityChanged, object: nil)
        do {
            try self.reachability.startNotifier()
        }
        catch(let error) {
            printDebug("Error occured while starting reachability notifications : \(error.localizedDescription)")
        }
    }

@objc func reachabilityChanged(note: Notification) {
    let reachability = note.object as! Reachability
    switch reachability.connection {
    case .cellular:
        printDebug("Network available via Cellular Data.")
        if !AppUserDefaults.value(forKey: .isNexmoUserConnected).boolValue && UserModel.main.isWelcomed {
            //AppDelegate.shared.connectUserToNexmo()
        }
        break
    case .wifi:
        printDebug("Network available via WiFi.")
        if !AppUserDefaults.value(forKey: .isNexmoUserConnected).boolValue && UserModel.main.isWelcomed {
//            AppDelegate.shared.connectUserToNexmo()
        }
        break
    case .none:
        printDebug("Network is not available.")
        showNetworkAlert()
        break
    case .unavailable:
        printDebug("Network is  unavailable.")
        showNetworkAlert()
        break
    }
  }
  
    func showNetworkAlert(){
        let refreshAlert = UIAlertController(title: "Lost Connection", message: "Check your internet and try again.", preferredStyle: UIAlertController.Style.alert)

        refreshAlert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action: UIAlertAction!) in
              print("Handle Ok logic here")
        }))
        AppDelegate.shared.window?.rootViewController?.present(refreshAlert, animated: true, completion: nil)    }
}
