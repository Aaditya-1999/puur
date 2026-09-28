//
//  PostReactionListVM.swift
//  Puur
//
//  Created by appinventiv on 08/06/23.
//

import Foundation

class PostReactionListVM {
    
    enum ReactionsType {
        case like, redHeart, care, haha, wow, sad, angry
    }
    
    //MARK: - Private Variables
    
    private let limit = 10
    private var isFetching = false
    private var postListReactionVMs: [ReactionTVCellVM] = []
    var filterPostListReactionVMs: [ReactionTVCellVM] = []
    
    //MARK: - Public Variables
    
    var responseCompletionBlock: (()-> Void?)? = nil
    var reloadTableViewCompletionBlock: (()-> Void?)? = nil
    var totoalThumpsUp = 0
    var totalAngry = 0
    var totalCare = 0
    var totalLike = 0
    var totalWow = 0
    var totalSad = 0
    var totalHaha = 0
    var totalCount = 0
    
    //MARK: - Class Init Methods
    
    init() {}
    
    //MARK: - Public Methods
    
    func getListCount() -> Int { self.filterPostListReactionVMs.count }
    
    func getReactionVm(at index: Int) -> ReactionTVCellVM {
        self.filterPostListReactionVMs[index]
    }
    
    func filterReactionList(id: Int,type: String) {
        if id == 0 {
            self.filterPostListReactionVMs = self.postListReactionVMs
        }else {
            self.filterPostListReactionVMs = self.postListReactionVMs.filter{$0.commentType == type}
        }
        self.reloadTableViewCompletionBlock?()
    }
    
    func fetchPostReactionsListData(postId: String, page: Int, shouldAppend: Bool, loader: Bool = true){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var params:JSONDictionary = [ApiKey.limit: limit, ApiKey.pageNo: page, ApiKey.postId: postId, ApiKey.type: "all"]
        isFetching = true
        WebServices.getPostReactionsList(params: &params, loader: loader) {[weak self] (response) in
            guard let self = self else { return  }
            self.isFetching = false
            switch response{
            case .success(let data):
                guard let responseData = data.data?.list else { return }
                guard let postData = data.data?.post else { return }
                let data = responseData.map{ReactionTVCellVM(model: $0)}
                
                self.totalAngry = postData.totalAngry
                self.totalCare = postData.totalCare
                self.totalLike = postData.totalLike
                self.totalWow = postData.totalWow
                self.totalSad = postData.totalSad
                self.totalHaha = postData.totalHaha
                self.totoalThumpsUp = postData.totalThumpsUp
                self.totalCount = (postData.totalAngry + postData.totalCare + postData.totalLike + postData.totalWow  + postData.totalSad + postData.totalHaha + postData.totalHaha)
                
                self.postListReactionVMs.append(contentsOf: data)
                self.filterPostListReactionVMs.removeAll()
                self.filterPostListReactionVMs.append(contentsOf: self.postListReactionVMs)
                self.responseCompletionBlock?()

            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }
        }
    }
    
    
    
    func fetchcommentReactionsListData(postId: String, page: Int, shouldAppend: Bool, loader: Bool = true){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var params:JSONDictionary = [ApiKey.limit: limit, ApiKey.pageNo: page, ApiKey.commentId: postId, ApiKey.type: "all"]
        isFetching = true
        WebServices.getCommentReactionsList(params: &params, loader: loader) {[weak self] (response) in
            guard let self = self else { return  }
            self.isFetching = false
            switch response{
            case .success(let data):
                guard let responseData = data.data?.list else { return }
                guard let postData = data.data?.commentPost else { return }
                let data = responseData.map{ReactionTVCellVM(model: $0)}
                
                self.totalAngry = postData.totalAngry
                self.totalCare = postData.totalCare
                self.totalLike = postData.totalLike
                self.totalWow = postData.totalWow
                self.totalSad = postData.totalSad
                self.totalHaha = postData.totalHaha
                self.totoalThumpsUp = postData.totalThumpsUp
                self.totalCount = (postData.totalAngry + postData.totalCare + postData.totalLike + postData.totalWow  + postData.totalSad + postData.totalHaha + postData.totalHaha)
                
                self.postListReactionVMs.append(contentsOf: data)
                self.filterPostListReactionVMs.removeAll()
                self.filterPostListReactionVMs.append(contentsOf: self.postListReactionVMs)
                self.responseCompletionBlock?()

            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }
        }
    }
}
