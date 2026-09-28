//
//  recommendationVM.swift
//  Puur
//
//  Created by Admin on 17/03/25.
//

protocol RecommendationDelegate : AnyObject{
    func usersList(list:[RecommendationList])
    func Failed(msg:String)
}

class RecommendationVM {
    var userListData = [RecommendationList]()
    
    weak var delegate: RecommendationDelegate?
    
    func getRecommendationList(userId : String){
        let params : JSONDictionary = [ApiKey.pageNo:1,ApiKey.limit:20]
        WebServices.getRecommendation(params: params,loader: true, success: { [weak self] (json) in
            guard let self else {return}
            let userList = RecommendationData(json["data"])
            userListData = userList.list
            self.delegate?.usersList(list: userList.list)
        }) { (error, stat) in
            self.delegate?.Failed(msg: error.localizedDescription)
        }
    }
}
