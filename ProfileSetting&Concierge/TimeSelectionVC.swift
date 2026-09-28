//
//  timeSelectionVC.swift
//  Puur
//
//  Created by Admin on 10/12/20.
//

import UIKit


class TimeSelectionVC: BaseVC {
    
    //MARK:- IBOutlets
    //=================
    @IBOutlet weak var timePicker: UIDatePicker!
    @IBOutlet weak var nextBtn: UIButton!
    @IBOutlet weak var timeMsgLabel: UILabel!
    
    //MARK:- Varibles
    //================
    fileprivate lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "hh:mm a"
        formatter.amSymbol = "AM"
        formatter.pmSymbol = "PM"
        formatter.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        return formatter
    }()
    
    fileprivate lazy var dateFormatter2: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeZone = NSTimeZone(name: "UTC") as TimeZone?
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
    
    var selectedMeridian: Meridian = .open
    var Twoselection = ""
   
    //MARK:- View Life cycle methods
    //===============================
    @IBAction func backBtn(_ sender: UIButton) {
        self.pop()
    }
    override func viewDidLoad() {
        super.viewDidLoad()
        if #available(iOS 13.4, *) {
           timePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        setupBorderColor()
        setupColors()
        setupFonts()
        setupText()
        timePicker.datePickerMode = .time
        timePicker.minuteInterval = 15
        setUpTimePicker()
        if selectedMeridian == .pm{
            timeMsgLabel.text = "What's the latest time you can PUUR?"
            let date = dateFormatter.date(from: "08:00 PM") ?? Date()
            timePicker.timeZone = AppDateFormatter.instance.customCurrentTimeZone
            timePicker.date = date
        }else{
            timePicker.timeZone = AppDateFormatter.instance.customCurrentTimeZone
            if Twoselection == "2"{
                timeMsgLabel.text = "What’s the earliest time you can PUUR?"
            }else{
                timeMsgLabel.text = "What’s the earliest time you can PUUR?"
            }
            let date = dateFormatter.date(from: "08:00 AM") ?? Date()
            timePicker.date = date 
        }
    }
    
    //MARK:- IBActions
    //===================
    @IBAction func nexttapped(_ sender: UIButton) {
        let earliestTime = timePicker.date.toString(dateFormat: "HH:mm")
        let timeZone = TimeZone.current.offsetFromUTC()
        let date = "2022-01-01"
        printDebug(date)
    
        if selectedMeridian == .am{
            
            SecondProfileSettingVM.shared.setupDataForStep3(earliestTime: "\(date)T\(earliestTime):00")
            SecondProfileSettingVM.shared.setupDataForStep4(latestTime: "\(date)T20:00:00")
            let vc = SyncCalendarVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
            navigationController?.pushViewController(vc, animated: true)
        }else {
            if Twoselection == "2"{
                guard let startDate = AppDateFormatter.instance.getUTCStringFromDateForPuurHours(date: timePicker.date)
                       else { return }
                printDebug(startDate)
                
                SecondProfileSettingVM.shared.setupDataForStep3(earliestTime: "\(date)T\(earliestTime):00")
                let vc = LatestTimeSelectionVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                printDebug(dateFormatter2.string(from: timePicker.date))
                vc.minimumDate = timePicker.date.plus(minutes: 30)
                vc.sMeridian = selectedMeridian
                navigationController?.pushViewController(vc, animated: true)
            }else{
                
                SecondProfileSettingVM.shared.setupDataForStep3(earliestTime: "\(date)T08:00:00")
                SecondProfileSettingVM.shared.setupDataForStep4(latestTime: "\(date)T\(earliestTime):00")
                let vc = SyncCalendarVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
                navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
}

//MARK:- Private functions
//===========================
extension TimeSelectionVC {
    private func setUpTimePicker() {
        let dateFormat = DateFormatter()
        dateFormat.dateFormat = "hh:mm a"
        dateFormat.amSymbol = "AM"
        dateFormat.pmSymbol = "PM"
        dateFormat.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        
        var min: Date?
        var max: Date?
        
        switch selectedMeridian {
        case .open, .am:
            min = dateFormat.date(from: "12:00 AM")
            max = dateFormat.date(from: "11:45 AM")
        case .pm:
            min = dateFormat.date(from: "12:00 PM")
            max = dateFormat.date(from: "11:45 PM")
        }
        
        timePicker.minimumDate = min
        timePicker.maximumDate = max
    }

    private func setupBorderColor() {
        nextBtn.borderWidth = 1
        nextBtn.borderColor = AppColors.rgb35_31_32
    }
    
    private func setupColors() {
        nextBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
    }
    
    private func setupFonts() {
        nextBtn.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
    }
    
    private func setupText() {
        nextBtn.setTitle(LocalizedString.next.localized.uppercased(), for: .normal)
    }
    
    private func makeTimeAccordingToTodayDate(date:Date) -> Date{
        var calendar = Calendar.current
        calendar.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        let components = calendar.dateComponents([.minute,.hour], from: date)
        return (calendar.date(bySettingHour: components.hour!, minute: components.minute!, second: 0, of: date))!
    }
}


extension UIDatePicker {

   func setDate(from string: String, format: String, animated: Bool = true) {

      let formater = DateFormatter()

      formater.dateFormat = format

      let date = formater.date(from: string) ?? Date()

      setDate(date, animated: animated)
   }
}
