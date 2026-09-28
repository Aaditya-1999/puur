//
//  BlockUserVM.swift
//  Puur
//
//  Created by Admin on 28/11/23.
//

import Foundation


protocol BlockUserVMDelegate : AnyObject{
    func blockUsersList(list:BlockData)
    func blockFailed(msg:String)
    func userUnblocked(index:Int)
}

class BlockUserVM {
    weak var delegate: BlockUserVMDelegate?
    var userList = BlockData()
    
    func getBlockList(userId : String){
        let params : JSONDictionary = [ApiKey.pageNo:1,ApiKey.limit:20]
        WebServices.getBlockList(params: params,loader: true, success: { [weak self] (json) in
            guard let self else {return}
            self.userList = BlockData(json["data"])
            self.delegate?.blockUsersList(list: self.userList)
        }) { (error, stat) in
            self.delegate?.blockFailed(msg: error.localizedDescription)
        }
    }
    
    func blockUnblockUser(userId : String,index:Int){
        let params : JSONDictionary = [ApiKey.userId : userId, "isBlock":false]
        WebServices.blockUnblock(parameters: params, requireAccesstoken: true, success: { (json) in
            CommonFunctions.showToastWithMessage("User unblocked successfully.")
            SocketIOManager.shared.emitBlockUser(params: ["opponentId" :userId,
                                                            "blockedUser": false]) {status in}
            AppUserDefaults.save(value: false, forKey: .isBlockedByMe)
            self.delegate?.userUnblocked(index: index)
        }) { (error) -> (Void) in
            self.delegate?.blockFailed(msg: error.localizedDescription)
            printDebug(error.localizedDescription)
        }
    }
}
