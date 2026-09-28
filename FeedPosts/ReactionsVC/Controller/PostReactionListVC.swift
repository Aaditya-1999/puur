//
//  PostReactionListVC.swift
//  Puur
//
//  Created by appinventiv on 08/06/23.
//

import UIKit

protocol ShowReactionView: NSObject{
    func isDismissView()
    func pushNewVC(id:String)
}

class ReactionModel {
    var id: Int
    var reactionTitle: String
    var reactionCount: Int
    var reactionImage: String
    var isSelected: Bool = false
    
    init(id: Int, reactionTitle: String, reactionCount: Int, reactionImage: String, isSelected: Bool = false) {
        self.id = id
        self.reactionTitle = reactionTitle
        self.reactionCount = reactionCount
        self.reactionImage = reactionImage
        self.isSelected = isSelected
    }
    
}

class PostReactionListVC: BaseVC {
    
    //MARK: - IBOutelets
    
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var reactionsCollectionView: UICollectionView!
    
    //MARK: - Private Properties
    
    private lazy var viewModel: PostReactionListVM = {
        return PostReactionListVM()
    }()
    private var reactionListModel: [ReactionModel] = []
    private var totalReactionCount: Int = 0
    weak var delegate: ShowReactionView?
    var isForPost=true
    var isFromCommentDetails=false
    //MARK: - Public Properties
    
    var model: PostListModel!
    
    //MARK: - View Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupTableView()
        self.setupCollectionView()
        if isForPost{
            self.getReactionLists()
        }else{
            self.fetchcommentReactionsListData()
        }
    }
    
    
    //MARK: - Private Methods
    
    private func setIntialData() {
        reactionListModel.removeAll()
        self.totalReactionCount = viewModel.totoalThumpsUp + viewModel.totalAngry + viewModel.totalCare + viewModel.totalLike + viewModel.totalWow + viewModel.totalSad + viewModel.totalHaha
        
        reactionListModel.append(ReactionModel(id: 0, reactionTitle: "all", reactionCount: totalReactionCount, reactionImage: "all", isSelected: true))
        
        if viewModel.totalLike != 0 {
            reactionListModel.append(ReactionModel(id: 1, reactionTitle: "like", reactionCount: viewModel.totalLike , reactionImage: "like"))
        }
        
        if viewModel.totalCare != 0 {
            reactionListModel.append(ReactionModel(id: 2, reactionTitle: "care", reactionCount: viewModel.totalCare , reactionImage: "care"))
        }
        
        if viewModel.totalHaha != 0 {
            reactionListModel.append(ReactionModel(id: 3, reactionTitle: "haha", reactionCount: viewModel.totalHaha , reactionImage: "haha"))
        }
        
        if viewModel.totalWow != 0 {
            reactionListModel.append(ReactionModel(id: 4, reactionTitle: "wow", reactionCount: viewModel.totalWow , reactionImage: "wow"))
        }
        
        if viewModel.totoalThumpsUp != 0 {
            reactionListModel.append(ReactionModel(id: 5, reactionTitle: "thumpsup", reactionCount: viewModel.totoalThumpsUp , reactionImage: "thumpsup"))
        }
        
        if viewModel.totalAngry != 0 {
            reactionListModel.append(ReactionModel(id: 6, reactionTitle: "angry", reactionCount: viewModel.totalAngry , reactionImage: "angry"))
        }
        
        if viewModel.totalSad != 0 {
            reactionListModel.append(ReactionModel(id: 7, reactionTitle: "sad", reactionCount: viewModel.totalSad , reactionImage: "sad"))
        }
        
        reactionsCollectionView.reloadData()
    }
    
    private func setupTableView() {
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.registerCell(with: ReactionTVCell.self)
    }
    
    private func setupCollectionView() {
        // self.reactionsCollectionView.addBottomDropShadow()
        
        self.reactionsCollectionView.delegate = self
        self.reactionsCollectionView.dataSource = self
        self.reactionsCollectionView.register(UINib(nibName: "ReactionCVCell", bundle: nil), forCellWithReuseIdentifier: "ReactionCVCell")
    }
    
    private func getReactionLists() {
        if let postID = model._id {
            viewModel.fetchPostReactionsListData(postId: postID, page: 1, shouldAppend: true)
            viewModel.responseCompletionBlock = {[weak self] in
                guard let `self` = self else { return }
                DispatchQueue.main.async {
                    self.setIntialData()
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    private func fetchcommentReactionsListData() {
        if let postID = model._id {
            viewModel.fetchcommentReactionsListData(postId: postID, page: 1, shouldAppend: true)
            viewModel.responseCompletionBlock = {[weak self] in
                guard let `self` = self else { return }
                DispatchQueue.main.async {
                    self.setIntialData()
                    self.tableView.reloadData()
                }
            }
        }
    }
    
    private func pushToUserProfileVC(userID: String) {
        if isFromCommentDetails{
            pushNewVC(id: userID)
        }else{
            self.dismiss(animated: true)
            self.delegate?.pushNewVC(id: userID)
        }
        
    }
    
    private func pushToSubscriptionVC() {
        let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
        subscriptionVC.hidesBottomBarWhenPushed = true
        self.navigationController?.pushViewController(subscriptionVC, animated: true)
    }
    
    func pushNewVC(id: String) {
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = id
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    @IBAction private func dismissTapped(_ sender: UIButton) {
        self.delegate?.isDismissView()
        self.dismiss(animated: true)
    }
    
}

//MARK: - UITableViewDataSource Methods

extension PostReactionListVC: UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.viewModel.getListCount()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: ReactionTVCell  = tableView.dequeueCell(with: ReactionTVCell.self, indexPath: indexPath)
        //cell.palErisaLikesStack.isHidden = true
        cell.configCell(viewModel: self.viewModel.getReactionVm(at: indexPath.row))
        return cell
    }
    
}

//MARK: - UITableViewDelegate Methods

extension PostReactionListVC: UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        let reactionVm = viewModel.getReactionVm(at: indexPath.row)
        let userID = reactionVm.userID
        
        if userID == UserModel.main.uid {
            self.pushToUserProfileVC(userID: userID)
            return
        }
        
        if reactionVm.friendShipStatus == .invited {
            self.pushToUserProfileVC(userID: userID)
            return
        } else if reactionVm.friendShipStatus == .puurPal {
            self.pushToUserProfileVC(userID: userID)
            return
        }else{
            if !UserModel.main.hasPurchasedSubscription && !UserModel.main.isFreeTrialSubscription {
                self.showAlert(title: "Subscription Expired 🔒", msg: "To invite this member, you need to purchase a subscription. Go to Profile -> Subscription.", {
                    return
                })
            }
            if reactionVm.palCount > 3 || UserModel.main.isCommunityCompleted {
                self.pushToUserProfileVC(userID: userID)
                return
            } else {
                self.showAlert(title: "Community Locked 🔒", msg: "To invite this member, you need to unlock the community first. See the black banner on HOME.", {
                    return
                })
            }
            
        }
    }
}

//MARK: - UICollectionViewDataSource Methods

extension PostReactionListVC: UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return reactionListModel.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell: ReactionCVCell = collectionView.dequeueReusableCell(withReuseIdentifier: "ReactionCVCell", for: indexPath) as? ReactionCVCell else { return UICollectionViewCell()}
        cell.setCellData(model: reactionListModel[indexPath.row], index: indexPath.row)
        return cell
    }
    
}

//MARK: - UICollectionViewDelegate Methods

extension PostReactionListVC: UICollectionViewDelegate, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let padding: CGFloat =  10
        let totalCount: CGFloat = 7//CGFloat(reactionListModel.count + 1)
        let collectionViewSize = collectionView.frame.size.width - padding
        return CGSize(width: collectionViewSize/totalCount, height: 57.0)
    }
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        reactionListModel.forEach{$0.isSelected = false}
        reactionListModel[indexPath.row].isSelected = true
        self.viewModel.filterReactionList(id: reactionListModel[indexPath.row].id, type: reactionListModel[indexPath.row].reactionTitle)
        collectionView.reloadData()
        self.tableView.reloadData()
    }
    
}
