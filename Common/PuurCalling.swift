//
//  PuurCalling.swift
//  PUUR
//
//  Created by Rhytam Gulati on 28/03/21.
//

import Foundation
import CallKit
import AVKit
import SwiftyJSON
import Firebase
import RealmSwift
import AgoraRtcKit


protocol PuurCallingDelegate:AnyObject {
    func callEnded(notificationId:String)
    func callConnected()
    func callAnswered()
}

class PuurCalling:NSObject {
    
    let ref = Database.database().reference()
    private override init(){}
    static let instance = PuurCalling()
    weak var delegate:PuurCallingDelegate?
    var notificationID=""
    var backUpModel:[String:AnyObject]?
    var puurModel:PUURModel = PUURModel(){
        didSet{
        }
    }
        
    func configureAudio(){
       // PuurCallAudio.sharedHelper.configureAudio()
    }
    
    
    func playRingTone(){
        PuurCallAudio.sharedHelper.playRingTone()
    }
    
    func stopRingTone(){
        PuurCallAudio.sharedHelper.stopBackgroundMusic()
    }
    
    
    func stopLitseningToVOIP(){
        
    }
      
    
    func showCallingScreen(callType:CallType,isAsapCall:Bool){
        DispatchQueue.main.async {
            guard let topVC = (UIApplication.shared.delegate as! AppDelegate).window?.rootViewController as? MainTabBarController, let nav = topVC.viewControllers?.first as? UINavigationController else{return}
            topVC.selectedIndex = 0
            let vc = CallScreenVC.instantiate(fromAppStoryboard: .Call)
            vc.isAsapCall = isAsapCall
            vc.hidesBottomBarWhenPushed = true
            vc.callType = callType
            self.delegate = vc
            if self.puurModel.puurId.isEmpty, let model = self.backUpModel  {
                vc.puurData = PUURModel(json: JSON(model))
                self.backUpModel = nil
            }else{
                vc.puurData = self.puurModel
            }
            nav.pushViewController(vc, animated: true)
        }
    }
}


extension PuurCalling{
    /// To make the server know that the call has been made, so that missed call notification is not delivered
    func updatePuurStatus(){
        var puurID = self.puurModel.puurId
        if puurID.isEmpty, let backUp = backUpModel, let id = backUp["_id"] as? String{
            puurID = id
        }
        WebServices.updatePuurStatus(params: [ApiKey.puurId: puurID, ApiKey.status: PUURStatus.initiated.rawValue], loader: true, success: { (json) in
        }, failure: { (error, code) in
            
        })
    }
    
}
