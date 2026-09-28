//
//  CommentDisplayView.swift
//  Puur
//
//  Created by Bikramjeet Singh  on 09/06/23.
//

import UIKit
import Photos
import Mentions
import SKPhotoBrowser

enum CommentAction: String {
    
    case reply, edit, copy, delete, reportcomment, hide, unhide, none
    
    var value: String {
        switch self {
        case .reply:
            return "Reply"
        case .edit:
            return "Edit"
        case .copy:
            return "Copy"
        case .delete:
            return "Delete"
        case .reportcomment:
            return "Report Comment"
        case .hide:
            return "Hide"
        case .none:
            return ""
        case .unhide:
            return "UnHide"
        }
    }
}

class CommentDisplayView: UIView {
    
    //MARK: - IBOutlets
    
    @IBOutlet private var contentView: UIView!
    @IBOutlet private weak var commentContentView: UIStackView!
    @IBOutlet private weak var userNameLabel: UILabel!
    @IBOutlet private weak var commentTextLabel: ActiveLabel!
    @IBOutlet private weak var commentTimeLabel: UILabel!
    @IBOutlet private weak var likeButton: UIButton!
    @IBOutlet private weak var replyButton: UIButton!
    @IBOutlet private weak var totalReactionCountLabel: UILabel!
    @IBOutlet private weak var commentImageView: UIImageViewAligned!
    @IBOutlet private weak var videoPlayButton: UIButton!
    @IBOutlet private weak var mediaViewHeightConstraints: NSLayoutConstraint!
    @IBOutlet private weak var likeReplyView: UIView!
    @IBOutlet private weak var commentPostingView: UIView!
    @IBOutlet private weak var commentPostingLabel: UILabel!
    @IBOutlet private weak var commentContentStackView: UIStackView!
    @IBOutlet private weak var commentLikeReplyStackView: UIStackView!
    @IBOutlet private weak var reactionsStackView: UIStackView!
    @IBOutlet private weak var firstReactionImageView: UIImageView!
    @IBOutlet private weak var secondReactionImageView: UIImageView!
    @IBOutlet private weak var commentDescriptionTextView: MentionTextView!
    @IBOutlet private weak var mediaStack: UIView!
    
    @IBOutlet weak var facebookReactionButton: ReactionButton!
    @IBOutlet weak var likeViewHeight: NSLayoutConstraint!
    @IBOutlet weak var feedbackLeadingConstraint: NSLayoutConstraint!
    @IBOutlet weak var extraLAbel: UILabel!
    @IBOutlet weak var extraLabelLeading: NSLayoutConstraint!
    @IBOutlet weak var firstStackkForTap: UIStackView!
    @IBOutlet weak var commentTextView: UITextView!
    @IBOutlet weak var CommentPostview: UIView!
    
    
    @IBAction func facebookButtonReactionTouchedUpAction(_ sender: AnyObject) {
        if facebookReactionButton.isSelected == false {
            facebookReactionButton.reaction   = Reaction.facebook.like
            
        }
        likeButtonTapAction()
    }
    
    @IBOutlet weak var feedbackLabel: UILabel! {
        didSet {
            feedbackLabel.isHidden = true
            extraLAbel.isHidden = true
            commentPostingView.isHidden = true
        }
    }
    
    
    //MARK: - Private Variables
    private var totalMentions = [CommentMentionModel]()

    private var attributedcommentData = NSMutableAttributedString()
    private var commentCellVM: CommentCellViewModel!
    private var playerBtnTap:Bool = false
    private let identifier: String = {
        return String(describing: CommentDisplayView.self)
    }()
    private lazy var commentDetailsVMObj: PuurCommentDetailsViewModel = {
        return PuurCommentDetailsViewModel()
    }()
    private var workItemReference: DispatchWorkItem? = nil
    private lazy var reactionView: ReactionView = {
        return ReactionView()
    }()
    var allReactionsTapHandler: (() -> Void)?

    private let reactions: [Reactionss] = [
        Reactionss(title: "thumpsup", imageName: "thumpsup"),
        Reactionss(title: "like", imageName: "like"),
        Reactionss(title: "care", imageName: "care"),
        Reactionss(title: "laugh", imageName: "haha"),
        Reactionss(title: "wow", imageName: "wow"),
        Reactionss(title: "crying", imageName: "sad"),
        Reactionss(title: "angry", imageName: "angry")]
    private var reactionsList: [ReactionList] = []
    
    //MARK: - Public Variables
    
    var didTapOnReplyComment: ((_ model: CommentCellViewModel, _ tag: Int)-> Void)? = nil
    var playLoadVideo: ((_ url: String)-> Void)? = nil
    var reloadMoreComment: (()-> Void)? = nil
    var didTapOnCommentActions: ((_ viewModel: CommentCellViewModel, _ commentAction: CommentAction)-> Void)? = nil
    
    //MARK: - View Lifecycle Methods
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    //MARK: - Public Methods
    
    private func showCommentText(_ commentCellVM: CommentCellViewModel) {
        if var commentText = commentCellVM.description {
            
            let attributedText = NSMutableAttributedString(string: commentText)
            let font = AppFonts.SourceSansProRegular.withSize(17)
            let fullRange = NSRange(location: 0, length: commentText.utf16.count)
            // Set default text color to black for all text
            attributedText.addAttributes([.font: font, .foregroundColor: UIColor.black], range: fullRange)

            totalMentions = commentCellVM.mention
            for user in totalMentions {
                // For CommentMentionModel, userId and name are optional
                // Allow mentions even if userId is empty (for display purposes)
                guard let name = user.name, !name.isEmpty else { continue }
                let id = user.userId ?? ""
                
                // The name might already have "@" prefix (e.g., "@Alexa Google") or not (e.g., "Alexa Google")
                // We need to search for the mention in the text, which should have "@" prefix
                let nameWithoutAt = name.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
                guard !nameWithoutAt.isEmpty else { continue }
                
                // Search for "@name" pattern in the text, ensuring it matches the full multi-word mention
                // Use escaped pattern and add lookahead to ensure proper boundaries
                // CRITICAL FIX: Include punctuation characters (comma, period, etc.) in the pattern
                let escapedName = NSRegularExpression.escapedPattern(for: nameWithoutAt)
                // Pattern: @name followed by whitespace, @, punctuation, end of string, or newline
                // Updated to include common punctuation: , . ! ? ; : ) ] } etc.
                // Pattern: @name - match mentions regardless of what follows (like CreatePostCellClass does)
                // CRITICAL FIX: Match the mention name exactly, ensuring @ is not part of a word character before it
                // Allow mentions to be followed by anything (letters, numbers, punctuation, etc.)
                let pattern = "(?<!\\w)@\(escapedName)"
                let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
                regex?.enumerateMatches(in: commentText, options: [], range: fullRange) { match, _, _ in
                    if let matchRange = match?.range {
                        // CRITICAL FIX: Always highlight the mention if regex matches, regardless of what follows
                        // This matches the behavior in CreatePostCellClass.swift and PostListController.swift
                        attributedText.addAttribute(.link, value: "user://\(id)", range: matchRange)
                        // Add color to make mention visually highlighted
                        attributedText.addAttribute(.foregroundColor, value: UIColor.link, range: matchRange)
                    }
                }
            }
            // Add attributes for links
            let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
            detector?.enumerateMatches(in: commentText, options: [], range: NSRange(location: 0, length: commentText.utf16.count)) { (match, _, _) in
                guard let match = match, let url = match.url else { return }
                attributedText.addAttribute(.link, value: url, range: match.range)
            }
            
            commentTextLabel.enabledTypes = [.mention, .url]
            commentTextLabel.textColor = .black
            if commentText.containsEmoji(){
                commentTextLabel.text = "\(commentText)\n"
            }else{
                commentTextLabel.text = commentText
            }
            commentTextLabel.isHidden = true
            commentTextView.isHidden = false
            commentTextView.attributedText = attributedText
            commentTextLabel.numberOfLines = 0
            commentTextLabel.setNeedsLayout()

        }
    }
    
    func setViewData(commentCellVM: CommentCellViewModel) {
        self.commentCellVM = commentCellVM
        self.addGestureAction()
        self.implementedReactionFunctionalityMethod()
        self.userNameLabel.text = UserModel.main.uid == commentCellVM.userID ? (UserModel.main.firstName + " " +  UserModel.main.lastName).capitalizedFirst : (commentCellVM.userName)?.capitalizedFirst
        self.commentContentView.backgroundColor = commentCellVM.description?.isEmpty ?? true ? .clear : AppColors.rgb239_239_239
        if !commentCellVM.isMediaAvailable && commentCellVM.selctedAssetsToLoad.isEmpty{
            mediaStack.isHidden = true
        }else{
            mediaStack.isHidden = false
        }
        self.handleVideoOrImage(data: commentCellVM)
        let totalcount = (commentCellVM.totalReactionCount)
        self.totalReactionCountLabel.text = totalcount == 0 ? "" : "\(commentCellVM.totalReactionCount)"
        self.likeReplyView.isHidden = !self.commentCellVM.isPostingComment
        self.commentPostingView.isHidden = self.commentCellVM.isPostingComment
        if commentCellVM.isCommentUpdated {
            self.commentTimeLabel.text = "Edited \(commentCellVM.updatedCommentTime)"
        }else{
            self.commentTimeLabel.text = commentCellVM.commentTime
        }
        self.commentContentView.alpha = commentCellVM.isHidden ? 0.5 : 1.0
        self.mediaStack.alpha = commentCellVM.isHidden ? 0.5 : 1.0
        self.commentLikeReplyStackView.isHidden = commentCellVM.isHidden ? true : false
        self.reactionsStackView.isHidden = commentCellVM.isHidden ? true : false
        self.commentTimeLabel.alpha = commentCellVM.isHidden ? 0.5 : 1.0
        self.reactionsStackView.isHidden = commentCellVM.totalReactionCount == 0 ? true : false
    
        if commentCellVM.isHidden {
            self.commentTextLabel.isHidden = true
            self.commentTextView.text = "This comment has been hidden."
            self.commentTextLabel.text = "This comment has been hidden."
            self.commentTextLabel.font = AppFonts.SourceSansProRegular.withSize(17)
            self.commentTextLabel.textColor = AppColors.mentionColor
            self.commentTextLabel.font = AppFonts.SourceSansProSemiBold.withSize(17)
            self.mediaViewHeightConstraints.constant = 0.0
            self.reactionsStackView.alpha = 0.5
            self.mediaStack.alpha = 0.5
            self.reactionsStackView.isHidden = true
     
        }else {
            if !commentCellVM.isMediaAvailable && commentCellVM.selctedAssetsToLoad.isEmpty{
                mediaStack.isHidden = true
            }else{
                mediaStack.isHidden = false
            }
            self.reactionsStackView.isHidden = false
            self.totalReactionCountLabel.isHidden = totalcount == 0 ? true : false
            self.totalReactionCountLabel.text = totalcount == 0 ? "" : "\(commentCellVM.totalReactionCount)"
            self.reactionsStackView.alpha = 1
           
            if let commentText = commentCellVM.description {
                
                let commentPost = commentText
                let attributedText = NSMutableAttributedString(string: commentPost)
                let font = AppFonts.SourceSansProRegular.withSize(17)
                let fullRange = NSRange(location: 0, length: commentPost.utf16.count)
                // Set default text color to black for all text
                attributedText.addAttributes([.font: font, .foregroundColor: UIColor.black], range: fullRange)

                let totalMentions = commentCellVM.mention
                for user in totalMentions {
                    // For CommentMentionModel, userId and name are optional
                    // Allow mentions even if userId is empty (for display purposes)
                    guard let name = user.name, !name.isEmpty else { continue }
                    let id = user.userId ?? ""
                    
                    // The name might already have "@" prefix (e.g., "@Alexa Google") or not (e.g., "Alexa Google")
                    // We need to search for the mention in the text, which should have "@" prefix
                    let nameWithoutAt = name.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
                    guard !nameWithoutAt.isEmpty else { continue }
                    
                    // Search for "@name" pattern in the text, ensuring it matches the full multi-word mention
                    // Use escaped pattern and add lookahead to ensure proper boundaries
                    // CRITICAL FIX: Include punctuation characters (comma, period, etc.) in the pattern
                    let escapedName = NSRegularExpression.escapedPattern(for: nameWithoutAt)
                    // Pattern: @name - match mentions regardless of what follows (like CreatePostCellClass does)
                    // CRITICAL FIX: Match the mention name exactly, ensuring @ is not part of a word character before it
                    // Allow mentions to be followed by anything (letters, numbers, punctuation, etc.)
                    let pattern = "(?<!\\w)@\(escapedName)"
                    let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive])
                    regex?.enumerateMatches(in: commentPost, options: [], range: fullRange) { match, _, _ in
                        if let matchRange = match?.range {
                            // CRITICAL FIX: Always highlight the mention if regex matches, regardless of what follows
                            // This matches the behavior in CreatePostCellClass.swift and PostListController.swift
                            attributedText.addAttribute(.link, value: "user://\(id)", range: matchRange)
                            // Add color to make mention visually highlighted
                            attributedText.addAttribute(.foregroundColor, value: UIColor.link, range: matchRange)
                        }
                    }
                }
                // Add attributes for links
                let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
                detector?.enumerateMatches(in: commentPost, options: [], range: NSRange(location: 0, length: commentPost.utf16.count)) { (match, _, _) in
                    guard let match = match, let url = match.url else { return }
                    attributedText.addAttribute(.link, value: url, range: match.range)
                }
                attributedcommentData = attributedText

                commentTextLabel.enabledTypes = [.mention, .url]
                commentTextLabel.textColor = .black
                if commentText.containsEmoji(){
                    commentTextLabel.text = "\(commentText)\n"
                }else{
                    commentTextLabel.text = commentText
                }
                commentTextLabel.numberOfLines = 0
                commentTextLabel.setNeedsLayout()
                
                commentTextView.attributedText = attributedcommentData
            }
            commentContentView.setNeedsLayout()
        }
    }
    
    //MARK: - Private Methods
    
    private func commonInit() {
        Bundle.main.loadNibNamed(identifier, owner: self, options: nil)
        contentView.fixInView(self)
        setInitialData()
        setupReactionButton()
    }
    
    private func setInitialColorAndFonts() {
        userNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
        userNameLabel.textColor = AppColors.rgb35_31_32
        commentTextLabel.font = AppFonts.SourceSansProRegular.withSize(16.0)
        commentTextLabel.textColor = AppColors.rgb35_31_32
        commentTimeLabel.font = AppFonts.SourceSansProRegular.withSize(13.0)
        commentTimeLabel.textColor = AppColors.rgb101_98_98
        replyButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(13.0)
        replyButton.setTitleColor(AppColors.rgb101_98_98, for: .normal)
        totalReactionCountLabel.font = AppFonts.SourceSansProRegular.withSize(12.0)
        totalReactionCountLabel.textColor = AppColors.rgb101_98_98
        commentPostingLabel.font = AppFonts.SourceSansProRegular.withSize(12.0)
        commentPostingLabel.textColor = AppColors.rgb35_31_32
        
        firstReactionImageView.addTapGestureRecognizer(action: {[weak self] in
            guard let self else { return }
            self.allReactionsTapHandler?()
        })
    }
    
    private func setInitialData() {
        
        commentTextLabel.isHidden = true
        commentTextView.isEditable = false
        commentTextView.delegate = self
        commentTextView.dataDetectorTypes = [.link]
        // Configure link text attributes to ensure mentions are displayed in blue
        commentTextView.linkTextAttributes = [.foregroundColor: UIColor.link]

        
        feedbackLabel.font = AppFonts.SourceSansProSemiBold.withSize(14)
        feedbackLabel.textColor = AppColors.rgb35_31_32
        feedbackLabel.isHidden = true
        extraLAbel.isHidden = true
        self.commentPostingLabel.text = "Posting"
        self.commentContentView.roundCorners(15.0)
        self.commentImageView.roundCorners(15.0)
        self.commentImageView.contentMode = .scaleAspectFill
        self.setInitialColorAndFonts()
        
        commentTextLabel.handleMentionTap { [weak self] userHandle in
            printDebug("\(userHandle) tapped")
            guard let self  else { return }
            let mentionData = self.commentCellVM.mention.filter{$0.name?.dropFirst() ?? "" == userHandle}
            if let userID = mentionData.first?.userId {
                guard let rootViewController = appDelegate.topViewController() else {
                    return
                }
                self.pushToUserProfileVC(userID: userID, controller: rootViewController)
            }
        }
        
        commentTextLabel.handleURLTap { linkUrl in
            if let url = URL(string: "\(linkUrl)") {
                if UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: { (success) in
                        if success {
                            printDebug("URL opened successfully")
                        } else {
                            printDebug("Failed to open URL")
                        }
                    })
                } else {
                    printDebug("Cannot open URL: \(url)")
                }
            } else {
                printDebug("Invalid URL")
            }
        }
        
    }
    
    func initiateRectionView(sourceView:UIView?){
//        reactionView.initialize(delegate: self, reactionsArray: reactions,
//                                sourceView: sourceView ?? self,
//                                gestureView: likeButton,
//                                tagOnView: 0,
//                                Height:33.0)

    }
    
    private func openActionSheetForCommentActions() {
        var commentActionArray: [String] = []
        var commentActionEnumArray: [CommentAction] = []
        
        if self.commentCellVM.userID == UserModel.main.uid {
            commentActionArray = [CommentAction.reply.value, CommentAction.edit.value, CommentAction.copy.value, CommentAction.delete.value]
            commentActionEnumArray = [.reply, .edit, .copy, .delete]
            
        }else {
            
            commentActionArray = [CommentAction.reply.value, CommentAction.copy.value, CommentAction.reportcomment.value, self.commentCellVM.isHidden ? CommentAction.unhide.value : CommentAction.hide.value]
            
            commentActionEnumArray = [.reply, .copy, .reportcomment, self.commentCellVM.isHidden ? .unhide : .hide]
        }
        
        UIAlertController.presentActionSheet(title: "", options: commentActionArray, callBack: {[weak self] actionValue in
            guard let `self` = self else { return }
            if let index = actionValue {
                self.didTapOnCommentActions?(self.commentCellVM, commentActionEnumArray[index])
            }
        })
    }
    
    private func addGestureAction() {
        
        userNameLabel.addTapGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            guard let rootViewController = appDelegate.topViewController() else {
                return
            }
            self.pushToUserProfileVC(userID: self.commentCellVM.userID, controller: rootViewController)
        })
        
        if self.commentCellVM.isPostingComment {
            firstStackkForTap.addLongPressGestureRecognizer(action: {[weak self] in
                guard let `self` = self else { return }
                self.openActionSheetForCommentActions()
            })
            
//            commentTextLabel.addLongPressGestureRecognizer(action: {[weak self] in
//                guard let `self` = self else { return }
//                self.openActionSheetForCommentActions()
//            })
        }
        
        commentImageView.addLongPressGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            self.openActionSheetForCommentActions()
        })
        
        commentTextView.addLongPressGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            self.openActionSheetForCommentActions()
        })
        
        videoPlayButton.addLongPressGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            self.openActionSheetForCommentActions()
        })
        
    }
    
    private func handleVideoOrImage(data: CommentCellViewModel) {
        
        if let asset = data.selctedAssetsToLoad.first {
            if asset.mediaType == 2 {
                self.videoPlayButton.isHidden = false
                commentImageView.image = asset.image
            }else {
                self.videoPlayButton.isHidden = true
                commentImageView.image = asset.image
            }
            //            self.commentContentStackView.spacing = 5.0
        }else {
            if data.mediaType.value == ApiKey.video {
                self.videoPlayButton.isHidden = false
                self.videoPlayButton.setImage(UIImage(named:"ic-play-button"), for: .normal)
                self.commentImageView.setImage_kf_loader(imageString: data.mediaThumb , placeHolderImage: nil)
            } else {
                if data.mediaURL.contains(s: "giphy.com"){
                    commentImageView.contentMode = .scaleAspectFill
                    commentImageView.backgroundColor = #colorLiteral(red: 0.9881039262, green: 0.9660089612, blue: 0.9624919295, alpha: 1)
                }else{
                    commentImageView.contentMode = .scaleAspectFill
                    commentImageView.backgroundColor = .clear
                }
                
                self.videoPlayButton.isHidden = false
                self.videoPlayButton.setImage(nil, for: .normal)
                
                self.commentImageView.setImage_kf_loader(imageString: data.mediaURL , placeHolderImage: nil)
            }
        }
        
        let des = data.description ?? ""
        if des.isBlank{
            commentTextLabel.isHidden = true
            CommentPostview.isHidden = true
        }else{
            commentTextLabel.isHidden = true
            CommentPostview.isHidden = false
        }

    }
    
    private func openGifController(url: String){
        var images = [SKPhoto]()
        if let url = URL(string: url){
            let photo = SKPhoto.photoWithImageURL("\(url)")
            photo.shouldCachePhotoURLImage = true
            images.append(photo)
        }
        
        let browser = SKPhotoBrowser(photos: images)
        browser.initializePageIndex(0)
        SKPhotoBrowserOptions.displayBackAndForwardButton = false
        SKPhotoBrowserOptions.displayCounterLabel = true
        SKPhotoBrowserOptions.displayAction = false
        if let tab = AppDelegate.shared.window?.rootViewController as? MainTabBarController{
            tab.present(browser, animated: true, completion: {})
        }
        
    }
    
    func openCustomPhotoBrowser(url: String){
        var imageURLS = [String]()
        imageURLS.append(url)
        let customPhotoBrowser = CustomPhotoBrowserViewController()
        customPhotoBrowser.imageURLs = imageURLS
        customPhotoBrowser.modalPresentationStyle = .fullScreen
        customPhotoBrowser.initialPosition = 0
        if let tab = AppDelegate.shared.window?.rootViewController as? MainTabBarController{
            tab.present(customPhotoBrowser, animated: true, completion: {})
        }
    }
    
    private func openImageController(url: String) {
        var images = [SKPhoto]()

        if let imageURL = URL(string: url) {
            let dispatchGroup = DispatchGroup()
            dispatchGroup.enter()

            // Use URLSession to load image asynchronously
            URLSession.shared.dataTask(with: imageURL) { (data, response, error) in
                defer { dispatchGroup.leave() }

                if let error = error {
                    printDebug("Error loading image: \(error)")
                    return
                }

                if let data = data, let image = UIImage(data: data) {
                    // Create SKPhoto object with the image
                    let fixedImage = image.fixOrientations()
                    let photo = SKPhoto.photoWithImage(fixedImage)
                    photo.shouldCachePhotoURLImage = true

                    images.append(photo)
                }
            }.resume()

            dispatchGroup.notify(queue: .main) {
                let browser = SKPhotoBrowser(photos: images)
                browser.initializePageIndex(0)
                SKPhotoBrowserOptions.displayBackAndForwardButton = false
                SKPhotoBrowserOptions.displayCounterLabel = true
                SKPhotoBrowserOptions.displayAction = false

                if let tab = AppDelegate.shared.window?.rootViewController as? MainTabBarController {
                    tab.present(browser, animated: true, completion: {})
                }
            }
        }
    }

    func getUserName(id:String)->String{
        var name = ""
        for userName in commentCellVM.mention{
            let userid = userName.userId ?? ""
            if id == userid{
                name =  userName.name ?? ""
            }
        }
        return name.replace(string: "@", withString: "")
    }
    
    private func pushToUserProfileVC(userID: String, controller: UIViewController) {
        let userName = getUserName(id: userID)
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = userID
        vc.userName = userName
        vc.isFromChat = true

        //        vc.homePostUpdateDelegate = self
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        vc.updateUserFeedOnList = {  [weak self] (updatedPost) in
            guard let _self = self else { return }
            //            _self.viewModel.postListData!.list[indexPath.row].totalLike = updatedPost.totalLike
            //            _self.viewModel.postListData!.list[indexPath.row].totalThumpsUp = updatedPost.totalThumpsUp
            //            _self.viewModel.postListData!.list[indexPath.row].isLiked = updatedPost.isLiked
            //            cell.postDetail = post
        }
        vc.hidesBottomBarWhenPushed = true
        controller.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    private func implementedLikeUnLikePostLogic() {
        self.totalReactionCountLabel.text = "\(commentCellVM.totalReactionCount)"
        self.reactionsStackView.isHidden = self.commentCellVM.totalReactionCount == 0 ? true : false
        self.firstReactionImageView.isHidden = false
    
        if commentCellVM.isLiked {
            facebookReactionButton.isSelected = true
            if commentCellVM.likeType == "thumpsup"{
                facebookReactionButton.reaction = Reaction.facebook.like
                
            }else if commentCellVM.likeType == "like"{
                facebookReactionButton.reaction = Reaction.facebook.love
                
            }else if commentCellVM.likeType == "haha"{
                facebookReactionButton.reaction = Reaction.facebook.haha
                
            }else if commentCellVM.likeType == "sad"{
                facebookReactionButton.reaction = Reaction.facebook.sad
                
            }else if commentCellVM.likeType == "care"{
                facebookReactionButton.reaction = Reaction.facebook.care
                
            }else if commentCellVM.likeType == "wow"{
                facebookReactionButton.reaction = Reaction.facebook.wow
                
            }else if commentCellVM.likeType == "angry"{
                facebookReactionButton.reaction = Reaction.facebook.angry
            }
        }else{
            facebookReactionButton.isSelected = false
            facebookReactionButton.reaction = Reaction.facebook.like
        }
        
        self.implementedReactionFunctionalityMethod()

   
    }
    
    
    private func implementedReactionFunctionalityMethod() {
        var totalReactionCount: Int = 0
        if let totoalThumpsUp = commentCellVM.model.totalThumpsUp, let totalAngry = commentCellVM.model.totalAngry, let totalCare = commentCellVM.model.totalCare, let totalLike = commentCellVM.model.totalLike, let totalWow = commentCellVM.model.totalWow, let totalSad = commentCellVM.model.totalSad, let totalHaha = commentCellVM.model.totalHaha {
            totalReactionCount = totoalThumpsUp + totalAngry + totalCare + totalLike + totalWow + totalSad + totalHaha
        }
        
        if totalReactionCount > 0 {
            self.implementReactionData()
            self.reactionsStackView.isHidden = false
            self.firstReactionImageView.isHidden = true
            self.secondReactionImageView.isHidden = true
            
            let largestNumbers = self.reactionsList.sorted(by: >).prefix(2)
            self.totalReactionCountLabel.text = "\(totalReactionCount)"
            if commentCellVM.isLiked == true {
                facebookReactionButton.isSelected = true
                if commentCellVM.likeType == "thumpsup"{
                    facebookReactionButton.reaction = Reaction.facebook.like
                    
                }else if commentCellVM.likeType == "like"{
                    facebookReactionButton.reaction = Reaction.facebook.love
                    
                }else if commentCellVM.likeType == "haha"{
                    facebookReactionButton.reaction = Reaction.facebook.haha
                    
                }else if commentCellVM.likeType == "sad"{
                    facebookReactionButton.reaction = Reaction.facebook.sad
                    
                }else if commentCellVM.likeType == "care"{
                    facebookReactionButton.reaction = Reaction.facebook.care
                    
                }else if commentCellVM.likeType == "wow"{
                    facebookReactionButton.reaction = Reaction.facebook.wow
                    
                }else if commentCellVM.likeType == "angry"{
                    facebookReactionButton.reaction = Reaction.facebook.angry
                }
            }else {
                facebookReactionButton.isSelected = false
                facebookReactionButton.reaction = Reaction.facebook.like
            }
            if largestNumbers.count == 1 {
                self.firstReactionImageView.isHidden = false
                self.firstReactionImageView.image = UIImage(named: largestNumbers.first?.imageName ?? "ic_like")
            }else if largestNumbers.count > 1 {
                self.firstReactionImageView.isHidden = false
                self.secondReactionImageView.isHidden = false
                
                self.firstReactionImageView.image = UIImage(named: largestNumbers.first?.imageName ?? "ic_like")
                self.secondReactionImageView.image = UIImage(named: largestNumbers.last?.imageName ?? "ic_like")
            }
        }else {
            self.reactionsStackView.isHidden = true
            facebookReactionButton.isSelected = false
            facebookReactionButton.reaction = Reaction.facebook.like
        }
    }
    
    private func implementReactionData() {
        
        self.reactionsList.removeAll()
        
        if commentCellVM.model.totalThumpsUp ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "thumpsup", reactionCout: commentCellVM.model.totalThumpsUp ?? 0))
        }
        
        if commentCellVM.model.totalHaha ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "haha", reactionCout: commentCellVM.model.totalHaha ?? 0))
        }
        
        if commentCellVM.model.totalLike ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "like", reactionCout: commentCellVM.model.totalLike ?? 0))
        }
        
        if commentCellVM.model.totalSad ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "sad", reactionCout: commentCellVM.model.totalSad ?? 0))
        }
        
        if commentCellVM.model.totalCare ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "care", reactionCout: commentCellVM.model.totalCare ?? 0))
        }
        
        if commentCellVM.model.totalWow ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "wow", reactionCout: commentCellVM.model.totalWow ?? 0))
        }
        
        if commentCellVM.model.totalAngry ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "angry", reactionCout: commentCellVM.model.totalAngry ?? 0))
        }
    }
}

//MARK: - IBActions Extension

extension CommentDisplayView {
    
    //@IBAction func didTapOnLikeButton(_ sender: UIButton) {
    func likeButtonTapAction() {
        
        var likeType: String = ""
        if self.commentCellVM.isLiked == false {
            likeType = "thumpsup"
            self.commentCellVM.likeType = "thumpsup"
            self.commentCellVM.isLiked = true
        }else {
            likeType = self.commentCellVM.likeType ?? ""
            self.commentCellVM.isLiked = false
        }
        
        if commentCellVM.isLiked == true {
            self.commentCellVM.model.totalThumpsUp! +=  1
        }else {
            switch ReactionType(rawValue: likeType) {
            case .thumpsup:
                self.commentCellVM.model.totalThumpsUp! -=  1
            case .haha:
                self.commentCellVM.model.totalHaha! -=  1
            case .like:
                self.commentCellVM.model.totalLike! -=  1
            case .sad:
                self.commentCellVM.model.totalSad! -=  1
            case .care:
                self.commentCellVM.model.totalCare! -=  1
            case .wow:
                self.commentCellVM.model.totalWow! -=  1
            case .angry:
                self.commentCellVM.model.totalAngry! -=  1
            case .none:
                break
            }
        }
        
        self.implementedReactionFunctionalityMethod()
        
        self.workItemReference?.cancel()
        let commentLikeItem = DispatchWorkItem {
            self.commentDetailsVMObj.likeComment(commentId: self.commentCellVM.id, value: self.commentCellVM.isLiked, type: likeType)
        }
        
        self.workItemReference = commentLikeItem
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(1), execute: commentLikeItem)
    }
    
    @IBAction func didTapOnReplyButton(_ sender: UIButton) {
        didTapOnReplyComment?(commentCellVM, sender.tag)
    }
    
    @IBAction func didTapOnPlayVideoButton(_ sender: UIButton) {
        if commentCellVM.mediaType.value == ApiKey.video{
            playLoadVideo?(commentCellVM.mediaURL)
        }else{
            openCustomPhotoBrowser(url: commentCellVM.mediaURL)
        }
    }
}

//MARK: - FacebookLikeReactionDelegate

extension CommentDisplayView: FacebookLikeReactionDelegate {
   
    func selectedReaction(reaction: Reactionss, index: Int) {
        
        if self.commentCellVM.isLiked == true {
            
            switch ReactionType(rawValue: self.commentCellVM.likeType ?? "") {
            case .thumpsup:
                if self.commentCellVM.model.totalThumpsUp! != 0 {
                    self.commentCellVM.model.totalThumpsUp! -= 1
                }
            case .haha:
                if self.commentCellVM.model.totalHaha! != 0 {
                    self.commentCellVM.model.totalHaha! -= 1
                }
            case .like:
                if self.commentCellVM.model.totalLike! != 0 {
                    self.commentCellVM.model.totalLike! -= 1
                }
            case .sad:
                if self.commentCellVM.model.totalSad! != 0 {
                    self.commentCellVM.model.totalSad! -= 1
                }
            case .care:
                if self.commentCellVM.model.totalCare! != 0 {
                    self.commentCellVM.model.totalCare! -= 1
                }
            case .wow:
                if self.commentCellVM.model.totalWow! != 0 {
                    self.commentCellVM.model.totalWow! -= 1
                }
            case .angry:
                if self.commentCellVM.model.totalAngry! != 0 {
                    self.commentCellVM.model.totalAngry! -= 1
                }
            case .none:
                break
            }
        }
        
        self.commentCellVM.likeType = reaction.imageName
        self.commentCellVM.isLiked = true
        
        switch ReactionType(rawValue: reaction.title) {
            
        case .thumpsup:
            self.commentCellVM.model.totalThumpsUp! += 1
        case .haha:
            self.commentCellVM.model.totalHaha! += 1
        case .like:
            self.commentCellVM.model.totalLike! += 1
        case .sad:
            self.commentCellVM.model.totalSad! += 1
        case .care:
            self.commentCellVM.model.totalCare! += 1
        case .wow:
            self.commentCellVM.model.totalWow! += 1
        case .angry:
            self.commentCellVM.model.totalAngry! += 1
        case .none:
            break
        }
        
        self.implementedReactionFunctionalityMethod()
        
        self.commentDetailsVMObj.likeComment(commentId: self.commentCellVM.id, value: true, type: reaction.title ?? "like")
    }
}

extension CommentDisplayView {
   
    func selectedReaction(reaction: String) {

        if self.commentCellVM.isLiked == true {
            
            switch ReactionType(rawValue: self.commentCellVM.likeType ?? "") {
            case .thumpsup:
                if self.commentCellVM.model.totalThumpsUp! != 0 {
                    self.commentCellVM.model.totalThumpsUp! -= 1
                }
            case .haha:
                if self.commentCellVM.model.totalHaha! != 0 {
                    self.commentCellVM.model.totalHaha! -= 1
                }
            case .like:
                if self.commentCellVM.model.totalLike! != 0 {
                    self.commentCellVM.model.totalLike! -= 1
                }
            case .sad:
                if self.commentCellVM.model.totalSad! != 0 {
                    self.commentCellVM.model.totalSad! -= 1
                }
            case .care:
                if self.commentCellVM.model.totalCare! != 0 {
                    self.commentCellVM.model.totalCare! -= 1
                }
            case .wow:
                if self.commentCellVM.model.totalWow! != 0 {
                    self.commentCellVM.model.totalWow! -= 1
                }
            case .angry:
                if self.commentCellVM.model.totalAngry! != 0 {
                    self.commentCellVM.model.totalAngry! -= 1
                }
            case .none:
                break
            }
        }
        
        self.commentCellVM.likeType = reaction
        self.commentCellVM.isLiked = true
        
        switch ReactionType(rawValue: reaction) {
            
        case .thumpsup:
            self.commentCellVM.model.totalThumpsUp! += 1
        case .haha:
            self.commentCellVM.model.totalHaha! += 1
        case .like:
            self.commentCellVM.model.totalLike! += 1
        case .sad:
            self.commentCellVM.model.totalSad! += 1
        case .care:
            self.commentCellVM.model.totalCare! += 1
        case .wow:
            self.commentCellVM.model.totalWow! += 1
        case .angry:
            self.commentCellVM.model.totalAngry! += 1
        case .none:
            break
        }
        
        self.implementedReactionFunctionalityMethod()
        
        self.commentDetailsVMObj.likeComment(commentId: self.commentCellVM.id, value: true, type: reaction)
    }
}


extension CommentDisplayView {
    func apply(string: NSMutableAttributedString, word: String) -> NSMutableAttributedString {
        let range = (string.string as NSString).range(of: word)
        return apply(string: string, word: word, range: range, last: range)
    }
    
    func apply(string: NSMutableAttributedString, word: String, range: NSRange, last: NSRange) -> NSMutableAttributedString {
        let paragraphStyle1 = NSMutableParagraphStyle()
        paragraphStyle1.alignment = .center
        paragraphStyle1.lineSpacing = 6.0
        let attributes: [NSAttributedString.Key: Any] = [
            .font: AppFonts.SourceSansProRegular.withSize(17),
            .foregroundColor: AppColors.red
        ]
        if range.location != NSNotFound {
            string.addAttributes(attributes, range: range)
            let start = last.location + last.length
            let end = string.string.count - start
            let stringRange = NSRange(location: start, length: end)
            let newRange = (string.string as NSString).range(of: word, options: [], range: stringRange)
        }
        return string
    }
}


extension CommentDisplayView {
    private func setupReactionButton() {
        
        facebookReactionButton.reactionSelector = ReactionSelector()
        facebookReactionButton.isforCommentDetails = true
        facebookReactionButton.config = ReactionButtonConfig {
            $0.iconMarging = 8
            $0.spacing = 4
            $0.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
            $0.neutralTintColor = AppColors.rgb101_98_98
            $0.alignment = .commentCenter
        }
        facebookReactionButton.reactionSelector?.feedbackDelegate = self
        facebookReactionButton.reactionSelector?.addTarget(self, action: #selector(reactionDidChanged), for: .touchUpInside)
        
    }
    
    @objc func reactionDidChanged(_ sender: AnyObject) {
        let name = facebookReactionButton.reactionSelector?.selectedReaction?.id ?? ""
        selectedReaction(reaction: name)
    }
}

extension CommentDisplayView: ReactionFeedbackDelegate {
    func reactionFeedbackDidChanged(_ feedback: ReactionFeedback?) {
        feedbackLabel.isHidden = feedback == nil
        extraLAbel.isHidden = feedback == nil
        if feedback == nil{
            likeViewHeight.constant = 18
        }else{
            likeViewHeight.constant = 25
        }
        if commentCellVM.commentLavel == .first{
            feedbackLeadingConstraint.constant = -43
            extraLabelLeading.constant = 0
            
        }else if commentCellVM.commentLavel == .second{
            feedbackLabel.textAlignment = .left
            feedbackLeadingConstraint.constant = 25
            extraLabelLeading.constant = 0
       
        }else{
            feedbackLabel.textAlignment = .left
            feedbackLeadingConstraint.constant = 0
            extraLabelLeading.constant = -20
        }
        feedbackLabel.text = feedback?.localizedString
      
    }
}


extension CommentDisplayView:UITextViewDelegate{
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange) -> Bool {
            if URL.scheme == "user" {
                // Handle user tap
                let userId = URL.host
                printDebug("User tapped with id: \(String(describing: userId))")
                // Perform actions based on userId
                
                if let userID = userId {
                    guard let rootViewController = appDelegate.topViewController() else {
                        return true
                    }
                    self.pushToUserProfileVC(userID: userID, controller: rootViewController)
                }
                return false
            } else {
                // Handle URL tap
                printDebug("Link tapped: \(URL.absoluteString)")
                return true
            }
        }
}
