//
//  RecommendationVC.swift
//  Puur
//
//  Created by Admin on 17/03/25.
//

import UIKit

class RecommendationVC: BaseVC {
    
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var RCollectionView: UICollectionView!
    
    
    //MARK:- properties
    var viewModel = RecommendationVM()
    var widthh:CGFloat = 0
    
    //MARK:- View cycle
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    
    func initialSetup(){
        viewModel.delegate = self
        viewModel.getRecommendationList(userId: "")
        RCollectionView.registerCell(with: RecommendationCell.self)
        titleLabel.font = AppFonts.SourceSansProSemiBold.withSize(20)
        titleLabel.textColor = AppColors.navTitleColor
        RCollectionView.delegate = self
        RCollectionView.dataSource = self
    }
    
    
}

//MARK:- IBACTIONS
//=====================
extension RecommendationVC{
    @IBAction func backButtonTap(_ sender: UIButton) {
        self.pop()
    }
    
    
    private func openUserProfile(userId:String,profileMode:ProfileMode){
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = userId
        vc.isShowInviteButton = true
        vc.viewModel.viewType = profileMode
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
}


extension RecommendationVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView,
                        numberOfItemsInSection section: Int) -> Int {
        return viewModel.userListData.count
    }
    
    
    
    func collectionView(_ collectionView: UICollectionView,
                        cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(with: RecommendationCell.self, for: indexPath)
        let data = viewModel.userListData[indexPath.item]
        //cell.drawShadow(ofColor: AppColors.themeSeparator, radius: 5, offset: .zero, opacity: 0.3, cornerRadius: 1)

        cell.populateData(userData: data)
        cell.cellWidth.constant = (widthh)
        cell.didTap = { [weak self] in
            guard let self  else { return }
            self.openUserProfile(userId: data.Id,profileMode: .CompleteProfile)
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        sizeForItemAt indexPath: IndexPath) -> CGSize {
        
        let itemsPerRow: CGFloat = 2
        let sectionInsets = self.collectionView(collectionView, layout: collectionViewLayout, insetForSectionAt: indexPath.section)
        let spacing = self.collectionView(collectionView, layout: collectionViewLayout, minimumInteritemSpacingForSectionAt: indexPath.section)

        let totalSpacing = sectionInsets.left + sectionInsets.right + (spacing * (itemsPerRow - 1))
        let width = (collectionView.bounds.width - totalSpacing) / itemsPerRow
        let height: CGFloat = 278 // You can change this as needed
        widthh =  width
        return CGSize(width: floor(width), height: height)
    }

    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 5, left: 5, bottom: 0, right: 5)
    }
    
    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5 // Equal horizontal spacing between cells
    }

    func collectionView(_ collectionView: UICollectionView,
                        layout collectionViewLayout: UICollectionViewLayout,
                        minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 5 // Equal vertical spacing between rows
    }


    
    func collectionView(_ collectionView: UICollectionView,
                        didSelectItemAt indexPath: IndexPath) {
        printDebug("tapped")
        let data = viewModel.userListData[indexPath.item]
        self.openUserProfile(userId: data.Id,profileMode: .CompleteProfile)
    }
}

//MARK:- IBACTIONS
//=====================
extension RecommendationVC: RecommendationDelegate {
    func usersList(list:[RecommendationList]){
        RCollectionView.reloadData()
        printDebug(list)
        
    }
    func Failed(msg:String){
        CommonFunctions.showToastWithMessage(msg)
    }
}
