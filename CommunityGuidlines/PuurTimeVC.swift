//
//  PuurTimeVC.swift
//  Puur
//
//  Created by Admin on 21/11/20.
//


import UIKit

enum DayState:Int,CaseIterable{
 //   case ASAP = 0, Flexible, Morning, Afternoon, Evening, Puuri
    case Puuri = 0,ASAP, Flexible, Morning, Afternoon, Evening

    
    func returnStringValue()->String{
        switch self{
        case .Morning:
            return "Morning"
        case .Afternoon:
            return "Afternoon"
        case .Evening:
            return "Evening"
        case .Flexible:
            return "Flexible"
        case .ASAP:
            return "ASAP"
        case .Puuri:
            return "PUUR i"
        }
    }
    
    func getStartingHour() -> Int{
        switch self{
        case .Morning:
            return 5
        case .Evening:
            return 18
        case .Afternoon:
            return 12
        default:
            return 0
        }
    }
}

class PuurTimeVC: BaseVC {
    
    //MARK:- Varibles
    //==================
    private var startDate: Date!
    private var endDate: Date!
    private var nextTime = false
    private var selectedDate : Date = Date()
    private var selectedTime : Date?
    var selectedShift:DayState = .ASAP
    var selectedShiftIndex = 0
    var timeArray : [Date] = []
    var timeAsapArray: [Date] = []
    var asapArray : [Date] = []
    var filterTimeArray :[Date] = []
    private var checkAsapForTime = true
    private var checkAsapForDate = true
    private var shiftName = ""
    private var isNowSelected = false
    private let firstFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.setLocalizedDateFormatFromTemplate("eeeMMMd")
        return formatter
    }()
    private let secondFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter
    }()
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm:ssZ"
        return formatter
    }()
    
    private let finalFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"
        return formatter
    }()
    var shiftForToday = AppDateFormatter.instance.getDayState()
    var shiftsAfterToday:[DayState] = [.Puuri,.Flexible,.Morning,.Afternoon,.Evening]
    private var isAsapSelected = true
    private var repeatValue : Repeat = .na
    var viewModel = PuurTimeViewModel()
    var asapViewModel = NoShowViewModel()
    
    //MARK:- Outlets
    //====================
    @IBOutlet weak var pickerView: UIPickerView!
    @IBOutlet weak var doneBtn: UIButton!
    @IBOutlet weak var action: UILabel!
    @IBOutlet weak var pickaPUURLabel: UILabel!
    
    //MARK:- View Life Cycle Method
    //===============================
    override func viewDidLoad() {
        super.viewDidLoad()
        configurePicker()
        startDate =  CommonFunctions.utcToLocalDate(dateStr: UserModel.main.earliestTime, format: .yyyyMMddTHHmmssSSSZ) ?? Date()
                
        endDate = CommonFunctions.utcToLocalDate(dateStr: UserModel.main.latestTime, format: .yyyyMMddTHHmmssSSSZ) ?? Date()

        startDate = startDate.addingTimeInterval(19800)
        endDate = endDate.addingTimeInterval(19800)
        var myCalendar = Calendar.current
        myCalendar.timeZone = TimeZone(abbreviation: "UTC")!
        let startDateComponents = myCalendar.dateComponents([.day, .month, .year], from: startDate)
        let endDateComponents = myCalendar.dateComponents([.day, .month, .year], from: endDate)
        
        if startDateComponents.day != endDateComponents.day || startDateComponents.month != endDateComponents.month || startDateComponents.year != endDateComponents.year {
            let diff = endDateComponents.day! - startDateComponents.day!
            startDate = myCalendar.date(byAdding: .day, value: diff, to: startDate)
        }
        doneBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.tabBarController?.tabBar.isHidden = true
    }
    
    private func moveToPUURiSelecction(isPuurSession:Bool=false){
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
        vc.viewModel.showChangeDate = true
        vc.viewModel.date = self.selectedDate
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func doneTapped(_ sender: UIButton) {
        if AppDateFormatter.instance.isDateinThisDate(dateToBeChecked: selectedDate, inDate: Date()){
            if selectedShiftIndex == 0{
                moveToPUURiSelecction(isPuurSession: isNowSelected)
            }else if selectedShiftIndex == 1{
                if !UserModel.main.isCommunityCompleted {
                    CommonFunctions.showToastWithMessage("Please unlock your community first")
                        return
                }
                let date: Date = Date()
                if !AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: date){
                    let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
                    navigationController?.pushViewController(subscriptionVC, animated: true)
                    return
                }
                selectedShift = .ASAP
               let alert = UIAlertController(title: "PUUR ASAP",
                                              message: "We'll find a PUUR pal for you ASAP. Once a pal is found, you'll be joined in a chat to find a time to PUUR.",
                                              preferredStyle: UIAlertController.Style.alert)
                let cancelAction = UIAlertAction(title: LocalizedString.cancel.localized,
                                                 style: .cancel) { action in
                }
                
                let OKAction = UIAlertAction(title: "Awesome", style: .default) { action in
                    if UserModel.main.firstName.isBlank{
                       // CommonFunctions.showToastWithMessage("Please go to 👤 PROFILE to fill out your info before sending a PUUR ASAP request.")
                        
                        self.showAlert(title: "Name & Email Required",
                                  msg: "Please go to 👤 PROFILE to fill out your info before sending a PUUR ASAP request."){
                            self.navigationController?.popViewController(animated: true)
                        }
                        
                        
                    }else if !UserModel.main.isCommunityCompleted {
                        CommonFunctions.showToastWithMessage("Please unlock your community first")
                    }else{
                        self.asapViewModel.scheduleAsap(isScheduleAsap: true) { (json) in
                            let vc = PuurConciergeVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                            vc.currentScreenState = .asap
                            vc.hidesBottomBarWhenPushed = true
                            self.navigationController?.pushViewController(vc, animated: true)
                            
                        }
                    }
                }
                alert.addAction(cancelAction)
                alert.addAction(OKAction)
                alert.preferredAction = OKAction
                self.present(alert, animated: true, completion: nil)
            }else{
                selectedShift = shiftForToday[selectedShiftIndex]
                fetchPalList()
            }
        }else{
            selectedShift = shiftsAfterToday[selectedShiftIndex]
            if selectedShift == .Puuri{
                moveToPUURiSelecction(isPuurSession: true)
            }else{
                selectedDate =  AppDateFormatter.instance.setHoursMinSecToDatecurrent(hour: selectedShift.getStartingHour(), min: 0, sec: 0, toDate: selectedDate) ?? selectedDate
             fetchPalList()
            }
        }
    }
    
    private func fetchPalList(){
        viewModel.getPalsForTime(selectedDate: selectedDate, selectedShift: selectedShift) {[weak self] (json) in
            guard let self = self else{return}
            
            AnalyticsManager.shared.trackEvent(name: "PUUR_Invitation_Shift", parameters: [
                "Userid": UserModel.main.uid,
                "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)",
                "Shift": shiftName
            ])
            
            let vc = PicAPalVC.instantiate(fromAppStoryboard: .Community)
            vc.puurPalData = PuurPalDetailModel(json[ApiKey.data])
            vc.repeatValue = .na
            vc.finalTime = self.selectedDate
            vc.selectedShift = self.selectedShift
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func backTapped(_ sender: UIButton) {
        self.tabBarController?.tabBar.isHidden = false
        self.pop()
    }
    
}

//MARK:- Private Functions
//===========================
extension PuurTimeVC {
    private func configurePicker() {
        action.font = AppFonts.SourceSansProSemiBold.withSize(12)
        pickaPUURLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        pickerView.dataSource = self
        pickerView.delegate = self
    }
}

//MARK:- Picker View Methods
//=============================
extension PuurTimeVC : UIPickerViewDelegate, UIPickerViewDataSource{
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 2
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        if component == 0 {
            // Start from today (no "Now")
            let totalDays = Calendar.current.dateComponents([.day], from: Date(), to: Calendar.current.date(byAdding: .year, value: 1, to: Date())!).day!
            return totalDays + 1 // Today + remaining days
        } else {
            let isToday = AppDateFormatter.instance.isDateinThisDate(dateToBeChecked: selectedDate, inDate: Date())
            return isToday ? shiftForToday.count : shiftsAfterToday.count
        }
    }

    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        let now = Date()

        if component == 0 {
            isNowSelected = false // "Now" is removed

            if row == 0 {
                selectedDate = now // Today
            } else if row == 1 {
                selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: now)!
            } else {
                selectedDate = Calendar.current.date(byAdding: .day, value: row, to: now)!
            }

            pickerView.reloadComponent(1)
            pickerView.selectRow(0, inComponent: 1, animated: true)
            selectedShiftIndex = 0
            shiftName = ""
        } else {
            selectedShiftIndex = row
            let isToday = AppDateFormatter.instance.isDateinThisDate(dateToBeChecked: selectedDate, inDate: now)
            shiftName = isToday ? shiftForToday[row].returnStringValue() : shiftsAfterToday[row].returnStringValue()
        }
    }

    func pickerView(_ pickerView: UIPickerView,
                    rowHeightForComponent component: Int) -> CGFloat {
        return 50   // default is ~32–44
    }

    
    func pickerView(_ pickerView: UIPickerView, viewForRow row: Int, forComponent component: Int, reusing view: UIView?) -> UIView {
        let label = (view as? UILabel) ?? UILabel()
        label.font = AppFonts.SourceSansProRegular.withSize(21)
        label.textAlignment = .center

        let now = Date()

        if component == 0 {
            if row == 0 {
                label.text = "Today"
            } else if row == 1 {
                label.text = "Tomorrow"
            } else {
                let date = Calendar.current.date(byAdding: .day, value: row, to: now)!
                label.text = firstFormatter.string(from: date)
            }
        } else {
            if isNowSelected {
                let attributedText = NSMutableAttributedString(string: "PUUR i")
                attributedText.addAttribute(.foregroundColor, value: AppColors.puuriColor, range: NSRange(location: 5, length: 1))
                attributedText.addAttribute(.font, value: AppFonts.SourceSansProBold.withSize(21), range: NSRange(location: 5, length: 1))
                label.attributedText = attributedText
            } else {
                let isToday = AppDateFormatter.instance.isDateinThisDate(dateToBeChecked: selectedDate, inDate: now)
                let shift = isToday ? shiftForToday[row] : shiftsAfterToday[row]

                if shift == .Puuri {
                    let attributedText = NSMutableAttributedString(string: "PUUR i")
                    attributedText.addAttribute(.foregroundColor, value: AppColors.puuriColor, range: NSRange(location: 5, length: 1))
                    attributedText.addAttribute(.font, value: AppFonts.SourceSansProBold.withSize(21), range: NSRange(location: 5, length: 1))
                    label.attributedText = attributedText
                } else {
                    label.textColor = .label
                    label.text = shift.returnStringValue()
                }
            }
        }

        return label
    }

}

