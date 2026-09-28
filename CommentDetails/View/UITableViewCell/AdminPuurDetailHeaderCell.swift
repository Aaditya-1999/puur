//
//  AdminPuurDetailHeaderCell.swift
//  Puur
//
//  Created by Admin on 01/06/23.
//

import UIKit
import Mentions
import SKPhotoBrowser


class AdminPuurDetailHeaderCell: UITableViewCell {
    
    //MARK:- IBOutlets
    //userPostTextLabel
    
    @IBOutlet private weak var userPostTextLabel: ActiveLabel!
    @IBOutlet weak var attachmentCollView: UICollectionView!
    @IBOutlet private weak var commentButton: UIButton!
    @IBOutlet private weak var commentImpressionLabel: UILabel!
    @IBOutlet private weak var pageControl: FlexiblePageControl!
    @IBOutlet private weak var attachmentCollectionViewHeight: NSLayoutConstraint!
    @IBOutlet private weak var reactionImpressionView: UIView!
    @IBOutlet private weak var firstReactionImageView: UIImageView!
    @IBOutlet private weak var secondReactionImageView: UIImageView!
    @IBOutlet private weak var reactionsStackView: UIStackView!
    @IBOutlet private weak var currentReactionImageView: UIImageView!
    @IBOutlet private weak var shareButton: UIButton!
    @IBOutlet private weak var descriptionLAbel: UIView!
    @IBOutlet private weak var attachmentView: UIView!
    @IBOutlet private weak var mediaStack: UIStackView!
    @IBOutlet private weak var adminDesc: UILabel!
    
    @IBOutlet weak var facebookReactionButton: ReactionButton!
    @IBOutlet weak var feedbackLabel: UILabel! {
        didSet {
            feedbackLabel.isHidden = true
        }
    }
    @IBAction func facebookButtonReactionTouchedUpAction(_ sender: AnyObject) {
        if facebookReactionButton.isSelected == false {
            facebookReactionButton.reaction   = Reaction.facebook.like
            
        }
       // likeButtonTapAction(reaction: facebookReactionButton.reaction.id)
        likeButtonTapAction()
    }
    
    
    
    //MARK:- Public Variables
    
    var didTapOnWriteComment: ((_ model: PostListModel)-> Void)? = nil
    var didTapOnShareComment: (()-> Void)? = nil
    var didTapOnLikeComment: ((_ model: PostListModel)-> Void)? = nil
    static var identifier: String = {
        return String(describing: CommentDetailsHeaderCell.self)
    }()
    var tapOnVideoPost: ((_ videoUrl:String)-> Void)?
    var allReactionsTapHandler: (() -> Void)?
    var isAdminPosts = false
    
    //MARK:- Private Variables
    
    
    
    private var postDetailModel: PostListModel!
    private lazy var commentDetailsVMObj: PuurCommentDetailsViewModel = {
        return PuurCommentDetailsViewModel()
    }()
    private var workItemReference: DispatchWorkItem? = nil
    private var reactionsList: [ReactionList] = []
    private var totalReactionCount: Int = 0
    
    
    
    
    
    //MARK:- View LifeCycle Methods
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        setIntialSetup()
        configurePageControl()
        configureCollectionView()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        pageControl.setCurrentPage(at: 0)
    }
    
    //MARK:- Private Methods
    
    private func setIntialSetup() {
        feedbackLabel.font = AppFonts.SourceSansProSemiBold.withSize(14)
        feedbackLabel.textColor = AppColors.rgb35_31_32
        feedbackLabel.isHidden = true
        
        descriptionLAbel.isHidden = true
        attachmentView.isHidden = true
        mediaStack.isHidden = true
        userPostTextLabel.font = AppFonts.PlayfairDisplay_Regular.withSize(23.0)
        adminDesc.font = AppFonts.SourceSansProRegular.withSize(16)
        userPostTextLabel.textColor = AppColors.rgb35_31_32
    
        commentButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
        commentButton.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        
        commentButton.setImage(UIImage(named: "comment")?.withRenderingMode(.alwaysOriginal),
                               for: .normal)
        shareButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
        
        
        commentImpressionLabel.font = AppFonts.SourceSansProSemiBold.withSize(15.0)
        commentImpressionLabel.textColor = AppColors.rgb35_31_32
        
        
        userPostTextLabel.handleMentionTap { [weak self] userHandle in
            printDebug("\(userHandle) tapped")
            guard let self  else { return }
            let mentionData = self.postDetailModel.mention.filter{$0.name.dropFirst() ==  userHandle}
            if let userID = mentionData.first?.userId {
                guard let rootViewController = appDelegate.topViewController() else {
                    return
                }
                self.pushToUserProfileVC(userID: userID, controller: rootViewController)
            }
        }
        
        userPostTextLabel.handleURLTap { linkUrl in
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
        
        
        setupReactionButton()
        reactionsStackView.addTapGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            self.allReactionsTapHandler?()
        })
        
    }
    
    private func setupReactionButton() {
        facebookReactionButton.reactionSelector = ReactionSelector()
        facebookReactionButton.config = ReactionButtonConfig {
            $0.iconMarging = 8
            $0.spacing = 4
            $0.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
            $0.neutralTintColor = AppColors.pureBlack
            $0.alignment = .center
        }
        facebookReactionButton.reactionSelector?.feedbackDelegate = self
        facebookReactionButton.reactionSelector?.addTarget(self, action: #selector(reactionDidChanged), for: .touchUpInside)
        
    }
    
    @objc func reactionDidChanged(_ sender: AnyObject) {
        printDebug(facebookReactionButton.reactionSelector?.selectedReaction)
        let name = facebookReactionButton.reactionSelector?.selectedReaction?.id ?? ""
        selectedReaction(reaction: name)
    }
    
    private func configureCollectionView() {
        attachmentCollView.registerCell(with: PostImageVideoCollectionViewCell.self)
        attachmentCollView.delegate = self
        attachmentCollView.dataSource = self
        attachmentCollView.backgroundColor = .white
    }
    
    private func configurePageControl() {
        let config = FlexiblePageControl.Config(
            displayCount: 7,
            dotSize: 6,
            dotSpace: 4,
            smallDotSizeRatio: 0.5,
            mediumDotSizeRatio: 0.7
        )
        pageControl.hidesForSinglePage = true
        pageControl.pageIndicatorTintColor = .lightGray
        pageControl.currentPageIndicatorTintColor = AppColors.black
        pageControl.setConfig(config)
        pageControl.setCurrentPage(at: 0)
    }
    
    private func pushToUserProfileVC(userID: String, controller: UIViewController) {
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = userID
        //        vc.homePostUpdateDelegate = self
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        vc.updateUserFeedOnList = {  [weak self] (updatedPost) in
            guard let _self = self else { return }
        }
        vc.hidesBottomBarWhenPushed = true
        controller.navigationController?.pushViewController(vc, animated: true)
    }
    
    private func implementReactionData() {
        reactionsList.removeAll()
        
        if postDetailModel.totalThumpsUp ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "thumpsup", reactionCout: postDetailModel.totalThumpsUp ?? 0))
        }
        
        if postDetailModel.totalHaha ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "haha", reactionCout: postDetailModel.totalHaha ?? 0))
        }
        
        if postDetailModel.totalLike ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "like", reactionCout: postDetailModel.totalLike ?? 0))
        }
        
        if postDetailModel.totalSad ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "sad", reactionCout: postDetailModel.totalSad ?? 0))
        }
        
        if postDetailModel.totalCare ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "care", reactionCout: postDetailModel.totalCare ?? 0))
        }
        
        if postDetailModel.totalWow ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "wow", reactionCout: postDetailModel.totalWow ?? 0))
        }
        
        if postDetailModel.totalAngry ?? 0 > 0 {
            reactionsList.append(ReactionList(imageName: "angry", reactionCout: postDetailModel.totalAngry ?? 0))
        }
        
    }
    
    //MARK:- Public Methods
    
    func setCellDataFirst(model: PostListModel?) {
        if let listModel = model {
            self.postDetailModel = listModel
            let title = listModel.title ?? ""
            var textPost = listModel.description ?? title
            if textPost.isBlank{
                textPost = title
            }
            let mediaPostt = listModel.media
            
            if textPost.isEmpty && !mediaPostt.isEmpty{
                userPostTextLabel.isHidden = true
                descriptionLAbel.isHidden = true
                attachmentView.isHidden = false
            }else if !textPost.isEmpty && mediaPostt.isEmpty {
                descriptionLAbel.isHidden = false
                userPostTextLabel.isHidden = false
                attachmentView.isHidden = true
            }else{
                userPostTextLabel.isHidden = false
                attachmentView.isHidden = false
                descriptionLAbel.isHidden = false
            }
            self.mediaStack.isHidden = false
            let screenRect = UIScreen.main.bounds
            let screenWidth = screenRect.size.width
            attachmentCollView.reloadData()
            if postDetailModel.isAdminPuurPost ?? false{
               // attachmentCollectionViewHeight.constant = listModel.media.isEmpty ? 0 : (screenWidth - 70)
            }else{
               // attachmentCollectionViewHeight.constant = listModel.media.isEmpty ? 0 : screenWidth
            }
            attachmentCollView.layoutIfNeeded()
            attachmentCollView.reloadData()
        }
    }
    
    func setCellData(model: PostListModel?) {
        printDebug("line 287== \(model?.likeType ?? "")")
        if let listModel = model {
            self.postDetailModel = listModel
            self.implementedLikeUnLikePostLogic()
            self.implementReactionData()
            userPostTextLabel.enabledTypes = [.mention, .url]
            userPostTextLabel.textColor = .black
            userPostTextLabel.numberOfLines = 0
            let description = listModel.description ?? ""
            let titlev = listModel.title ?? " "
            if titlev.isBlank{
                userPostTextLabel.isHidden = true
            }else{
                userPostTextLabel.isHidden = false
            }
            if listModel.isAdminPost ?? false || listModel.isAdminPuurPost ?? false{
                //"\(titlev)\n\n\(description)\n"
                userPostTextLabel.text = "\(titlev)"
                adminDesc.text = "\(description)\n"
            }else{
               // userPostTextLabel.text = "\n\(description)\n"
                userPostTextLabel.text = "\(titlev)"
                adminDesc.text = "\(description)\n"
                
            }

            pageControl.setCurrentPage(at: listModel.lastIndex ?? 0)
            pageControl.numberOfPages = listModel.media.count
            implementedReactionFunctionalityMethod()
            let screenRect = UIScreen.main.bounds
            let screenWidth = screenRect.size.width
            attachmentCollView.reloadData()
            if postDetailModel.isAdminPuurPost ?? false{
                //let aspectRatio = (width: 16.0, height: 9.0)
                //let width = calculateWidth(forHeight: screenWidth, aspectRatio: aspectRatio)
                
               // attachmentCollectionViewHeight.constant = listModel.media.isEmpty ? 0 : width//(screenWidth - 70)
            }else{
                //attachmentCollectionViewHeight.constant = listModel.media.isEmpty ? 0 : screenWidth
            }
            attachmentCollView.layoutIfNeeded()
            attachmentCollView.reloadData()
        }
        
        func calculateWidth(forHeight height: Double, aspectRatio: (width: Double, height: Double)) -> Double {
            return (aspectRatio.width / aspectRatio.height) * height
        }
        
    }
    
    private func implementedReactionFunctionalityMethod() {
        setupYouOther()
    }
    
    func implementedLikeUnLikePostLogic() {
        printDebug("line 393\(postDetailModel.likeType)")
        if postDetailModel.isLiked ?? false{
            facebookReactionButton.isSelected = true
            if postDetailModel.likeType == "thumpsup"{
                facebookReactionButton.reaction = Reaction.facebook.like
                
            }else if postDetailModel.likeType == "like"{
                facebookReactionButton.reaction = Reaction.facebook.love
                
            }else if postDetailModel.likeType == "haha"{
                facebookReactionButton.reaction = Reaction.facebook.haha
                
            }else if postDetailModel.likeType == "sad"{
                facebookReactionButton.reaction = Reaction.facebook.sad
                
            }else if postDetailModel.likeType == "care"{
                facebookReactionButton.reaction = Reaction.facebook.care
                
            }else if postDetailModel.likeType == "wow"{
                facebookReactionButton.reaction = Reaction.facebook.wow
                
            }else if postDetailModel.likeType == "angry"{
                facebookReactionButton.reaction = Reaction.facebook.angry
            }
        }else{
            facebookReactionButton.isSelected = false
            facebookReactionButton.reaction = Reaction.facebook.like
        }
        
    }
}

//MARK:- IBActions Extension

extension AdminPuurDetailHeaderCell {
    
    func likeButtonTapAction() {
        printDebug("line 429\(postDetailModel.likeType)")
        defer {
                self.didTapOnLikeComment?(self.postDetailModel)
        }
        
        var likeType: String = ""
        if self.postDetailModel.isLiked == false {
            likeType = "thumpsup"
            self.postDetailModel.likeType = "thumpsup"
            postDetailModel.isLiked = true
            postDetailModel.totalReaction! += 1
        }else {
            likeType = self.postDetailModel.likeType
            postDetailModel.isLiked = false
            postDetailModel.totalReaction! -= 1
        }
        
        if postDetailModel.isLiked == true {
            self.postDetailModel.totalThumpsUp! +=  1
        }else {
            switch ReactionType(rawValue: likeType) {
            case .thumpsup:
                self.postDetailModel.totalThumpsUp! -=  1
            case .haha:
                self.postDetailModel.totalHaha! -=  1
            case .like:
                self.postDetailModel.totalLike! -=  1
            case .sad:
                self.postDetailModel.totalSad! -=  1
            case .care:
                self.postDetailModel.totalCare! -=  1
            case .wow:
                self.postDetailModel.totalWow! -=  1
            case .angry:
                self.postDetailModel.totalAngry! -=  1
            case .none:
                break
            }
        }
        
        self.workItemReference?.cancel()
        let commentLikeItem = DispatchWorkItem {
            self.commentDetailsVMObj.likePost(postId: self.postDetailModel._id ?? "", value: self.postDetailModel.isLiked ?? false, type: likeType)
        }
        
        self.workItemReference = commentLikeItem
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(1), execute: commentLikeItem)
    }
    
    @IBAction func didTapOnCommentButton(_ sender: UIButton) {
        didTapOnWriteComment?(postDetailModel)
    }
    @IBAction func tapOnShareButton(_ sender: UIButton) {
        didTapOnShareComment?()
    }
    
}


extension AdminPuurDetailHeaderCell {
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


extension AdminPuurDetailHeaderCell : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return postDetailModel.media.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(with: PostImageVideoCollectionViewCell.self, for: indexPath)
        cell.viewWidth = collectionView.bounds.width
        cell.isAdminPosts = isAdminPosts
        if postDetailModel.isAdminPost ?? false && (postDetailModel.isAdminPuurPost ?? false) {
            cell.populateCellForAdmin(media: postDetailModel.media[indexPath.item],isAdminPost:self.postDetailModel.isAdminPost ?? false)
        }else{
            cell.populateCell(media: postDetailModel.media[indexPath.item],isAdminPost:self.postDetailModel.isAdminPost ?? false)
        }
        cell.playvideo = {[weak self] in
            guard let _self = self else { return }
            if let handler = _self.tapOnVideoPost{
                let hsl = _self.postDetailModel.media[indexPath.item].hls ?? ""
                if hsl.isEmpty{
                    let data = _self.postDetailModel.media[indexPath.item].url
                    handler(data ?? "")
                }else{
                    handler(hsl)
                }
            }
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if postDetailModel.media[indexPath.item].mediaType == "image"{
            openCustomPhotoBrowser(currentIndex: indexPath.item)
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: attachmentCollView.bounds.size.width, height: attachmentCollView.bounds.size.width)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        pageControl.setProgress(contentOffsetX: scrollView.contentOffset.x, pageWidth: scrollView.bounds.width)
        postDetailModel.lastIndex = pageControl.currentPage
    }
    
    func openCustomPhotoBrowser(currentIndex:Int){
        var imageURLS = [String]()
        for media in postDetailModel.media{
            if media.mediaType == ApiKey.image{
                if let url = media.url{
                    imageURLS.append(url)
                }
            }}
        let customPhotoBrowser = CustomPhotoBrowserViewController()
        customPhotoBrowser.imageURLs = imageURLS
        customPhotoBrowser.modalPresentationStyle = .fullScreen
        customPhotoBrowser.initialPosition = currentIndex
        if let tab = AppDelegate.shared.window?.rootViewController as? MainTabBarController{
            tab.present(customPhotoBrowser, animated: true, completion: {})
        }
    }
    
    func openGifController(currentIndex:Int){
        var images = [SKPhoto]()
        for media in postDetailModel.media{
            if media.mediaType == ApiKey.image{
                if let url = URL(string: media.url ?? ""){
                    let photo = SKPhoto.photoWithImageURL("\(url)")
                    photo.shouldCachePhotoURLImage = true
                    images.append(photo)
                }
            }}
        let browser = SKPhotoBrowser(photos: images)
        browser.initializePageIndex(0)
        SKPhotoBrowserOptions.displayBackAndForwardButton = false
        SKPhotoBrowserOptions.displayCounterLabel = true
        SKPhotoBrowserOptions.displayAction = false
        if let tab = AppDelegate.shared.window?.rootViewController as? MainTabBarController{
            tab.present(browser, animated: true, completion: {})
        }
        
    }
    
    func openImageController(currentIndex: Int) {
        var images = [SKPhoto]()

        let dispatchGroup = DispatchGroup()

        for media in postDetailModel.media {
            if media.mediaType == ApiKey.image, let urlString = media.url, let url = URL(string: urlString) {
                dispatchGroup.enter()

                // Use URLSession to load image asynchronously
                URLSession.shared.dataTask(with: url) { (data, response, error) in
                    defer { dispatchGroup.leave() }

                    if let error = error {
                        printDebug("Error loading image: \(error)")
                        return
                    }

                    if let data = data, let image = UIImage(data: data) {
                        // Fix the orientation of the image
                        let fixedImage = image.fixOrientations()

                        // Create SKPhoto object with the fixed image
                        let photo = SKPhoto.photoWithImage(fixedImage)
                        photo.shouldCachePhotoURLImage = true

                        DispatchQueue.main.async {
                            images.append(photo)
                        }
                    }
                }.resume()
            }
        }

        dispatchGroup.notify(queue: .main) {
            let browser = SKPhotoBrowser(photos: images)
            browser.initializePageIndex(currentIndex)
            SKPhotoBrowserOptions.displayBackAndForwardButton = false
            SKPhotoBrowserOptions.displayCounterLabel = true
            SKPhotoBrowserOptions.displayAction = false

            if let tab = AppDelegate.shared.window?.rootViewController as? MainTabBarController {
                tab.present(browser, animated: true, completion: {})
            }
        }
    }
}


//MARK: - FacebookLikeReactionDelegate
extension AdminPuurDetailHeaderCell {
    func selectedReaction(reaction: String) {
        printDebug("578====-->>\(reaction)")
        let totalEmotion = self.postDetailModel.totalReaction ?? 0
        guard let data = self.postDetailModel else{return}
        var like = false
        if data.isLiked ?? false {
            if data.likeType == reaction{
                like = false
                self.postDetailModel.isLiked = false
                self.postDetailModel.totalReaction  = totalEmotion == 0 ? 0 : (totalEmotion - 1)
                self.increaseDescreEmotions(emotionName: reaction, count: -1)
            }else{
                like = true
                self.postDetailModel.isLiked = true
            }
        }else{
            like = true
            self.postDetailModel.isLiked = true
            self.postDetailModel.totalReaction  = totalEmotion + 1
            self.increaseDescreEmotions(emotionName: reaction, count: 1)
        }
        
        postDetailModel.likeType = reaction
        self.workItemReference?.cancel()
        let commentLikeItem = DispatchWorkItem {
            self.commentDetailsVMObj.likePost(postId: self.postDetailModel._id ?? "", value: like, type: reaction)
            self.didTapOnLikeComment?(self.postDetailModel)
        }
        self.workItemReference = commentLikeItem
        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(1), execute: commentLikeItem)
        
    }
    
    func increaseDescreEmotions(emotionName:String,count:Int)  {
        if emotionName == "thumpsup"{
            postDetailModel?.totalThumpsUp! += (count)
        } else if emotionName == "haha"{
            postDetailModel?.totalHaha! += (count)
        }else if emotionName == "like"{
            postDetailModel?.totalLike! += (count)
        }else if emotionName == "sad"{
            postDetailModel?.totalLike!  += (count)
        }else if emotionName == "care"{
            postDetailModel?.totalCare! += (count)
        }else if emotionName == "wow"{
            postDetailModel?.totalWow! += (count)
        }else if emotionName == "angry"{
            postDetailModel?.totalAngry! += (count)
        }
    }
    
    func setupYouOther(){
        if postDetailModel.totalReaction ?? 0 > 1{
            reactionsStackView.isHidden = false
            currentReactionImageView.isHidden = true
        }
        
        if postDetailModel.totalReaction == 0{
            commentImpressionLabel.text = ""
        } else if postDetailModel.totalReaction == 1{
            if postDetailModel.isLiked ?? false{
                commentImpressionLabel.text = "You"
            }else{
                commentImpressionLabel.text = ""
            }
        }else if postDetailModel.totalReaction == 2{
            if postDetailModel.isLiked ?? false{
                commentImpressionLabel.text = "You and 1 other"
            }else{
                commentImpressionLabel.text = "2 others"
            }
        }else if postDetailModel.totalReaction ?? 0 > 2 && postDetailModel.isLiked ?? false{
            commentImpressionLabel.text = "You and \((postDetailModel.totalReaction ?? 0) - 1) others"
        } else if postDetailModel.totalReaction ?? 0 >= 3 {
            let otherText = ((postDetailModel.totalReaction ?? 0)) == 1 ? "other" : "others"
            commentImpressionLabel.text = "\((postDetailModel.totalReaction ?? 0)) \(otherText)"
        }else{
            commentImpressionLabel.text = ""
        }
        
        
        if !postDetailModel.lastLikeDetails.isEmpty {
            if postDetailModel.lastLikeDetails.count == 1 && postDetailModel.isLiked ?? false {
                if postDetailModel.likeType == postDetailModel.lastLikeDetails[0].Id {
                    firstReactionImageView.image = UIImage(named: postDetailModel.likeType ) ?? AppImages.likeReaction
                    self.firstReactionImageView.isHidden = false
                    self.secondReactionImageView.isHidden = true
                    
                }else{
                    firstReactionImageView.image = UIImage(named: postDetailModel.likeType ) ?? AppImages.likeReaction
                    secondReactionImageView.image = UIImage(named: postDetailModel.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                    self.firstReactionImageView.isHidden = false
                    self.secondReactionImageView.isHidden = false
                    
                }
                return
            }else if postDetailModel.lastLikeDetails.count == 1 && !(postDetailModel.isLiked ?? false) {
                firstReactionImageView.image = UIImage(named: postDetailModel.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                secondReactionImageView.image = nil
                self.firstReactionImageView.isHidden = false
                self.secondReactionImageView.isHidden = true
                
            }else if postDetailModel.lastLikeDetails.count >= 2 && postDetailModel.isLiked ?? false {
                if postDetailModel.likeType == postDetailModel.lastLikeDetails[0].Id {
                    firstReactionImageView.image = UIImage(named: postDetailModel.likeType ) ?? AppImages.likeReaction
                    self.firstReactionImageView.isHidden = false
                    self.secondReactionImageView.isHidden = true
                    
                }else{
                    firstReactionImageView.image = UIImage(named: postDetailModel.likeType ) ?? AppImages.likeReaction
                    secondReactionImageView.image =  UIImage(named: postDetailModel.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                    
                    self.firstReactionImageView.isHidden = false
                    self.secondReactionImageView.isHidden = false
                    
                }
            }else{
                firstReactionImageView.image = UIImage(named: postDetailModel.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                secondReactionImageView.image =  UIImage(named: postDetailModel.lastLikeDetails[1].Id ?? "") ?? AppImages.likeReaction
                self.firstReactionImageView.isHidden = false
                self.secondReactionImageView.isHidden = false
                
            }
        }else{
            if postDetailModel.lastLikeDetails.count == 0 && postDetailModel.isLiked ?? false {
                firstReactionImageView.image = UIImage(named: postDetailModel.likeType ) ?? AppImages.likeReaction
                self.firstReactionImageView.isHidden = false
                self.secondReactionImageView.isHidden = true
                secondReactionImageView.image = nil
            }else{
                firstReactionImageView.image = nil
                secondReactionImageView.image = nil
                self.firstReactionImageView.isHidden = true
                self.secondReactionImageView.isHidden = true
            }
        }
    }
}

extension AdminPuurDetailHeaderCell: ReactionFeedbackDelegate {
    func reactionFeedbackDidChanged(_ feedback: ReactionFeedback?) {
        feedbackLabel.isHidden = feedback == nil
        feedbackLabel.text = feedback?.localizedString
    }
}


