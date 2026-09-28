//
//  PUURCalendar.swift
//  PUUR
//
//  Created by Rhytam Gulati on 22/03/21.
//

import Foundation
import EventKit
import RealmSwift
import Realm
import SwiftyJSON

class PUURCalendar {
    var calendarName = "PUUR Calendar"
    
    private init() {}
    
    static let instance = PUURCalendar()
    var eventStore = EKEventStore()
    var puurCalendar:EKCalendar!
    let queue = DispatchQueue(label: "realmSync",qos: .utility)
    let globalQueue = DispatchQueue(label: "calSync",qos: .utility)
    
    func instanciate(){
        do{
            if let cal = eventStore.calendars(for: .event).filter({$0.title == calendarName}).first{
                puurCalendar = cal
            }else{
                puurCalendar = getCalendar()
                try eventStore.saveCalendar(puurCalendar, commit: true)
                printDebug("cal Saved")
            }
        }catch let err{
            printDebug(err.localizedDescription)
        }
    }
    
    private func getCalendar() -> EKCalendar{
        eventStore.defaultCalendarForNewEvents?.isImmutable
        let cal = EKCalendar(for: .event, eventStore: eventStore)
        cal.title = calendarName
        cal.source = eventStore.defaultCalendarForNewEvents?.source ?? eventStore.sources.first
        cal.cgColor = AppColors.themeColor.cgColor
        return cal
    }
    
    func removeObserver(){
        NotificationCenter.default.removeObserver(self)
    }
    func addObserver(){
    }
    
    func checkForChangesInCalendar(){
        
    }
    
    
    @objc func notifiedToChangeEvent(_ object:NSNotification){
        
        CommonFunctions.syncCalendar(checkTime: true)
    }
    
    
    func requestAccess(completion:(()->())?){
        let permission = EKEventStore.authorizationStatus(for: .event)
        switch  permission {
        case .authorized:
            self.instanciate()
            completion?()
        case .notDetermined:
            if #available(iOS 17.0, *) {
                EKEventStore().requestFullAccessToEvents { granted, error in
                    if granted {
                        DispatchQueue.main.async {
                            self.instanciate()
                            completion?()
                        }
                    }else{
                        if AppUserDefaults.value(forKey: .calPermissionPopup).boolValue {
                            self.showPermissionErrorPopup()
                        }
                    }
                }
            }else {
                EKEventStore().requestAccess(to: .event) {[weak self] (success, error) in
                    guard let self = self else{return}
                    if success{
                        self.instanciate()
                        completion?()
                    }else{
                        if AppUserDefaults.value(forKey: .calPermissionPopup).boolValue {
                            self.showPermissionErrorPopup()
                        }
                    }
                    
                }
            }
        case .denied,.restricted:
            if AppUserDefaults.value(forKey: .calPermissionPopup).boolValue {
                self.showPermissionErrorPopup()
            }
            break
            
        case .writeOnly, .fullAccess:
            self.instanciate()
            completion?()
            break
        @unknown default:
            break
        }
    }
    
    
    
    private func checkForPermission(completion:@escaping(()->())){
        guard EKEventStore.authorizationStatus(for: .event) != .authorized else {
            completion();return
        }
        requestAccess {
            completion()
        }
    }
    
    private func showPermissionErrorPopup(){
        AppUserDefaults.save(value: false, forKey: .calPermissionPopup)
        DispatchQueue.main.async {
            guard let delegate = UIApplication.shared.delegate as? AppDelegate, let window = delegate.window, let rootVC = window.rootViewController else {return}
            let alertController = UIAlertController (title: "Just a friendly reminder", message: "If you change your mind, go to Settings > PUUR App > Turn on Calendar access", preferredStyle: .alert)
            let settingsAction = UIAlertAction(title: "Settings", style: .default) { (_) -> Void in
                guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                    return
                }
                if UIApplication.shared.canOpenURL(settingsUrl) {
                    UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                        printDebug("Settings opened: \(success)") // Prints true
                    })
                }
            }
            alertController.addAction(settingsAction)
            let cancelAction = UIAlertAction(title: "OK", style: .default, handler: nil)
            alertController.addAction(cancelAction)
            rootVC.present(alertController, animated: true, completion: nil)
        }
    }
    
    func clearFutureCalendar(){
        checkForPermission {[weak self] in
            guard let self = self else{return}
            let group = DispatchGroup()
            self.getRealmSavedEvents {[weak self] response in
                let rightNow = Date()
                let upcomingEvents = response.filter({($0.startDate?.isGreaterThan(rightNow)) ?? false})
                for object in upcomingEvents {
                    group.enter()
                    guard let self = self else{return}
                    if let eventID = object.eventID, let event = self.eventStore.event(withIdentifier: eventID){
                        self.deleteEventFromCal(event: event, completion: nil)
                        group.leave()
                        continue
                    }
                    group.leave()
                    try? self.eventStore.commit()
                }
            }
            
            group.notify(queue: self.queue) {[weak self] in
                guard let self = self else {return}
                do{
                    let realm = try Realm()
                    try realm.write{
                        realm.deleteAll()
                    }
                }catch let err{
                    printDebug(err.localizedDescription)
                }
            }
        }
    }
    
    func clearCalendar(){
        checkForPermission {[weak self] in
            guard let self = self else{return}
            let group = DispatchGroup()
            self.getRealmSavedEvents {[weak self] response in
                for object in response{
                    group.enter()
                    guard let self = self else{return}
                    if let eventID = object.eventID, let event = self.eventStore.event(withIdentifier: eventID){
                        self.deleteEventFromCal(event: event, completion: nil)
                        group.leave()
                        continue
                    }
                    group.leave()
                    try? self.eventStore.commit()
                }
            }
            
            group.notify(queue: self.queue) {[weak self] in
                guard let self = self else {return}
                do{
                    let realm = try Realm()
                    try realm.write{
                        realm.deleteAll()
                    }
                }catch let err{
                    printDebug(err.localizedDescription)
                }
            }
        }
    }
    
    
    func deleteCancelledEvents(json:[JSON],month:Int){
        getRealmSavedEvents { events in
            let thisMonthEvents = events.filter({$0.startDate?.hasMonth(month: month) ?? false})
            for event in thisMonthEvents{
                if let _ = json.filter({$0[ApiKey.underScoreId].stringValue == event.puurID}).first{
                    continue
                }else{
                    self.queue.async {
                        let realm = try? Realm()
                        try? realm?.write{
                            realm?.delete(event)
                        }
                    }
                    if let calEvent = self.eventStore.event(withIdentifier: event.eventID ?? ""){
                        self.deleteEventFromCal(event: calEvent , completion: nil)
                    }
                }
            }
        }
    }
    
    func updateLocalCalendar(status:String,startDate:Date,endDate:Date,notes:String,title:String,puurID:String,reocurenceRule:[EKRecurrenceRule]? = nil,firstDate:Date ,completion:(()->())?){
        globalQueue.async{
            self.getEventOnPuurID(puurID: puurID) { event in
                if event == nil{
                    self.saveEvent(status:status,startDate: startDate, endDate: endDate, notes: notes, title: title, puurID: puurID,firstDate: firstDate) { _ in
                        completion?()
                        CommonFunctions.syncCalendar(checkTime: true)
                    }
                }else{
                    self.editEvent(status:status,puurID: puurID, startDate: startDate
                                   , endDate: endDate, firstDate: firstDate,title: title) {
                        completion?()
                        CommonFunctions.syncCalendar(checkTime: true)
                    }
                }
            }
        }
    }
    
    func saveEvent(status:String,startDate:Date,endDate:Date,notes:String,title:String,puurID:String,reocurenceRule:[EKRecurrenceRule]? = nil,firstDate:Date, completion:((_ event:EKEvent)->())?){
        checkForPermission { [weak self] in
            guard let self = self else{return}
            self.queue.async {
                self.containsCalendar()
                self.getEventOnPuurID(puurID: notes) { event in
                    if event == nil{
                        self.proceedFurtherToSaveEvent(status:status,startDate: startDate, endDate: endDate, notes: notes, title: title, puurID: puurID, reocurenceRule: reocurenceRule, firstDate: firstDate, completion: completion)
                    }else{
                        //printDebug("EXISTING EVENT FOUND")
                    }
                }
            }
        }
    }
    
    
    private func proceedFurtherToSaveEvent(status:String,startDate:Date,endDate:Date,notes:String,
                                           title:String,puurID:String,reocurenceRule:[EKRecurrenceRule]? = nil,
                                           firstDate:Date, completion:((_ event:EKEvent)->())?){
        if !UserModel.main.uid.isEmpty{
            var newStartDate = Date()
            var newEndDate = Date()
            let newTitle = status + "PUUR with " + title
            let event = EKEvent(eventStore: self.eventStore)
            
            newStartDate = startDate
            newEndDate = endDate
            
            
            event.startDate = newStartDate
            event.endDate = newEndDate
            event.notes = "To edit your PUUR booking, go to PUUR app. Changes made here will not reflect in the PUUR app \n\n#\(notes)"
            event.title = newTitle
            event.calendar = self.puurCalendar ?? self.eventStore.defaultCalendarForNewEvents
            event.recurrenceRules = reocurenceRule
     
            let realmObject = RealmEventObject()
            realmObject.endDate = newEndDate
            realmObject.startDate = newStartDate
            
            realmObject.notes = notes
            realmObject.title = newTitle
            realmObject.puurID = puurID
            do{
                let realm = try Realm()
                if event.calendar == nil {
                    self.containsCalendar()
                    event.calendar = self.puurCalendar ?? self.eventStore.defaultCalendarForNewEvents
                }
                if !self.eventAlreadyExists(event: event) {
                    do {
                        try self.eventStore.save(event, span: .thisEvent)
                        try self.eventStore.commit()
                    } catch {
                        printDebug("Saved_Failed_Event_")
                    }
                } else {
                    // printDebug("Already added:-->>")
                }
                realmObject.eventID = event.eventIdentifier
                try realm.write{
                    realm.add(realmObject, update: .all)
                }
                completion?(event)
            }catch let err{
                printDebug("Event not save due to\(err.localizedDescription)")
            }
        }
    }
    
    
    
    func editEvent(status:String,puurID:String,startDate:Date,endDate:Date,firstDate:Date,title:String,completion:(()->())?){
        if !UserModel.main.uid.isEmpty{
            checkForPermission {
                self.getRealmSavedEvents { (allEvents) in
                    let realmEvents = allEvents.filter({$0.puurID == puurID})
                    for realmEvent in realmEvents{
                        if let event = self.eventStore.event(withIdentifier: realmEvent.eventID ?? ""){
                            let newTitle = status + "PUUR with " + title
                            var newStartDate = Date()
                            var newEndDate = Date()
                            
                            newStartDate = startDate
                            newEndDate = endDate
                            
                            event.startDate = newStartDate
                            event.endDate = newEndDate
                            event.title = newTitle
                            
                            self.queue.async {
                                do {
                                    let realm = try Realm()
                                    // Perform operations within a write transaction
                                    try realm.write {
                                        if !self.eventAlreadyExists(event: event) {
                                            // Save event to external event store
                                            do {
                                                // printDebug("EditeventSavedON\(event)")
                                                try self.eventStore.save(event, span: .thisEvent)
                                                try self.eventStore.commit()
                                            } catch {
                                                // printDebug("Failed")
                                            }
                                        }
                                        
                                        // Update realmEvent within the write transaction
                                        realmEvent.endDate = newEndDate
                                        realmEvent.startDate = newStartDate
                                        
                                        // Add or update realmEvent in the Realm database
                                        realm.add(realmEvent, update: .all)
                                    }
                                    
                                    completion?()
                                } catch let error {
                                    printDebug(error.localizedDescription)
                                }
                            }
                            
                        }
                    }
                }
            }
        }
    }
    
    private func eventAlreadyExists(event eventToAdd: EKEvent) -> Bool {
        let predicate = eventStore.predicateForEvents(withStart: eventToAdd.startDate, end: eventToAdd.endDate, calendars: nil)
        let existingEvents = eventStore.events(matching: predicate)
        
        let eventAlreadyExists = existingEvents.contains { (event) -> Bool in
            return eventToAdd.title == event.title && event.startDate == eventToAdd.startDate && event.endDate == eventToAdd.endDate && event.notes == eventToAdd.notes
        }
        return eventAlreadyExists
    }
    
    
    
    func deleteEventFromCal(event:EKEvent,completion:(()->())?){
        checkForPermission {
            do{
                try self.eventStore.remove(event, span: .thisEvent)
                try self.eventStore.commit()
                completion?()
            }catch let err{
                printDebug(err.localizedDescription)
            }
        }
    }
    
    func deleteEventFromCal(puurIDs:[String],completion:(()->())?){
        for id in puurIDs{
            getEventOnPuurID(puurID: id) { (event) in
                do{
                    guard event != nil else{return}
                    try self.eventStore.remove(event!, span: .thisEvent,commit: true)
                    try self.eventStore.commit()
                    completion?()
                }catch let err{
                    printDebug(err)
                }
            }
        }
    }
    
    func deleteEventFromServer(puurIDs:[String],completion:(()->())?){
        guard !puurIDs.isEmpty else {
            return
        }
        WebServices.syncCanceledPuurFromCalendar(params: ["canceledPuurIds" : puurIDs]) { (json) in
            completion?()
        } failure: { (err, code) in
            CommonFunctions.showToastWithMessage(err.localizedDescription)
        }
    }
    
    
    func getEventOnPuurID(puurID:String,completion:@escaping((_ event:EKEvent?)->())){
        getRealmSavedEvents { (events) in
            //printDebug("saveeed Events-->")
            guard let realmEvent = events.first(where: {$0.puurID == puurID}),let eventId = realmEvent.eventID, let event = self.eventStore.event(withIdentifier: eventId) else{completion(nil); return}
            completion(event)
        }
    }
    
    
    func containsCalendar() {
        if eventStore == nil {
        }
        if puurCalendar == nil || !eventStore.calendars(for: .event).contains(self.puurCalendar){
            puurCalendar = eventStore.defaultCalendarForNewEvents
        }else if puurCalendar != nil && puurCalendar.source == nil{
            puurCalendar.source = eventStore.defaultCalendarForNewEvents?.source ?? eventStore.sources.first
        }
        
    }
    
    func getAllUpcomingCalendarEvents(_ completion:@escaping((_ events:[EKEvent])->())){
        var calEvents = [EKEvent]()
        getRealmSavedEvents { events in
            let rightNow = Date()
            
            let upcomingEvents = events.filter({($0.startDate?.isGreaterThan(rightNow)) ?? false})
            
            for event in upcomingEvents{
                if let foundEvent = self.eventStore.event(withIdentifier: event.eventID ?? ""){
                    calEvents.append(foundEvent)
                }else{
                    self.queue.async{
                        let realm = try? Realm()
                        do{
                            try realm?.write {
                                realm?.delete(event)
                            }
                        }catch let err{
                            printDebug(err.localizedDescription)
                        }
                    }
                }
            }
            completion(calEvents)
        }
    }
    
    private func getRealmSavedEvents(complition: @escaping (_ events: Results<RealmEventObject>)->()){
        queue.async {
            let realm = try? Realm()
           // printDebug("RealmID----\(realm)")
           // printDebug("RealmID----\(realm?.configuration)")

            let allObj = realm?.objects(RealmEventObject.self)
            //printDebug("RealmObjects---\(allObj)")
            var objs = [RealmEventObject]()
            allObj?.forEach { (event) in
                objs.append(event)
            }
            if let remaingEvents = realm?.objects(RealmEventObject.self){
                complition(remaingEvents)
            }
        }
    }
    
    func deleteRealmFile() {
        let realm = try? Realm()
        guard let realmURL = realm?.configuration.fileURL else {
            return
        }
        
        do {
            // Delete the Realm file
            try FileManager.default.removeItem(at: realmURL)
            printDebug("Realm url sucess- \(realmURL)")
        } catch {
            print("Error deleting Realm file: \(error)")
        }
    }
    
    func deleteAllEventsFromCalendar() async {
        let eventStore = EKEventStore()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yyyy, h:mm a"
        let startDate = dateFormatter.date(from: "01/01/2022, 12:00 AM") ?? Date()
        let endDate = dateFormatter.date(from: "12/31/2050, 11:59 PM") ?? Date()

        do {
            if #available(iOS 17.0, *) {
                try await eventStore.requestFullAccessToEvents()
            } else {
                try await eventStore.requestAccess(to: .event)
            }

            let calendars = eventStore.calendars(for: .event)

            for calendar in calendars {
                // Skip read-only calendars (birthdays, holidays etc.)
                guard calendar.allowsContentModifications else {
                    print("Skipping read-only calendar: \(calendar.title)")
                    continue
                }

                let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: [calendar])
                let events = eventStore.events(matching: predicate)

                for event in events {
                    guard let title = event.title, title.contains("PUUR with") else { continue }

                    // Skip read-only events
                    guard !event.isDetached else { continue }

                    do {
                        try eventStore.remove(event, span: .futureEvents, commit: false) // commit: false for batch
                        print("Marked for deletion: \(title)")
                    } catch {
                        print("Error removing event: \(error.localizedDescription)")
                    }
                }
            }

            // Commit all deletions at once
            try eventStore.commit()
            print("All deletions committed successfully.")

        } catch {
            print("Error: \(error.localizedDescription)")
        }
    }

    
    //neww
    func removeDuplicateEventsFromCalendar() {
        let eventStore = EKEventStore()
        let calendar = Calendar.current
        var endDate = Date(timeIntervalSinceReferenceDate: 1772563200)
        //        var startDate = Date(timeIntervalSinceReferenceDate: 630763200)  // January 1, 2020
        var dateComponents = DateComponents()
        dateComponents.year = 2030
        dateComponents.month = 12
        dateComponents.day = 31
        
        if let endDatee = calendar.date(from: dateComponents) {
            endDate = endDatee
        }
        let startDate = Date(timeIntervalSinceReferenceDate: 630763200)  // January 1, 2020
        // endDate = calendar.date(byAdding: .day, value: 1, to: startDate)!
        
        let calendars = eventStore.calendars(for: .event)
        
        for calendar in calendars {
            let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: [calendar])
            let events = eventStore.events(matching: predicate)
            
            //printDebug("\(events)")
            
            var uniqueEventIDs = Set<String>() // Using a set to store unique event identifiers
            var duplicateEventsToRemove: [EKEvent] = []
            var uniqueEvents:[EKEvent] = []
            var duplicateID:[String]=[]
            
           // printDebug("Event Count\(events.count)")
            for event in events {
             //   printDebug("notesss\(event.notes ?? "")")
                if let eventNotes = event.notes {
                    let eventID = extractEventID(from: eventNotes)
                    if let eventID = eventID {
                        if uniqueEventIDs.contains(eventID) {
                            // Found a duplicate event, store it in the dictionary
                            duplicateEventsToRemove.append(event)
                            duplicateID.append(eventID)
                        } else {
                            uniqueEventIDs.insert(eventID)
                            uniqueEvents.append(event)
                        }
                    }
                }
            }
            // Remove duplicate events
            for duplicateEvent in duplicateEventsToRemove {
                do {
                    if duplicateEvent.title.contains(s: "PUUR with"){
                        try eventStore.remove(duplicateEvent, span: .thisEvent)
                    }
                    print("Removed duplicate event: \(duplicateEvent)")
                } catch {
                    print("Failed to remove duplicate event: \(error)")
                }
            }
            
            for event in uniqueEvents {
                if let eventNotes = event.notes {
                    let eventID = extractEventID(from: eventNotes) ?? ""
                    if duplicateID.contains(eventID){
                        do {
                            if event.title.contains(s: "PUUR with"){
                                try eventStore.remove(event, span: .thisEvent)
                            }
                            print("Removed another duplicate event: \(event)")
                        } catch {
                            print("Failed to remove duplicate event: \(error)")
                        }
                    }
                }
                
                
            }
        }
    }
    func extractEventID(from notes: String) -> String? {
        let parts = notes.split(separator: "#")
        if let eventID = parts.last {
            let eventIDString = String(eventID)
            return eventIDString
        }
        return nil
    }
    
}


class RealmEventObject: Object{
    
    @objc dynamic var startDate:Date?
    @objc dynamic var endDate:Date?
    @objc dynamic var notes:String?
    @objc dynamic var title:String?
    @objc dynamic var puurID:String!
    @objc dynamic var eventID:String?
    
    override class func primaryKey() -> String? {
        return "puurID"
    }
}
