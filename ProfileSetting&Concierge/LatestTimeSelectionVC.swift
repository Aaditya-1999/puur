//
//  latestTimeSelectionVC.swift
//  Puur
//
//  Created by Admin on 10/12/20.
//

import UIKit

class LatestTimeSelectionVC: BaseVC {

    @IBOutlet weak var latestTimePicker: UIDatePicker!
    @IBOutlet weak var nextBtn: UIButton!
    
    fileprivate lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm a"
        return formatter
    }()
    
    fileprivate lazy var dateFormatter2: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeZone = NSTimeZone(name: "UTC") as TimeZone?
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
    
    var minimumDate = Date()
    var sMeridian: Meridian = .open
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBorderColor()
        setupColors()
        setupFonts()
        setupText()
        if #available(iOS 13.4, *) {
            latestTimePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        setUpTimePicker()
        latestTimePicker.datePickerMode = .time
        latestTimePicker.minuteInterval = 15

    }
    
    
    @IBAction func nextTapped(_ sender: UIButton) {
        let timeZone = TimeZone.current.offsetFromUTC()
        let latestTime = latestTimePicker.date.toString(dateFormat: "HH:mm")
        let date = "2022-01-01"
//        SecondProfileSettingVM.shared.setupDataForStep4(latestTime: "\(date)T\(latestTime):00.000\(timeZone)")
        SecondProfileSettingVM.shared.setupDataForStep4(latestTime: "\(date)T\(latestTime):00")
        let vc = SyncCalendarVC.instantiate(fromAppStoryboard: .ProfileSettingAndConcierge)
        navigationController?.pushViewController(vc, animated: true)
    }
    
}

//MARK:- Private Functions
//===========================
extension LatestTimeSelectionVC {
    private func setupBorderColor() {
        nextBtn.borderWidth = 1
        nextBtn.borderColor = AppColors.rgb35_31_32
    }
    
    private func setupColors() {
        nextBtn.setTitleColor(AppColors.rgb35_31_32, for: .normal)
    }
    
    private func setupFonts() {
        nextBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)
    }
    
    private func setupText() {
        nextBtn.setTitle(LocalizedString.next.localized.uppercased(), for: .normal)
    }
    
    
    private func setUpTimePicker() {
//        let dateFormatter = DateFormatter()
//        dateFormatter.dateFormat = "HH:mm"
            let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "hh:mm a"
        dateFormatter.amSymbol = "AM"
        dateFormatter.pmSymbol = "PM"
        dateFormatter.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        latestTimePicker.timeZone = AppDateFormatter.instance.customCurrentTimeZone

        var max: Date?
        switch sMeridian {

        case .open:
            max = dateFormatter.date(from: "11:45 PM")
            latestTimePicker.minimumDate = dateFormatter.date(from: "12:00 PM") //setting min time to picker
            let date = dateFormatter.date(from: "08:00 PM") ?? Date()
            latestTimePicker.date = date
            latestTimePicker.maximumDate = max //setting max time to picker
        case .am:
            max = dateFormatter.date(from: "11:45 AM")
            latestTimePicker.minimumDate = minimumDate //setting min time to picker
            latestTimePicker.date = minimumDate
            latestTimePicker.maximumDate = max //setting max time to picker

        case .pm:
            max = dateFormatter.date(from: "11:45 PM")
            latestTimePicker.minimumDate = minimumDate //setting min time to picker
            latestTimePicker.date = minimumDate
            latestTimePicker.maximumDate = max //setting max time to picker

        }
    }
}
