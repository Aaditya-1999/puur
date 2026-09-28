//
//  PuurCommentDetailsViewModel.swift
//  Puur
//
//  Created by Bikramjeet Singh  on 12/06/23.
//

import Photos
import UIKit
import Foundation

protocol commentDetialsDelegate:AnyObject{
    func postError(msg:String)
    func commentError()
}

class PuurCommentDetailsViewModel {
    
    //MARK: - Public Variables
    
    var isFetching = false
    var nextHit: Int = 1
    var subCommentNextHit: Int = 1
    let limit = 10
    var postListData: PostListData?
    var commentsListViewModel: [CommentCellViewModel] = []
    var selectedAssetArray: [(asset: PHAsset, image: UIImage, mediaType: Int , mediaUrl: String)] = []
    var assetsToLoad = [PHAsset]()
    var commentsListCount: Int {
        return commentsListViewModel.count
    }
    var responseCompletionBlock: (()-> Void?)? = nil
    var awsImageUploadedCompletionBlock: ((_ mediaURL: String, _ mediaType: MediaType, _ thumbImageURL: String)-> Void?)? = nil
    var deletePostCompletionBlock: (()-> Void?)? = nil
    var reloadParticularRowCompletionBlock: (()-> Void?)? = nil
    var reloadTableViewCompletionBlock: (()-> Void?)? = nil
    var postDetailsCompletionBlock: ((_ postListModel: PostListModel)-> Void?)? = nil
    weak var delegate:commentDetialsDelegate?
    private var isPostDeleted:Bool=false
    var randomCodeForHLS:String = ""
    
    //MARK: - Public Methods
    
    func recursiveUpload(desciption:String)  {
        
        var awsImageOrVideoURL: String = ""
        var thumbImageURL: String = ""
        var mediaType: MediaType = .image
        
        let asset = self.selectedAssetArray[0]
        if asset.mediaType == 2 {//Video
            printDebug(asset.mediaUrl)
            if let url = URL(string: asset.mediaUrl){
                
                AWSS3Manager.uploadVideo(videoUrl: url,randomCode: randomCodeForHLS ,alreadyEncoded: true, progress: { (progress) in
                    printDebug("\(progress) of \(String(describing: index))")
                }) { (urlString, error) in
                    guard let videoUrl = urlString, error == nil else{return}
                    asset.image.upload(progress: { (progress) in
                        printDebug(progress)
                    }) { (urlString, error) in
                        guard let imageURL = urlString, error == nil else{return}
                        awsImageOrVideoURL = AppConstants.s3cloudFront + videoUrl
                        thumbImageURL = imageURL
                        mediaType = .video
                        self.awsCompletion(awsImageOrVideoURL: awsImageOrVideoURL, thumbImageURL: thumbImageURL, mediaType: mediaType)
                    }
                }
                
            }
        } else {
            if asset.asset.getExtension() == "GIF"{
                asset.asset.requestContentEditingInput(with: PHContentEditingInputRequestOptions()) { (eidtingInput, info) in
                    if let input = eidtingInput, let imgURL = input.fullSizeImageURL {
                        printDebug(imgURL)
                        let fileName = asset.asset.getFileName() ?? "GIFIMAGE"
                        //                                group.enter()
                        AWSS3Manager.uploadGifFile(imageURL:imgURL,fileName: fileName, conentType: "image/gif", progress: { (progress) in
                            //printDebug("\(progress) of \(index)")
                        }) { (urlString, error) in
                            CommonFunctions.hideActivityLoaderCreatePost()
//                            guard let url = urlString, error == nil else{return}
                            //let object = PostMedia(thumb: nil, url: url, mediaType: ApiKey.image)
                            //                                    mediaUploaded.append(object)
                            //                                    group.leave()
                            self.awsCompletion(awsImageOrVideoURL: "", thumbImageURL: "", mediaType: .none)
                        }
                    }
                }
            }else{
                //                        group.enter()
                asset.image.upload(uniqueIdentifier: "\(index)", progress: { (progress) in
                    //printDebug("\(progress) of \(index)")
                }) { (urlString, error) in
                    guard let url = urlString, error == nil else{return}
                    awsImageOrVideoURL = url
                    mediaType = .image
//                    let object = PostMedia(thumb: nil, url: url, mediaType: ApiKey.image)
                    //                            mediaUploaded.append(object)
                    self.awsCompletion(awsImageOrVideoURL: awsImageOrVideoURL, thumbImageURL: "", mediaType: mediaType)
                }
            }
        }
    }
    
    private func awsCompletion(awsImageOrVideoURL: String, thumbImageURL: String, mediaType: MediaType) {
        self.awsImageUploadedCompletionBlock?(awsImageOrVideoURL, mediaType, thumbImageURL)
        AWSS3Manager.deleteAllProcessedFiles()
    }
    
    func getModel(index: Int) -> CommentCellViewModel {
        return commentsListViewModel[index]
    }
    
    func postLocalComment(model: CommentDataModel) {
//        commentsListViewModel.insert(CommentCellViewModel(model: model), at: 0)
        commentsListViewModel.append(CommentCellViewModel(model: model))

    }
}


class CommentCellViewModel {
    
    var id: String
    var description: String?
    var userID: String
    var userName: String?
    var firstName: String = ""
    var lastName: String = ""
    var profilePicture: String?
    var commentImage: String?
    var isMediaAvailable: Bool = true
    var mediaType: MediaType = .none
    var mediaURL: String = ""
    var mediaThumb: String = ""
    var isLiked: Bool = false
    var likeType: String?
    var selctedAssetsToLoad: [(asset: PHAsset, image: UIImage, mediaType: Int , mediaUrl: String)] = []
    var totalReactionCount: Int = 0
    var isHidden: Bool = false
    var isPostingComment: Bool = false
    var totalLike: Int = 0
    var replies : [CommentCellViewModel] = []
    var parentID: String
    var mention : [CommentMentionModel] = []
    var commentCount: Int = 0
    var localCommentCount: Int = 0
    var isExpand: Bool = false
    var commentTime: String = ""
    var updatedCommentTime: String = ""
    var commentLavel: CommentLevel = .first
    var model: CommentDataModel
    var isCommentUpdated:Bool=false
    
    init(model: CommentDataModel) {
        self.model = model
        self.id = model._id
        self.parentID = model.parentId ?? ""
        self.description = model.description
        self.firstName = model.firstName ?? ""
        self.lastName = model.lastName ?? ""
        self.userName = self.firstName + " " + self.lastName
        self.profilePicture = model.profilePicture
        self.commentImage = model.media?.first?.url
        self.mediaURL = model.media?.first?.url ?? ""
        self.mediaThumb = model.media?.first?.thumb ?? ""
        self.isMediaAvailable = self.mediaURL.isEmpty ? false : true
        self.mediaType = MediaType(rawValue: model.media?.first?.mediaType ?? "") ?? .none
        self.isLiked = model.isLiked ?? false
        self.selctedAssetsToLoad = model.selctedAssetsToLoad
        self.userID = model.uid ?? ""
        self.likeType = model.likeType
        self.isHidden = model.isHidden ?? false
        self.isPostingComment = model.isPostingComment
        self.totalLike = model.totalLike ?? 0
        self.mention = model.mention ?? []
        self.commentCount = model.commentCount ?? 0
        self.isCommentUpdated = model.isUpdated ?? false
//        self.commentTime = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: model.updated))"
//        self.updatedCommentTime = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: model.updatedAt))"
        if let date = model.updated?.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) {
            self.commentTime =  date.timeAgoSince
            self.updatedCommentTime =  date.timeAgoSince

        } else {
            self.commentTime = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: model.updated))"
            self.updatedCommentTime = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: model.updatedAt))"
        }
        
        
        if let repliesData = model.replies {
            let data = repliesData.map{CommentCellViewModel(model: $0)}
            self.replies.append(contentsOf: data)
        }
        if let totoalThumpsUp = model.totalThumpsUp, let totalAngry = model.totalAngry, let totalCare = model.totalCare, let totalLike = model.totalLike, let totalWow = model.totalWow, let totalSad = model.totalSad, let totalHaha = model.totalHaha {
            self.totalReactionCount = totoalThumpsUp + totalAngry + totalCare + totalLike + totalWow + totalSad + totalHaha
        }
    }
}

//MARK: -

extension PuurCommentDetailsViewModel {
    
    /*Fetch Post Details */
    
    func fetchPostDetailsData(postId: String, loader: Bool = true){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        isFetching = true
        
        WebServices.fetchPostDetailsData(postID: postId,loader:loader) {[weak self] (response) in
            guard let self = self else { return  }
            self.isFetching = false
            switch response{
            case .success(let data):
                guard let responseData = data.data else { return }
                self.postDetailsCompletionBlock?(responseData)
            case .failure(let err):
                printDebug(err)
                if err._domain == "USER_BLOCKED"{
                    
                }else{
                    CommonFunctions.showToastWithMessage(err.localizedDescription)
                }
                self.isPostDeleted = true
                self.delegate?.postError(msg: err.localizedDescription)
            }
        }
    }
    
    
    /*Fetch Comment List*/
    
    func fetchCommentsListData(postId: String, page: Int, shouldAppend: Bool, loader: Bool = true){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var params:JSONDictionary = [ApiKey.limit: limit, ApiKey.pageNo: page, ApiKey.postId: postId]
        isFetching = true
        WebServices.getPostCommentList(params: &params, loader: loader) {[weak self] (response) in
            guard let self = self else { return  }
            self.isFetching = false
            switch response{
            case .success(let data):
                guard let responseData = data.data?.list else { return }
                self.nextHit = data.data?.nextHit ?? 1
                let data = responseData.map{CommentCellViewModel(model: $0)}
                if page == 1 {
                    self.commentsListViewModel.removeAll()
                }
                self.commentsListViewModel.append(contentsOf: data)
                if page == 1 {
                    self.responseCompletionBlock?()
                }else {
                    self.reloadTableViewCompletionBlock?()
                }
                if self.isPostDeleted{
                    self.delegate?.commentError()
                }
            case .failure(let err):
                self.delegate?.commentError()
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }
        }
    }
    
    /*Fetch Sub Comment List*/
    
    func fetchSubCommentsListData(commentId: String, page: Int, shouldAppend: Bool, loader: Bool = true){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var params:JSONDictionary = [ApiKey.limit: 50, ApiKey.pageNo: page, ApiKey.commentId: commentId]
        isFetching = true
        WebServices.getSubCommentList(params: &params, loader: loader) {[weak self] (response) in
            guard let self = self else { return  }
            self.isFetching = false
            switch response{
            case .success(let data):
                guard let responseData = data.data?.list else { return }
                self.subCommentNextHit = data.data?.nextHit ?? 1
                let data = responseData.map{CommentCellViewModel(model: $0)}
                let filterComment = self.commentsListViewModel.filter{$0.id == commentId}
                
                if let commentsData = filterComment.first {
                    if page == 1 {
                        commentsData.replies.removeAll()
                    }
                    commentsData.isExpand = true
                    commentsData.replies.append(contentsOf: data)
                }else {
                    
                    let filterData = self.commentsListViewModel.compactMap{$0.replies.filter{$0.id == commentId}}
                    
                    for repliesFilterData in filterData {
                        if !repliesFilterData.isEmpty {
                            if let commentsData = repliesFilterData.first {
                                if page == 1 {
                                    commentsData.replies.removeAll()
                                }
                                commentsData.isExpand = true
                                commentsData.replies.append(contentsOf: data)
                                commentsData.replies.forEach{$0.isExpand = true}
                            }
                        }
                    }
                }
                self.reloadParticularRowCompletionBlock?()
            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }
        }
    }
    
    /*Post Comment*/
    
    func postComment(apiModel: PostCommentAPIModel, viewModel: CommentCellViewModel? = nil,isMediaEmpty:Bool=false) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        if apiModel.isEdit {
            var parms = JSONDictionary()
            if isMediaEmpty{
                parms = apiModel.finalParamsForPostCommentEmptyMedia()
            }else{
               parms = apiModel.finalParamsForPostComment()
            }
            WebServices.editComment(params: parms, completion: {[weak self] (response) in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    guard let `self` = self else { return  }
                    switch response{
                    case .success(let res):
                        if let commentData = res.data {
                            
                            if let viewModelData = viewModel {
                                switch viewModelData.commentLavel {
                                case .none:
                                    break
                                case .first:
                                    let filterComment = self.commentsListViewModel.filter{$0.id == commentData._id}
                                    let filterIndex = self.commentsListViewModel.firstIndex{$0 === filterComment.first} ?? 0
                                    self.commentsListViewModel[filterIndex].isCommentUpdated = commentData.isUpdated ?? false
                                    self.commentsListViewModel[filterIndex].description = commentData.description
                                    self.commentsListViewModel[filterIndex].mention = commentData.mention ?? apiModel.mention
                                    self.commentsListViewModel[filterIndex].mediaURL = (commentData.media?.first?.url ?? "")
                                    self.commentsListViewModel[filterIndex].isMediaAvailable = commentData.media?.isEmpty ?? false ? false : true
                                    self.commentsListViewModel[filterIndex].updatedCommentTime =  "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: commentData.updatedAt))"
                                    self.commentsListViewModel[filterIndex].isPostingComment = true
                                    if commentData.media?.first?.mediaType ?? "" == "video"{
                                        self.commentsListViewModel[filterIndex].mediaType = .video
                                    }else{
                                        self.commentsListViewModel[filterIndex].mediaType = .image

                                    }
                             
                                case .second:
                                    let filterData = self.commentsListViewModel.flatMap{$0.replies.filter{$0.id == commentData._id}}
                                    filterData.first?.isCommentUpdated = commentData.isUpdated ?? false
                                    filterData.first?.description = commentData.description
                                    filterData.first?.mention = commentData.mention ?? apiModel.mention
                                    filterData.first?.updatedCommentTime = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: commentData.updatedAt))"
                                    filterData.first?.isPostingComment = true
                                    filterData.first?.mediaURL = (commentData.media?.first?.url ?? "")
                                    filterData.first?.isMediaAvailable = commentData.media?.isEmpty ?? false ? false : true

                            
                                case .third:
                                    let filterComment = self.commentsListViewModel.flatMap{$0.replies.flatMap{$0.replies .filter{$0.id == commentData._id}}}
                                    filterComment.first?.isCommentUpdated = commentData.isUpdated ?? false
                                    filterComment.first?.description = commentData.description
                                    filterComment.first?.mention = commentData.mention ?? apiModel.mention
                                    filterComment.first?.updatedCommentTime = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: commentData.updatedAt))"
                                    filterComment.first?.isPostingComment = true
                                    filterComment.first?.mediaURL = (commentData.media?.first?.url ?? "")
                                    filterComment.first?.isMediaAvailable = commentData.media?.isEmpty ?? false ? false : true
                                }
                            }else {
//                                self.commentsListViewModel.remove(at: 0)
//                                self.commentsListViewModel.insert(CommentCellViewModel(model: commentData), at: 0)
                                
                                self.commentsListViewModel.removeLast()
                                self.commentsListViewModel.append(CommentCellViewModel(model: commentData))

                            }
                            self.reloadParticularRowCompletionBlock?()
                        }
                    case .failure(let err):
                        CommonFunctions.hideActivityLoaderCreatePost()
                        CommonFunctions.showToastWithMessage(err.localizedDescription)
                    }
                }
            })
        }else {
            WebServices.postComment(params: apiModel.finalParamsForPostComment(), completion: {[weak self] (response) in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    guard let `self` = self else { return  }
                    switch response{
                    case .success(let res):
                        if let commentData = res.data {
                            if let viewModelData = viewModel {
                                switch viewModelData.commentLavel {
                                case .none:
                                    break
                                case .first:
                                    let filterComment = self.commentsListViewModel.filter{$0.id == commentData.parentId}
//                                    filterComment.first?.replies.remove(at: 0)
//                                    filterComment.first?.replies.insert(CommentCellViewModel(model: commentData), at: 0)
                                
                                    filterComment.first?.replies.removeLast()
                                    filterComment.first?.replies.append(CommentCellViewModel(model: commentData))

                                case .second:
                                    
                                    let filterData = self.commentsListViewModel.flatMap{$0.replies.filter{$0.id == commentData.parentId}}
                                    
//                                    filterData.first?.replies.remove(at: 0)
//                                    filterData.first?.replies.insert(CommentCellViewModel(model: commentData), at: 0)

                                    filterData.first?.replies.removeLast()
                                    filterData.first?.replies.append(CommentCellViewModel(model: commentData))


                                    filterData.first?.replies.forEach{$0.isExpand = true}
                                    
                                case .third:
                                    let filterDataq = self.commentsListViewModel.flatMap{$0.replies.filter{$0.id == commentData.parentId}}

                                    filterDataq.first?.replies.removeLast()
                                    filterDataq.first?.replies.append(CommentCellViewModel(model: commentData))

                                    
                                }
                            }else {
                                //self.commentsListViewModel.remove(at: 0)
                                //self.commentsListViewModel.insert(CommentCellViewModel(model: commentData), at: 0)
                                
                                self.commentsListViewModel.removeLast()
                                self.commentsListViewModel.append(CommentCellViewModel(model: commentData))
                                
                            }
                            if viewModel?.commentLavel == nil {
                                self.responseCompletionBlock?()
                            }else {
                                self.reloadParticularRowCompletionBlock?()
                            }
                        }
                    case .failure(let err):
                        CommonFunctions.hideActivityLoaderCreatePost()
                        CommonFunctions.showToastWithMessage(err.localizedDescription)
                    }
                }
            })
        }
    }
    
    /*Like Comment*/
    
    func likeComment(commentId: String, value: Bool, type: String) {
        
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        let params:JSONDictionary = [ApiKey.commentId: commentId, ApiKey.isLikeComment: value, ApiKey.type: type]
        
        WebServices.likeComment(params: params) { (response) in
            switch response{
            case .success(let res):
                printDebug(res)
            case .failure(let err):
                CommonFunctions.hideActivityLoaderCreatePost()
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }
        }
    }
    
    
    /*Like Post*/
    
    func likePost(postId: String, value: Bool, type: String) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        let params:JSONDictionary = [ApiKey.postId: postId, ApiKey.isLikePost:value, ApiKey.type: type]
        
        WebServices.updatePostLikeFav(params: params) { (response) in
            switch response{
            case .success(_):
                break
            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
                break
            }
        }
    }
    
    /*Report Comment*/
    
    func reportComment(commentId: String, parentReason: Int, to: String, isPostReport: Bool) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        if isPostReport {
            
            let params:JSONDictionary = [ApiKey.postId: commentId, ApiKey.parentReason: parentReason, ApiKey.to: to]
            
            WebServices.reportPosts(params: params, success: { (json) in
                printDebug(json)
                CommonFunctions.showToastWithMessage(json[ApiKey.message].stringValue)
            }) { (error, _) in
                CommonFunctions.showToastWithMessage(error.localizedDescription)
            }
        }else {
            
            let params:JSONDictionary = [ApiKey.commentId: commentId, ApiKey.parentReason: parentReason, ApiKey.to: to]
            
            WebServices.reportComment(params: params, success: { (json) in
                printDebug(json)
                CommonFunctions.showToastWithMessage(json[ApiKey.message].stringValue)
            }) { (error, _) in
                CommonFunctions.showToastWithMessage(error.localizedDescription)
            }
        }
        
        
    }
    
    /*Delete Comment*/
    
    func deleteComment(commentId: String, viewModel: CommentCellViewModel) {
        
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        WebServices.deleteComment(commentID: viewModel.id, params: [:], completion: {[weak self] (json) in
            guard let `self` = self else { return }
            
            switch viewModel.commentLavel {
            case .none:
                break
            case .first:
                let filterMainLevelComment = self.commentsListViewModel.filter{$0.id == commentId}
                let mainLevelCommentIndex = self.commentsListViewModel.firstIndex{$0 === filterMainLevelComment.first} ?? 0
                filterMainLevelComment.first?.commentCount -= 1
                self.commentsListViewModel.remove(at: mainLevelCommentIndex)
            case .second:
                let filterMainLevelComment = self.commentsListViewModel.filter{$0.id == viewModel.parentID}
                if let innerDataf =  filterMainLevelComment.first?.replies {
                    for i in 0..<innerDataf.count {
                        let innerData = innerDataf[i]
                        if innerData.id == commentId {
                            filterMainLevelComment.first?.commentCount -= 1
                            filterMainLevelComment.first?.replies.remove(at: i)
                        }
                    }
                }
                
            case .third:
                
                
                let data = self.commentsListViewModel.flatMap{$0.replies.filter{$0.id == viewModel.parentID}}
                
                if let innerDataf =  data.first?.replies {
                    for i in 0..<innerDataf.count {
                        let innerData = innerDataf[i]
                        if innerData.id == commentId {
                            data.first?.commentCount -= 1
                            data.first?.replies.remove(at: i)
                        }
                    }
                }
            }
            
            self.reloadTableViewCompletionBlock?()
            
        }) { (error) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)
        }
    }
    
    /*Hide Comment*/
    
    func hideComment(commentId: String, isHide: Bool) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        let params:JSONDictionary = [ApiKey.commentId: commentId, ApiKey.isHide: isHide]
        
        WebServices.hideComment(params: params, completion: {[weak self] (response) in
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                guard let _ = self else { return  }
                switch response{
                case .success(let res):
                    printDebug(res)
                case .failure(let err):
                    CommonFunctions.hideActivityLoaderCreatePost()
                    CommonFunctions.showToastWithMessage(err.localizedDescription)
                }
            }
        })
    }
    
    /*Delete Post*/
    
    func deletePost(postId: String) {
        let params: JSONDictionary = [
            ApiKey.postId : postId
        ]
        WebServices.deletePost(params: params) { [weak self] (json) in
            guard let `self` = self else { return }
            self.deletePostCompletionBlock?()
        } failure: { (error) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)
        }
        
    }
    
}
