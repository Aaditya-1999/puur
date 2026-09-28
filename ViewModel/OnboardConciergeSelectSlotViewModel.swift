//
//  OnboardConciergeSelectSlotViewModel.swift
//  Puur
//
//  Created by Aashima Anand on 18/12/20.
//

import Foundation

protocol OnboardConciergeSelectSlotViewModelDelegate: AnyObject {
    func reloadSlots()
}
//OnboardConciergeSelectSlotViewModel
final class OnboardConciergeSelectSlotViewModel {
    //MARK: PROPERTIES
    weak var delegate: OnboardConciergeSelectSlotViewModelDelegate?
    private var pal: PUURPalModel = PUURPalModel()
    private var isFromCal: Bool = false
    private var isFromDemo: Bool = false
    private var datePicked: Int = Int(Date().timeIntervalSince1970*1000)
    private var availableSlots: [TimeSlotsModel] = []
    private var palID = ""
    
    //MARK: LIFE CYCLE
    init(delegate: OnboardConciergeSelectSlotViewModelDelegate, pal: PUURPalModel, datePicked: Int = Int(Date().timeIntervalSince1970*1000),isFromCal:Bool=false,isFromDemo:Bool=false,palID:String=""){
        self.delegate = delegate
        self.pal = pal
         self.palID = palID
        self.datePicked = datePicked
        self.isFromCal = isFromCal
        self.isFromDemo = isFromDemo
        fetchTimeSlots(forDateTimestamp: datePicked)

    }
    //MARK: PRIVATE FUNCTIONS
    func fetchTimeSlots(forDateTimestamp: Int) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        datePicked = forDateTimestamp
        var dict = JSONDictionary()
        dict[ApiKey.palId] = pal.id
        dict[ApiKey.puurId] = palID
        dict[ApiKey.selectedDate] =  forDateTimestamp
        if isFromDemo{
            dict["isDemoScreen"] = true
        }
        
        WebServices.getPalTimeSlotsnew(params: dict, loader: true, success: { [weak self] (slots) in
            guard let self = self else { return }
            self.availableSlots = slots.data.palTimeSlots
            self.delegate?.reloadSlots()
        }) { (error, code) in
            if code == .unregisteredUser{
                
            }else{
                WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
            }
        }
    }
    func fetchSlotDate() -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(datePicked/1000))
        if date.isToday {
            return LocalizedString.today.rawValue.capitalizedFirst
        } else if date.isTomorrow {
            return LocalizedString.tomorrow.rawValue.capitalizedFirst
        }
        return date.toString(dateFormat: DateFormat.eeeeMMMd.rawValue)
    }
    func fetchSelectedSlot(indexpath: IndexPath) -> TimeSlotsModel{
        return availableSlots[indexpath.item]
    }
    
    func isSelectedSlotValid(indexpath: IndexPath) -> Bool {
        guard let sTime = availableSlots[indexpath.item].startTime.toLocal(format: DateFormat.yyyyMMddTHHmmssSSSZ)?.timeIntervalSince1970 else { return false }
        let difference = Date().timeIntervalSince1970 - sTime
        return true//difference < 0
    }
    
    func bookPUUR(indexPath: IndexPath) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        let slot = availableSlots[indexPath.item]
        let selectedDate: JSONDictionary = [
            ApiKey.startTime: slot.startTime.toTimeStamp(),
            ApiKey.endTime: slot.endTime.toTimeStamp()
        ]
        let param: JSONDictionary = [
            ApiKey.palId: pal.id,
            ApiKey.selectedTimeSlot: selectedDate
        ]
        
        
        WebServices.bookPUUR(params: param, paramsForChat: param, loader: true, success: { (json) in
            CommonFunctions.showToastWithMessage("PUUR BOOOKED")
        }) { (error, status) in
            WebServices.showErrorMessage(code: status, defaultMsg: error.localizedDescription)
        }

    }
    
    func compareDateWithSubscription() -> Bool{
        if AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: Date(timeIntervalSince1970: TimeInterval(datePicked/1000))){
            return true
        }else{
            return false
        }
    }
    
    
    //MARK: IBACTIONS
}
//MARK: EXTENSIONS
extension OnboardConciergeSelectSlotViewModel {
    func numberOfItems() -> Int {
        return availableSlots.count
    }
    
    func dataForItem(indexpath: IndexPath) -> String {
        printDebug("indexxx--\(availableSlots[indexpath.item].startTime)")
        guard let dateTime = availableSlots[indexpath.item].startTime.toLocal(format: .hhmmazzz) else {
            return ""
        }
        return dateTime.toString(dateFormat: DateFormat.hmmazzz.rawValue)
    }
    
    func parseDateToString(indexpath: IndexPath) -> String{
        guard let dateTime = availableSlots[indexpath.item].startTime1?.toLocalString(dateFormat:  DateFormat.hmmazzz.rawValue) else {
            return ""
        }
        return dateTime//startTime.toLocalString(dateFormat:  DateFormat.hmmazzz.rawValue)
    }
    
    func palFirstName() -> String {
        return pal.firstName
    }
    
    func profilePicture() -> String {
        return pal.profilePicture
    }
    func palInfo() -> PUURPalModel {
        return pal
    }
}
