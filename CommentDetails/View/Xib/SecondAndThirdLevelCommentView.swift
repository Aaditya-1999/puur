//
//  SecondAndThirdLevelCommentView.swift
//  CommentingDemo
//
//  Created by Bikramjeet Singh  on 07/06/23.
//

import UIKit
import Foundation

class SecondAndThirdLevelCommentView: UIView {
    
    //MARK:- IBOutlets
    
    @IBOutlet weak var commentDisplayStackView: UIStackView!
    @IBOutlet private var contentView: UIView!
    @IBOutlet private weak var repliedCommentView: UIView!
    @IBOutlet private weak var internalCommentsView: UIView!
    @IBOutlet private weak var userImageForRepliedMoreImageView: UIImageView!
    @IBOutlet private weak var repliedMoreLabel: UILabel!
    @IBOutlet private weak var userImageView: UIImageView!
    @IBOutlet private weak var userImageViewLeadingConstarints: NSLayoutConstraint!
    @IBOutlet private weak var bottomCommentUserImageView: UIImageView!
    @IBOutlet private weak var commentTextButton: UIButton!
    @IBOutlet private weak var singleLavelCommentView: UIView!
    @IBOutlet private weak var singleLavelCommentViewHeightConstraints: NSLayoutConstraint!
    @IBOutlet private weak var indicatorLabel: UILabel!
    @IBOutlet weak var repliedUserImageWidth: NSLayoutConstraint!
    
    //MARK:- Public Variables
    
    var didTapOnReplyComment: ((_ model: CommentCellViewModel, _ tag: Int)-> Void)? = nil
    var tapOnVideoPost: ((_ videoUrl:String)-> Void)?
    var reloadMoreComment: (()-> Void)? = nil
    var didTapOnCommentActions: ((_ viewModel: CommentCellViewModel, _ commentAction: CommentAction)-> Void)? = nil
    var tapOnProfileImage: ((_ model: CommentCellViewModel)-> Void)?
    var fetchSubCommentsListData: ((_ model: CommentCellViewModel)-> Void)?
    var tablevieww:UITableView?
    var postDetailModel: PostListModel!

    //MARK:- Private Variables
    
    private var commentCellVM: CommentCellViewModel!
    private let identifier: String = {
        return String(describing: SecondAndThirdLevelCommentView.self)
    }()
    
    //MARK:- View Lifecycle Methods
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    //MARK:- Private Methods
    
    private func commonInit() {
        Bundle.main.loadNibNamed(identifier, owner: self, options: nil)
        contentView.fixInView(self)
        setInitialData()
    }
    
   private func setInitialData() {
        userImageForRepliedMoreImageView.roundCorners(userImageForRepliedMoreImageView.frame.width/2.0)
        userImageView.roundCorners(userImageView.frame.width/2.0)
        bottomCommentUserImageView.roundCorners(bottomCommentUserImageView.frame.width/2.0)
        commentTextButton.borderWidth(borderWidth: 1.0, color: .lightGray)
        commentTextButton.roundCorners(commentTextButton.frame.height/2.0)
        indicatorLabel.isHidden = true
        userImageView.addTapGestureRecognizer(action: {[weak self] in
           guard let `self` = self else { return }
           self.tapOnProfileImage?(self.commentCellVM)
        })
    }
    
    private func loadMoreComments(commentCellVM: CommentCellViewModel) {

        for i in 0..<commentCellVM.replies.count {
            let data = commentCellVM.replies[i]
            if i == commentCellVM.replies.count {
                
            }
            self.repliedCommentView.isHidden = true
            showSubComments(commentCellVM: data)
        }
    }

    private func showSubComments(commentCellVM: CommentCellViewModel) {
        
        commentCellVM.commentLavel = .third

        let norecordView = SecondAndThirdLevelCommentView(frame: CGRect(x: self.commentDisplayStackView.frame.origin.x, y: self.commentDisplayStackView.frame.origin.y, width: self.commentDisplayStackView.frame.width, height: 100.0))


        norecordView.userImageViewLeadingConstarints.constant = 0.0
        norecordView.setData(commentCellVM: commentCellVM,postData: postDetailModel)

        self.commentDisplayStackView.translatesAutoresizingMaskIntoConstraints = false
        self.commentDisplayStackView.addArrangedSubview(norecordView)

        norecordView.didTapOnReplyComment = {[weak self] (model, tag) in
            guard let `self` = self else { return  }
            self.didTapOnReplyComment?(model, tag)
        }
        
        norecordView.didTapOnCommentActions = {[weak self] (data, commentAction) in
            guard let `self` = self else { return  }
            self.didTapOnCommentActions?(data, commentAction)
        }
    }
    
    private func pushToPostReactionListVC() {
        let reactionListVC = PostReactionListVC.instantiate(fromAppStoryboard: .FeedPost)
        reactionListVC.modalPresentationStyle = .overCurrentContext
        reactionListVC.model = postDetailModel
        reactionListVC.isForPost = false
        reactionListVC.isFromCommentDetails = true
        reactionListVC.model._id = commentCellVM.id
        
        AppDelegate.shared.window?.rootViewController?.present(reactionListVC, animated: true)
    }
    
    //MARK:- Public Methods
    
    func setData(commentCellVM: CommentCellViewModel,postData:PostListModel) {
        self.postDetailModel = postData
        self.commentCellVM = commentCellVM
        let fullName = "\(UserModel.main.firstName) \(UserModel.main.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        self.bottomCommentUserImageView.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: placeholderImage)
        if UserModel.main.uid == commentCellVM.userID  {
            self.userImageView.setImage_kf(imageString: UserModel.main.profilepic,
                                           placeHolderImage: placeholderImage)
            self.userImageForRepliedMoreImageView.setImage_kf(imageString: UserModel.main.profilepic,
                                                              placeHolderImage: placeholderImage)
        }else {
            let fullName = "\(commentCellVM.firstName) \(commentCellVM.lastName)"
            let placeholderImagee = UIImage.getCharImage(with: fullName.capitalized)

            self.userImageView.setImage_kf(imageString: commentCellVM.profilePicture ?? "", placeHolderImage: placeholderImagee)
            self.userImageForRepliedMoreImageView.setImage_kf(imageString: commentCellVM.profilePicture ?? "", placeHolderImage: placeholderImagee)
        }

        
        self.userImageView.alpha = commentCellVM.isHidden ? 0.5 : 1.0
                
        self.commentDisplayStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let commentDisplayView = CommentDisplayView(frame: CGRect(x: self.commentDisplayStackView.frame.origin.x, y: self.commentDisplayStackView.frame.origin.y, width: self.commentDisplayStackView.frame.width, height: 200.0))
                    
        commentDisplayView.setViewData(commentCellVM: commentCellVM)
        
        commentDisplayView.didTapOnReplyComment = {[weak self] (model, tag) in
            guard let `self` = self else { return  }
            //self.didTapOnReplyComment?(self.commentCellVM, tag)
            self.didTapOnReplyComment?(model, tag)
        }
        
        commentDisplayView.playLoadVideo = {[weak self] videoURL in
            guard let `self` = self else { return  }
            printDebug(videoURL)
        }
        
        commentDisplayView.didTapOnCommentActions = {[weak self] (data, commentAction) in
            guard let `self` = self else { return  }
            self.didTapOnCommentActions?(data, commentAction)
        }
        
        commentDisplayView.allReactionsTapHandler = {[weak self]  in
            guard let `self` = self else { return }
            self.pushToPostReactionListVC()
        }
        
        self.commentDisplayStackView.translatesAutoresizingMaskIntoConstraints = false
        self.commentDisplayStackView.addArrangedSubview(commentDisplayView)
        let count:UIView? = commentDisplayStackView.subviews.count == 1 ? self.tablevieww : nil
        //commentDisplayView.initiateRectionView(sourceView: count )

                
        printDebug(commentCellVM.isHidden)
        
        if commentCellVM.isExpand {
            if commentCellVM.replies.count > 1 {
                userImageForRepliedMoreImageView.isHidden = true
                self.singleLavelCommentView.isHidden = true//false
                if commentCellVM.replies.count < commentCellVM.commentCount {
                    userImageForRepliedMoreImageView.isHidden = true
                    self.repliedMoreLabel.font = AppFonts.SourceSansProSemiBold.withSize(13)
                    self.repliedMoreLabel.textColor = AppColors.rgb101_98_98
                    let repliesText = commentCellVM.replies.count == 1 ? "reply" : "replies"
                    self.repliedMoreLabel.text = "View \(commentCellVM.commentCount - commentCellVM.replies.count) more \(repliesText)"
                    // self.repliedMoreLabel.attributedText = CommonClass.createCustom(firstText: commentCellVM.userName ?? "", secondText: "replied", third: ". \(commentCellVM.commentCount - commentCellVM.replies.count) replies")
                    self.repliedCommentView.isHidden = false
                }else {
                    self.repliedCommentView.isHidden = true
                }
            }else {
                self.singleLavelCommentView.isHidden = true
                self.repliedCommentView.isHidden = true
            }
            self.loadMoreComments(commentCellVM: commentCellVM)
        }else {
            if commentCellVM.commentCount >= 1 {
                userImageForRepliedMoreImageView.isHidden = true
                self.repliedMoreLabel.font = AppFonts.SourceSansProSemiBold.withSize(13)
                self.repliedMoreLabel.textColor = AppColors.rgb101_98_98
                let repliesText = commentCellVM.commentCount == 1 ? "reply" : "replies"
                self.repliedMoreLabel.text = "View \(commentCellVM.commentCount + commentCellVM.localCommentCount) more \(repliesText)"
                //self.repliedMoreLabel.attributedText = CommonClass.createCustom(firstText: commentCellVM.userName ?? "", secondText: "replied", third: ". \(commentCellVM.commentCount + commentCellVM.localCommentCount) replies")
                self.singleLavelCommentView.isHidden = true
                self.repliedCommentView.isHidden = false
            }else {
                self.repliedCommentView.isHidden = true
                self.singleLavelCommentView.isHidden = true
                self.loadMoreComments(commentCellVM: commentCellVM)
            }
        }

    }
}

extension SecondAndThirdLevelCommentView {
    
    @IBAction func didTapOnCommentTextboxButton(_ sender: UIButton) {
        didTapOnReplyComment?(commentCellVM, sender.tag)
    }
    
    @IBAction func didTapOnMoreReplyButtonAction(_ sender: UIButton) {
        fetchSubCommentsListData?(commentCellVM)
    }
    
}
