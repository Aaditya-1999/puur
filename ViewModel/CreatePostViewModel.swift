//
//  CreatePostViewModel.swift
//  Puur
//
//  Created by Rhytam Gulati on 21/11/20.
//

import Foundation
import Photos
import UIKit
import SwiftyJSON

//protocol CreatePostViewDelegate : class {
//    func sharePostSuccess(urls:[String] , text : String)
//}

protocol CreatePostViewModelDelegate: NSObjectProtocol {
    func postCreatedSuccessfully()
    func postCreatingStarting()
    func postEditedSuccessfully(data: PostListModel)
    func getMentionApiSuccess(isSuccess: Bool, count: Int)
}

protocol PostViewUpdateProtocol: NSObjectProtocol {
    func popVC()
    func invalidRequest()
    func uploadProgress(value:Double)
    func uploadfinish()
    func postCreatingStartingg()
    
}

extension CreatePostViewModelDelegate {
    func postCreatingStarting() {}
    func postCreatedSuccessfully() {}
    func postEditedSuccessfully(data: PostListModel) {}
    func getMentionApiSuccess(isSuccess: Bool, count: Int) { }
}

class CreatePostViewModel{
    
    enum CurrenScreenState {
        case create
        case edit
    }
    
    weak var delegate: CreatePostViewModelDelegate?
    
    var overallProgress: Float = 0.0
    var totalTasks = 0
    
    
    // This variable is used to save selected asset on gallery image selction...
    var assetsToLoad = [PHAsset]()
    
    // This variable contains the newly converted asset, which need to upload on S3 first
    var selectedAssetArray : [(asset: PHAsset, image: UIImage, mediaType: Int , mediaUrl: String)] = []
    
    weak var postVCDelegate: PostViewUpdateProtocol?
    
    var createdPostData: PostListModel = PostListModel()
    
    var currentScreenType: CurrenScreenState = .create
    var mentionsName:[String]=[""]
    var randomCodeForHLS:String = ""
    
    
    var mentionModel: MentionModel?
    private var isNextPageAvailable: Bool = true
    private var isAPIInProgress: Bool = false
    private var mentionSearchPageNo: Int = 1
    private var limit: Int = 20
    var mentionId = [[String:String]]()
    
    
    func getMentionSearchedUserCount() -> Int { self.mentionModel?.data?.list?.count ?? 0 }
    
    func getUsername(at index: Int) -> String {
        self.mentionModel?.data?.list?[index].fullName ?? ""
    }
    
    func getProfilePic(at index: Int) -> String {
        self.mentionModel?.data?.list?[index].profilePicture ?? ""
    }
    
    func removeDuplicatess(from array: [[String: String]]) -> [[String: String]] {
        var uniqueElements = Set<[[String: String]].Element>()
        
        let uniqueArray = array.filter { uniqueElements.insert($0).inserted }
        
        return uniqueArray
    }
    
    func checkValidation(areVideoImporting: Bool) {
        guard !areVideoImporting, assetsToLoad.isEmpty else {
            CommonFunctions.showToastWithMessage("Please wait for importing to finish.")
            return
        }
        let postDescription = createdPostData.description?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        
        
        let withoutSymbol = mentionsName.map { $0.replacingOccurrences(of: "@", with: "") }
        
        let uniquesName = withoutSymbol.removingDuplicates()
        
        let finalcomment = addSymbolToString(originalString: postDescription, namesArray: uniquesName)
        
        let originalText = finalcomment
        
        let mediaCount: Double = Double(currentScreenType == .edit ? selectedAssetArray.count + createdPostData.media.count :  selectedAssetArray.count + createdPostData.media.count)
        
        if postDescription.isEmpty, mediaCount.isZero  {
            // means not added anything
            CommonFunctions.showToastWithMessage("Please enter a description or add some media.")
        } else {
            self.postVCDelegate?.postCreatingStartingg()
            if currentScreenType == .edit{
                createPost(description: originalText, isEdit: "")
                //                createPost(description: originalText, isEdit: "Updating post...")
            }else{
                //                createPost(description: originalText, isEdit: "Creating post...")
                createPost(description: originalText, isEdit: "")
            }
        }
    }
    
    func addSymbolToString(originalString: String, namesArray: [String]) -> String {
        var modifiedString = originalString
        
        for name in namesArray {
            // Remove any existing "@" from the name to normalize it
            let normalizedName = name.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
            guard !normalizedName.isEmpty else { continue }
            
            let symbol = "@\(normalizedName)"
            let nameWithAt = "@\(normalizedName)"
            
            // Check if the name already appears with "@" prefix in the text
            // Use case-insensitive search to be safe
            if modifiedString.range(of: nameWithAt, options: [.caseInsensitive]) != nil {
                // Name already has "@" prefix, skip adding it
                continue
            }
            
            // Use regex with negative lookbehind to only replace names that don't already have "@" before them
            let escapedName = NSRegularExpression.escapedPattern(for: normalizedName)
            let pattern = "(?<!@)\(escapedName)"
            
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) {
                let nsString = modifiedString as NSString
                let range = NSRange(location: 0, length: nsString.length)
                modifiedString = regex.stringByReplacingMatches(in: modifiedString, options: [], range: range, withTemplate: symbol)
            } else {
                // Fallback: simple replacement (shouldn't happen, but just in case)
                modifiedString = modifiedString.replacingOccurrences(of: normalizedName, with: symbol)
            }
        }
        
        return modifiedString
    }
    
    func createPost(description:String,isEdit:String) {
        
        //        CommonFunctions.showActivityLoaderForCreatePost(text: isEdit)
        //        CommonFunctions.showActivityLoader(message: isEdit,backgroundColor:.lightGray)
        guard selectedAssetArray.count > 0 else {
            makeServerAPICall(description: description, uploadedMedia: createdPostData.media)
            return
        }
        
        recursiveUpload(description: description)
    }
    
    private func recursiveUpload(description: String) {
        let concurrentQueue = DispatchQueue(label: "com.queue.uploadAWS", qos: .utility, attributes: .concurrent)
        
        let group = DispatchGroup()
        
        var mediaUploaded: [PostMedia] = createdPostData.media
        totalTasks = selectedAssetArray.count
        
        
        for (index, asset) in selectedAssetArray.enumerated() {
            group.enter()
            
            concurrentQueue.async {
                if asset.mediaType == 2 { // Video
                    if let url = URL(string: asset.mediaUrl) {
                        AWSS3Manager.uploadVideo(videoUrl: url,randomCode: self.randomCodeForHLS, alreadyEncoded: true, progress: { progress in
                            printDebug("\(progress) of \(index)")
                            // Ensure progress is within the valid range (0 to 1)
                            let normalizedProgress = max(0, min(1, progress))
                            
                            // Update UI with progress
                            let individualProgress = Float(normalizedProgress) / Float(self.totalTasks)
                            self.overallProgress += individualProgress
                            //print("Individual progress: \(individualProgress)")
                            
                            self.overallProgress = min(1, self.overallProgress)
                            print("Overall video progress: \(self.overallProgress)")
                            DispatchQueue.main.async {
                                self.postVCDelegate?.uploadProgress(value: Double(self.overallProgress))
                            }
                        }) { (urlString, error) in
                            guard let videoUrl = urlString, error == nil else {
                                group.leave()
                                return
                                
                            }
                            
                            asset.image.upload(progress: { progress in
                                printDebug(progress)
                            }) { (urlString, error) in
                                guard let imageURL = urlString, error == nil else {
                                    group.leave()
                                    //                                    CommonFunctions.hideActivityLoader()
                                    CommonFunctions.hideActivityLoader()
                                    CommonFunctions.showToastWithMessage("Please try again")
                                    return
                                }
                                
                                let object = PostMedia(thumb: imageURL, url: AppConstants.s3cloudFront+videoUrl, mediaType: ApiKey.video)
                                mediaUploaded.append(object)
                                group.leave()
                            }
                        }
                    }
                } else {
                    if asset.asset.getExtension() == "GIF" {
                        asset.asset.requestContentEditingInput(with: PHContentEditingInputRequestOptions()) { (editingInput, info) in
                            if let input = editingInput, let imgURL = input.fullSizeImageURL {
                                printDebug(imgURL)
                                let fileName = asset.asset.getFileName() ?? "GIFIMAGE"
                                AWSS3Manager.uploadGifFile(imageURL: imgURL, fileName: fileName, conentType: "image/gif", progress: { progress in
                                    printDebug("\(progress) of \(index)")
                                    let individualProgress = Float(progress) / Float(self.totalTasks)
                                    self.overallProgress += individualProgress
                                    DispatchQueue.main.async {
                                        self.postVCDelegate?.uploadProgress(value: Double(self.overallProgress))
                                    }
                                }) { (urlString, error) in
                                    CommonFunctions.hideActivityLoader()
                                    guard let url = urlString, error == nil else {
                                        group.leave()
                                        return
                                    }
                                    
                                    let object = PostMedia(thumb: nil, url: url, mediaType: ApiKey.image)
                                    mediaUploaded.append(object)
                                    group.leave()
                                }
                            }
                        }
                    } else {
                        asset.image.upload(uniqueIdentifier: "\(index)", progress: { progress in
                            printDebug("\(progress) of \(index)")
                            //self.postVCDelegate?.uploadProgress(value: progress)
                        }) { (urlString, error) in
                            self.postVCDelegate?.uploadfinish()
                            guard let url = urlString, error == nil else {
                                group.leave()
                                return
                            }
                            
                            let object = PostMedia(thumb: nil, url: url, mediaType: ApiKey.image)
                            mediaUploaded.append(object)
                            group.leave()
                        }
                    }
                }
            }
        }
        
        group.notify(queue: .main) { [weak self] in
            self?.postVCDelegate?.uploadProgress(value: 1) // Set completion progress to 100%
            self?.makeServerAPICall(description: description, uploadedMedia: mediaUploaded)
            AWSS3Manager.deleteAllProcessedFiles()
        }
    }
    
    // Function to convert a dictionary to a Mention object
    func mentionsd(from array: [[String: String]]) -> [Mention] {
        var uniqueElements = Set<Mention>()
        
        return array.compactMap { dictionary -> Mention? in
            let mentionObject = Mention(userId: dictionary["userId"] ?? "",
                                        name: dictionary["name"]?.replace(string: "@", withString: "") ?? "")
            // Add any other properties as needed
            
            return uniqueElements.insert(mentionObject).inserted ? mentionObject : nil
        }
    }
    
    
    private func makeServerAPICall(description:String, uploadedMedia: [PostMedia]) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var params:JSONDictionary = [ApiKey.description:description]
        let uniqueMentions = removeDuplicatess(from: mentionId)
        //randomCode
        if !uniqueMentions.isEmpty{
            createdPostData.mention = mentionsd(from: uniqueMentions)
        }
        
        if !uploadedMedia.isEmpty{
            if let encodedData = try? JSONEncoder().encode(uploadedMedia), let encoded = try?  JSONSerialization.jsonObject(with: encodedData, options: []) as? [JSONDictionary] {
                params[ApiKey.media] = encoded
            }
        }else{
            params[ApiKey.media] = []
        }
        
        if !mentionId.isEmpty{
            if let encodedData = try? JSONEncoder().encode(uniqueMentions), let encoded = try?  JSONSerialization.jsonObject(with: encodedData, options: []) as? [JSONDictionary] {
                params["mention"] = encoded
            }
        }else {
            params["mention"] = []
        }
        // params["randomCode"] = randomCodeForHLS
        
        if currentScreenType == .edit {
            params[ApiKey.postId] = self.createdPostData._id ?? ""
            let  randomCode = self.createdPostData.randomCode ?? ""
            if !randomCode.isEmpty{
                //params["randomCode"] = randomCode
            }
            printDebug("parmas --> \( self.createdPostData.description ?? "")")
            WebServices.editPost(params: params) { [weak self] (json) in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    guard let _self = self else { return }
                    var successData = PostListModel()
                    
                    do {
                        let jsonData = try json.rawData()
                        let responseData = try JSONDecoder().decode(EditPostResponseData.self, from: jsonData)
                        if let response = responseData.data {
                            successData = response
                        }
                    } catch {
                        print("Error decoding JSON: \(error)")
                    }
                    
                    CommonFunctions.showToastWithMessage(json["message"].stringValue)
                    _self.postVCDelegate?.uploadProgress(value: 1.1)
                    _self.createdPostData.media = uploadedMedia
                    _self.createdPostData.description = description
                    _self.createdPostData.mention = successData.mention
                    _self.delegate?.postEditedSuccessfully(data: _self.createdPostData)
                    _self.postVCDelegate?.uploadfinish()
                    _self.postVCDelegate?.popVC()
                }
            } failure: { (error) in
                //                CommonFunctions.hideActivityLoaderCreatePost()
                // CommonFunctions.hideActivityLoader()
                CommonFunctions.showToastWithMessage(error.localizedDescription)
            }
        } else {
            WebServices.createPost(params: params) { [weak self] (response) in
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                    guard let self = self else { return  }
                    switch response{
                    case .success(let res):
                        self.postVCDelegate?.uploadProgress(value: 1.1)
                        CommonFunctions.showToastWithMessage(res.message ?? "")
                        self.delegate?.postCreatedSuccessfully()
                        self.postVCDelegate?.popVC()
                        self.postVCDelegate?.uploadfinish()
                        
                    case .failure(let err):
                        //                        CommonFunctions.hideActivityLoaderCreatePost()
                        CommonFunctions.hideActivityLoader()
                        CommonFunctions.showToastWithMessage(err.localizedDescription)
                    }
                }
            }
        }
    }
    
    func checkAndCallApiToMentionUser(searchStr: String = "") {
        //        guard self.isNextPageAvailable && !self.isAPIInProgress else { return }
        guard !self.isAPIInProgress else { return }
        self.hitMentionApi(searchStr: searchStr.replace(string: "@", withString: ""))
    }
    
    private func hitMentionApi(searchStr: String) {
        self.isAPIInProgress = true
        let param: JSONDictionary = [
            ApiKey.mentionSearch: searchStr,
            ApiKey.pageNo: self.mentionSearchPageNo,
            ApiKey.limit: self.limit
        ]
        WebServices.commonGetAPI(parameters: param, endPoint: .mentionUser) { [weak self] json in
            guard let self = self else { return }
            printDebug(json)
            self.isNextPageAvailable = json[ApiKey.data][ApiKey.nextHit].intValue > self.mentionSearchPageNo
            if json[ApiKey.data][ApiKey.nextHit].intValue != 0 {
                self.mentionSearchPageNo += 1
            }
            self.updateModel(with: json)
            self.isAPIInProgress = false
            let count = self.mentionModel?.data?.list?.count ?? 0
            self.delegate?.getMentionApiSuccess(isSuccess: true, count: count)
        } failure: { [weak self] error in
            self?.isNextPageAvailable  = false
            self?.isAPIInProgress = false
            self?.delegate?.getMentionApiSuccess(isSuccess: false, count: 0)
        }
    }
    
    private func updateModel(with json: JSON) {
        if self.mentionModel == nil {
            self.mentionModel = MentionModel(json)
        } else {
            let list = json[ApiKey.data]["list"].arrayValue
            self.mentionModel?.data?.list?.append(contentsOf: list.map { MentionList($0) })
        }
    }
}

struct ArrayWrapper: Hashable {
    let array: [[String: String]]
    
    init(_ array: [[String: String]]) {
        self.array = array
    }
    
    func hash(into hasher: inout Hasher) {
        for element in array {
            hasher.combine(element)
        }
    }
    
    static func == (lhs: ArrayWrapper, rhs: ArrayWrapper) -> Bool {
        return lhs.array.elementsEqual(rhs.array) { (dict1, dict2) -> Bool in
            return NSDictionary(dictionary: dict1).isEqual(to: dict2)
        }
    }
}
