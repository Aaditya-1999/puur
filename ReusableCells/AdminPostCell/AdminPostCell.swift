//
//  AdminPostCell.swift
//  Puur
//
//  Created by Admin on 28/10/23.
//

import UIKit


//class GetStartedCell: UITableViewCell {
//    override func awakeFromNib() {
//        super.awakeFromNib()
//    }
//}

class AdminPostCell: UITableViewCell {
    
    @IBOutlet weak var adminImage: UIImageView!
    @IBOutlet weak var postTime: UILabel!
    @IBOutlet weak var adminNAme: UILabel!
    @IBOutlet weak var postDescription: ActiveLabel!
    @IBOutlet weak var postTitle: UILabel!
    @IBOutlet weak var postImageView: UIImageView!
    @IBOutlet weak var playerView: AGVideoPlayerView!
    @IBOutlet weak var holderView:UIView!
    @IBOutlet weak var playBtn: UIButton!
    @IBOutlet weak var shareBtn: UIButton!
    @IBOutlet weak var commentBtn: UIButton!
    
    @IBOutlet weak var labelLikeDesc: UILabel!
    @IBOutlet weak var labelNumberOfComments: UILabel!
    @IBOutlet weak var blueLikeImage: UIImageView!
    @IBOutlet weak var redHeartImage: UIImageView!
    @IBOutlet weak var secondEmotionWidth: NSLayoutConstraint!
    @IBOutlet weak var dailyPuurHeight: NSLayoutConstraint!
    
    @IBOutlet weak var dailyPuurTop: NSLayoutConstraint! //15
    @IBOutlet weak var postTiltleBottom: NSLayoutConstraint!//8.5
    @IBOutlet weak var postDescBottom: NSLayoutConstraint!//15

    @IBOutlet weak var commentsReactionHeight: NSLayoutConstraint!
    
    @IBOutlet weak var parentViewHeight: NSLayoutConstraint!
    @IBOutlet weak var commentReactionView: UIView!
    @IBOutlet weak var gryView: UIView!
    
    @IBOutlet weak var gryViewHeight: NSLayoutConstraint!
    
    
    @IBOutlet weak var heightWidthConstratint: NSLayoutConstraint!
    @IBOutlet weak var feedbackLabel: UILabel! {
        didSet {
            feedbackLabel.isHidden = true
        }
    }
    @IBOutlet weak var facebookReactionButton: ReactionButton!

    
    @IBAction func facebookButtonReactionTouchedUpAction(_ sender: AnyObject) {
        if facebookReactionButton.isSelected == false {
            facebookReactionButton.reaction   = Reaction.facebook.like
            delegatee?.likeFavUpdated(indexPath: indexPath, value: (postDetail?.isLiked ?? false), type: .like)

        }else{
            delegatee?.likeFavUpdated(indexPath: indexPath, value: (postDetail?.isLiked ?? false), type: .like)
        }
    }

    
    weak var delegatee:UserPostCellDelegate?
    var taponvideoPost: ((_ videoUrl:String)-> Void)?
    weak var delegate: AdminPostCellDelegate?
    var indexPath:IndexPath!
    var shareTapHandler: (() -> Void)?
//    var commentTapHandler: ((_ model: PostListModel) -> Void)?
    var commentTapHandler: ((_ model: PostListModel, _ isComment: Bool) -> Void)?
    var allReactionsTapHandler: (() -> Void)?
    var reactionsTapHandler: (() -> Void)?
    var emotionPress:((String,Int)->())?
    var postDetail:PostListModel?{
        didSet{
            populateCell()
        }
    }
    
    @IBAction func commentTapped(_ sender: UIButton) {
        if let data = postDetail{
            self.commentTapHandler?(data,false)
        }
    }
    
    @IBAction func shareButtonTap(_ sender: UIButton) {
        shareTapHandler?()
    }
    
    
    @IBAction func allReactionTapped(_ sender: Any) {
        if UserModel.main.firstName.isBlank{
            AppDelegate.shared.window?.rootViewController?.showAlert(title: "Name & Email Required",
                                                                     msg: "Please go to 👤 PROFILE to fill out your info before giving the reaction in the post."){
                return
            }
            return
        }
        guard let allReactionsTapHandler = allReactionsTapHandler else {return}
        allReactionsTapHandler()
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        postDescription.enabledTypes = [.url]
        self.blueLikeImage.setBorder(width: 1.0, color: .white)
        self.blueLikeImage.round()
        self.redHeartImage.round()
        feedbackLabel.font = AppFonts.SourceSansProSemiBold.withSize(14)
        feedbackLabel.textColor = AppColors.rgb35_31_32
        feedbackLabel.isHidden = true

        let tap = UITapGestureRecognizer(target: self, action: #selector(tapFunction))
        labelLikeDesc.isUserInteractionEnabled = true
        labelLikeDesc.addGestureRecognizer(tap)
        
        setupLabelTap()
        setupReactionButton()
        
        postDescription.handleURLTap { linkUrl in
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
        facebookReactionButton.reactionDelegate = self
        facebookReactionButton.reactionSelector?.addTarget(self, action: #selector(reactionDidChanged), for: .touchUpInside)
        
    }
    
    
    @objc func reactionDidChanged(_ sender: AnyObject) {
        let name = facebookReactionButton.reactionSelector?.selectedReaction?.id ?? ""
        emotionPress?(name, indexPath.row)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
    }
    override func prepareForReuse() {
        super.prepareForReuse()
        postImageView.image = nil
        playerView?.playerController.player?.pause()
        playerView?.playerController.player = nil

    }
    
    func setupLabelTap() {
        labelNumberOfComments.font = AppFonts.SourceSansProRegular.withSize(14.0)
        let labelTap = UITapGestureRecognizer(target: self, action: #selector(self.labelTapped(_:)))
        self.labelNumberOfComments.isUserInteractionEnabled = true
        self.labelNumberOfComments.addGestureRecognizer(labelTap)
        
    }
    
    @objc func labelTapped(_ sender: UITapGestureRecognizer) {
        if let dataa = postDetail{
            self.commentTapHandler?(dataa,true)
        }
    }
    
    @objc func tapFunction(sender:UITapGestureRecognizer) {
        if UserModel.main.firstName.isBlank{
            AppDelegate.shared.window?.rootViewController?.showAlert(title: "Name & Email Required",
                                                                     msg: "Please go to 👤 PROFILE to fill out your info before giving the reaction in the post."){
                return
            }
            return
        }
        guard let allReactionsTapHandler = allReactionsTapHandler else {return}
        allReactionsTapHandler()
    }
    
    @IBAction func playTapped(_ sender: UIButton) {
        guard let str = postDetail?.media.first?.url else{return}
        if let handler = taponvideoPost{
            let hsl =  postDetail?.media.first?.hls ?? ""
            if hsl.isEmpty{
                handler(str)
            }else{
                handler(hsl)
            }
        }
        //delegate?.playVideo(url:url)
    }
    
    func populateCell() {
        dailyPuurHeight.constant = 0
        
        let desc =  postDetail?.description ?? ""
        let titlee = postDetail?.title ?? ""
        
        dailyPuurTop.constant = desc.isBlank ? 15 : 15
        postTiltleBottom.constant = titlee.isBlank ? 0 : 8.5
        postDescBottom.constant = desc.isBlank ? 0 : 15
        postTime.font = AppFonts.SourceSansProRegular.withSize(12.0)

        

        adminNAme.font = AppFonts.SourceSansProSemiBold.withSize(17)
        postDescription.font = AppFonts.SourceSansProRegular.withSize(17)
        postTime.text = "\(AppDateFormatter.instance.convertNetworkDateToUSerFormat(date: postDetail?.createdAt))"
        adminImage.image = AppImages.dummyIcomn
        adminImage.layer.cornerRadius = adminImage.frame.width/2
        postDescription.text = postDetail?.description
        postTitle.text = postDetail?.title ?? "" //comment sentenced here
        guard let media = postDetail?.media.first else { return }
       
        if media.mediaType == ApiKey.video {
            guard let url = URL(string: media.url ?? "") else {return}
            playerView.isHidden = true
            playBtn.isHidden = false
            postImageView.isHidden = false
            postImageView.setImage_kf(imageString: media.thumb ?? "", placeHolderImage: nil, loader: true)
            playerView.videoUrl = url
        } else {
            postImageView.setImage_kf(imageString: media.url ?? "", placeHolderImage: nil, loader: true)
            playerView.isHidden = true
            playBtn.isHidden = true
            postImageView.isHidden = false
        }
        
        let postCount = postDetail?.commentCount ?? 0
        let postRecCount  = postDetail?.totalReaction ?? 0
        
        if postCount == 0 && postRecCount == 0{
            parentViewHeight.constant = (71 - 32)
            commentsReactionHeight.constant = 1
            blueLikeImage.isHidden = true
            redHeartImage.isHidden = true
            gryViewHeight.constant = 1
            commentReactionView.alpha = 0.25
            gryView.isHidden = false
            gryView.alpha = 0.25
            gryView.backgroundColor = AppColors.rgb35_31_32
            
        }else{
            commentsReactionHeight.constant = 32
            parentViewHeight.constant = 71
            blueLikeImage.isHidden = false
            redHeartImage.isHidden = false
            commentReactionView.alpha = 1
            gryView.isHidden = false
            gryViewHeight.constant = 1
            gryView.alpha = 0.25
            gryView.backgroundColor = AppColors.rgb35_31_32

        }
        
        //==>>> Like comment share
        guard let postData = postDetail else {return}
        shareBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
        shareBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
        
        commentBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(14.0)
        commentBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)

        if (postData.commentCount ?? 0) == 1 {
            labelNumberOfComments.text = "\(postData.commentCount ?? 0) Comment"
        }else if (postData.commentCount ?? 0) == 0{
            labelNumberOfComments.text = ""
        }else{
            labelNumberOfComments.text = "\(postData.commentCount ?? 0) Comments"
        }
        
        
        if postData.totalReaction == 0{
            labelLikeDesc.text = ""
        } else if postData.totalReaction ?? 0 == 1{
            if postData.isLiked ?? false{
                labelLikeDesc.text = ""
            }else{
                labelLikeDesc.text = ""
            }
        }else if postData.totalReaction ?? 0 == 2{
            if postData.isLiked ?? false{
                labelLikeDesc.text = "You and 1 other"
            }else{
                labelLikeDesc.text = "2 others"
            }
        }else if postData.totalReaction ?? 0 > 2 && postData.isLiked ?? false{
            labelLikeDesc.text = "You and \((postData.totalReaction ?? 0) - 1) others"
        } else if postData.totalEmotions >= 3 {
            let otherText = (postData.totalReaction ?? 0) == 1 ? "other" : "others"
            labelLikeDesc.text = "\(postData.totalReaction ?? 0) \(otherText)"
        }else{
            labelLikeDesc.text = ""
        }
        
        if postData.isLiked ?? false{
            facebookReactionButton.isSelected = true
            if postData.likeType == "thumpsup"{
                facebookReactionButton.reaction = Reaction.facebook.like
                
            }else if postData.likeType == "like"{
                facebookReactionButton.reaction = Reaction.facebook.love
                
            }else if postData.likeType == "haha"{
                facebookReactionButton.reaction = Reaction.facebook.haha
                
            }else if postData.likeType == "sad"{
                facebookReactionButton.reaction = Reaction.facebook.sad
                
            }else if postData.likeType == "care"{
                facebookReactionButton.reaction = Reaction.facebook.care
                
            }else if postData.likeType == "wow"{
                facebookReactionButton.reaction = Reaction.facebook.wow
                
            }else if postData.likeType == "angry"{
                facebookReactionButton.reaction = Reaction.facebook.angry
                
            }
        }else{
            facebookReactionButton.isSelected = false
            facebookReactionButton.reaction = Reaction.facebook.like
        }

        if !postData.lastLikeDetails.isEmpty {
            if postData.lastLikeDetails.count == 1 && postData.isLiked ?? false {
                if postData.likeType == postData.lastLikeDetails[0].Id {
                    blueLikeImage.image = UIImage(named: postData.likeType ) ?? AppImages.likeReaction
                    secondEmotionWidth.constant = 0
                }else{
                    blueLikeImage.image = UIImage(named: postData.likeType ) ?? AppImages.likeReaction
                    redHeartImage.image = UIImage(named: postData.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                    secondEmotionWidth.constant = 19
                }
                return
            }else if postData.lastLikeDetails.count == 1 && !(postData.isLiked ?? false) {
                blueLikeImage.image = UIImage(named: postData.lastLikeDetails[0].Id ?? "thumpsup") ?? AppImages.likeReaction
                redHeartImage.image = nil
                secondEmotionWidth.constant = 0
            }else if postData.lastLikeDetails.count >= 2 && postData.isLiked ?? false {
                if postData.likeType == postData.lastLikeDetails[0].Id {
                    blueLikeImage.image = UIImage(named: postData.likeType ) ?? AppImages.likeReaction
                    secondEmotionWidth.constant = 0
                }else{
                    blueLikeImage.image = UIImage(named: postData.likeType ) ?? AppImages.likeReaction
                    redHeartImage.image =  UIImage(named: postData.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                    secondEmotionWidth.constant = 19
                }
            }else{
                blueLikeImage.image = UIImage(named: postData.lastLikeDetails[0].Id ?? "") ?? AppImages.likeReaction
                redHeartImage.image =  UIImage(named: postData.lastLikeDetails[1].Id ?? "") ?? AppImages.likeReaction
                secondEmotionWidth.constant = 19
            }
        }else{
            if postData.lastLikeDetails.count == 0 && postData.isLiked ?? false {
                blueLikeImage.image = UIImage(named: postData.likeType ) ?? AppImages.likeReaction
                redHeartImage.image = nil
                secondEmotionWidth.constant = 0
            }else{
                blueLikeImage.image = nil
                redHeartImage.image = nil
                secondEmotionWidth.constant = 0
            }
        }
        
        //====>>>
        printDebug("Height--?\(postImageView.frame.height)")
        
        postDescription.isUserInteractionEnabled = true
        
        let labelLongPressGesture = UILongPressGestureRecognizer(target: self, action: #selector(handleLongPressLabel(_:)))
        postDescription.addGestureRecognizer(labelLongPressGesture)

    }
    
    @objc func handleLongPressLabel(_ gesture: UILongPressGestureRecognizer) {
            if gesture.state == .began {
                // Handle text copy here
                if let text = postDescription.text {
                    UIPasteboard.general.string = text.replacingOccurrences(of: "@", with: "")
                    CommonFunctions.showToastWithMessage("Text copied")
                }
            }
        }
}


extension AdminPostCell: ReactionFeedbackDelegate {
    func reactionFeedbackDidChanged(_ feedback: ReactionFeedback?) {
        feedbackLabel.isHidden = feedback == nil
        feedbackLabel.text = feedback?.localizedString
    }
}

extension AdminPostCell: ReactionsSelectionDelegate{
    func selectedReactions(name:String,isButtonTapped:Bool,reaction:Reaction){
        if !isButtonTapped{
            printDebug("falseee")
        }
    }
}
