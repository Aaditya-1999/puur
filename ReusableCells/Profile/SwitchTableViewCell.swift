//
//  SwitchTableViewCell.swift
//  Puur
//
//  Created by Aashima Anand on 01/02/21.
//

import UIKit
enum NotificationSettingSwitchAction {
    case email , push
}

enum NotificationSettingSwitchType {
    case reminder
    case invitations
    case newsfeed
    case newsAndOffers
    
    var title: String {
        switch self {
        case .reminder: return LocalizedString.PUURReminders.localized
        case .invitations: return LocalizedString.invitations.localized
        case .newsfeed: return LocalizedString.newsfeed.localized
        case .newsAndOffers: return LocalizedString.PUURNewsOffers.localized
        }
    }
    var subTitle: String {
        switch self {
        case .reminder: return LocalizedString.soYouWontMissYourPUUR.localized
        case .invitations: return LocalizedString.whenAnInvitationIsReceived.localized
        case .newsfeed: return LocalizedString.stayTunedWhenPeopleReactToYourActivities.localized
        case .newsAndOffers: return LocalizedString.newsPromosAndNewFeaturesForYou.localized
        }
    }
}
protocol SwitchTableViewCellDelegate: AnyObject {
    func didToggleSetting(value: Bool, of type: NotificationSettingSwitchType, action: NotificationSettingSwitchAction)
}

struct SwitchTableViewCellViewModel {
    var action: NotificationSettingSwitchAction
    var type: NotificationSettingSwitchType
}
//SwitchTableViewCell
class SwitchTableViewCell: UITableViewCell {
    //MARK: IBOUTLETS
    @IBOutlet weak var switchLabel: UILabel!
    @IBOutlet weak var switchPsh: UISwitch!
    //MARK: PROPERTIES
    private weak var delegate: SwitchTableViewCellDelegate!
    private var switchType: NotificationSettingSwitchType = .reminder
    private var switchAction: NotificationSettingSwitchAction = .push

    //MARK: LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
        switchLabel.font = AppFonts.SourceSansProRegular.withFixedSizeTwenty()//withSize(17)
        switchLabel.textColor = AppColors.rgb35_31_32
    }
    //MARK: FUNCTIONS
    func configure(viewModel: SwitchTableViewCellViewModel, delegate: SwitchTableViewCellDelegate) {
        switchLabel.text = viewModel.action == .push ? LocalizedString.pushNotification.localized : LocalizedString.emailNotification.localized
        switchType  = viewModel.type
        switchAction = viewModel.action
        self.delegate = delegate
    }
    //MARK: IBACTIONS
    @IBAction func switchTapped(_ sender: UISwitch) {
        delegate?.didToggleSetting(value: switchPsh.isOn, of: switchType, action: switchAction)
    }
    
}
//MARK: EXTENSIONS
