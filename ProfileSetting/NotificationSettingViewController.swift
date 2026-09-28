//
//  NotificationSettingViewController.swift
//  Puur
//
//  Created by Aashima Anand on 01/02/21.
//

import UIKit

//NotificationSettingViewController
class NotificationSettingViewController: BaseVC {
    //MARK: IBOUTLETS
    @IBOutlet weak var backBtn: UIButton!
    @IBOutlet weak var notificationsHeadingLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    
    //MARK: PROPERTIES
    private var viewModel: NotificationSettingViewModel = NotificationSettingViewModel()
    //MARK: LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpView()
    }
    //MARK: PRIVATE FUNCTIONS
    private func setUpView() {
        backBtn.setImage(AppImages.icBack, for: .normal)
        notificationsHeadingLabel.text = LocalizedString.notifications.localized
//        notificationsHeadingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        notificationsHeadingLabel.textColor = AppColors.rgb35_31_32
        tableView.delegate = self
        tableView.dataSource = self
        tableView.registerCell(with: SwitchTableViewCell.self)
        tableView.registerHeaderFooter(with: TitleSubtitleHeaderView.self)
        tableView.showsVerticalScrollIndicator = false
        tableView.showsHorizontalScrollIndicator = false
    }
    //MARK: IBACTIONS
    
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
    }
    
}
//MARK: EXTENSIONS
extension NotificationSettingViewController: UITableViewDelegate, UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        return viewModel.numberOfSections()
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.numberOfRows(inSection: section)
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cellModel = viewModel.cellViewModelForIndexPath(indexPath)
        let cell = tableView.dequeueCell(with: SwitchTableViewCell.self)
        cell.configure(viewModel: cellModel, delegate: self)
        cell.switchPsh.isOn = viewModel.getValue(for: cellModel.type, action: cellModel.action)
        return cell
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let sectiontype = viewModel.getSectionTypeFor(section)
        let headerView = tableView.dequeueHeaderFooter(with: TitleSubtitleHeaderView.self)
        headerView.configure(type: sectiontype)
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 70
    }
}

extension NotificationSettingViewController: SwitchTableViewCellDelegate {
    
    func didToggleSetting(value: Bool, of type: NotificationSettingSwitchType, action: NotificationSettingSwitchAction) {
        
        viewModel.updateNotificationData(value: value, of: type, action: action)
                
        viewModel.updateAccount { [weak self] (completion) in
            guard let _self = self else { return }
            if !completion {
                _self.viewModel.updateNotificationData(value: !value, of: type, action: action)
                let indexPath = _self.viewModel.getSection(for: type, action: action)
                _self.tableView.reloadRows(at: [indexPath], with: .fade)
            }
        }
        
    }
    
}
// MARK: VIEWMODEL

final class NotificationSettingViewModel {

    fileprivate var sections: [NotificationSettingSwitchType] = [.reminder, .invitations,]
    //[.reminder, .invitations, .newsfeed, .newsAndOffers]
    
    private var notificationData: (
                        isPuurRemindersPushNotification: Bool,
                        isPuurRemindersEmailNotification: Bool,
                        isInvitationsPushNotification: Bool,
                        isInvitationsEmailNotification: Bool,
                        isNewsfeedPushNotification: Bool,
                        isNewsfeedEmailNotification: Bool,
                        isPuurNewsOffersPushNotification: Bool,
                        isPuurNewsOffersEmailNotification: Bool
    )
    
    init() {
        let currentUserData = UserModel.main
        notificationData.isInvitationsEmailNotification = currentUserData.isInvitationsEmailNotification
        notificationData.isInvitationsPushNotification = currentUserData.isInvitationsPushNotification
        
        notificationData.isPuurNewsOffersEmailNotification = currentUserData.isPuurNewsOffersEmailNotification
        notificationData.isPuurNewsOffersPushNotification = currentUserData.isPuurNewsOffersPushNotification
        
        notificationData.isNewsfeedEmailNotification = currentUserData.isNewsfeedEmailNotification
        notificationData.isNewsfeedPushNotification = currentUserData.isNewsfeedPushNotification
        
        notificationData.isPuurRemindersEmailNotification = currentUserData.isPuurRemindersEmailNotification
        notificationData.isPuurRemindersPushNotification = currentUserData.isPuurRemindersPushNotification
    }
    
    fileprivate func getSection(for type: NotificationSettingSwitchType, action: NotificationSettingSwitchAction) -> IndexPath {
        let section = sections.firstIndex(of: type)
        let row = action == .push ? 0 : 1
        return IndexPath(row: row, section: section ?? 0)
    }
    
    fileprivate func getValue(for type: NotificationSettingSwitchType, action: NotificationSettingSwitchAction) -> Bool {
        switch type {
        case .invitations:
            return action == .email ? notificationData.isInvitationsEmailNotification : notificationData.isInvitationsPushNotification
        case .newsAndOffers:
            return action == .email ? notificationData.isPuurNewsOffersEmailNotification : notificationData.isPuurNewsOffersPushNotification
        case .newsfeed:
            return action == .email ? notificationData.isNewsfeedEmailNotification : notificationData.isNewsfeedPushNotification
        case .reminder:
            return action == .email ? notificationData.isPuurRemindersEmailNotification : notificationData.isPuurRemindersPushNotification
        }
    }
    
    fileprivate func updateNotificationData(value: Bool,of type: NotificationSettingSwitchType, action: NotificationSettingSwitchAction) {
        switch type {
        case .invitations:
            if action == .email {
                notificationData.isInvitationsEmailNotification = value
            } else {
                notificationData.isInvitationsPushNotification = value
            }
        case .newsAndOffers:
            if action == .email {
                notificationData.isPuurNewsOffersEmailNotification = value
            } else {
                notificationData.isPuurNewsOffersPushNotification = value
            }
        case .newsfeed:
            if action == .email {
                notificationData.isNewsfeedEmailNotification = value
            } else {
                notificationData.isNewsfeedPushNotification = value
            }
        case .reminder:
            if action == .email {
                notificationData.isPuurRemindersEmailNotification = value
            } else {
                notificationData.isPuurRemindersPushNotification = value
            }
        }
    }
    
    func numberOfSections() -> Int {
        return sections.count
    }
    
    func numberOfRows(inSection: Int) -> Int {
        return 2
    }
    
    func cellViewModelForIndexPath(_ indexPath: IndexPath) -> SwitchTableViewCellViewModel {
        let action: NotificationSettingSwitchAction = indexPath.row == 0 ? .push : .email
        return SwitchTableViewCellViewModel(action: action, type: sections[indexPath.section] )
    }
    func getSectionTypeFor(_ section: Int) -> NotificationSettingSwitchType {
        return sections[section]
    }
    
    func updateAccount(completion : @escaping (Bool)->()) {
        
        let params : JSONDictionary = [
            ApiKey.isPuurRemindersPushNotification: notificationData.isPuurRemindersPushNotification,
            ApiKey.isPuurRemindersEmailNotification: notificationData.isPuurRemindersEmailNotification,
            ApiKey.isInvitationsPushNotification: notificationData.isInvitationsPushNotification,
            ApiKey.isInvitationsEmailNotification: notificationData.isInvitationsEmailNotification,
            ApiKey.isNewsfeedPushNotification: notificationData.isNewsfeedPushNotification,
            ApiKey.isNewsfeedEmailNotification: notificationData.isNewsfeedEmailNotification,
            ApiKey.isPuurNewsOffersPushNotification: notificationData.isPuurNewsOffersPushNotification,
            ApiKey.isPuurNewsOffersEmailNotification: notificationData.isPuurNewsOffersEmailNotification
        ]
                
        WebServices.updateUser(parameters: params, loader: false, success: { (json) in
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            completion(true)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: LocalizedString.sorryWeCouldntUpdateYourProfile.localized)
            completion(false)
        }
    }
    
}
