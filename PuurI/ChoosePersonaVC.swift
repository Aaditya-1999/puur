//
//  ChoosePersonaVC.swift
//  Puur
//
//  Created by Admin on 04/07/25.
//

import UIKit

class ChoosePersonaVC: UIViewController {
    
    
    // MARK: - IBOutlets
    @IBOutlet weak var titleLAbel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var Emmaview: UIView!
    @IBOutlet weak var secondPersona: UIView!
    @IBOutlet weak var emaaImage: UIImageView!
    @IBOutlet weak var EmmaNameLabel: UILabel!
    @IBOutlet weak var secondPeronaImage: UIImageView!
    @IBOutlet weak var secondPersonaName: UILabel!
    @IBOutlet weak var continueButton: UIButton!
    
    
    // MARK: - Variables
    private enum SelectedPersona {
        case persona1
        case persona2
        case none
    }
    
    private var selectedPersona: SelectedPersona = .none
    var viewModel = ChoosePeronaVM()
    var isFromPickATimeSlot: Bool = false
    private var selectedUser: PuurIUsers?
    private var didApplyInitialStyles = false
    
    var repeatValue : Repeat = .na
    var finalTime : Date = Date()
    var selectedShift:DayState = .Flexible
    var isNeedToshowChnageDate:Bool = false

    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        if !didApplyInitialStyles {
            stylePersonaCard(view: Emmaview)
            stylePersonaCard(view: secondPersona)
            didApplyInitialStyles = true
        }
    }
    
}

// MARK: - Private functions
//===========================
extension ChoosePersonaVC    {
    // MARK: - UI Setup
    //=================
    private func setupUI() {
        viewModel.delegate = self
        viewModel.getPUURAIList(userId: "")
        EmmaNameLabel.font = AppFonts.SourceSansProSemiBold.withSize(16)
        secondPersonaName.font = AppFonts.SourceSansProSemiBold.withSize(16)
        titleLAbel.font = AppFonts.PlayfairDisplay_Bold.withSize(24)
        continueButton.isHidden = true
        backgroundViewShadows(to: Emmaview)
        backgroundViewShadows(to: secondPersona)

    }
    
    private func stylePersonaCard(view: UIView) {
        view.layer.cornerRadius = 5
        view.layer.masksToBounds = false
        view.backgroundColor = .white
    }
    
    private func gotProfileDetials(id: String) {
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        if environment == .dev{
          vc.userId = "68676b5f75ec77079e945016" //DEV
        }else if environment == .staging{
            vc.userId = "6891d5c01220c0706e177dcf" //QA
        }else{
            vc.userId = "6883cad38683dd6d047a85bb" //Prod
        }
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .OnlySlots
        vc.viewModel.isAI = true
        
        //vc.viewModel.slotsShift = self.selectedShift
        if isNeedToshowChnageDate{
            vc.viewModel.showChangeDate = true
            vc.viewModel.slotsShift = .Flexible
        }else{
            vc.viewModel.showChangeDate = false
        }
        vc.viewModel.date = self.finalTime
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
    
    
    private func backgroundViewShadows(to view: UIView) {
        view.layer.cornerRadius = 5
        view.layer.masksToBounds = false
        view.layer.shadowColor = UIColor.black.cgColor//UIColor.lightGray.cgColor
        view.layer.shadowOpacity = 0.2
        view.layer.shadowOffset = CGSize(width: 0, height: 6)
        view.layer.shadowRadius = 8
        view.layer.transform = CATransform3DMakeRotation(.pi / 180 * 3, 1, 0, 0)
    }
    
    private func buildUserDetails(for user: PuurIUsers, isOnline: Bool = false, isLogout: Bool = false) -> [String: Any] {
        var userDetails: [String: Any] = [:]
        userDetails[DatabaseNode.Users.deviceId.rawValue] = DeviceDetail.deviceId
        userDetails[DatabaseNode.Users.deviceToken.rawValue] = isLogout ? "" : DeviceDetail.deviceToken
        userDetails[DatabaseNode.Users.name.rawValue] = "\(user.firstName) \(user.lastName)"
        userDetails[DatabaseNode.Users.email.rawValue] = ""
        userDetails[DatabaseNode.Users.profilePic.rawValue] = user.profilePicture
        userDetails[DatabaseNode.Users.userId.rawValue] = user.Id
        userDetails[DatabaseNode.Users.DeviceType.rawValue] = "2"
        userDetails[DatabaseNode.Users.mobile.rawValue] = ""
        userDetails[DatabaseNode.Users.isPUURi.rawValue] = true
        userDetails[DatabaseNode.Users.online.rawValue] = isOnline ? isOnline : ChatHelper.timestamp
        return userDetails
    }
}




// MARK: - Actions
//=================
extension ChoosePersonaVC    {
    
    @IBAction func backButtonTap(_ sender: UIButton) {
        self.pop()
    }
    
    @IBAction func secondAItap(_ sender: UIButton) {
        
        selectedPersona = .persona2
        if viewModel.userListData.indices.contains(1) {
            selectedUser = viewModel.userListData[1]
        }
        
        // Highlight second persona view
        secondPersona.backgroundColor = AppColors.pickerSelection
        
        // Reset Emma view
        Emmaview.backgroundColor = .white
        backgroundViewShadows(to: Emmaview)

        
        // Enable continue button
        continueButton.isHidden = false
        continueButton.alpha = 1.0
    }
    
    
    @IBAction func emaaTap(_ sender: UIButton) {
        selectedPersona = .persona1
        if viewModel.userListData.indices.contains(0) {
            selectedUser = viewModel.userListData[0]
        }
        // Highlight Emma view
        Emmaview.backgroundColor = AppColors.pickerSelection
        
        // Reset second persona view
        secondPersona.backgroundColor = .white
        backgroundViewShadows(to: secondPersona)

        
        // Enable continue button
        continueButton.isHidden = false
        continueButton.alpha = 1.0
    }
    
    @IBAction func continueTap(_ sender: UIButton) {
        guard let user = selectedUser else { return }
        gotProfileDetials(id: user.Id)
    }
    
}

//MARK:- VIEWModel DELAGATE
//=========================
extension ChoosePersonaVC: ChoosePeronaDelegate {
    func usersList(list:[PuurIUsers]){
        for user in viewModel.userListData {
            let userDetails = buildUserDetails(for: user)
            ChatHelper.updateUserDetails(userId: user.Id, details: userDetails)
        }
        
        if list.indices.contains(0) {
            let first = list[0]
            EmmaNameLabel.text = first.firstName
            emaaImage.setImage_kf(imageString: first.profilePicture, placeHolderImage: #imageLiteral(resourceName: "icProfile"))
            
        }
        
        if list.indices.contains(1) {
            let second = list[1]
            secondPersonaName.text = second.firstName
            secondPeronaImage.setImage_kf(imageString: second.profilePicture, placeHolderImage: #imageLiteral(resourceName: "icProfile"))
            
        }
    }
    
    func Failed(msg:String){
        CommonFunctions.showToastWithMessage(msg)
    }
}
