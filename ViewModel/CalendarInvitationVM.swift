//
//  CalendarInvitationVM.swift
//  Puur
//
//  Created by Admin on 31/12/20.
//

import Foundation
import SwiftyJSON
import EventKit

protocol CalendarList : AnyObject {
    func getListData(list: JSON, isPaginatedData: Bool)
    func getListDataUpcomingPast(list: JSON, isPaginatedData: Bool)

    
    func refreshView()
    func eventsDatesReceived(dated:[Date])
    func eventsdotsReceived(dated:[Date])

}
extension CalendarList{
    func getListDataUpcomingPast(list: JSON, isPaginatedData: Bool){}
}

class CalendarInvitationVM {
    
    var invitationList = CalendarListModel()
    let limit = 100
    var isFetching = false
    weak var delegate : CalendarList?
    static let shared = CalendarInvitationVM()
    
    fileprivate lazy var dateFormatter2: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeZone = NSTimeZone(name: "UTC") as TimeZone?
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        return formatter
    }()
    
    func fetchInvitationList(page: Int, requestFor : String? = "", selectedDate: String? = nil, month : Int? = 0, year: Int? = 0){
        var params: JSONDictionary = [ApiKey.limit:  limit, ApiKey.pageNo: page]
        if selectedDate != nil{
            guard let selectedDate = selectedDate else { return  }
            if selectedDate.contains(s: "000Z") {
                params[ApiKey.selectedDate] = selectedDate.toTimeStamp()
            }else{
                params[ApiKey.selectedDate] = selectedDate
            }
        }
        if(!(requestFor?.isEmpty ?? true)){
            params[ApiKey.requestFor] = requestFor
            params[ApiKey.selectedYear] = year
            params[ApiKey.selectedMonth] = month
        }
        params[ApiKey.isCalendarPuur] = true
        WebServices.getUpcomingPUURList(params: params, loader: false,success: { [weak self] (json) in
            guard let self = self else { return }
           // printDebug("firstData\(json)")
            self.delegate?.getListData(list: json, isPaginatedData: page > 1)
            self.savePuurEventsFromJson(json: json[ApiKey.data][ApiKey.requestList].arrayValue)
            self.delegate?.getListDataUpcomingPast(list: json, isPaginatedData: page > 1)

        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
    
    
    
    func fetchInvitationListForSelectedDate(page: Int, requestFor : String? = "", selectedDate: String? = nil, month : Int? = 0, year: Int? = 0){
        var params: JSONDictionary = [ApiKey.limit:  limit, ApiKey.pageNo: page]
        if selectedDate != nil{
            guard let selectedDate = selectedDate else { return  }
            if selectedDate.contains(s: "000Z") {
                params[ApiKey.selectedDate] = selectedDate.toTimeStamp()
            }else{
                params[ApiKey.selectedDate] = selectedDate
            }
        }
        if(!(requestFor?.isEmpty ?? true)){
            params[ApiKey.requestFor] = requestFor
            params[ApiKey.selectedYear] = year
            params[ApiKey.selectedMonth] = month
        }
        params[ApiKey.isCalendarPuur] = true
        WebServices.getUpcomingPUURList(params: params, loader: false,success: { [weak self] (json) in
            guard let self = self else { return }
           // printDebug(json)
            self.delegate?.getListData(list: json, isPaginatedData: page > 1)
          //  self.savePuurEventsFromJson(json: json[ApiKey.data][ApiKey.requestList].arrayValue)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
    
    
    
    
    func getDataToDisplayDots(month:Int,year:Int){
        var params: JSONDictionary = [ApiKey.limit:  2000, ApiKey.pageNo: 1]
        params[ApiKey.requestFor] = "all"//PUURType.upcoming.rawValue
        params[ApiKey.selectedYear] = year
        params[ApiKey.selectedMonth] = month
        params[ApiKey.isCalendarPuur] = true
        
        WebServices.getUpcomingPUURList(params: params, loader: false,success: { [weak self] (json) in
            guard let self = self else { return }
            let array = json[ApiKey.data][ApiKey.requestList].arrayValue.compactMap({CommonFunctions.utcToLocalDate(dateStr: $0[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)})
            self.savePuurEventsFromJson(json: json[ApiKey.data][ApiKey.requestList].arrayValue)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
    
    func displayCalDots(month:Int,year:Int){
        var params = JSONDictionary()
          params["year"] = year
          params["month"] = month
        
        WebServices.getMontsDots(params: params, loader: false,success: { [weak self] (json) in
            guard let self = self else { return }
            
            let array = json[ApiKey.data].arrayValue.compactMap({CommonFunctions.utcToLocalDate(dateStr: $0[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)})
           // printDebug("localCalDate\(json)")
            self.delegate?.eventsdotsReceived(dated: array)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
    
    func getDataToDisplayPastDots(month:Int,year:Int){
        var params: JSONDictionary = [ApiKey.limit:  2000, ApiKey.pageNo: 1]
        params[ApiKey.requestFor] = PUURType.past.rawValue
        params[ApiKey.selectedYear] = year
        params[ApiKey.selectedMonth] = month
        params[ApiKey.isCalendarPuur] = true
        
        WebServices.getUpcomingPUURList(params: params, loader: false,success: { [weak self] (json) in
            guard let self = self else { return }
            let array = json[ApiKey.data][ApiKey.requestList].arrayValue.compactMap({CommonFunctions.utcToLocalDate(dateStr: $0[ApiKey.startTime].stringValue, format: .yyyyMMddTHHmmssSSSZ)})
            //printDebug("saveArray:--\(array)")
            self.delegate?.eventsDatesReceived(dated: array)//for event dot
            self.savePuurEventsFromJson(json: json[ApiKey.data][ApiKey.requestList].arrayValue)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
    
    func savePuurEventsFromJson(json:[JSON],isRepeatPuurSaving:Bool = false){
        var copy = json
        let actualDate = Date()
        copy.removeAll(where: {($0[ApiKey.status].stringValue == "Conflict") || (AppDateFormatter.instance.getDateFromString(date: $0[ApiKey.endTime].stringValue)?.isLessThan(actualDate) ?? false)})
        
        if !isRepeatPuurSaving{
            copy.removeAll(where: {!($0[ApiKey.repeatPuurId].stringValue.isEmpty)})
        }
        let group = DispatchGroup()
        let fs = copy.first
        let firstSlot = CommonFunctions.utcToLocalDate(dateStr: fs?[ApiKey.startTime].stringValue ?? "",
                                                       format: .yyyyMMddTHHmmssSSSZ) ?? Date()


        for each in copy{
            if each[ApiKey.repeatPuur].intValue == 2 && !isRepeatPuurSaving {
                let params : JSONDictionary = [ApiKey.pageNo: 1, ApiKey.limit: 1000, ApiKey.repeatPuurId: each[ApiKey.underScoreId]]
                fetchParentChildList(params: params) { json in
                    printDebug("Saved in localcal")
                    printDebug(json)
                    printDebug("--Saved in localcal--")
                    self.savePuurEventsFromJson(json: json[ApiKey.data][ApiKey.requestList].arrayValue, isRepeatPuurSaving: true)
                }
            }else{
                group.enter()
                let palName = each["from"].stringValue == UserModel.main.uid ? each["palName"].stringValue : each["userName"].stringValue
                let status = each["status"].stringValue
                var statusValue = ""
                if status == "Accepted" || status == "Initiated"{
                    statusValue = "✅"
                }else if status == "Invited" {
                    statusValue = "❓"
                }else if status == "Declined" || status == "Expired"{
                    statusValue = "✖️"
                }else{
                    statusValue = ""
                }
                PUURCalendar.instance.updateLocalCalendar(status: statusValue, startDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.startTime].stringValue,
                                                                                                    format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                          endDate: CommonFunctions.utcToLocalDate(dateStr: each[ApiKey.endTime].stringValue,
                                                                                                  format: .yyyyMMddTHHmmssSSSZ) ?? Date(),
                                                          notes: each[ApiKey.underScoreId].stringValue,
                                                          title: palName,
                                                          puurID: each[ApiKey.underScoreId].stringValue,
                                                          reocurenceRule: nil, firstDate: firstSlot){
                    group.leave()
                }
            }
        }
        group.notify(queue: .main) {
            self.delegate?.refreshView()
            self.removeCancelledEvents(json: json,month: AppDateFormatter.instance.getMonth(date: json.first?[ApiKey.startTime].stringValue ?? ""))
        }
        
    }
    
    func removeCancelledEvents(json:[JSON],month:Int){
        PUURCalendar.instance.deleteCancelledEvents(json: json, month: month)
    }
    
    func updateEventId(eventId: String, puuId: String, status: String, success: @escaping SuccessResponse){
        
        //DEEPAK: XCODE: 11.3.1
        WebServices.updateEventId(params: [ApiKey.puurId : puuId, ApiKey.eventId : eventId, ApiKey.status : status], success: { [weak self] (json) in
            guard self != nil else { return }
            success(json)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
        
    }
    
    func fetchParentChildList(params : JSONDictionary, success: @escaping SuccessResponse) {
        WebServices.getUpcomingPUURList(params: params, loader: false,success: { [weak self] (json) in
            guard self != nil else { return }
            success(json)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: error.localizedDescription)
        }
    }
        
    
    func createEventWithPuurId(status:String,startDate: Date, endDate: Date, puurId: String, name : String,firstDate:Date,completion:((_ event:EKEvent)->())?) {
        PUURCalendar.instance.saveEvent(status: status, startDate: startDate, endDate: endDate, notes: puurId, title: name, puurID: puurId, reocurenceRule: nil,firstDate: Date(),completion: completion)
    }
    
    func createEventPuurId(status:String,startDate: Date, endDate: Date, puurId: String, name : String,firstDate:Date, complition: @escaping (_ success: Bool) -> Void) {
        PUURCalendar.instance.saveEvent(status: status, startDate: startDate, endDate: endDate, notes: puurId, title: name, puurID: puurId, reocurenceRule: nil,firstDate: Date(), completion: {_ in
            complition(true)
        })
    }
    
    func removeEventUsingPuurId(purrID: [String], startDate: Date,endDate: Date){
        PUURCalendar.instance.deleteEventFromCal(puurIDs: purrID) {
        self.delegate?.refreshView()
        }
    }
    
    func removeEvent(id: String, span :EKSpan) {
        guard let event = PUURCalendar.instance.eventStore.event(withIdentifier: id) else{return}
        PUURCalendar.instance.deleteEventFromCal(event: event) {
            self.delegate?.refreshView()
        }
    }
    
    func removeEventWithOutUpdate(id: String){
        guard let event = PUURCalendar.instance.eventStore.event(withIdentifier: id) else{return}
        PUURCalendar.instance.deleteEventFromCal(event: event) {
            self.delegate?.refreshView()
        }
    }
    
    func editEvent(id: String, status: String, puurId : String, sucess : @escaping SuccessResponse) {
        let store = EKEventStore()

        store.requestAccess(to: .event) { (granted, error) in
            if !granted { return }
            // checking if event exists
            if let eventToRemove = store.event(withIdentifier: id) {
                do {
                    printDebug("editing: \(id)")
                    eventToRemove.startDate = Date()
                    try store.save(eventToRemove, span: .thisEvent, commit: true)
                    printDebug("event edited sucessfully")
                    DispatchQueue.main.async {
                        self.updateEventId(eventId: id, puuId: puurId, status: status) { (json) in
                            sucess(json)
                        }
                    }
                } catch let error as NSError {
                    printDebug("error: \(error)")
                }

            } else {
                printDebug("event doesnt exist.")
            }

        }
    }
    
    func findEventId(stratDate: Date, endDate: Date) -> [String]{
        let calendarArray = PUURCalendar.instance.eventStore.calendars(for: .event)
        var eventIdArray : [String] = []
        for calendar in calendarArray {
            let eventsPredicate = PUURCalendar.instance.eventStore.predicateForEvents(withStart: stratDate, end: endDate, calendars: [calendar])
            let events = PUURCalendar.instance.eventStore.events(matching: eventsPredicate)
            for event in events{
                if event.title.contains("PUUR with"){
                    eventIdArray.append(event.eventIdentifier)
                }
            }
        }
        return eventIdArray
    }
    
    func fetchOtherEvents(stratDate: Date, endDate: Date,completion:@escaping((_ events:[JSONDictionary])->())){
        DispatchQueue.global(qos: .background).async{
            let calendarArray = PUURCalendar.instance.eventStore.calendars(for: .event)
            var eventArray : [JSONDictionary] = []
            let predicate = PUURCalendar.instance.eventStore.predicateForEvents(withStart: stratDate, end: endDate, calendars: calendarArray)
            let allEvents = PUURCalendar.instance.eventStore.events(matching: predicate)
            for event in allEvents{
                
                if event.calendar != nil, event.calendar.allowsContentModifications {
                    let id = event.notes?.components(separatedBy: "#").last ?? ""
                    var selectedDate = JSONDictionary()
                    if id.isBlank{
                        selectedDate[ApiKey.startTime] = self.dateFormatter2.string(from: event.startDate)
                        selectedDate[ApiKey.endTime] =  self.dateFormatter2.string(from: event.endDate)
                    }else if id.contains(s: "https://"){
                        selectedDate[ApiKey.startTime] = self.dateFormatter2.string(from: event.startDate)
                        selectedDate[ApiKey.endTime] =  self.dateFormatter2.string(from: event.endDate)
                    }else{
                        selectedDate[ApiKey.startTime] = self.dateFormatter2.string(from: event.startDate)
                        selectedDate[ApiKey.endTime] =  self.dateFormatter2.string(from: event.endDate)
                        selectedDate["eventId"] = id
                    }
                    //  printDebug(id)
                    eventArray.append(selectedDate)
                }
            }
            completion(eventArray)
        }
    }
    
    func removeEventByUsingDate(startDate: Date, endDate: Date, id : String, cancelType : Int, complition: @escaping (_ success: Bool) -> Void){
        let eventStore = EKEventStore()
        eventStore.requestAccess(to: .event) { (granted,error) in
            if granted , error == nil{
                let eventsPredicate = PUURCalendar.instance.eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: nil)
                
                let ev = eventStore.events(matching: eventsPredicate)
                for events in ev {
                    if events.eventIdentifier == id {
                        do {
                            printDebug("removing: \(id)")
                            try eventStore.remove(events, span: cancelType == 1 ? .thisEvent : .futureEvents, commit: true)
                            printDebug("event removed sucessfully")
                        } catch let error as NSError {
                            printDebug("error: \(error)")
                        }
                        
                    } else {
                        printDebug("event doesnt exist.")
                    }
                }
                complition(true)
            }
        }
    }
    
    func getRepeatValue (_ option : Int, endDate: Date) -> EKRecurrenceRule {
        switch option {
        case 1:
            let rule = EKRecurrenceRule(recurrenceWith: EKRecurrenceFrequency.daily, interval: 1, end: EKRecurrenceEnd.init(end: endDate))
            return rule
            
        case 2:
            let rule = EKRecurrenceRule(recurrenceWith: EKRecurrenceFrequency.daily, interval: 7, end: EKRecurrenceEnd.init(end: endDate))
            return rule
            
        case 3:
            let rule = EKRecurrenceRule(recurrenceWith: EKRecurrenceFrequency.daily, interval: 30, end: EKRecurrenceEnd.init(end: endDate))
            return rule

        case 4:
            let rule = EKRecurrenceRule(recurrenceWith: EKRecurrenceFrequency.daily, interval: 14, end: EKRecurrenceEnd.init(end: endDate))
            return rule
            
        case 0:
            return EKRecurrenceRule()
        default:
            return EKRecurrenceRule()
        }
    }
    
}

