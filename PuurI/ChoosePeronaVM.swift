//
//  ChoosePeronaVM.swift
//  Puur
//
//  Created by Admin on 04/07/25.
//

protocol ChoosePeronaDelegate : AnyObject{
    func usersList(list:[PuurIUsers])
    func Failed(msg:String)
}

class ChoosePeronaVM {
    var userListData = [PuurIUsers]()
    
    weak var delegate: ChoosePeronaDelegate?
    
    func getPUURAIList(userId : String,isLoader:Bool = true){
        let params : JSONDictionary = [ApiKey.pageNo:1,ApiKey.limit:20]
        WebServices.getAIUsers(params: params,loader: isLoader, success: { [weak self] (json) in
            guard let self else {return}
            let userList = PUURIUsersList(json)
            userListData = userList.data
            self.delegate?.usersList(list: userList.data)
        }) { (error, stat) in
            self.delegate?.Failed(msg: error.localizedDescription)
        }
    }
}
