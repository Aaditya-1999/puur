//
//  CongratulationsVC.swift
//  Puur
//
//  Created by Admin on 19/11/20.
//

import UIKit

class CongratulationsVC: BaseVC {
    //MARK:- Properties
    //===============
    var viewModel: CongratulationViewModel!
    //MARK:- Outlets
    //===============
    @IBOutlet weak var subTitleLabel: UILabel!
    @IBOutlet weak var choosePUURPalLabel: UILabel!
    @IBOutlet weak var congratulationsLabel: UILabel!
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var laterButton: UIButton!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var tableheight: NSLayoutConstraint!
    //MARK:- View Life Cycle Method
    //=============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    @IBAction func laterbuttonTapped(_ sender: UIButton) {
        AnalyticsManager.shared.trackEvent(name: "Tap_Later_Booking", parameters: [
            "Userid": UserModel.main.uid,
        ])
        AppDelegate.shared.makeRootToTabBarVC()
    }
    @IBAction func tyapedc(_ sender: Any) {
        viewModel.fetchPals()
    }
    @IBAction func backTapped(_ sender: UIButton) {
        self.pop()
//        AppDelegate.shared.resetRootViewController()
    }
}

extension CongratulationsVC {
    private func initialSetup() {
        setFonts()
        setColors()
        setTexts()
        registerCell()
        backButton.isHidden = !UserModel.main.isFirstPuurScheduled
        congratulationsLabel.isHidden = UserModel.main.isFirstPuurScheduled
    }
    
    private func setFonts() {
        congratulationsLabel.font = AppFonts.SourceSansProBold.withSize(12)
        subTitleLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        choosePUURPalLabel.font = AppFonts.SourceSansProRegular.withSize(17)
    }
    
    private func setColors() {
        congratulationsLabel.textColor = AppColors.rgb49_50_53
        subTitleLabel.textColor = AppColors.rgb35_31_32
        choosePUURPalLabel.textColor = AppColors.rgb49_50_53
    }
    
   
    private func setTexts() {
        let subtitle = UserModel.main.isFirstPuurScheduled ? LocalizedString.letsBookYourPUUR.localized : LocalizedString.masterClassCompletedLetBookYourPUUR.localized
        subTitleLabel.text = subtitle
        choosePUURPalLabel.text = LocalizedString.chooseAPuurPal.localized
        congratulationsLabel.text = LocalizedString.congratulations.localized.uppercased()
    }
    private func registerCell() {
        tableView.registerCell(with: PickAPalFirstWeekTableViewCell.self)
        tableView.delegate = self
        tableView.dataSource = self
    }
    
}

// MARK: EXTENSIONS
// MARK: UITableViewDelegate & Datasource
extension CongratulationsVC: UITableViewDelegate, UITableViewDataSource, PickAPalFirstWeekTableViewCellDelegate{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return viewModel.numberOfRows()
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueCell(with: PickAPalFirstWeekTableViewCell.self)
        cell.indexPath = indexPath
        cell.configure(with: viewModel.palFor(indexPath: indexPath))
        cell.unlockTap = { 
            FlowManager.pushSubscriptionController()
        }
        cell.delegate = self
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 138
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: viewModel.palFor(indexPath: indexPath).palSlots[0].startTime){
            AnalyticsManager.shared.trackEvent(name: "MaleFemaleSlotsBooked", parameters: [
                "Userid": UserModel.main.uid,
            ])
            let vc = OnboardConciergeSelectSlotVC.instantiate(fromAppStoryboard: .Congratulation)
            vc.selectedDate = CommonFunctions.utcToLocalDate(dateStr: viewModel.pals[indexPath.row].palSlots[0].startTime, format: .yyyyMMddTHHmmssSSSZ) ?? Date()
            vc.viewModel = OnboardConciergeSelectSlotViewModel(delegate: vc, pal: viewModel.palFor(indexPath: indexPath), datePicked: viewModel.pals[indexPath.row].palSlots[0].startTime.toTimeStamp(),isFromDemo: true)
            self.navigationController?.pushViewController(vc, animated: true)
        }else{
            FlowManager.pushSubscriptionController()
        }
    }
    
    func proceedToSlotBooking(slot: TimeSlotsModel,indexPath:IndexPath) {
        CommonFunctions.bookSlotConfirmation(viewController: self, slot: slot, isForEdit: false, message: nil, startTime: Date(), endTime: Date(), pal: viewModel.pals[indexPath.row], isSlotUnavailable: false)
    }
}

extension CongratulationsVC: CongratulationViewModelDelegate {
    func reloadData() {
        self.tableheight.constant = CGFloat((viewModel.numberOfRows() * 138) + 50)
        if viewModel.numberOfRows() == 0 {
            tableView.showNoContent(message: "No Senior Pals available")
        }else {
            tableView.removeNoContent()
        }
        tableView.reloadData()
    }
}


// MARK: VIEWMODEL
// MARK: CongratulationViewModel
protocol CongratulationViewModelDelegate: AnyObject {
    func reloadData()
}

final class CongratulationViewModel {
    var pals: [PUURPalModel] = []
    weak var delegate : CongratulationViewModelDelegate?
    
    init(delegate: CongratulationViewModelDelegate)
     {
        self.delegate = delegate
        fetchPals()
    }
     func fetchPals() {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
//        WebServices.getPalsForFirstWeek(loader: true, success: { [weak self] (pals) in
         WebServices.getMaleFemalePals(loader: true, success: { [weak self] (pals) in
         guard let self = self else { return }
            self.pals = pals
            self.delegate?.reloadData()
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }

    }
    func numberOfRows() -> Int {
        return pals.count
    }
    
    func palFor(indexPath: IndexPath) -> PUURPalModel {
        return pals[indexPath.row]
    }
}
