//
//  BlockUsersVC.swift
//  Puur
//
//  Created by Admin on 28/11/23.
//

import UIKit

class BlockUsersVC: BaseVC {
    
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var blockTableView: UITableView!
    @IBOutlet weak var emptyMsg: UILabel!
    
    //MARK:- Properties
    //=================
    var viewModel = BlockUserVM()
    var isAPiCalled=false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    private func initialSetup(){
        viewModel.delegate = self
        viewModel.getBlockList(userId: "")
        blockTableView.delegate = self
        blockTableView.dataSource = self
        
        titleLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(28.8)
        subTitleLabel.font = AppFonts.SourceSansProRegular.withSize(15.4)
        
        blockTableView.registerCell(with: BlockListCell.self)
        emptyMsg.font = AppFonts.SourceSansProSemiBold.withSize(15)
        emptyMsg.textColor = AppColors.rgb35_31_32_opacity
        emptyMsg.text = "No Blocked Users Yet"

    }
    
}

//MARK:- IBACTIONS
//================
extension BlockUsersVC{
    @IBAction func backBtnTap(_ sender: UIButton) {
        self.pop()
    }
}

//MARK:- TABLEVIEW DELEGATE DATASOURCE
//====================================
extension BlockUsersVC: UITableViewDelegate, UITableViewDataSource{
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let count = viewModel.userList.list.count
        return count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = blockTableView.dequeueCell(with: BlockListCell.self)
        cell.populateBlockData(userData: viewModel.userList.list[indexPath.row])
        
        cell.unblockTap = {[weak self] in
            guard let self else {return}
            let userData = self.viewModel.userList.list[indexPath.row]
            let name = self.viewModel.userList.list[indexPath.row].fullName.components(separatedBy: " ").first ?? ""
            
            self.showAlertWithUnBlock(title:"Unblock \(userData.fullName )?\n",
                                       msg: "If you unblock, \(name) will be able to see your posts, tag you, invite you to PUUR, and start a conversation with you.\n\nTags you and \(name) previously added to each other may be restored.",
                                       completion: {[weak self] index in
                guard let self else { return }
                if index == 1 {
                    viewModel.blockUnblockUser(userId: userData.Id , index: indexPath.row)
                }
            })
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        printDebug(indexPath.row)
    }
}


extension BlockUsersVC: BlockUserVMDelegate{
    func blockUsersList(list:BlockData){
        isAPiCalled = true
        if list.list.isEmpty{
            emptyMsg.isHidden = false
            blockTableView.isHidden = true
        }else{
            emptyMsg.isHidden = true
            blockTableView.isHidden = false
        }
        blockTableView.reloadData()
    }
    
    func blockFailed(msg:String){
        CommonFunctions.showToastWithMessage(msg)
    }
    
    func userUnblocked(index:Int){
        ChatHelper.unBlock(userId: viewModel.userList.list[index].Id, curUserId: UserModel.main.uid)
       // self.blockTableView.beginUpdates()
        viewModel.userList.list.remove(at: index)
        self.blockTableView.deleteRows(at: [IndexPath(row: index, section: 0)], with: .none)

        //self.blockTableView.endUpdates()
        
        if  viewModel.userList.list.isEmpty{
            emptyMsg.isHidden = false
            blockTableView.isHidden = true
        }else{
            emptyMsg.isHidden = true
            blockTableView.isHidden = false
        }
        blockTableView.reloadData()
    }
}
