//
//  DatePickerViewController.swift
//  Puur
//
//  Created by Aashima Anand on 18/12/20.
//

import UIKit


//DatePickerViewController
class DatePickerViewController: BaseVC {
    
    
    //MARK: IBOUTLETS
    //===============
    @IBOutlet weak var pickerContainerView: UIView!
    @IBOutlet weak var datePicker: UIDatePicker!
    @IBOutlet weak var selectDateLabe: UILabel!
    @IBOutlet weak var doneButtonLabel: UIButton!
    
    
    //MARK: PROPERTIES
    //================
    var onDoneTap: ((Date)->())?
    var selectedDate: Date?
    
    
    //MARK: LIFE CYCLE
    //================
    override func viewDidLoad() {
        super.viewDidLoad()
        doneButtonLabel.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(17)
        selectDateLabe.font = AppFonts.SourceSansProSemiBold.withSize(17)
        datePicker.timeZone = .current //AppDateFormatter.instance.customCurrentTimeZone
        datePicker.minimumDate =  Date()  //selectedDate ?? Date() 
        datePicker.date = selectedDate ?? Date()
        datePicker.maximumDate = selectedDate?.plus(days: 60) //Date().plus(days: 45)
        datePicker.backgroundColor = AppColors.appBasicBG
        datePicker.datePickerMode = .date

        if #available(iOS 13.4, *) {
           datePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
    } 
    
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        pickerContainerView.roundCorners(corners: [.topLeft, .topRight], radius: 25.0)
    }
    
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        self.dismiss(animated: true, completion: nil)
    }

    //MARK: IBACTIONS
    //==============
    @IBAction func doneTapped(_ sender: UIButton) {
        onDoneTap?(datePicker.date)
        self.dismiss(animated: true, completion: nil)
    }
}
//MARK: EXTENSIONS
