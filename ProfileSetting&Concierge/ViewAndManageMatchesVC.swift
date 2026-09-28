//
//  ViewAndManageMatchesVC.swift
//  Puur
//
//  Created by Admin on 08/02/21.
//

import UIKit

class ViewAndManageMatchesVC: BaseVC {
    
    @IBOutlet weak var matchesTableView: UITableView!
    @IBOutlet weak var doneBtn: UIButton!
    @IBOutlet weak var subtitleLabel: UILabel!
    
    
    
    //    var matchesList: PuurPalDetailModel = PuurPalDetailModel()
    var matchesList: MatchesPalModel = MatchesPalModel()
    var model : PUURPalModel?
    var indexPath = IndexPath()
    var acceptArray = [Int]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
    }
    
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }
    
    private func initialSetup() {
        getUnseenNotificationCount()
        matchesTableView.delegate = self
        matchesTableView.dataSource = self
        matchesTableView.registerCell(with: ManageMatchesCell.self)
        if UserModel.main.remainToCompletePuurCounter > 0 {
            if UserModel.main.totalBookedPuurCounter > 1{
                subtitleLabel.text = "You have \(UserModel.main.totalBookedPuurCounter.toWords) existing bookings. Just need to book \((UserModel.main.remainToBookPuurCounter).toWords) more PUUR."
                
            }else{
                subtitleLabel.text = "You have \(UserModel.main.totalBookedPuurCounter.toWords) existing booking. Just need to book \((UserModel.main.remainToBookPuurCounter).toWords) more PUUR."
            }
        } else {
            subtitleLabel.text = "Respond to each invites. Tap “Edit” to change time"
        }
    }
    
    @IBAction func laterBtnAction(_ sender: UIButton) {
        AppDelegate.shared.makeRootToTabBarVC()
    }
    
    @IBAction func doneTapped(_ sender: UIButton) {
        guard !acceptArray.isEmpty else {
            CommonFunctions.showToastWithMessage("Please select at least 1 session.");return}
        var sessionSelected:[PUURPalModel] = []
        for index in acceptArray{
            sessionSelected.append(matchesList.pals[index])
        }
        postMultipleInvites(pals: sessionSelected)
    }
    
    func openUserProfile(id:String){
        let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
        vc.userId = id
        vc.isShowInviteButton = true
        vc.viewModel.viewType = .CompleteProfile
        if !id.isBlank{
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    func getUnseenNotificationCount() {
        
        WebServices.getUnseenNotificationCount(params: ["screenType":"HomePostList"], success: { (json) in
            UserModel.main.remainToCompletePuurCounter = json[ApiKey.data][ApiKey.remainToCompletePuurCounter].intValue
            UserModel.main.totalBookedPuurCounter = json[ApiKey.data][ApiKey.totalBookedPuurCounter].intValue
            UserModel.main.isFreeTrialSubscription = json[ApiKey.data]["isfreetrialuser"].boolValue
            UserModel.main.isSubscription = json[ApiKey.data]["isSubscribed"].boolValue
            UserModel.main.isCommunityCompleted = json[ApiKey.data]["isCommunityCompleted"].boolValue
            UserModel.main.remainToBookPuurCounter = json[ApiKey.data]["remainToBookPuurCounter"].intValue
            UserModel.main.masterclassThumbnailUrl = json[ApiKey.data]["masterclassThumbnailUrl"].stringValue
            if UserModel.main.remainToCompletePuurCounter > 0 {
                if UserModel.main.totalBookedPuurCounter > 1{
                    self.subtitleLabel.text = "You have \(UserModel.main.totalBookedPuurCounter.toWords) existing bookings. Just need to book \((UserModel.main.remainToBookPuurCounter).toWords) more PUUR."
                    
                }else{
                    self.subtitleLabel.text = "You have \(UserModel.main.totalBookedPuurCounter.toWords) existing booking. Just need to book \((UserModel.main.remainToBookPuurCounter).toWords) more PUUR."
                }
            }
        }) { (error, code) in
            //            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
        
    }
}

extension ViewAndManageMatchesVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return matchesList.pals.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(with: ManageMatchesCell.self)
        cell.populateDate(data: matchesList.pals[indexPath.row])
        if self.acceptArray.contains(indexPath.row) {
            cell.acceptBtn.backgroundColor = AppColors.pureBlack
            cell.acceptBtn.setTitleColor(AppColors.white, for: .normal)
        }else {
            cell.acceptBtn.backgroundColor = .clear
            cell.acceptBtn.setTitleColor(AppColors.coralPink, for: .normal)
        }
        cell.didTapOnLockBtn = {[weak self ] in
            guard let _self = self else {return}
            //let subscriptionVC = SubscriptionVC.instantiate(fromAppStoryboard: .Subscription)
            let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
            _self.navigationController?.pushViewController(subscriptionVC, animated: true)
        }
        cell.didTapOnImage = {[weak self] in
            self?.openUserProfile(id: self?.matchesList.pals[indexPath.row].id ?? "")
        }
        
        cell.didTapOnButton = { [weak self] button in
            guard self != nil else {
                return
            }
            
            switch button {
            case cell.acceptBtn:
                for index in 0..<(self!.matchesList.pals.count) {
                    self!.matchesList.pals[index].isSelectedAcceptBtn = false
                    self!.matchesList.pals[index].isSelectedEditBtn = false
                }
                if let index = self?.acceptArray.firstIndex(of: indexPath.row) {
                    self?.acceptArray.remove(at: index)
                }else {
                    self?.acceptArray.append(indexPath.row)
                }
                self!.matchesList.pals[indexPath.row].isSelectedAcceptBtn = true
                self!.doneBtn.tag = 0
                self!.model = self!.matchesList.pals[indexPath.row]
                self!.matchesTableView.reloadData()
                break
            case cell.editBtn:
                for index in 0..<(self!.matchesList.pals.count) {
                    self!.matchesList.pals[index].isSelectedAcceptBtn = false
                    self!.matchesList.pals[index].isSelectedEditBtn = false
                }
                self?.indexPath = indexPath
                self!.matchesList.pals[indexPath.row].isSelectedEditBtn = true
                self!.doneBtn.tag = 1
                self!.model = self!.matchesList.pals[indexPath.row]
                self?.editSlot()
                self!.matchesTableView.reloadData()
                break
            default:
                break
            }
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
    }
    
    private func editSlot() {
        let startTime = model?.startTime?.toTimeStamp()
        let vc = OnboardConciergeSelectSlotVC.instantiate(fromAppStoryboard: .Congratulation)
        vc.delegate = self
        vc.viewModel = OnboardConciergeSelectSlotViewModel(delegate: vc, pal: model ?? PUURPalModel(), datePicked: startTime ?? 0)
        vc.selectMatch = true
        vc.isFromCalendar = false
        navigationController?.pushViewController(vc, animated: true)
    }
}

extension ViewAndManageMatchesVC : editMatch {
    func editMatch(timeSlot: TimeSlotsModel) {
        matchesList.pals[indexPath.row].startTime = timeSlot.startTime
        matchesList.pals[indexPath.row].endTime = timeSlot.endTime
        matchesTableView.reloadRows(at: [indexPath], with: .none)
    }
}


// Hit network request
extension ViewAndManageMatchesVC{
    
    func postMultipleInvites(pals:[PUURPalModel]){
        
        var slots = [JSONDictionary]()
        
        for pal in pals{
            let selectedTimeSlot: JSONDictionary = [
                ApiKey.startTime: pal.startTime?.toTimeStamp() ?? 0,
                ApiKey.endTime: pal.endTime?.toTimeStamp() ?? 0
            ]
            //            let outerDict: JSONDictionary = [ApiKey.palId: pal.id,ApiKey.selectedTimeSlot:selectedTimeSlot]
            let outerDict: JSONDictionary = [ApiKey.palId: pal.id,ApiKey.startTime:pal.startTime?.toTimeStamp() ?? 0]
            slots.append(outerDict)
        }
        let params:JSONDictionary = [ApiKey.timeSlotsDetails:slots,ApiKey.repeatPuur:0]
        ProfileSettingVM.shared.setDataForPUURBooking(dict: params)
        if !UserModel.main.firstName.isBlank{
            if UserModel.main.profilepic.isBlank{
                let vc = ProfilePictureVC.instantiate(fromAppStoryboard: .ProfileSetting)
                self.navigationController?.pushViewController(vc, animated: true)
            }else if UserModel.main.email.isBlank{
                let vc = ProfileSettingEmailVC.instantiate(fromAppStoryboard: .ProfileSetting)
                vc.onboardingEmailFlow = false
                vc.isFromHome = false
                self.navigationController?.pushViewController(vc, animated: true)
            }else{
                WebServices.bookMultiplePuur(params: params) {[weak self] (response) in
                    guard let self = self else{return}
                    DispatchQueue.main.async {
//                        let vc = AsapPopupVC.instantiate(fromAppStoryboard: .Community)
//                        vc.type = .invite
//                        vc.isPuurIInvite = true
//                        self.navigationController?.pushViewController(vc, animated: true)
                        let vc = PuurConciergeVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                        vc.isEmmaUser = true
                        vc.currentScreenState = .asap
                        self.navigationController?.pushViewController(vc, animated: true)

                    }
                    let object = MultipleInviteModel(json: response)
                    
                    if object.data?.invalidTimeSlotsDetails.isEmpty ?? true{ } else{ }
                    self.saveEventsToCalendar(puurs: object.data?.validTimeSlotsDetails ?? [PUURModel](), pals: pals)
                } failure: { (error, code) in
                    CommonFunctions.showToastWithMessage(error.localizedDescription)
                }            }
        }else{
            let vc = ProfileSettingNameVC.instantiate(fromAppStoryboard: .ProfileSetting)
            vc.isFromHome = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    private func saveEventsToCalendar(puurs:[PUURModel],pals:[PUURPalModel]){
        let firstSlot = puurs.first?.startTime ?? Date()
        for puur in puurs{
            let status = puur.status
            var statusValue = ""
            if status == .accepted || status == .initiated{
                statusValue = "✅"
            }else if status == .invited {
                statusValue = "❓"
            }else if status == .declined || status == .expired{
                statusValue = "✖️"
            }else{
                statusValue = ""
            }
            let palName = puur.from == UserModel.main.uid ? puur.userName : puur.palName
            PUURCalendar.instance.saveEvent(status: statusValue, startDate: puur.startTime ?? Date(), endDate: puur.endTime ?? Date(), notes: puur.puurId, title: palName, puurID: puur.puurId,firstDate: firstSlot, completion: nil)
        }
    }
}

