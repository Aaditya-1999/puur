//
//  AppDateFormatter.swift
//  Tipps
//
//  Created by Rhytam on 05/09/20.
//  Copyright © 2020 Appinventiv. All rights reserved.
//

import Foundation

class AppDateFormatter{
    
    static let instance = AppDateFormatter()
    
    private init(){
        customCurrentTimeZone = TimeZone(secondsFromGMT: secondsFromUTC) //+ Int(dayLightOffset))!
//        customCurrentTimeZone = TimeZone(secondsFromGMT: secondsFromUTC + Int(dayLightOffset))!
    }
    
    private var dayLightOffset = TimeZone.current.daylightSavingTimeOffset()
    private var secondsFromUTC = TimeZone.current.secondsFromGMT()
    var formatter = DateFormatter()
    var appCalender = Calendar.current
    var customCurrentTimeZone:TimeZone!
  
    func convertNetworkDateToUSerFormat(date:String?) -> String{
        
        guard let myDate = date else{return ""}
        formatter.timeZone = TimeZone(abbreviation: "UTC")!
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        guard let networkDate = formatter.date(from: myDate) else{return ""}
        
        
        let calendar = Calendar.current
        let now = Date()
//        let unitFlags: NSCalendar.Unit = [.second, .minute, .hour, .day,.weekOfYear,.month,.year]
        let unitFlags: NSCalendar.Unit = [.minute, .hour, .day,.weekOfYear]
        let components = (calendar as NSCalendar).components(unitFlags, from: networkDate, to: now, options: [])
        
        if let year = components.year, year >= 2 {
            return "\(year)y"
        }
        
        if let year = components.year, year >= 1 {
            return "1y"
        }
        
        if let month = components.month, month >= 2 {
            return "\(month)m"
        }
        
        if let month = components.month, month >= 1 {
            return "1m"
        }
        
        if let week = components.weekOfYear, week >= 2 {
            return "\(week)w"
        }
        
        if let week = components.weekOfYear, week >= 1 {
            return "1w"
        }
        
        if let day = components.day, day >= 2 {
            return "\(day)d"
        }
        
        if let day = components.day, day >= 1 {
            return "Yesterday"
        }
        
        if let hour = components.hour, hour >= 2 {
            return "\(hour)h"
        }
        
        if let hour = components.hour, hour >= 1 {
            return "1h"
        }
        
        if let minute = components.minute, minute >= 2 {
            return "\(minute)m"
        }
        
        if let minute = components.minute, minute >= 1 {
            return "1m"
        }
        
        if let second = components.second, second >= 3 {
           // return "\(second) seconds ago"
        }
        
        return "Just now"
    }
    
    
    
    
    
     func getTime(date:Date) -> String{
        formatter.timeZone = customCurrentTimeZone
        formatter.dateFormat = "h:mm a"
        formatter.amSymbol = "AM"
        formatter.pmSymbol = "PM"
        return formatter.string(from: date)
    }
    
    func getTimePuurHours(date:Date) -> String{
       formatter.dateFormat = "h:mm a"
       formatter.amSymbol = "AM"
       formatter.pmSymbol = "PM"
       formatter.timeZone = TimeZone(secondsFromGMT: 0)
       return formatter.string(from: date)
   }
    
    func getDatePUURFromString(date:String) -> Date?{
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.date(from: date)
    }
    
     func getFullDate(date:Date) -> String{
        formatter.timeZone = customCurrentTimeZone
        formatter.dateFormat = "MMM d, yyyy"
        formatter.amSymbol = "AM"
        formatter.pmSymbol = "PM"
        return formatter.string(from: date)
    }
    
    func getDateFromString(date:String) -> Date?{
        formatter.timeZone = TimeZone(abbreviation: "UTC")!
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        return formatter.date(from: date)
    }
    
    func getUTCStringFromDate(date:Date) -> String?{
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        formatter.timeZone = TimeZone(abbreviation: "UTC")!
        return formatter.string(from: date)
    }
    
    func getUTCStringFromDateForPuurHours(date:Date) -> String?{
        printDebug("selecteddDate \(date)")
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        let currentDate = Date().toString(dateFormat: DateFormat.yyyy_MM_dd.rawValue,timeZone: TimeZone(identifier: "UTC")!)
        let earliestTime = date.toString(dateFormat: "HH:mm:ss",timeZone: TimeZone(identifier: "UTC")!)
        printDebug(earliestTime)
        let dt = "\(currentDate)T\(earliestTime)"
        let newDate = dt.toDate(dateFormat: "yyyy-MM-dd'T'HH:mm:ss",timeZone: TimeZone(identifier: "UTC")!) ?? Date()
        formatter.timeZone = TimeZone(identifier: "UTC")
        return formatter.string(from: newDate)
    }
    
    func getUTCStringPuurHours(date:Date) -> String?{
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        let currentDate = Date().toPUURString(dateFormat: DateFormat.yyyy_MM_dd.rawValue)
        let earliestTime = date.toPUURString(dateFormat: "HH:mm:ss.SSS'Z'")
        printDebug(earliestTime)
        let dt = "\(currentDate)T\(earliestTime)"
        let newDate = dt.toDate(dateFormat: "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'") ?? Date()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        return formatter.string(from: newDate)
    }
    
    
    func getUTCStringFromDateForPuurHoursCalendar(date:Date) -> String?{
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        let currentTime = Date()
        let currentDate = date.toString(dateFormat: "yyyy-MM-dd")
        let earliestTime = currentTime.toString(dateFormat: "HH:mm:ss.SSS'Z'")
        printDebug(earliestTime)
        let dt = "\(currentDate)T\(earliestTime)"
        let newDate = dt.toDate(dateFormat: "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'") ?? Date()
        formatter.timeZone = TimeZone(abbreviation: "UTC")!
        return formatter.string(from: newDate)
    }
    
    func getLocalDateFromString(date:String) -> Date?{
        formatter.timeZone = customCurrentTimeZone
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        return formatter.date(from: date)
    }
    
    func getLocalDateFromDate(date:Date,timeZone:TimeZone = AppDateFormatter.instance.customCurrentTimeZone) -> String{
        formatter.timeZone = customCurrentTimeZone
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        return formatter.string(from: date)
    }
    
    func getDayState() -> [DayState]{
        formatter.timeZone = customCurrentTimeZone
        formatter.locale = Locale.current
        return getCurrentShiftState(date: Date())
    }
    
    private func getCurrentShiftState(date:Date) -> [DayState]{
        let components = appCalender.dateComponents([.hour,.minute], from: date)
        if components.hour ?? 0 < 12{
            return DayState.allCases
        }else if components.hour ?? 0 < 18{
            return [.Puuri,.ASAP,.Flexible,.Afternoon,.Evening]
        }else{
            return [.Puuri,.ASAP,.Flexible,.Evening]
        }
    }
    
    func isDateinThisDate(dateToBeChecked:Date, inDate:Date) -> Bool{
        let checkedDateComp = appCalender.dateComponents([.day,.month,.year], from: dateToBeChecked)
        let inDateComp = appCalender.dateComponents([.day,.month,.year], from: inDate)
        return checkedDateComp == inDateComp
    }
    
    func setHoursMinSecToDatecurrent(hour:Int,min:Int,sec:Int,toDate:Date) -> Date?{
        appCalender.timeZone = TimeZone.current //TimeZone(abbreviation: "UTC")!
        return appCalender.date(bySettingHour: hour, minute: min, second: sec, of: toDate)
    }
    
    func setHoursMinSecToDateLocal(hour:Int,min:Int,sec:Int,toDate:Date) -> Date?{
        appCalender.timeZone = TimeZone(abbreviation: "UTC")!
        return appCalender.date(bySettingHour: hour, minute: min, second: sec, of: toDate)
    }
    
    func isDateUnderSubscriptionPeriod(date:String?) -> Bool{
        formatter.timeZone = TimeZone(abbreviation: "UTC")!
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let subscriptionDate = formatter.date(from: UserModel.main.subscriptionEndDate)
        let compareDate = formatter.date(from: date ?? "")
        return (compareDate ?? Date() < subscriptionDate ?? Date())
    }
    
    func isDateUnderSubscriptionPeriod(date:Date?) -> Bool{
        formatter.timeZone = TimeZone(abbreviation: "UTC")!
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        let subscriptionDate = formatter.date(from: UserModel.main.subscriptionEndDate)
        return (date ?? Date() < subscriptionDate ?? Date())
    }
    
    func getDateInCurrentTimeZone(date:Date) -> Date{
        let diff = customCurrentTimeZone.secondsFromGMT()
        return date.addingTimeInterval(TimeInterval(diff))        
    }
    
    func getRoundOffDate(date:Date) -> String{
        var calendar = Calendar.current
        calendar.timeZone = TimeZone(abbreviation: "UTC")!
        let updatedDate = calendar.date(bySetting: .second, value: 0, of: date) ?? Date()
        formatter.timeZone = TimeZone(abbreviation: "UTC")!
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        return formatter.string(from: updatedDate)
    }
    
    
    func getMonth(date:String) -> Int{
        formatter.timeZone = customCurrentTimeZone
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
        let date = formatter.date(from: date) ?? Date()
        return appCalender.component(.month, from: date)
    }
}


extension Date{
    
    func hasMonth(month:Int) -> Bool{
        let currentDateMonth = Calendar.current.component(.month, from: self)
        return month == currentDateMonth
    }
}

extension TimeZone {

    func offsetFromUTC() -> String
    {
        let localTimeZoneFormatter = DateFormatter()
        localTimeZoneFormatter.timeZone = self
        localTimeZoneFormatter.dateFormat = "Z"
        return localTimeZoneFormatter.string(from: Date())
    }

    func offsetInHours() -> String
    {
    
        let hours = secondsFromGMT()/3600
        let minutes = abs(secondsFromGMT()/60) % 60
        let tz_hr = String(format: "%+.2d:%.2d", hours, minutes) // "+hh:mm"
        return tz_hr
    }
    
    func convertToUTC(dateToConvert:String) -> String {
         let formatter = DateFormatter()
         formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'"
         let convertedDate = formatter.date(from: dateToConvert)
         formatter.timeZone = TimeZone(identifier: "UTC")
         return formatter.string(from: convertedDate!)
            
        }
}
