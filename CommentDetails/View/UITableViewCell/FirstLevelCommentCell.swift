//
//  FirstLevelCommentCell.swift
//  CommentingDemo
//
//  Created by Bikramjeet Singh  on 31/05/23.
//

import UIKit

class FirstLevelCommentCell: UITableViewCell {
    
    //MARK:- IBOutlets
    
    @IBOutlet weak var commentDisplayStackView: UIStackView!
    @IBOutlet private weak var userImageView: UIImageView!
    @IBOutlet private weak var indicatorLabel: UILabel!
    @IBOutlet private weak var bottomCommentUserImageView: UIImageView!
    @IBOutlet private weak var commentTextButton: UIButton!
    @IBOutlet private weak var singleLavelCommentView: UIView!
    @IBOutlet private weak var repliedCommentView: UIView!
    @IBOutlet private weak var userImageForRepliedMoreImageView: UIImageView!
    @IBOutlet private weak var repliedMoreLabel: UILabel!
    @IBOutlet private weak var repliedStack: UIStackView!
    
    //MARK:- Public Variables
    
    var didTapOnReplyComment: ((_ model: CommentCellViewModel)-> Void)? = nil
    var reloadMoreComment: (()-> Void)? = nil
    var tapOnVideoPost: ((_ videoUrl:String)-> Void)?
    var tapOnProfileImage: ((_ model: CommentCellViewModel)-> Void)?
    var didTapOnCommentActions: ((_ parentViewModel: CommentCellViewModel, _ viewModel: CommentCellViewModel, _ commentAction: CommentAction)-> Void)? = nil
    var fetchSubCommentsListData: ((_ model: CommentCellViewModel)-> Void)?
    
    var tapOnReactionImage: ((_ model: CommentCellViewModel)-> Void)?
    
    static var identifier: String = {
        return String(describing: FirstLevelCommentCell.self)
    }()
    var tableVieww:UITableView?
    var postDetailModel: PostListModel!

    //MARK:- Private Variables
    
//    private var tempData: [CommentNewModel] = []
    private var commentCellVM: CommentCellViewModel!
    private lazy var commentDetailsVMObj: PuurCommentDetailsViewModel = {
        return PuurCommentDetailsViewModel()
    }()
    
    //MARK:- View LifeCycle Methods
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        setInitialData()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
    //MARK:- Private Methods
    
    private func setInitialData() {
        userImageForRepliedMoreImageView.roundCorners(userImageForRepliedMoreImageView.frame.width/2.0)
        userImageView.roundCorners(userImageView.frame.width/2.0)
        bottomCommentUserImageView.roundCorners(bottomCommentUserImageView.frame.width/2.0)
        commentTextButton.borderWidth(borderWidth: 1.0, color: .lightGray)
        commentTextButton.roundCorners(commentTextButton.frame.height/2.0)
        singleLavelCommentView.isHidden = true
        repliedCommentView.isHidden = true
        indicatorLabel.isHidden = true
        userImageView.addTapGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            self.tapOnProfileImage?(self.commentCellVM)
        })
        
        userImageForRepliedMoreImageView.addTapGestureRecognizer(action: {[weak self] in
            guard let `self` = self else { return }
            self.tapOnProfileImage?(self.commentCellVM)
        })
    }
    
    private func pushToPostReactionListVC(id:String) {
        let reactionListVC = PostReactionListVC.instantiate(fromAppStoryboard: .FeedPost)
        reactionListVC.modalPresentationStyle = .overCurrentContext
        reactionListVC.model = postDetailModel
        reactionListVC.model._id = id
        reactionListVC.isForPost = false
        reactionListVC.isFromCommentDetails = true
        AppDelegate.shared.window?.rootViewController?.present(reactionListVC, animated: true)
    }
    
    private func loadMoreComments(commentCellVM: CommentCellViewModel) {
        self.repliedCommentView.isHidden = true
        for i in 0..<commentCellVM.replies.count {
            let commentData = commentCellVM.replies[i]
            showSubComments(commentCellVM: commentData)
        }
    }
    
    private func showSubComments(commentCellVM: CommentCellViewModel) {
        
        commentCellVM.commentLavel = .second

        let secondLevelCommentView = SecondAndThirdLevelCommentView(frame: CGRect(x: self.commentDisplayStackView.frame.origin.x, y: self.commentDisplayStackView.frame.origin.y, width: self.commentDisplayStackView.frame.width, height: 100.0))
        secondLevelCommentView.tablevieww = tableVieww
        secondLevelCommentView.postDetailModel = postDetailModel
        secondLevelCommentView.setData(commentCellVM: commentCellVM, postData: postDetailModel)

        self.commentDisplayStackView.translatesAutoresizingMaskIntoConstraints = false
        self.commentDisplayStackView.addArrangedSubview(secondLevelCommentView)

        secondLevelCommentView.didTapOnReplyComment = {[weak self] (model, tag) in
            guard let `self` = self else { return  }
            self.didTapOnReplyComment?(model)
        }

        secondLevelCommentView.reloadMoreComment = {[weak self] in
            guard let `self` = self else { return }
            self.reloadMoreComment?()
        }
        
        secondLevelCommentView.didTapOnCommentActions = {[weak self] (data, commentAction) in
            guard let `self` = self else { return  }
            self.didTapOnCommentActions?(commentCellVM, data, commentAction)
        }
        
        secondLevelCommentView.tapOnProfileImage = {[weak self] model in
            guard let `self` = self else { return }
            self.tapOnProfileImage?(self.commentCellVM)
        }
        
        secondLevelCommentView.fetchSubCommentsListData = {[weak self] model in
            guard let `self` = self else { return }
            self.fetchSubCommentsListData?(model)
        }
    }
    
    func setCellData(commentCellVM: CommentCellViewModel) {
        self.commentCellVM = commentCellVM
        let fullName = "\(UserModel.main.firstName) \(UserModel.main.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        self.bottomCommentUserImageView.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: placeholderImage)
       
        if UserModel.main.uid == commentCellVM.userID  {
            self.userImageView.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: placeholderImage)
            self.userImageForRepliedMoreImageView.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: placeholderImage)
        }else {
            let fullName = "\(commentCellVM.firstName) \(commentCellVM.lastName)"
            let placeholderImagee = UIImage.getCharImage(with: fullName.capitalized)
            self.userImageView.setImage_kf(imageString: commentCellVM.profilePicture ?? "", placeHolderImage: placeholderImagee)
            self.userImageForRepliedMoreImageView.setImage_kf(imageString: commentCellVM.profilePicture ?? "", placeHolderImage: placeholderImagee)
        }
        
        self.userImageView.alpha = commentCellVM.isHidden ? 0.5 : 1.0
        self.indicatorLabel.isHidden = commentCellVM.replies.isEmpty ? true : false
      
        self.commentDisplayStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
     
        let commentDisplayView = CommentDisplayView(frame: CGRect(x: self.commentDisplayStackView.frame.origin.x,
                                                                  y: self.commentDisplayStackView.frame.origin.y,
                                                                  width: self.commentDisplayStackView.frame.width,
                                                                  height: 200.0))
        commentDisplayView.setViewData(commentCellVM: commentCellVM)
        
        commentDisplayView.didTapOnReplyComment = {[weak self] (model, tag) in
            guard let `self` = self else { return  }
            self.didTapOnReplyComment?(model)
        }
        
        commentDisplayView.reloadMoreComment = {[weak self] in
            guard let `self` = self else { return }
            self.reloadMoreComment?()
        }
        
        commentDisplayView.playLoadVideo = {[weak self] videoURL in
            guard let `self` = self else { return  }
            self.tapOnVideoPost?(videoURL)
        }
        
        commentDisplayView.didTapOnCommentActions = {[weak self] (data, commentAction) in
            guard let `self` = self else { return  }
            self.didTapOnCommentActions?(commentCellVM, data, commentAction)
        }
        
        commentDisplayView.allReactionsTapHandler = {[weak self]  in
            guard let `self` = self else { return }
            self.pushToPostReactionListVC(id: commentCellVM.id)
          //  self.tapOnReactionImage?(self.commentCellVM)
        }
        
        self.commentDisplayStackView.translatesAutoresizingMaskIntoConstraints = false
        self.commentDisplayStackView.addArrangedSubview(commentDisplayView)
   
        let count:UIView? = commentDisplayStackView.subviews.count == 1 ? self.tableVieww : nil
            commentDisplayView.initiateRectionView(sourceView: count )
        
        
        let filterRepliesData = commentCellVM.replies.filter{$0.isExpand == true}
        
        if commentCellVM.isExpand || !filterRepliesData.isEmpty {
            if commentCellVM.replies.count < commentCellVM.commentCount {
                userImageForRepliedMoreImageView.isHidden = true
                self.repliedMoreLabel.font = AppFonts.SourceSansProSemiBold.withSize(13)
                self.repliedMoreLabel.textColor = AppColors.rgb101_98_98
                let repliesText = commentCellVM.replies.count == 1 ? "reply" : "replies"
                self.repliedMoreLabel.text = "View \(commentCellVM.commentCount - commentCellVM.replies.count) more \(repliesText)"
                //.attributedText = CommonClass.createCustom(firstText: commentCellVM.userName ?? "", secondText: "replied", third: ". \(commentCellVM.commentCount - commentCellVM.replies.count) replies")
                self.repliedCommentView.isHidden = false
            }else {
                self.repliedCommentView.isHidden = true
            }
            self.singleLavelCommentView.isHidden = true//false
            self.loadMoreComments(commentCellVM: commentCellVM)
        }else {
            printDebug(commentCellVM.replies.count)
            printDebug(commentCellVM.commentCount)
            if commentCellVM.commentCount > 1 {
                userImageForRepliedMoreImageView.isHidden = true
                self.repliedMoreLabel.font = AppFonts.SourceSansProSemiBold.withSize(13)
                self.repliedMoreLabel.textColor = AppColors.rgb101_98_98
                let repliesText = commentCellVM.commentCount == 1 ? "reply" : "replies"
                self.repliedMoreLabel.text = "View \(commentCellVM.commentCount + commentCellVM.localCommentCount) more \(repliesText)"
                //.attributedText = CommonClass.createCustom(firstText: commentCellVM.userName ?? "", secondText: "replied", third: ". \(commentCellVM.commentCount + commentCellVM.localCommentCount) replies")
                self.singleLavelCommentView.isHidden = true
                self.repliedCommentView.isHidden = false
            }else {
                self.repliedCommentView.isHidden = true
                if commentCellVM.replies.count > 0 {
                    self.singleLavelCommentView.isHidden = true//false
                }else {
                    self.singleLavelCommentView.isHidden = true
                }
                self.loadMoreComments(commentCellVM: commentCellVM)
            }
        }
        //commentDisplayView.initiateRectionView(sourceView: self.tableVieww)
    }
}

extension FirstLevelCommentCell {
    
    @IBAction func didTapOnCommentTextboxButton(_ sender: UIButton) {
        didTapOnReplyComment?(commentCellVM)
    }
    
    @IBAction func didTapOnMoreReplyButtonAction(_ sender: UIButton) {
        fetchSubCommentsListData?(commentCellVM)
    }
    
}

