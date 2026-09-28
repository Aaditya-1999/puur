//
//  PostListControllerViewModel.swift
//  Puur
//
//  Created by Rhytam Gulati on 24/11/20.
//

import Foundation
import SwiftyJSON

enum PostLikeType:String {
    case thumpsup
    case like
    case laugh
    case crying
    case care
    case wow
    case angry
}

protocol PostListControllerViewModelDelegate: NSObjectProtocol {
    func reloadData(isForPost:Bool)
    func updateSnackBar(puur: CalendarListModel,isASAP:Bool)
    
    // For handling basic home setting data
    func handleUnseenNotificationCount(count: Int)
    func handleInfoView()
    func pushMasterClassVC()
    func pushPUURPerDayVC()
//    func pushMatchesVC(matchingData: PuurPalDetailModel)
    func pushMatchesVC(matchingData: MatchesPalModel)
    func postDeleted(postID: String,index:Int)
}

final class PostListControllerViewModel{
    
    var postListData: PostListData?
    var adminPost: [PostListModel] = []
    private var cachedHeaderPersonList: [HeaderPersonListModel]?
    var headerPersonVMs: [HeaderPersonViewModel] {
        return getPlaces()?.map { HeaderPersonViewModel(model: $0) } ?? []
    }
    var responseCompletionBlock: (()-> Void?)? = nil
    private var hasRegisteredHeaderPersonListener = false
    var responsePostDeletionBlock: (()-> Void?)? = nil

    
    
    var headerViewState: HomeInfoHeaderViewState? = nil
    
    private weak var delegate: PostListControllerViewModelDelegate?
    var lastWatechedPurrDate:String?{
        get{
            return UserDefaults.standard.value(forKey: AppUserDefaults.Key.lastWatchedPuurDate.rawValue) as? String
        }set{
            UserDefaults.standard.set(newValue, forKey: AppUserDefaults.Key.lastWatchedPuurDate.rawValue)
            UserDefaults.standard.synchronize()
        }
    }
    let limit = 20
    var isFetching = false
    private var puurData : PUURModel = PUURModel()
    private var puurListData : CalendarListModel = CalendarListModel()
    
    
    init(delegate: PostListControllerViewModelDelegate) {
        self.delegate = delegate
        let loader = AppUserDefaults.value(forKey: .newInvite).boolValue
        refreshData(loader: !loader)
    }
    
    func refreshData(loader: Bool) {
        fetchData(page: 1, shouldAppend: false, loader: loader)
    }
    
    func fetchNearestPUUR(loader: Bool) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let params: JSONDictionary = [ApiKey.limit : 5,
                                      ApiKey.pageNo: 1,
                                      ApiKey.requestFor: PUURType.upcoming.rawValue,
                                      ApiKey.isUpcomingTenMinutes: true
        ]
        WebServices.getUpcomingPUURList(params: params, loader: loader, success: { [weak self] (json) in
            guard let self = self else { return }
            printDebug("10MinData===>>>\(json)")
            let list = json["data"]["list"].arrayValue
            if list.isEmpty {
                AppDelegate.shared.isBlackBannerHandled=true
                self.puurData = PUURModel()
                AppDelegate.shared.puurData = PUURModel()
                let puurList = CalendarListModel(json[ApiKey.data])
                self.puurListData = puurList
                self.delegate?.updateSnackBar(puur: self.puurListData, isASAP: false)
            } else {
                AppDelegate.shared.isBlackBannerHandled=false
                let puur = PUURModel(json: json["data"]["list"].arrayValue[0])
                let puurList = CalendarListModel(json[ApiKey.data])
                self.puurListData = puurList
                self.puurData = puur
                AppDelegate.shared.puurData = puur
                if AppUserDefaults.value(forKey: .isFirstPUUR) == JSON.null {
                    AppUserDefaults.save(value: json["data"]["isFirstPuurScheduled"].boolValue, forKey: .isFirstPUUR)
                }
                self.delegate?.updateSnackBar(puur: self.puurListData, isASAP: json["data"]["list"].arrayValue[0]["isAsapPuur"].boolValue)
            }
        }, failure: { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
            
        })
        
    }
    func fetchPUURDetails() -> PUURModel {
        return self.puurData
    }
    
    
    func isItValidToPlaceCall() -> Bool {
        if let startTime = puurData.startTime {
            let difference = startTime.timeIntervalSince1970 - Date().timeIntervalSince1970
            return difference >= -960
        } else {
            return false
        }
    }
    func fetchData(page: Int, shouldAppend: Bool, loader: Bool = true){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var params:JSONDictionary = [ApiKey.limit: limit, ApiKey.pageNo: page]
        isFetching = true
        WebServices.getPostList(params: &params, loader: loader) {[weak self] (response) in
            guard let self = self else { return  }
            self.isFetching = false
            switch response{
            case .success(let data):
                // Can update this and save isSubscription value to userDefault, instead of updating complete AppuserDefault for User, can store it on on separate key
                let model = UserModel.main
                UserModel.main = model
                if shouldAppend && self.postListData != nil{
                    self.postListData?.nextHit = data.data?.nextHit
                    self.postListData?.pageNo = data.data?.pageNo
                    self.postListData?.totalPage = data.data?.totalPage
                    self.postListData?.total = data.data?.total
                    self.postListData?.list.append(contentsOf: data.data?.list ?? [PostListModel]())
                }else{
                    self.postListData = data.data
                }
                self.delegate?.reloadData(isForPost: true)
            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }
        }
    }
    
    func handleDailyPUUR(adminPost:[PostListModel]){
        if AppDateFormatter.instance.getDateFromString(date: adminPost.first?.createdAt ?? "") ?? Date() > AppDateFormatter.instance.getDateFromString(date: self.lastWatechedPurrDate ?? "") ?? Date() || lastWatechedPurrDate == nil{
            self.adminPost = adminPost
            self.postListData?.list.removeAll(where: {$0._id == adminPost.first?._id})
        }else{
            self.adminPost.removeAll()
        }
    }
    
    func videoWatched(post:PostListModel){
        self.lastWatechedPurrDate = post.createdAt
        self.adminPost.removeAll()
        self.postListData?.list.append(post)
        self.postListData?.list.sort(by: { AppDateFormatter.instance.getDateFromString(date: $0.createdAt ?? "") ?? Date() > AppDateFormatter.instance.getDateFromString(date: $1.createdAt ?? "") ?? Date()})
        self.delegate?.reloadData(isForPost: false)
    }
    
    func likeFavUpdated(indexPath:Int,value:Bool,type:PostLikeType,emotionType:String){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let em = emotionType.isEmpty ? "like" : emotionType
        let params:JSONDictionary = [ApiKey.postId:postListData?.list[indexPath]._id ?? "",ApiKey.isLikePost:value,ApiKey.type:em]
        WebServices.updatePostLikeFav(params: params) { (response) in
            switch response{
            case .success(let info):break
            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
                self.responsePostDeletionBlock?()
                break
            }
        }
    }
    
    func reportPost(params : JSONDictionary){
        
        //DEEPAK: XCODE: 11.3.1
        WebServices.reportPosts(params: params, success: { (json) in
            printDebug(json)
            CommonFunctions.showToastWithMessage(json[ApiKey.message].stringValue)
        }) { (error, _) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)
        }
        
        //        WebServices.reportPosts(params: params) { (json) in
        //            printDebug(json)
        //        } failure: { (error, code) in
        //            CommonFunctions.showToastWithMessage(error.localizedDescription)
        //        }
    }
    
    
    //MARK:- This handle the unseen notification count and user Preferences
    func getUnseenNotificationCount() {
        
        WebServices.getUnseenNotificationCount(params: ["screenType":"HomePostList"], success: { [weak self] (json) in
            guard let _self = self else { return }
            _self.checkIfInfoViewShouldShow(json: json)
            UserModel.main.remainToCompletePuurCounter = json[ApiKey.data][ApiKey.remainToCompletePuurCounter].intValue
            UserModel.main.totalBookedPuurCounter = json[ApiKey.data][ApiKey.totalBookedPuurCounter].intValue
            UserModel.main.isFreeTrialSubscription = json[ApiKey.data]["isfreetrialuser"].boolValue
            UserModel.main.isSubscription = json[ApiKey.data]["isSubscribed"].boolValue
            UserModel.main.isCommunityCompleted = json[ApiKey.data]["isCommunityCompleted"].boolValue
            UserModel.main.remainToBookPuurCounter = json[ApiKey.data]["remainToBookPuurCounter"].intValue
            UserModel.main.isUnreadMessage = json[ApiKey.data]["isUnreadMessage"].boolValue
            UserModel.main.masterclassUrl = json[ApiKey.data]["masterClass"]["masterclassUrl"].stringValue
            AppUserDefaults.save(value: UserModel.main.masterclassUrl, forKey: .masterVideoURL)
            if !UserModel.main.isMasterClassCompleted{
                DispatchQueue.main.async {
                    VideoDownloader.shared.download()
                }
            }
            
            _self.delegate?.handleUnseenNotificationCount(count: json[ApiKey.data][ApiKey.totalUnseenNotificationCounter].intValue)

            
            if !AppUserDefaults.value(forKey: .accessToken).stringValue.isEmpty && AppUserDefaults.value(forKey: .loggedIn).boolValue{
                //SocketIOManager.shared.establishConnection()
                AppUserDefaults.save(value: false, forKey: .loggedIn)
            }
        }) { (error, code) in
            //            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
        
    }
    
    private func getMatchesList() {
        //DEEPAK: XCODE: 11.3.1
        WebServices.getMatchesList(params: [:],loader: false, success: { [weak self] (json) in
            guard let _self = self else { return }
            CommonFunctions.hideActivityLoader()
            //            _self.delegate?.pushMatchesVC(matchingData: PuurPalDetailModel(json[ApiKey.data]))
            _self.delegate?.pushMatchesVC(matchingData: MatchesPalModel(json))
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
    
    /// This function updates the headerViewState as per our test cases
    private func checkIfInfoViewShouldShow(json: JSON) {
        
        let isMasterClassCompleted = json[ApiKey.data][ApiKey.isMasterClassCompleted].boolValue
        UserModel.main.isMasterClassCompleted = json[ApiKey.data][ApiKey.isMasterClassCompleted].boolValue
        UserModel.main.isProfileSetting2Complete = json[ApiKey.data][ApiKey.isPofileSetting2Complete].boolValue
        let isProfileSettingCompleted = json[ApiKey.data][ApiKey.isPofileSetting2Complete].boolValue
        let showRecommendedPalsBand = json[ApiKey.data][ApiKey.showRecommendedPalsBand].boolValue
        let showCommunityLock = json[ApiKey.data][ApiKey.remainToCompletePuurCounter].intValue > 0 ? true : false
        
        if !isMasterClassCompleted {
            headerViewState = .masterClassNotCompleted
        } else if !isProfileSettingCompleted {
            headerViewState = .setUpPreferencesLater
        } else if showCommunityLock {
            headerViewState = .remainingPuurCounter
        } else if showRecommendedPalsBand {
            // Asked by client to remove
            //headerViewState = .acceptSeniorPalLater
            headerViewState = nil
        } else {
            headerViewState = nil
        }
        
        delegate?.handleInfoView()
        
    }
    
    func infoHeaderTapped() {
        switch headerViewState {
        case .acceptSeniorPalLater,.remainingPuurCounter:
            CommonFunctions.showActivityLoader()
            getMatchesList()
        case .masterClassNotCompleted:
            delegate?.pushMasterClassVC()
        case .setUpPreferencesLater:
            delegate?.pushPUURPerDayVC()
        case .none:
            break
        }
    }
    
    func deletePost(_ id: String,index:Int) {
        let params: JSONDictionary = [
            ApiKey.postId : id
        ]
        printDebug(postListData?.list[index])
        WebServices.deletePost(params: params) { [weak self] (json) in
            guard let _self = self else { return }
            _self.delegate?.postDeleted(postID: id, index: index)
        } failure: { (error) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)
        }
        
    }
    /*Fetch Header Person Data */
    
    func fetchHeaderPersonData(loader: Bool = true) {
        SocketIOManager.shared.connectSocket { [weak self] success in
            guard let self else { return }
            SocketIOManager.shared.emitSocketForHeaderPerson() { [weak self] data in
                guard let self else { return }
                AppUserDefaults.saveCodeableData(value: data, forKey: .headerPersonSocketData)
                self.cachedHeaderPersonList = data
                DispatchQueue.main.async {
                    self.responseCompletionBlock?()
                }
            }
            if !self.hasRegisteredHeaderPersonListener {
                self.hasRegisteredHeaderPersonListener = true
                SocketIOManager.shared.listenSocketForHeaderPerson { [weak self] data in
                    guard let self else { return }
                    AppUserDefaults.saveCodeableData(value: data, forKey: .headerPersonSocketData)
                    self.cachedHeaderPersonList = data
                    DispatchQueue.main.async {
                        self.responseCompletionBlock?()
                    }
                }
            }
        }
    }
    
    func getPlaces() -> [HeaderPersonListModel]? {
        if let cached = cachedHeaderPersonList { return cached }
        if let placeData = UserDefaults.standard.data(forKey: "headerPersonSocketData") {
            let placeArray = try? JSONDecoder().decode([HeaderPersonListModel].self, from: placeData)
            cachedHeaderPersonList = placeArray
            return placeArray
        }
        return []
    }
    
    func increaseDescreEmotions(emotionName:String,count:Int,index:Int)  {
        if emotionName == "thumpsup"{
            postListData?.list[index].totalThumpsUp! += (count)
        } else if emotionName == "haha"{
            postListData?.list[index].totalHaha! += (count)
        }else if emotionName == "like"{
            postListData?.list[index].totalLike! += (count)
        }else if emotionName == "sad"{
            postListData?.list[index].totalLike!  += (count)
        }else if emotionName == "care"{
            postListData?.list[index].totalCare! += (count)
        }else if emotionName == "wow"{
            postListData?.list[index].totalWow! += (count)
        }else if emotionName == "angry"{
            postListData?.list[index].totalAngry! += (count)
        }
    }
}

struct HeaderPersonViewModel {
    
    let id: String
    let userImage: String
    var userName: String = ""
    let model: HeaderPersonListModel
    
    init(model: HeaderPersonListModel) {
        self.id = model._id
        self.userImage = model.profilePicture ?? ""
        self.userName = (model.firstName ?? "") + " " + (model.lastName ?? "")
        self.model = model
    }
    
}



struct HeaderPersonListModel : Codable {
    let profilePicture : String?
    let _id : String
    let lastName : String?
    let firstName : String?
    let rating : Double?
    let personIndex : Int?
    let eircaPoints : Int?
    let uid : String?

    enum CodingKeys: String, CodingKey {

        case profilePicture = "profilePicture"
        case _id = "_id"
        case lastName = "lastName"
        case firstName = "firstName"
        case rating = "rating"
        case personIndex = "personIndex"
        case eircaPoints = "eircaPoints"
        case uid = "uid"
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        profilePicture = try values.decodeIfPresent(String.self, forKey: .profilePicture)
        _id = try values.decode(String.self, forKey: ._id)
        lastName = try values.decodeIfPresent(String.self, forKey: .lastName)
        firstName = try values.decodeIfPresent(String.self, forKey: .firstName)
        rating = try values.decodeIfPresent(Double.self, forKey: .rating)
        personIndex = try values.decodeIfPresent(Int.self, forKey: .personIndex)
        eircaPoints = try values.decodeIfPresent(Int.self, forKey: .eircaPoints)
        uid = try values.decodeIfPresent(String.self, forKey: .uid)
    }
    
    


}

