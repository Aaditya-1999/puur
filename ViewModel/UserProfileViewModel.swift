//
//  UserProfileViewModel.swift
//  Puur
//
//  Created by Admin on 07/01/21.
//

import Foundation

protocol UserProfileViewModelDelegate : AnyObject{
    func reloadData()
    func reloadInternalCollectionView()
    func showUserProfile(data : PUURPalModel)
    func postDeleted(postID: String)
    func userFailed(code:StatusCode,message:String)
}
extension UserProfileViewModelDelegate {
    func userFailed(code:StatusCode,message:String){}
}


enum SectionType:Int, CaseIterable{
    case userInfo = 0, Slots, postAndMention, Posts
}

enum ProfileMode{
    case CompleteProfile, OnlySlots
}


class UserProfileViewModel {
    
    var slotsShift:DayState = .Flexible
    var viewType:ProfileMode = .CompleteProfile
    var sections:[(sectionType:SectionType,cellsRequired:Int)] = [
        (SectionType.userInfo,0),
        (SectionType.Slots,0),
        (.postAndMention, 0),
        (SectionType.Posts,0)]
    weak var delegate: UserProfileViewModelDelegate?
    var postListData: PostListData?
    var mentionListData: PostListData?
    let limit = 20
    var isFetching = false
    var userID:String!
    var timeSlots:[TimeSlotsModel] = []
    var date: Date = Date()
    var isSeniorPal = false
    var isPostSelected = true
    var remainToCompletePuurCounter = 0
    var showChangeDate = true
    var isSubscribedUSer = false
    var isAI = false
    var isChnageDateATapped:Bool = false
    
    fileprivate lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeZone = NSTimeZone(name: "UTC") as TimeZone?
        formatter.dateFormat = DateFormat.yyyyMMddTHHmmssSSSZ.rawValue
        return formatter
    }()
    
    func setPostMentionSelection(isPostSelected: Bool) {
        self.isPostSelected = isPostSelected
        if isPostSelected {
            let count = (self.postListData?.list.count ?? 0)
            if count == 0{
                self.sections[SectionType.Posts.rawValue].cellsRequired = 1
            }else{
                self.sections[SectionType.Posts.rawValue].cellsRequired = self.postListData?.list.count ?? 0
            }
            self.delegate?.reloadData()
        } else {
            self.getMentions()
        }
    }
    
    func getPostMentionModel(at index: Int) -> PostListModel? {
        self.isPostSelected ? (self.postListData?.list[index]) : (self.mentionListData?.list[index])
    }
    
    func setPostMentionModel(data: PostListModel, at index: Int) {
        if self.isPostSelected {
            self.postListData?.list[index] = data
        } else {
            self.mentionListData?.list[index] = data
        }
    }
    
    func setAllPostMentionSelected() {
        if self.isPostSelected {
            self.postListData?.list.forEach({$0.isSelected = true})
        } else {
            self.mentionListData?.list.forEach({$0.isSelected = true})
        }
    }
    
    func setPostMentionSelected(at index: Int) {
        if self.isPostSelected {
            self.postListData?.list[index].isSelected = true
        } else {
            self.mentionListData?.list[index].isSelected = true
        }
    }
    
    func getPostMentionList() -> [PostListModel]? {
        self.isPostSelected ? (self.postListData?.list) : (self.mentionListData?.list)
    }
    
    func getPostMentionData() -> PostListData? {
        self.isPostSelected ? (self.postListData) : (self.mentionListData)
    }
    
    func removePost(at index: Int) {
        if isPostSelected {
            self.postListData?.list.remove(at: index)
        } else {
            self.mentionListData?.list.remove(at: index)
        }
    }
    
    func getMentions() {
        if isPostSelected { return }
        var params: JSONDictionary = [
            ApiKey.pageNo:  1,
            ApiKey.limit: 50,
            ApiKey.userId: userID ?? ""
        ]
        isFetching = true
        
          WebServices.getPostMentionList(params: &params, loader: true) {[weak self] (response) in
            guard let self = self else { return  }
            self.isFetching = false
            self.mentionListData?.list.removeAll()
            switch response{
            case .success(let data):
                if  self.mentionListData != nil{
                    self.mentionListData?.nextHit = data.data?.nextHit
                    self.mentionListData?.pageNo = data.data?.pageNo
                    self.mentionListData?.totalPage = data.data?.totalPage
                    self.mentionListData?.total = data.data?.total
                    self.mentionListData?.list.append(contentsOf: data.data?.list ?? [PostListModel]())
                } else {
                    self.mentionListData = data.data
                }
                if (self.mentionListData?.list.count ?? 0) == 0 {
                    self.sections[SectionType.Posts.rawValue].cellsRequired = 1
                }else{
                    self.sections[SectionType.Posts.rawValue].cellsRequired = self.mentionListData?.list.count ?? 0
                }
                self.delegate?.reloadData()
            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }
        }
    }

    func getUserProfile(userId : String,loader:Bool=true){
        self.userID = userId
        let params : JSONDictionary = [ApiKey.userId : userId ]
        
        WebServices.getUserDetails(params: params,loader: loader, success: { (json) in
            let userProfileData = PUURPalModel(json: json[ApiKey.data])
            self.isAI = userProfileData.isPuurIUser ?? false
            if userProfileData.firstName.isBlank{
                let isBlockedByMe = json["data"]["isBlockedByMe"].boolValue
                
                if isBlockedByMe {
                    self.delegate?.userFailed(code: .blockedd, message: "USER_BLOCKED")
                    return
                }else{
                    self.delegate?.userFailed(code: .blockedByOther, message: "USER_BLOCKED")
                    return
                }
            }
            
            self.delegate?.showUserProfile(data: userProfileData)
            self.sections[SectionType.userInfo.rawValue].cellsRequired = 1
            self.isSeniorPal = json[ApiKey.data][ApiKey.isSeniorPal].boolValue
            self.isSubscribedUSer = (!json[ApiKey.data][ApiKey.isFreeTrialSubscription].boolValue && json[ApiKey.data][ApiKey.isSubscription].boolValue)
            self.delegate?.reloadData()
            self.getSlots(date: self.date)
            if self.viewType == .CompleteProfile{
                self.fetchData(page: 1, shouldAppend: false, loader: false, userId: userId)
            }
        }) { (error, stat) in
            if error._domain == "USER_BLOCKED"{
                self.delegate?.userFailed(code: .blockedd, message: error.localizedDescription)
            }else{
                self.delegate?.userFailed(code: stat, message: error.localizedDescription)
                printDebug(error)
            }
        }
    }
    
    func fetchData(page: Int, shouldAppend: Bool, loader: Bool = true, userId : String){
        guard viewType == .CompleteProfile else{return}
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let pages = page == 1 ? 1 : page
        var params:JSONDictionary = [ApiKey.limit: limit, ApiKey.pageNo: pages, ApiKey.isMyPosts : true, ApiKey.userId: userId]

    
        isFetching = true
        WebServices.getPostList(params: &params, loader: loader) {[weak self] (response) in
            guard let self = self else { return  }
            self.isFetching = false
            switch response{
            case .success(let data):
                if shouldAppend && self.postListData != nil{
                    self.postListData?.nextHit = data.data?.nextHit
                    self.postListData?.pageNo = data.data?.pageNo
                    self.postListData?.totalPage = data.data?.totalPage
                    self.postListData?.total = data.data?.total
                    self.postListData?.list.append(contentsOf: data.data?.list ?? [PostListModel]())
                }else{
                    self.postListData = data.data
                }
           
                if (self.postListData?.list.count ?? 0) != 0 {
                    self.sections[SectionType.postAndMention.rawValue].cellsRequired = 1
                }else{
                    self.sections[SectionType.postAndMention.rawValue].cellsRequired = 1
                }
                
                let postCount = self.postListData?.list.count ?? 0
                if postCount == 0 {
                    self.sections[SectionType.Posts.rawValue].cellsRequired = 1
                }else{
                    self.sections[SectionType.Posts.rawValue].cellsRequired = postCount
                }
                self.delegate?.reloadData()
            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }
        }
    }
    
    func getSlots(date:Date, dateChanged: Bool = false){
        guard AppNetworking.isConnected() else {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
//        if !UserModel.main.isMasterClassCompleted{
//            return
//        }
     
        guard validateToShowSlots() else{self.sections[SectionType.Slots.rawValue].cellsRequired = 0;return}
     //   var slotsShift: DayState = .Flexible

        if isChnageDateATapped {
            slotsShift = .ASAP
        } else{
            if let previousState = DayState(rawValue: slotsShift.rawValue - 1) {
                slotsShift = previousState
            } else {
                print("No previous state found")
            }
        }
       
        CommonAPIFunctions.getPalTimeSlots(palID: self.userID,time: Int(date.timeIntervalSince1970*1000),selectedDayShift: slotsShift) { (result) in
            switch result{
            case .success(let slots):
                self.timeSlots = slots.data.palTimeSlots
                self.sections[SectionType.Slots.rawValue].cellsRequired = slots.data.isSubscriptionEnded ? 0 : 1
//                self.sections[SectionType.Slots.rawValue].cellsRequired = self.timeSlots.isEmpty ? 0 : 1
            case .failure(let err):
                CommonFunctions.showToastWithMessage(err.localizedDescription)
            }            
            if !dateChanged{
                self.delegate?.reloadData()
            }else {
                self.delegate?.reloadInternalCollectionView()
            }
        }
    }
    
//    func validateToShowSlots() -> Bool {
////        guard userID != UserModel.main.uid, !UserModel.main.isProfileSetting2Complete else{return false}
//        guard userID != UserModel.main.uid else{return false}
//        if UserModel.main.remainToCompletePuurCounter > 0 {
//            if UserModel.main.isFirstWeek || (!UserModel.main.isFirstWeek && UserModel.main.isSubscription) {
//                if isSeniorPal {
//                    return true
//                }else {
//                     return false
//                }
//            }else{
//                return false
//            }
//        }else {
//            if UserModel.main.isFirstWeek || (!UserModel.main.isFirstWeek && UserModel.main.isSubscription) {
//                return true
//            }else {
//                return false
//            }
//        }
//    }
    
    func validateToShowSlots() -> Bool {
        guard userID != UserModel.main.uid else { return false }
        
//        let isFirstWeekOrSubscription = UserModel.main.isFirstWeek || (!UserModel.main.isFirstWeek && UserModel.main.isSubscription)
//        
//        if UserModel.main.remainToCompletePuurCounter > 0 {
//            return isSeniorPal && isFirstWeekOrSubscription
//        } else {
//            return isFirstWeekOrSubscription
//        }
        
        return true
    }

    
    func likeFavUpdated(indexPath:IndexPath,value:Bool,type:PostLikeType){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let params:JSONDictionary = [ApiKey.postId:postListData?.list[indexPath.item]._id ?? "",ApiKey.isLikePost:value,ApiKey.type:type.rawValue]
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
    
    
    func likeFavUpdatedd(indexPath:IndexPath,value:Bool,type:PostLikeType,emotionType:String=""){
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let params:JSONDictionary = [ApiKey.postId:postListData?.list[indexPath.item]._id ?? "",ApiKey.isLikePost:value,ApiKey.type:emotionType]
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
    
    func deletePost(_ id: String) {
        let params: JSONDictionary = [
            ApiKey.postId : id
        ]
        WebServices.deletePost(params: params) { [weak self] (json) in
            guard let _self = self else { return }
            _self.delegate?.postDeleted(postID: id)
        } failure: { (error) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)        }
        
    }
    
    func reportUser(params : JSONDictionary){
        WebServices.reportUser(params: params, success: { (json) in
            printDebug(json)
            CommonFunctions.showToastWithMessage(json[ApiKey.message].stringValue)
        }) { (error, code) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)
        }
        
    }
    
    func reportPost(params : JSONDictionary){
        WebServices.reportPosts(params: params, success: { (json) in
            printDebug(json)
            CommonFunctions.showToastWithMessage(json[ApiKey.message].stringValue)
        }) { (error, _) in
            CommonFunctions.showToastWithMessage(error.localizedDescription)
        }
    }
    
    func fetchSlotDate() -> String {
        if date.isToday {
            return LocalizedString.today.rawValue.capitalizedFirst
        } else if date.isTomorrow {
            return LocalizedString.tomorrow.rawValue.capitalizedFirst
        }
        return date.toStringg(dateFormat: DateFormat.eeeeMMMd.rawValue)
    }
}
