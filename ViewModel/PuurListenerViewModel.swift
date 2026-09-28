//
//  PuurListenerViewModel.swift
//  Puur
//
//  Created by Admin on 15/12/20.
//

import Foundation

class PuurListenerViewModel {
    var startMsges : Bool = true
    var getcallState: CallStateModel?
    var spinningValue:String=""
    var newPuurQuesState = 0
    var isNewPuurSelection:Bool=false
    var isSwitchTap:Bool=false
    static let shared = PuurListenerViewModel()
    
    func callStateAPICall(state: Int, puurId : String,spinnerValue:String="",completion:(()->())? = nil){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var params = JSONDictionary()
        if spinnerValue.isBlank{
            params = [ApiKey.state : state, ApiKey.puurId : puurId] as [String : Any]
        }else{
            params = [ApiKey.state : state, ApiKey.puurId : puurId,"spinnerValue":spinnerValue ] as [String : Any]
        }
        WebServices.postCallState(params: params) { [weak self] (response) in
            completion?()
            guard self != nil else { return  }
            switch response{
            case .success(let res): break
            case .failure(let err):
                printDebug(err.localizedDescription)
            }
        }
    }
    
    //Shuffled Array
    //=============
    func setEmotionAPICall(puurId : String,shfulled:[String],completion:(()->())? = nil){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var params = JSONDictionary()
        params[ApiKey.puurId] = puurId
        params["shuffled"] = shfulled
        WebServices.saveShuffledEmotion(params: params) { json in
            printDebug(json)
            completion?()
        } failure: { err in
            printDebug(err.localizedDescription)
        }
    }
    
    func getCallStateAPI( puurId : String,loader:Bool = false, sucesss: @escaping callStateSuccess) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let params = [ApiKey.puurId : puurId]
        WebServices.getCallState(params: params,loader:loader) { [weak self] (response) in
            guard self != nil else { return  }
            switch response{
            case .success(let data):
                if let data  = data.data{
                    guard let self else {return}
                    self.isNewPuurSelection = data.isNewPuur
                    self.spinningValue = data.spinnerValue ?? ""
                    self.newPuurQuesState = data.state
                }
                sucesss(data)
                
            case .failure(let err):
                printDebug(err.localizedDescription)
            }
        }
    }
    
    func getCallerStateAPI( puurId : String,loader:Bool = false, sucesss: @escaping callStateSuccess) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let params = [ApiKey.puurId : puurId]
        WebServices.getCallState(params: params,loader:loader) { [weak self] (response) in
            guard self != nil else { return  }
            switch response{
            case .success(let data):
                if let data  = data.data{
                    guard let self else {return}
                }
                sucesss(data)
                
            case .failure(let err):
                printDebug(err.localizedDescription)
            }
        }
    }
    
    
    func setNewPuur( puurId : String, isNewPuur:Bool=false, sucesss: @escaping SuccessResponse) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let params = [ApiKey.puurId : puurId,"isNewPuur":isNewPuur] as [String : Any]
        WebServices.setPuurSelection(parameters: params) { json in
            sucesss(json)
        } failure: { error, code in
            print(error.localizedDescription)
        }
    }
    
    func deleteCallStateAPI(puurId: String) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let params = [ApiKey.puurId : puurId]
        WebServices.deleteCallState(value:"puurId=\(puurId)",params: params) { [weak self] (response) in
            guard self != nil else { return  }
            switch response{
            case .success(let data):
                printDebug(data.msg)
                
            case .failure(let err):
                printDebug(err.localizedDescription)
            }
        }
    }
}
