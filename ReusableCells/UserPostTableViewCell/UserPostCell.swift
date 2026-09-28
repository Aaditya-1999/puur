//
//  UserPostTableViewCells.swift
//  Puur
//
//  Created by Rhytam Gulati on 27/11/20.
//

import UIKit

protocol UserPostCellDelegate:AnyObject {
    func likeFavUpdated(indexPath:IndexPath,value:Bool,type:PostLikeType)
}
var emoPress:((Reactionss,Int)->())?

class UserPostCell: UITableViewCell {
    
    @IBOutlet weak var pagecontrolHeight: NSLayoutConstraint!
    @IBOutlet weak var commentReactionView: UIView!
    @IBOutlet weak var heartStarImage: UIImageView!
    @IBOutlet weak var holderView: UIView!
    @IBOutlet weak var userImageView: UIImageView!
    @IBOutlet weak var userNameLbl: UILabel!
    @IBOutlet weak var userPostTextLbl: ActiveLabel!
    @IBOutlet weak var userPostTextView: UITextView!
    
    @IBOutlet weak var postTimeLbl: UILabel!
    @IBOutlet weak var threeDotBtn: UIButton!
    @IBOutlet weak var attachmentCollView: UICollectionView!
    @IBOutlet weak var attachmentCollectionViewHeight: NSLayoutConstraint!
    @IBOutlet weak var pageControl: FlexiblePageControl!
    @IBOutlet weak var thumbsUp: UIImageView!
    @IBOutlet weak var shareToBtn: UIButton!
    @IBOutlet weak var reportBtn: UIButton!
    @IBOutlet weak var popOverView: UIView!
    @IBOutlet weak var deleteButton: UIButton!
    @IBOutlet weak var Rightbracket: UILabel!
    
    @IBOutlet weak var labelLikePost: UILabel!
    @IBOutlet weak var labelLikeDesc: UILabel!
    @IBOutlet weak var labelNumberOfComments: UILabel!
    @IBOutlet weak var blueLikeImage: UIImageView!
    @IBOutlet weak var redHeartImage: UIImageView!
    @IBOutlet weak var reactionBtn: UIButton!
    
    ///`Comments
    @IBOutlet weak var commentsStack: UIStackView!
    @IBOutlet weak var commentsView1: UIView!
    @IBOutlet weak var commentsView2: UIView!
    @IBOutlet weak var commentsViewBottom: NSLayoutConstraint!
    ///`first comment
    @IBOutlet weak var firstComUserImage: UIImageView!
    @IBOutlet weak var firstComUserName: UILabel!
    @IBOutlet weak var firstComUserDesc: UILabel!
    @IBOutlet weak var firstComUserCommentTime: UILabel!
    @IBOutlet weak var firstComUserLikeCount: UILabel!
    @IBOutlet weak var firstComUserLikeButton: UIButton!
    ///`second comment
    @IBOutlet weak var secondComUserImage: UIImageView!
    @IBOutlet weak var secondComUserName: UILabel!
    @IBOutlet weak var secondComUserDesc: UILabel!
    @IBOutlet weak var secondComUserCommentTime: UILabel!
    @IBOutlet weak var secondComUserLikeCount: UILabel!
    @IBOutlet weak var secondComUserLikeButton: UIButton!
    @IBOutlet weak var secondEmotionWidth: NSLayoutConstraint!
    @IBOutlet weak var shareBtn: UIButton!
    @IBOutlet weak var ratingCountLAbel: UILabel!
    @IBOutlet weak var commentBtn: UIButton!
    @IBOutlet weak var feedbackLabel: UILabel! {
        didSet {
            feedbackLabel.isHidden = true
        }
    }
    
    @IBOutlet weak var reactionCommentHeight: NSLayoutConstraint!
    @IBOutlet weak var parentViewHeight: NSLayoutConstraint!
    @IBOutlet weak var facebookReactionButton: ReactionButton!
    @IBOutlet weak var gryView: UIView!
    @IBOutlet weak var gryViewHeight: NSLayoutConstraint!
    @IBOutlet weak var ratingStar: UIImageView!
    @IBOutlet weak var postTextBottomConstraint: NSLayoutConstraint!
    @IBOutlet weak var LabelTop: NSLayoutConstraint!
    
    /// Height constraint for post text; updated from content so last line is not clipped (long text + image).
    private var userPostTextViewHeightConstraint: NSLayoutConstraint?
    
    weak var delegate:UserPostCellDelegate?
    var indexPath:IndexPath!
    var deleteTapHandler: (() -> Void)?
    var shareTapHandler: (() -> Void)?
//    var commentTapHandler: ((_ model: PostListModel) -> Void)?
    var commentTapHandler: ((_ model: PostListModel, _ isComment: Bool) -> Void)?
    var allReactionsTapHandler: (() -> Void)?
    var reactionsTapHandler: (() -> Void)?
    var taponvideoPost: ((_ videoUrl:String)-> Void)?
    var reportTap : ((UIButton)->())?
    var nameTap : (()->())?
    var emotionPress:((String,Int)->())?
    
    var postDetail:PostListModel!{
        didSet{
            populateCell()
        }
    }
    
    /// Only redraw shadow when view size changes (avoids drawShadow every layoutSubviews).
    private var lastPopOverViewSize: CGSize = .zero
    private var lastCommentsStackSize: CGSize = .zero
    /// Reload attachment collection only when post/media identity changes.
    private var lastMediaIdentity: String?
    
    override func awakeFromNib() {
        userPostTextLbl.isHidden = true
        userPostTextView.isEditable = false
        userPostTextView.delegate = self
        userPostTextView.dataDetectorTypes = [.link]
        userPostTextView.font =  AppFonts.SourceSansProRegular.withSize(17)
        userPostTextView.textContainerInset = .zero
        userPostTextView.textContainer.lineFragmentPadding = 0
        self.labelNumberOfComments.font = AppFonts.SourceSansProRegular.withSize(14.0)
        
        // Let TextView drive its own height so last line is not clipped (long text + image).
        setupPostTextViewHeightConstraint()

        super.awakeFromNib()
        setupReactionButton()
        feedbackLabel.font = AppFonts.SourceSansProSemiBold.withSize(14)
        feedbackLabel.textColor = AppColors.rgb35_31_32
        feedbackLabel.isHidden = true
        userPostTextLbl.font = AppFonts.SourceSansProRegular.withSize(17)
        heartStarImage.isHidden = true
        attachmentCollView.registerCell(with: PostImageVideoCollectionViewCell.self)
        userImageView.round()
        self.blueLikeImage.setBorder(width: 1.0, color: .white)
        self.blueLikeImage.round()
        self.redHeartImage.round()
        attachmentCollView.delegate = self
        attachmentCollView.dataSource = self
        attachmentCollView.backgroundColor = .white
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
        deleteButton.isHidden = true
        deleteButton.setTitleColor(.red, for: .normal)
        deleteButton.setTitle("Delete", for: .normal)
        
        let imageTapGesture = UITapGestureRecognizer(target: self, action: #selector(imageTapped))
        imageTapGesture.numberOfTapsRequired = 1
        userImageView.isUserInteractionEnabled = true
        userImageView.addGestureRecognizer(imageTapGesture)
        
        let tap = UITapGestureRecognizer(target: self, action: #selector(tapFunction))
        labelLikeDesc.isUserInteractionEnabled = true
        labelLikeDesc.addGestureRecognizer(tap)
        
        self.firstComUserDesc.textColor = AppColors.rgb35_31_32.withAlphaComponent(0.9)
        self.secondComUserDesc.textColor = AppColors.rgb35_31_32.withAlphaComponent(0.9)
        self.firstComUserImage.round()
        self.secondComUserImage.round()
       
        // show the mention text.
        userPostTextLbl.handleMentionTap { [weak self] userHandle in
            print("\(userHandle) tapped")
            guard let self  else { return }
            let mentionData = self.postDetail.mention.filter{$0.name.dropFirst() == userHandle}
            if let userID = mentionData.first?.userId {
                guard let rootViewController = appDelegate.topViewController() else {
                    return
                }
                self.pushToUserProfileVC(userID: userID, controller: rootViewController)
            }
        }
        
        userPostTextLbl.handleURLTap { linkUrl in
            let urll = linkUrl.sanitise
            if let url = URL(string: "\(urll)") {
                
                if UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:], completionHandler: { (success) in
                        if success {
                            print("URL opened successfully")
                        } else {
                            print("Failed to open URL")
                        }
                    })
                } else {
                    print("Cannot open URL: \(url)")
                }
            } else {
                print("Invalid URL")
            }
        }
        
        setupLabelTap()
        
        userPostTextLbl.isUserInteractionEnabled = true
        
        let labelLongPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPressLabel(_:)))
        userPostTextLbl.addGestureRecognizer(labelLongPressGesture)
        
        
    }
    
    /// Replace label-driven height with content-driven height so last line is not clipped.
    private func setupPostTextViewHeightConstraint() {
        guard let parent = userPostTextView.superview else { return }
        // Deactivate XIB constraint: textView.height = label.height (label was driving height incorrectly)
        let equalHeight = parent.constraints.first { c in
            let first = c.firstItem as? UIView, second = c.secondItem as? UIView
            return c.firstAttribute == .height && c.secondAttribute == .height
                && ((first == userPostTextView && second == userPostTextLbl) || (first == userPostTextLbl && second == userPostTextView))
        } ?? contentView.constraints.first { c in
            let first = c.firstItem as? UIView, second = c.secondItem as? UIView
            return c.firstAttribute == .height && c.secondAttribute == .height
                && ((first == userPostTextView && second == userPostTextLbl) || (first == userPostTextLbl && second == userPostTextView))
        }
        equalHeight?.isActive = false
        // TextView drives height; label follows
        let heightConstraint = userPostTextView.heightAnchor.constraint(equalToConstant: 1)
        heightConstraint.priority = .defaultHigh
        heightConstraint.isActive = true
        userPostTextViewHeightConstraint = heightConstraint
        userPostTextLbl.heightAnchor.constraint(equalTo: userPostTextView.heightAnchor).isActive = true
    }
    
    @objc func handleLongPressLabel(_ gesture: UILongPressGestureRecognizer) {
        if gesture.state == .began {
            // Handle text copy here
            if let text = userPostTextLbl.text {
                UIPasteboard.general.string = text.replacingOccurrences(of: "@", with: "")
                CommonFunctions.showToastWithMessage("Text copied")
            }
        }
    }
    
    private func setupReactionButton() {
        if facebookReactionButton.reactionSelector == nil {
            facebookReactionButton.reactionSelector = ReactionSelector()
        }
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
    
    func getCurrentVisibleMediaIndex() -> Int? {
            let visibleRect = CGRect(origin: attachmentCollView.contentOffset, size: attachmentCollView.bounds.size)
            let visiblePoint = CGPoint(x: visibleRect.midX, y: visibleRect.midY)
            if let indexPath = attachmentCollView.indexPathForItem(at: visiblePoint) {
                return indexPath.item
            }
            return nil
        }
    
    @objc func reactionDidChanged(_ sender: AnyObject) {
        print(facebookReactionButton.reactionSelector?.selectedReaction ?? "")
        let name = facebookReactionButton.reactionSelector?.selectedReaction?.id ?? ""
        emotionPress?(name, indexPath.row)
    }
    
    func setupLabelTap() {
        let labelTap = UITapGestureRecognizer(target: self, action: #selector(self.labelTapped(_:)))
        self.labelNumberOfComments.isUserInteractionEnabled = true
        self.labelNumberOfComments.addGestureRecognizer(labelTap)
        
    }
    
    @objc func labelTapped(_ sender: UITapGestureRecognizer) {
        self.commentTapHandler?(postDetail,true)
    }
    
    @objc func tapFunction(sender:UITapGestureRecognizer) {
        if UserModel.main.firstName.isBlank{
            AppDelegate.shared.window?.rootViewController?.showAlert(title: LocalizedString.nameEmailRequired.localized,
                                                                     msg: LocalizedString.nameEmailRequiredForReaction.localized){
                return
            }
            return
        }
        if postDetail.totalReaction ?? 0 >= 1{
            guard let allReactionsTapHandler = allReactionsTapHandler else {return}
            allReactionsTapHandler()
        }
    }
    
    func setupDescriptinLabel(text : String) {
        if text.isEmpty {
            userPostTextLbl.isHidden = true
            userPostTextView.isHidden = true
            postTextBottomConstraint.constant = -17
            LabelTop.constant = -10
            userPostTextViewHeightConstraint?.constant = 1
            return

        }else{
            postTextBottomConstraint.constant = 2
            LabelTop.constant = 2
            userPostTextLbl.isHidden = true
            userPostTextView.isHidden = false
        }
        
        
        let attributedText = NSMutableAttributedString(string: text)
        let font = AppFonts.SourceSansProRegular.withSize(17)
        let fullRange = NSRange(location: 0, length: text.utf16.count)
        attributedText.addAttribute(.font, value: font, range: fullRange)

        let totalMentions = postDetail.mention
        for user in totalMentions {
            if let name = user.name as? String, let id = user.userId as? String {
                let pattern = "\(name)"
                let regex = try? NSRegularExpression(pattern: NSRegularExpression.escapedPattern(for: pattern), options: [])
                regex?.enumerateMatches(in: text, options: [], range: fullRange) { match, _, _ in
                    if let matchRange = match?.range {
                        attributedText.addAttribute(.link, value: "user://\(id)", range: matchRange)
                    }
                }
            }
        }
        // Add attributes for links
        let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
        detector?.enumerateMatches(in: text, options: [], range: NSRange(location: 0, length: text.utf16.count)) { (match, _, _) in
            guard let match = match, let url = match.url else { return }
            attributedText.addAttribute(.link, value: url, range: match.range)
        }
        
        userPostTextLbl.isHidden = true
//        userPostTextView.text = text
        
        userPostTextLbl.enabledTypes = [.mention, .url]
        userPostTextLbl.textColor = .black
        userPostTextLbl.numberOfLines = 0
      
        if text.containsEmoji(){
            let fontSize =  UIFont.preferredFont(forTextStyle: .body)
            if fontSize.pointSize > 18.0{
                userPostTextLbl.text = "\(text)"
            }else{
                userPostTextLbl.text = "\(text)"
            }
        }else{
            userPostTextLbl.text = text
        }
        
        userPostTextView.attributedText = attributedText
        layoutIfNeeded()
        updatePostTextViewHeightFromContent()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        if popOverView.bounds.size != lastPopOverViewSize {
            lastPopOverViewSize = popOverView.bounds.size
            popOverView.drawShadow(ofColor: AppColors.rgb177_180_194_opacity_3, radius: 5, offset: .zero, opacity: 0.3, cornerRadius: 1)
        }
        if commentsStack.bounds.size != lastCommentsStackSize {
            lastCommentsStackSize = commentsStack.bounds.size
            commentsStack.drawShadow(ofColor: .darkGray, radius: 5, offset: CGSize(width: 0, height: 0), opacity: 0.20, cornerRadius: nil)
        }
        updatePostTextViewHeightFromContent()
    }
    
    /// Update text view height from content so last line is not clipped (long text + image).
    private func updatePostTextViewHeightFromContent() {
        guard let heightConstraint = userPostTextViewHeightConstraint,
              let attributedText = userPostTextView.attributedText, !attributedText.string.isEmpty,
              !userPostTextView.isHidden else { return }
        let width = userPostTextView.bounds.width > 0 ? userPostTextView.bounds.width : (contentView.bounds.width - 30)
        guard width > 0 else { return }
        let layoutManager = userPostTextView.layoutManager
        let textContainer = userPostTextView.textContainer
        textContainer.size = CGSize(width: width, height: .greatestFiniteMagnitude)
        layoutManager.ensureLayout(for: textContainer)
        let usedRect = layoutManager.usedRect(for: textContainer)
        let contentHeight = ceil(usedRect.height) + 8
        guard contentHeight > 0, abs(heightConstraint.constant - contentHeight) > 0.5 else { return }
        heightConstraint.constant = contentHeight
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        userImageView.image = nil
        pageControl.setCurrentPage(at: 0)
        self.firstComUserImage.image = nil
        self.secondComUserImage.image = nil
        lastPopOverViewSize = .zero
        lastCommentsStackSize = .zero
        lastMediaIdentity = nil
        userPostTextViewHeightConstraint?.constant = 1
    }
    
    func populateCell() {
        showEMoji()
        shareBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
        shareBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        
        commentBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
        postTimeLbl.font = AppFonts.SourceSansProRegular.withSize(12.0)
        commentBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        commentBtn.setImage(UIImage(named: "comment")?.withRenderingMode(.alwaysOriginal),
                            for: .normal)
        
        
        let postCount = (postDetail.commentCount ?? 0)
        let postRecCount  = postDetail.totalReaction
        
        if postCount == 0 && postRecCount == 0{
            parentViewHeight.constant = (70 - 32)
            blueLikeImage.isHidden = true
            redHeartImage.isHidden = true
            reactionCommentHeight.constant = 1
            gryViewHeight.constant = 1
            commentReactionView.alpha = 0.25
            gryView.isHidden = false
            gryView.alpha = 0.25
            gryView.backgroundColor = AppColors.rgb35_31_32
            
        }else{
            blueLikeImage.isHidden = false
            redHeartImage.isHidden = false
            reactionCommentHeight.constant = 32
            parentViewHeight.constant = 71
            commentReactionView.backgroundColor = .clear
            commentReactionView.alpha = 1
            gryView.isHidden = true
            gryViewHeight.constant = 0
        }
        
        if (postDetail.commentCount ?? 0) == 1 {
            labelNumberOfComments.text = "\(postDetail.commentCount ?? 0) Comment"
        }else if (postDetail.commentCount ?? 0) == 0{
            labelNumberOfComments.text = ""
        }else{
            labelNumberOfComments.text = "\(postDetail.commentCount ?? 0) Comments"
        }
        
        if postDetail.totalReaction == 0{
            labelLikeDesc.text = ""
        } else if postDetail.totalReaction ?? 0 == 1{
            if postDetail.isLiked ?? false{
                labelLikeDesc.text = ""
            }else{
                labelLikeDesc.text = ""
            }
        }else if postDetail.totalReaction ?? 0 == 2{
            if postDetail.isLiked ?? false{
                labelLikeDesc.text = "You and 1 other"
            }else{
                labelLikeDesc.text = "2 others"
            }
        }else if postDetail.totalReaction ?? 0 > 2 && postDetail.isLiked ?? false{
            labelLikeDesc.text = "You and \((postDetail.totalReaction ?? 0) - 1) others"
        } else if postDetail.totalEmotions >= 3 {
            let otherText = (postDetail.totalReaction ?? 0) == 1 ? "other" : "others"
            labelLikeDesc.text = "\(postDetail.totalReaction ?? 0) \(otherText)"
        }else{
            labelLikeDesc.text = ""
        }
        setupDescriptinLabel(text: postDetail.description ?? "")
        printDebug("----")
        printDebug(attachmentCollView.bounds.width)
        printDebug("----")
        let screenRect = UIScreen.main.bounds
        let screenWidth = screenRect.size.width
        attachmentCollectionViewHeight.constant = postDetail.media.isEmpty ? 0 : screenWidth//attachmentCollView.bounds.size.width
        pagecontrolHeight.constant = postDetail.media.isEmpty ? 0 : 10
        self.layoutIfNeeded()
        let fullName = "\(postDetail.firstName ?? "") \(postDetail.lastName ?? "")"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        let rating = String(postDetail.rating ?? 0)
        let doubleStr = rating.substring(to: 3)

        
        userImageView.setImage_kf(imageString: postDetail.profilePicture ?? "", placeHolderImage: placeholderImage)
        Rightbracket.font =  AppFonts.SourceSansProRegular.withSize(17)
        
        if postDetail.isAdminPost ?? false {
            heartStarImage.isHidden = true
            Rightbracket.isHidden = true
            ratingStar.isHidden = true
            userNameLbl.text = "PUUR"
            userImageView.setImage_kf(imageString: postDetail.profilePicture ?? "", placeHolderImage: placeholderImage)
            userImageView.image = AppImages.dummyIcomn
            userImageView.layer.cornerRadius = userImageView.frame.width/2
            postTimeLbl.text = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: postDetail.createdAt))"

        }else{
            if (Int(postDetail.eircaPoints ?? 0)) == 0{
                heartStarImage.isHidden = true
                userNameLbl.text = "\(postDetail.firstName ?? "") \(postDetail.lastName ?? "")".capitalized
                Rightbracket.isHidden = true
                ratingCountLAbel.isHidden = true
            }else{
                heartStarImage.isHidden = false
                Rightbracket.isHidden = false
                ratingCountLAbel.isHidden = false
                
                let boldText  = "\(postDetail.firstName ?? "") \(postDetail.lastName ?? "")".capitalized
                let attrs = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(17)]
                let boldString = NSMutableAttributedString(string: boldText, attributes:attrs)
                
                let attrs1 = [NSAttributedString.Key.font : AppFonts.SourceSansProSemiBold.withSize(17)]
                let attributedString = NSMutableAttributedString(string: "".capitalized,attributes: attrs1)
//                let attributedString = NSMutableAttributedString(string: " (\(Int(postDetail.eircaPoints ?? 0))".capitalized,attributes: attrs1)
                boldString.append(attributedString)
                userNameLbl.attributedText = boldString
                ratingCountLAbel.font =  AppFonts.BrandonText_Medium.withSize(17)
                ratingCountLAbel.text = "(\(Int(postDetail.eircaPoints ?? 0))"
            }
            ratingStar.isHidden = false
            postTimeLbl.text = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: postDetail.createdAt))  |  \(doubleStr)"

        }
        
        pageControl.setCurrentPage(at: postDetail.lastIndex ?? 0)
        pageControl.numberOfPages = postDetail.media.count
        self.setupComments(with: postDetail.comments ?? [])
        
        let mediaIdentity = "\(postDetail._id ?? "")_\(postDetail.media.count)"
        if lastMediaIdentity != mediaIdentity {
            lastMediaIdentity = mediaIdentity
            attachmentCollView.reloadData()
        }
        attachmentCollView.layoutIfNeeded()
        
        if !postDetail.lastLikeDetails.isEmpty {
            if postDetail.lastLikeDetails.count == 1 && postDetail.isLiked ?? false {
                if postDetail.likeType == postDetail.lastLikeDetails[0].Id {
                    blueLikeImage.image = UIImage(named: postDetail.likeType ) ?? AppImages.likeReaction
                    secondEmotionWidth.constant = 0
                }else{
                    blueLikeImage.image = UIImage(named: postDetail.likeType ) ?? AppImages.likeReaction
                    redHeartImage.image = UIImage(named: postDetail.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                    secondEmotionWidth.constant = 17
                }
                return
            }else if postDetail.lastLikeDetails.count == 1 && !(postDetail.isLiked ?? false) {
                blueLikeImage.image = UIImage(named: postDetail.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                redHeartImage.image = nil
                secondEmotionWidth.constant = 0
            }else if postDetail.lastLikeDetails.count >= 2 && postDetail.isLiked ?? false {
                if postDetail.likeType == postDetail.lastLikeDetails[0].Id {
                    blueLikeImage.image = UIImage(named: postDetail.likeType ) ?? AppImages.likeReaction
                    secondEmotionWidth.constant = 0
                }else{
                    blueLikeImage.image = UIImage(named: postDetail.likeType ) ?? AppImages.likeReaction
                    redHeartImage.image =  UIImage(named: postDetail.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                    secondEmotionWidth.constant = 17
                }
            }else{
                blueLikeImage.image = UIImage(named: postDetail.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                redHeartImage.image =  UIImage(named: postDetail.lastLikeDetails[1].Id ?? "") ?? AppImages.likeReaction
                secondEmotionWidth.constant = 17
            }
        }else{
            if postDetail.lastLikeDetails.count == 0 && postDetail.isLiked ?? false {
                blueLikeImage.image = UIImage(named: postDetail.likeType ) ?? AppImages.likeReaction
                redHeartImage.image = nil
                secondEmotionWidth.constant = 0
            }else{
                if postDetail.totalReaction ?? 0 > 0{
                    setImageinFirst()
                }else{
                    blueLikeImage.image = nil
                    redHeartImage.image = nil
                    secondEmotionWidth.constant = 0
                }
            }
        }
    }
    
    private func setImageinFirst() {
        switch true {
        case postDetail.totalThumpsUp == 1:
            blueLikeImage.image = UIImage(named: "thumpsup")
        case postDetail.totalLike == 1:
            blueLikeImage.image = UIImage(named: "like")
        case postDetail.totalCare == 1:
            blueLikeImage.image = UIImage(named: "care")
        case postDetail.totalHaha == 1:
            blueLikeImage.image = UIImage(named: "haha")
        case postDetail.totalWow == 1:
            blueLikeImage.image = UIImage(named: "wow")
        case postDetail.totalSad == 1:
            blueLikeImage.image = UIImage(named: "sad")
        case postDetail.totalAngry == 1:
            blueLikeImage.image = UIImage(named: "angry")
        default:
            break
        }
    }

    
    private func showEMoji(){
        printDebug("indee\(indexPath.row )")
        if postDetail.isLiked ?? false{
            facebookReactionButton.isSelected = true
            facebookReactionButton.isHidden = false
            if postDetail.likeType == "thumpsup"{
                facebookReactionButton.reaction = Reaction.facebook.like
            }else if postDetail.likeType == "like"{
                facebookReactionButton.reaction = Reaction.facebook.love
                
            }else if postDetail.likeType == "haha"{
                facebookReactionButton.reaction = Reaction.facebook.haha
                
            }else if postDetail.likeType == "sad"{
                facebookReactionButton.reaction = Reaction.facebook.sad
                
            }else if postDetail.likeType == "care"{
                facebookReactionButton.reaction = Reaction.facebook.care
                
            }else if postDetail.likeType == "wow"{
                facebookReactionButton.reaction = Reaction.facebook.wow
                
            }else if postDetail.likeType == "angry"{
                facebookReactionButton.reaction = Reaction.facebook.angry
                
            }else{
                //self.labelLikePost.text = postDetail.likeType
                //self.thumbsUp.image = UIImage(named: postDetail.likeType) ?? AppImages.likeReaction
            }
        }else{
            facebookReactionButton.isSelected = false
            facebookReactionButton.reaction = Reaction.facebook.like
        }
    }
    
    private func setupComments(with comments: [Comments]) {
        self.commentsView1.isHidden = !(comments.first?.comment?.description?.isEmpty ?? false)
        self.commentsView2.isHidden = !(comments.last?.comment?.description?.isEmpty ?? false)
        
        self.firstComUserName.text = "\(comments.first?.firstName ?? "")" + " \(comments.first?.lastName ?? "")"
        self.firstComUserDesc.text = (comments.first?.comment?.description?.isEmpty ?? false) ? "No Description" : comments.first?.comment?.description
        self.firstComUserImage.setImage_kf(imageString: comments.first?.profilePicture ?? "", placeHolderImage: nil)
        self.firstComUserCommentTime.text = AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: comments.first?.comment?.createdAt)
        self.firstComUserLikeCount.text = "\(comments.first?.comment?.totalLike ?? 0)"
        
        self.secondComUserName.text = "\(comments.last?.firstName ?? "")" + " \(comments.last?.lastName ?? "")"
        self.secondComUserDesc.text = (comments.last?.comment?.description?.isEmpty ?? false) ? "No Description" : comments.last?.comment?.description
        self.secondComUserImage.setImage_kf(imageString: comments.last?.profilePicture ?? "", placeHolderImage: nil)
        self.secondComUserCommentTime.text = AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: comments.last?.comment?.createdAt)
        self.secondComUserLikeCount.text = "\(comments.last?.comment?.totalLike ?? 0)"
    }
    
    func updateLikeCount() {
    }
    
    func getUserName(id:String)->String{
        var name = ""
        for userName in postDetail.mention{
            if id == userName.userId {
                name =  userName.name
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
        //vc.homePostUpdateDelegate = self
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
}

//MARK:- collectionview delegate datasource
//=========================================
extension UserPostCell : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return postDetail.media.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(with: PostImageVideoCollectionViewCell.self, for: indexPath)
        cell.viewWidth = collectionView.bounds.width
        cell.populateCell(media: postDetail.media[indexPath.item])
        cell.playvideo = { [weak self] in
            guard let _self = self else { return }
            if let handler = _self.taponvideoPost{
                let hsl = _self.postDetail.media[indexPath.item].hls ?? ""
                if hsl.isEmpty{
                    let data = _self.postDetail.media[indexPath.item].url
                    handler(data ?? "")
                }else{
                    handler(hsl)
                }
            }
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if postDetail.media[indexPath.item].mediaType == "image"{
            printDebug("indexCout:\(indexPath.item)")
            openCustomPhotoBrowser(currentIndex: indexPath.item)
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        printDebug("-->>>cellHeightWidth\(CGSize(width: collectionView.bounds.size.width, height:collectionView.bounds.size.width))")
        let screenRect = UIScreen.main.bounds
        let screenWidth = screenRect.size.width
        return CGSize(width: screenWidth, height:screenWidth)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        pageControl.setProgress(contentOffsetX: scrollView.contentOffset.x, pageWidth: scrollView.bounds.width)
        postDetail.lastIndex = pageControl.currentPage
    }
    
    func openCustomPhotoBrowser(currentIndex:Int){
        var imageURLS = [String]()
        for media in postDetail.media{
            if media.mediaType == ApiKey.image{
                if let url = media.url{
                    imageURLS.append(url)
                }
            }else{
                if let url = media.thumb{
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
}

extension UserPostCell: ReactionFeedbackDelegate {
    func reactionFeedbackDidChanged(_ feedback: ReactionFeedback?) {
        feedbackLabel.isHidden = feedback == nil
        feedbackLabel.text = feedback?.localizedString
    }
}

extension UserPostCell: ReactionsSelectionDelegate{
    func selectedReactions(name:String,isButtonTapped:Bool,reaction:Reaction){
        if !isButtonTapped{
            printDebug("falseee")
        }
    }
}


//MARK:- IBACTIONS
//================
extension UserPostCell{
    @IBAction func facebookButtonReactionTouchedUpAction(_ sender: AnyObject) {
        if facebookReactionButton.isSelected == false {
            facebookReactionButton.reaction   = Reaction.facebook.like
            delegate?.likeFavUpdated(indexPath: indexPath, value: (postDetail.isLiked ?? false), type: .like)
        }else{
            delegate?.likeFavUpdated(indexPath: indexPath, value: (postDetail.isLiked ?? false), type: .like)
            
        }
    }
    
    @IBAction func commentTapped(_ sender: UIButton) {
        self.commentTapHandler?(postDetail,false)
    }
    
    @IBAction func deleteTapped(_ sender: UIButton) {
        deleteTapHandler?()
    }
    
    @IBAction func shareButtonTap(_ sender: UIButton) {
        shareTapHandler?()
    }
    
    @IBAction func allReactionTapped(_ sender: Any) {
        if UserModel.main.firstName.isBlank{
            AppDelegate.shared.window?.rootViewController?.showAlert(title: LocalizedString.nameEmailRequired.localized,
                                                                     msg: LocalizedString.nameEmailRequiredForReaction.localized){
                return
            }
            return
        }
        if postDetail.totalReaction ?? 0 >= 1{
            guard let allReactionsTapHandler = allReactionsTapHandler else {return}
            allReactionsTapHandler()
        }
    }
    
    @IBAction func thumbsUpTapped(_ sender: UIButton) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        
        if UserModel.main.firstName.isBlank{
            AppDelegate.shared.window?.rootViewController?.showAlert(title: LocalizedString.nameEmailRequired.localized,
                                                                     msg: LocalizedString.nameEmailRequiredForReaction.localized){
                return
            }
            return
        }
        delegate?.likeFavUpdated(indexPath: indexPath, value: (postDetail.isLiked ?? false), type: .like)
        guard let reactionsTapHandler = reactionsTapHandler else {return}
        reactionsTapHandler()
    }
    
    @IBAction func threeDotBtnTap(_ sender: UIButton) {
        self.reportTap?(sender)
    }
    
    @IBAction func nameTapped(_ sender: UIButton) {
        imageTapped()
    }
    
    @objc private func imageTapped(){
        self.nameTap?()
    }
    
    @IBAction func firstComUserLikeTapped(_ sender: UIButton) {
        
    }
    
    @IBAction func firstComUserReplyTapped(_ sender: UIButton) {
        
    }
    
    @IBAction func secondComUserLikeTapped(_ sender: UIButton) {
        
    }
    
    @IBAction func secondComUserReplyTapped(_ sender: UIButton) {
        
    }
    
}

extension UserPostCell:UITextViewDelegate{
    func textView(_ textView: UITextView, shouldInteractWith URL: URL, in characterRange: NSRange) -> Bool {
            if URL.scheme == "user" {
                // Handle user tap
                let userId = URL.host
                print("User tapped with id: \(String(describing: userId))")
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
                print("Link tapped: \(URL.absoluteString)")
                return true
            }
        }
}
