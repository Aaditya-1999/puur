//
//  SecondProfileSettingViewModel.swift
//  Puur
//
//  Created by Admin on 24/12/20.
//

import Foundation

final class SecondProfileSettingVM {
    private var puurPerDay : Int?
    private var timeSelection : Meridian = .open
    private var earliestTime : String = ""
    private var latestTime : String = ""
    private var isCalendarSynced : Bool = false
    static let shared = SecondProfileSettingVM()
    
    func setupDataForStep1(puurPerDay : Int) {
        self.puurPerDay = puurPerDay
    }
    
    func setupDataForStep2(timeSelection : Meridian){
        self.timeSelection = timeSelection
    }
    
    func setupDataForStep3(earliestTime : String){
        self.earliestTime = earliestTime
    }
    
    func setupDataForStep4(latestTime : String){
        self.latestTime = latestTime
    }
    
    func setupDateForStep5(isCalendarSynced : Bool){
        self.isCalendarSynced = isCalendarSynced
    }
    
    func updateUser(success: @escaping SuccessResponse, failure:  @escaping  FailureResponse){
        var dict = [String : Any]()
        dict[ApiKey.isCalendarSynced] = isCalendarSynced
        if puurPerDay != nil {
            dict[ApiKey.puurPerDay] = puurPerDay
        }
        
        if timeSelection != .open {
            if timeSelection == .am{
                dict[ApiKey.meridiem] = 1
            }else {
                dict[ApiKey.meridiem] = 2
            }
        }
        
        if !earliestTime.isEmpty {
            dict[ApiKey.earliestPuurTime] = earliestTime.convertLocalDateStringToUTCTimestamp()
        }
        
        if !latestTime.isEmpty {
            dict[ApiKey.latestPuurTime] = latestTime.convertLocalDateStringToUTCTimestamp()
            dict[ApiKey.isProfileSetting2Complete] = true
        }
        WebServices.updateProfile2User(parameters: dict, loader: true, success: { (json) in
            let user = UserModel(json[ApiKey.data])
            UserModel.main = user
            UserModel.main.isProfileSetting2Complete = true
            
            AnalyticsManager.shared.trackEvent(name: "SetPUURPrefences", parameters: [
                "Userid": UserModel.main.uid,
                "PUUR Prefences": true
            ])
            success(json)
        }) { (error, code) in
            WebServices.showErrorMessage(code: code, defaultMsg: LocalizedString.sorryWeCouldntUpdateYourProfile.localized)
            failure(error)
        }
    }
}
