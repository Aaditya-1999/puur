//
//  OnboardConciergeSelectSlotVC.swift
//  Puur
//
//  Created by Admin on 19/11/20.
//

import UIKit

protocol editMatch: NSObject {
    func editMatch(timeSlot: TimeSlotsModel)
}

//OnboardConciergeSelectSlotVC
class OnboardConciergeSelectSlotVC: BaseVC {
    //MARK: IBOUTLETS
    
    @IBOutlet weak var scrlview: UIScrollView!
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var hiNameeLabel: UILabel!
    @IBOutlet weak var pointsStack: UIStackView!
    @IBOutlet weak var ericaImg: UIImageView!
    @IBOutlet weak var ericaStack: UIStackView!
    @IBOutlet weak var ratingStack: UIStackView!
    @IBOutlet weak var palstack: UIStackView!
    @IBOutlet weak var ericaValueLabel: UILabel!
    @IBOutlet weak var ericaTextLabel: UILabel!
    @IBOutlet weak var ratingImg: UIImageView!
    @IBOutlet weak var ratingTextLabel: UILabel!
    @IBOutlet weak var ratingValueLabel: UILabel!
    @IBOutlet weak var palImg: UIImageView!
    @IBOutlet weak var palTextLabel: UILabel!
    @IBOutlet weak var palValueLabel: UILabel!
    @IBOutlet weak var userImg: UIImageView!
    @IBOutlet weak var userDescriptionLabel: UILabel!
    @IBOutlet weak var separatorImg: UIImageView!
    @IBOutlet weak var helpScroreTextLabel: UILabel!
    @IBOutlet weak var helpScoreValueLabel: UILabel!
    @IBOutlet weak var separatorImg2: UIImageView!
    @IBOutlet weak var todayLabel: UILabel!
    @IBOutlet weak var pickATimeLAbel: UILabel!
    @IBOutlet weak var changeDateButton: UIButton!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var collectionHeight: NSLayoutConstraint!
    @IBOutlet weak var rightArrowImg: UIImageView!
    @IBOutlet weak var lockImageView: UIImageView!
    @IBOutlet weak var emptyMsg: UILabel!
    
    //MARK: PROPERTIES
    var toolBar = UIToolbar()
    var datePicker  = UIDatePicker()
    var viewModel: OnboardConciergeSelectSlotViewModel!
    var isForEdit = false
    var startDate = Date()
    var enDate = Date()
    var selectedDate = Date()
    var message:ChatMessage!
    var lastMessage:ChatMessage?
    var isSlotUnavailable = false
    var selectMatch = false
    var updateType = 0
    var editType: EditType = .normal
    weak var delegate: editMatch?
    var isLocked = false
    var isFromCalendar = false
    var id=""
    var isDemo = false
    var userName:String?
    var isFromChat = false

    //MARK: LIFE CYCLE
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        
    }
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
    }
    //MARK: PRIVATE FUNCTIONS
    private func initialSetup() {
        
        ericaTextLabel.font = AppFonts.SourceSansProRegular.withSize(13)
        ratingTextLabel.font = AppFonts.SourceSansProRegular.withSize(13)
        palTextLabel.font = AppFonts.SourceSansProRegular.withSize(13)
       
        todayLabel.font = AppFonts.SourceSansProSemiBold.withSize(16)
        helpScroreTextLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        helpScoreValueLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        
        pickATimeLAbel.font = AppFonts.SourceSansProRegular.withSize(15)
        changeDateButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)

        emptyMsg.isHidden = true
        scrlview.isHidden = true
        setupXib()
        if isFromCalendar{
            getUserProfile(userId: viewModel.palInfo().id)
        }else{
            setUserData()
        }
    }
    
    func setupXib(){
        self.collectionView.registerCell(with: TimeSlotCollectionViewCell.self)
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
    }
    
    private func setUserData(){
        userDescriptionLabel.text = viewModel.palInfo().aboutMe
        hiNameeLabel.text = "Hi, I’m \(viewModel.palFirstName().capitalized)"
        ericaValueLabel.text = "\(viewModel.palInfo().eircaPoints ?? 0)"
        if viewModel.palInfo().averageRating?.count ?? 0 > 2 {
            ratingValueLabel.text = viewModel.palInfo().averageRating?.substring(to: 3)
        }else{
            ratingValueLabel.text = viewModel.palInfo().averageRating
        }
        palValueLabel.text = "\(viewModel.palInfo().yourPuurPals ?? 0)"
        helpScroreTextLabel.text = "\(viewModel.palFirstName()) has shown\ncompassion to others"
        let cc = ((viewModel.palInfo().compassionScore ?? 0)/2)
        if cc == 0 || cc > 1{
            self.helpScoreValueLabel.text = "\(cc) times"
        }else{
            self.helpScoreValueLabel.text = "\(cc) times"
        }
        
        let fullName = "\(UserModel.main.firstName) \(UserModel.main.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        
        userImg.setImage_kf(imageString: viewModel.profilePicture(), placeHolderImage: AppImages.icUserImglaceholder, loader: true)
        todayLabel.text = viewModel.fetchSlotDate()
//        collectionView.registerCell(with: TimeSlotCollectionViewCell.self)
//        collectionView.delegate = self
//        collectionView.dataSource = self
        lockOrUnlock()
        self.scrlview.isHidden = false
        collectionView.reloadData()
    }
    
    func showDatePicker(){
        let vc = DatePickerViewController.instantiate(fromAppStoryboard: .Congratulation)
        vc.selectedDate = self.selectedDate
        vc.modalPresentationStyle = .overCurrentContext
        vc.onDoneTap = { [weak self] (date) in
            guard let self = self else { return }
            self.selectedDate = date
//            if self.isFromCalendar{
//                self.viewModel.fetchTimeSlots(forDateTimestamp: Int(date.timeIntervalSince1970)*1000)
//            }else{
                let modifiedDate = Calendar.current.date(byAdding: .day, value: 0, to: date)
                self.viewModel.fetchTimeSlots(forDateTimestamp: Int(modifiedDate?.timeIntervalSince1970 ?? date.timeIntervalSince1970)*1000)
//            }
            self.todayLabel.text = self.viewModel.fetchSlotDate()
            self.lockOrUnlock()
        }
        self.navigationController?.present(vc, animated: true, completion: nil)
    }
    
    private func lockOrUnlock() {
        isLocked = !viewModel.compareDateWithSubscription()
        lockImageView.isHidden = !isLocked
    }
    
    
    //MARK: IBACTIONS
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
    @IBAction func changeDateTapped(_ sender: UIButton) {
        showDatePicker()
    }
    
    @IBAction func firstButtonTapped(_ sender: UIButton) {
        let vc = PushNotificationPermissionVC.instantiate(fromAppStoryboard: .ProfileSetting)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
}


//MARK: EXTENSIONS
// MARK: UICollectionViewDelegate, datasource
extension OnboardConciergeSelectSlotVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if viewModel.numberOfItems() == 0{
            collectionView.isHidden = true
            collectionView.showNoContent(message: "No slots found for this date    ")
            emptyMsg.text = "No slots found for this date    "
            emptyMsg.isHidden = false
            return viewModel.numberOfItems()
        }else{
            collectionView.isHidden =  false
            emptyMsg.isHidden = true
            collectionView.removeNoContent()
            return viewModel.numberOfItems()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(with: TimeSlotCollectionViewCell.self, for: indexPath)
       // printDebug("slots-->>>\(viewModel.dataForItem(indexpath: indexPath))")
        cell.configure(time: viewModel.parseDateToString(indexpath: indexPath))
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.width - 27) / 4
        let height = width * 0.45
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 9
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if isLocked{
            FlowManager.pushSubscriptionController()
        }else{
            if !viewModel.isSelectedSlotValid(indexpath: indexPath) {
                CommonFunctions.showToastWithMessage(LocalizedString.thisSlotIsNowUnavailable.localized)
                return
            }
            let slot = viewModel.fetchSelectedSlot(indexpath: indexPath)
            if !selectMatch {
                CommonFunctions.bookSlotConfirmation(viewController: self, slot: slot, isForEdit: isForEdit, message: message,lastChatMessage: lastMessage, pal: viewModel.palInfo(), isSlotUnavailable: isSlotUnavailable, updateType: updateType, editType: editType,id:id)
            }else {
                self.delegate?.editMatch(timeSlot: slot)
                self.pop()
            }
        }
    }
}

// MARK: OnboardConciergeSelectSlotViewModelDelegate
extension OnboardConciergeSelectSlotVC: OnboardConciergeSelectSlotViewModelDelegate, OnboardConciergeSelectSlotProtocol{
    func reloadSlots() {
        collectionView.reloadData()
        DispatchQueue.delay(0.5) { [weak self] in
            guard let self = self else { return }
            if self.viewModel.numberOfItems() == 0{
                self.collectionView.isHidden =  true
                self.emptyMsg.isHidden = false
            }else{
                self.collectionView.isHidden =  false
                self.emptyMsg.isHidden = true
                self.collectionHeight.constant = self.collectionView.contentSize.height + 30
                self.view.layoutIfNeeded()
            }
        }
        
    }
    
    func refreshSlotData() {
        self.viewModel.fetchTimeSlots(forDateTimestamp: Int(selectedDate.timeIntervalSince1970)*1000)
    }
}


extension OnboardConciergeSelectSlotVC {
    
    func getUserProfile(userId : String){
        let params : JSONDictionary = [ApiKey.userId : userId ]
        
        WebServices.getUserDetails(params: params,loader: true, success: { [weak self] (json) in
            let userProfileData = PUURPalModel(json: json[ApiKey.data])
            guard let self = self else {return}
            self.scrlview.isHidden = false
            self.userDescriptionLabel.text = self.viewModel.palInfo().aboutMe
            self.hiNameeLabel.text = "Hi, I’m \(self.viewModel.palFirstName())"
            self.ericaValueLabel.text = "\(userProfileData.eircaPoints ?? 0)"
            
            if userProfileData.averageRating?.count ?? 0 > 2 {
                self.ratingValueLabel.text = userProfileData.averageRating?.substring(to: 3)
            }else{
                self.ratingValueLabel.text = userProfileData.averageRating
            }
            
            //"\(Int(userProfileData.averageRating ?? 0))"
            self.palValueLabel.text = "\(userProfileData.yourPuurPals ?? 0)"
            self.helpScroreTextLabel.text = "\(self.viewModel.palFirstName()) has shown\ncompassion to others"
            let cc = ((userProfileData.eircaPoints ?? 0)/2)
            
            if cc == 0 || cc > 1{
                self.helpScoreValueLabel.text = "\(cc) times"
            }else{
                self.helpScoreValueLabel.text = "\(cc) time"
            }
            self.userImg.setImage_kf(imageString: self.viewModel.profilePicture(), placeHolderImage: AppImages.icUserImglaceholder, loader: true)
            self.todayLabel.text = self.viewModel.fetchSlotDate()
            self.lockOrUnlock()
            self.collectionView.reloadData()
        }) { (error, stat) in
            if error._domain == "USER_BLOCKED"{
                if !self.isFromChat{
                    self.pop()
                    CommonFunctions.showToastWithMessage("Profile not found.")
                }else{
                    let blockTitle = "Cannot View Profile"
                    let name =  self.userName ?? ""
                    let msg = "You have blocked \(name). To view this profile, please unblock this user first."
                    let alert = UIAlertController(title: blockTitle, message: msg, preferredStyle: .alert)
                    let unblock = UIAlertAction(title: "Unblock", style: .default) { [weak self] action in
                        guard let self else {return}
                        ChatHelper.unBlock(userId: userId, curUserId: UserModel.main.uid)
                        let params : JSONDictionary = [ApiKey.userId : userId , "isBlock":false ]
                        WebServices.blockUnblock(parameters: params, requireAccesstoken: true, success: { (json) in
                            CommonFunctions.showToastWithMessage("\(name) unblocked successfully.")
                            SocketIOManager.shared.emitBlockUser(params: ["opponentId" :userId,
                                                                            "blockedUser": false]) {status in}
                            self.getUserProfile(userId: userId)
                        }) { (error) -> (Void) in
                            printDebug(error.localizedDescription)
                        }
                    }
                    
                    let cancel = UIAlertAction(title: "Cancel", style: .cancel) { action in
                        self.pop()
                    }

                    alert.addAction(cancel)
                    alert.addAction(unblock)
                    alert.preferredAction = unblock
                    self.present(alert, animated: true, completion: nil)}
            }else{
                if stat == .unregisteredUser{
                    self.pop()
                    CommonFunctions.showToastWithMessage("User deleted")
                }else{
                    self.scrlview.isHidden = false
                    self.setUserData()
                }
                printDebug(error)
            }
        }
    }
    
}
