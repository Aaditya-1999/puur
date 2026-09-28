//
//  MyPuurHoursVC.swift
//  Puur
//
//  Created by Admin on 14/01/21.
//

import UIKit
import SwiftyJSON

class MyPuurHoursVC: BaseVC {
    
    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var earliestTimeLabel: UILabel!
    @IBOutlet weak var latestTimeLabel: UILabel!
    @IBOutlet weak var svBtn: UIButton!
    @IBOutlet weak var tol: UILabel!
    
    @IBOutlet weak var from: UILabel!
    @IBOutlet weak var subHeading: UILabel!
    var offSet:TimeInterval{
        return TimeZone.current.daylightSavingTimeOffset()
    }

    
    var earliestTime = Date()
    var latestTime = Date()
    var datePicker = UIDatePicker()
    var toolBar = UIToolbar()
    var earliestSelect = false
    var latestTimeSelected = false
    var viewModel = EditAccountInfoVM()
    
    var puurHoursEarliestTime=Date()
    var puurHoursLatestTime=Date()
    
    //MARK:- View Life cycle
    //========================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        svBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(18)
        subHeading.font = AppFonts.SourceSansProRegular.withSize(15)
        
        from.font = AppFonts.SourceSansProRegular.withSize(18)
        tol.font = AppFonts.SourceSansProRegular.withSize(18)
        earliestTimeLabel.font = AppFonts.SourceSansProRegular.withSize(18)
        latestTimeLabel.font = AppFonts.SourceSansProRegular.withSize(18)
        
        let earliestTimeTapped = UITapGestureRecognizer(target: self, action: #selector(earliestBtnTapped(_:)))
        earliestTimeLabel.isUserInteractionEnabled = true
        earliestTimeLabel.addGestureRecognizer(earliestTimeTapped)
        
        let latestTimeTapped = UITapGestureRecognizer(target: self, action: #selector(latestBtnTapped(_:)))
        latestTimeLabel.isUserInteractionEnabled = true
        latestTimeLabel.addGestureRecognizer(latestTimeTapped)
        printDebug("CurrentTimezone:--\(TimeZone.current)\n")
        
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
           let touch = touches.first
           if touch?.view != datePicker{
            toolBar.removeFromSuperview()
            datePicker.removeFromSuperview()
           }
       }
    
    //MARK:- IBActions
    @IBAction func backBtnTapped(_ sender: UIButton) {
        toolBar.removeFromSuperview()
        datePicker.removeFromSuperview()
        self.pop()
    }
    
    
    @IBAction func latestBtnTapped(_ sender: UIButton) {
        toolBar.removeFromSuperview()
        datePicker.removeFromSuperview()
        openTimePicker(status: 1,title: "To")
    }
    
    
    @IBAction func earliestBtnTapped(_ sender: UIButton) {
        toolBar.removeFromSuperview()
        datePicker.removeFromSuperview()
        openTimePicker(status: 0,title: "From")
    }
    
    @IBAction func saveBtnTapped(_ sender: UIButton) {
        var finalEarliestTime = 0
        var finalLatestTime = 0
      
        if earliestSelect && !latestTimeSelected{
            guard let startDate = AppDateFormatter.instance.getUTCStringFromDateForPuurHours(date: earliestTime) else {return}
            finalEarliestTime = startDate.convertDateStringToTimestamp()
            
        }else if !earliestSelect && latestTimeSelected{
            guard let endDate = AppDateFormatter.instance.getUTCStringFromDateForPuurHours(date: latestTime) else { return }
            finalLatestTime = endDate.convertDateStringToTimestamp()

            
        }else if !earliestSelect && !latestTimeSelected{
            self.pop()
            return
            
        }else if earliestSelect && latestTimeSelected{
            guard let startDate = AppDateFormatter.instance.getUTCStringFromDateForPuurHours(date: earliestTime), let endDate = AppDateFormatter.instance.getUTCStringFromDateForPuurHours(date: latestTime) else { return }
            printDebug("\(startDate)--\(endDate)")
            
            finalEarliestTime = startDate.convertDateStringToTimestamp()//toPuurHoursTimeStamp()
            finalLatestTime = endDate.convertDateStringToTimestamp()//toPuurHoursTimeStamp()
        }
        var params = JSONDictionary()
        if !latestTimeSelected{
            params = [ApiKey.earliestPuurTime:finalEarliestTime]
        }else if !earliestSelect{
            params = [ApiKey.latestPuurTime:finalLatestTime ]
        }else{
            params = [ApiKey.latestPuurTime:finalLatestTime,
                   ApiKey.earliestPuurTime : finalEarliestTime]
        }
        
        viewModel.editAccount(params: params, complition: { (value) in
            if value {
                AnalyticsManager.shared.trackEvent(name: "Set_PUUR_Hours", parameters: [
                    "Userid": UserModel.main.uid,
                    "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
                ])
                self.navigationController?.popToRootViewController(animated: true)
            }
        })
    }
    
    

    
    @objc func onDoneButtonClick() {
        earliestTime = datePicker.date
        let time = AppDateFormatter.instance.getTime(date: earliestTime) //Formatter.string(from: earliestTime)
        earliestTimeLabel.text = time
        toolBar.removeFromSuperview()
        datePicker.removeFromSuperview()
        earliestSelect = true
    }
    
    @objc func onDoneLatestButtonClick() {
        latestTime = datePicker.date
        let time = AppDateFormatter.instance.getTime(date: latestTime) // Formatter.string(from: latestTime)
        latestTimeLabel.text = time
        toolBar.removeFromSuperview()
        datePicker.removeFromSuperview()
        latestTimeSelected = true
    }
    
    
}

//MARK:- Private Functions
//===========================
extension MyPuurHoursVC{
    private func initialSetup() {
        printDebug(UserModel.main.earliestTime)
        printDebug(UserModel.main.latestTime)
        earliestTime = AppDateFormatter.instance.getDatePUURFromString(date: UserModel.main.earliestTime) ?? Date()
        earliestTimeLabel.text = puurHoursEarliestTime.toLocalString(dateFormat: DateFormat.hhmmazzz.rawValue)
        latestTime = AppDateFormatter.instance.getDatePUURFromString(date: UserModel.main.latestTime) ?? Date()
        latestTimeLabel.text = puurHoursLatestTime.toLocalString(dateFormat: DateFormat.hhmmazzz.rawValue)
    }
    
    private func openTimePicker(status : Int,title:String="") {
        var min: Date?
        var max: Date?
        
        let dateFormat = DateFormatter()
        dateFormat.dateFormat = "hh:mm a"
        dateFormat.amSymbol = "AM"
        dateFormat.pmSymbol = "PM"
        
        
        dateFormat.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        let customTimezone = AppDateFormatter.instance.customCurrentTimeZone
        datePicker = UIDatePicker.init()
        datePicker.backgroundColor = UIColor.white
        datePicker.timeZone = customTimezone
        datePicker.autoresizingMask = .flexibleWidth
        datePicker.datePickerMode = .time
        datePicker.minuteInterval = 15
        
   
        if status == 1 {
            min = dateFormat.date(from: "12:00 PM")
            max = dateFormat.date(from: "11:45 PM")
            datePicker.minimumDate = min
            datePicker.maximumDate = max
            //only PM TIME
        }else{
            //Only AM time
            min = dateFormat.date(from: "12:00 AM")
            max = dateFormat.date(from: "11:45 AM")
            
            datePicker.minimumDate = min
            datePicker.maximumDate = max

        }
       
        
        //DEEPAK: XCODE: 11.3.1
        if #available(iOS 13.4, *) {
            datePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        
        datePicker.frame = CGRect(x: 0.0, y: UIScreen.main.bounds.size.height - 250, width: UIScreen.main.bounds.size.width, height: 250)
        self.view.addSubview(datePicker)
        toolBar = UIToolbar(frame: CGRect(x: 0, y: UIScreen.main.bounds.size.height - 250, width: UIScreen.main.bounds.size.width, height: 50))
        let topBarTitleLabel = UILabel.init(frame: (CGRect.init(origin: CGPoint.init(x: 0.0, y: 0.0), size: CGSize.init(width: 0.0, height: 0.0))))
        topBarTitleLabel.text = title
        topBarTitleLabel.sizeToFit()
        topBarTitleLabel.backgroundColor = UIColor.clear
        topBarTitleLabel.textColor = UIColor.black
        topBarTitleLabel.textAlignment = NSTextAlignment.left
        let topBarButtonItemTitleLabel = UIBarButtonItem.init(customView: topBarTitleLabel)
        
        toolBar.items = [topBarButtonItemTitleLabel,UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil), UIBarButtonItem(title: "Done", style: .done, target: self, action: status == 0 ? #selector(self.onDoneButtonClick) : #selector(self.onDoneLatestButtonClick))]
        
        toolBar.sizeToFit()
        self.view.addSubview(toolBar)
        datePicker.date = (status == 0 ? makeTimeAccordingToTodayDate(date: earliestTime) : makeTimeAccordingToTodayDate(date: latestTime))
    }
    
  
    private func makeTimeAccordingToTodayDate(date:Date) -> Date{
        var calendar = Calendar.current
        calendar.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        let components = calendar.dateComponents([.minute,.hour], from: date)
        return (calendar.date(bySettingHour: components.hour!, minute: components.minute!, second: 0, of: date))!
    }
}
