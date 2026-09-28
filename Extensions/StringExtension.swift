//
//  StringExtention.swift
//  Created by Admin on 17/06/2020.
//

import Foundation
import UIKit
extension Int {
    var toWords: String {
        var wordNumber: String = ""
        //convert to words
        let numberValue = NSNumber(value: Int32(self)) //needs to be NSNumber!
        let numberFormatter = NumberFormatter()
        numberFormatter.numberStyle = .spellOut
        wordNumber = numberFormatter.string(from: numberValue) ?? ""
        return wordNumber
    }
}
extension String {
    
    ///Removes all spaces from the string
    var removeSpaces: String {
        return self.replacingOccurrences(of: " ", with: "")
    }
    
    ///Removes all HTML Tags from the string
    var removeHTMLTags: String {
        return self.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
    
    ///Returns a localized string
    var localized: String {
        return NSLocalizedString(self, tableName: nil, bundle: Bundle.main, value: "", comment: "")
    }
    
    ///Removes leading and trailing white spaces from the string
    var byRemovingLeadingTrailingWhiteSpaces: String {
        let spaceSet = CharacterSet.whitespaces
        return self.trimmingCharacters(in: spaceSet)
    }
    
    
    func condenseWhitespace() -> String {
        let components = self.components(separatedBy: .whitespacesAndNewlines)
        return components.filter { !$0.isEmpty }.joined(separator: " ")
    }
    
    public func trimTrailingWhitespace() -> String {
        if let trailingWs = self.range(of: "\\s+$", options: .regularExpression) {
            return self.replacingCharacters(in: trailingWs, with: "")
        } else {
            return self
        }
    }
    ///Returns 'true' if the string is any (file, directory or remote etc) url otherwise returns 'false'
    var isAnyUrl: Bool {
        return (URL(string: self) != nil)
    }
    
    var isNumberString: Bool {
        let spaceSet = CharacterSet.decimalDigits.inverted
        return (self.rangeOfCharacter(from: spaceSet) == nil)
    }
    
    ///Returns the json object if the string can be converted into it, otherwise returns 'nil'
    var jsonObject: Any? {
        if let data = self.data(using: .utf8) {
            do {
                return try JSONSerialization.jsonObject(with: data, options: [])
            } catch {
                printDebug(error.localizedDescription)
            }
        }
        return nil
    }
    
    ///Returns the base64Encoded string
    var base64Encoded: String {
        
        return Data(self.utf8).base64EncodedString()
    }
    
    ///Returns the string decoded from base64Encoded string
    var base64Decoded: String? {
        
        guard let data = Data(base64Encoded: self) else {
            return nil
        }
        return String(data: data, encoding: .utf8)
    }
    
    func heightOfText(_ width: CGFloat, font: UIFont) -> CGFloat {
        
        let constraintRect = CGSize(width: width, height: CGFloat.greatestFiniteMagnitude)
        
        let boundingBox = self.boundingRect(with: constraintRect, options: NSStringDrawingOptions.usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font], context: nil)
        
        return boundingBox.height
    }
    
    func widthOfText(_ height: CGFloat, font: UIFont) -> CGFloat {
        
        let constraintRect = CGSize(width: CGFloat.greatestFiniteMagnitude, height: height)
        
        let boundingBox = self.boundingRect(with: constraintRect, options: NSStringDrawingOptions.usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font], context: nil)
        
        return boundingBox.width
    }
    
    func localizedString(lang: String) -> String {
        
        let path = Bundle.main.path(forResource: lang, ofType: "lproj")
        printDebug(path)
        let bundle = Bundle(path: path!)
        printDebug(bundle)
        
        return NSLocalizedString(self, tableName: nil, bundle: bundle!, value: "", comment: "")
    }
    
    ///Returns 'true' if string contains the substring, otherwise returns 'false'
    func contains(s: String) -> Bool {
        return self.range(of: s) != nil ? true: false
    }
    
    ///Replaces occurances of a string with the given another string
    func replace(string: String, withString: String) -> String {
        return self.replacingOccurrences(of: string, with: withString, options: String.CompareOptions.literal, range: nil)
    }
    
    
    ///Converts the string into 'Date' if possible, based on the given date format and timezone. otherwise returns nil
    func toDate(dateFormat: String, timeZone: TimeZone = AppDateFormatter.instance.customCurrentTimeZone) -> Date? {
        
        let frmtr = DateFormatter()
        frmtr.locale = Locale(identifier: "en_US_POSIX")
        frmtr.dateFormat = dateFormat
        frmtr.timeZone = timeZone
        return frmtr.date(from: self)
    }
    
    func toDatePUURHours(dateFormat: String) -> Date? {
        
        let frmtr = DateFormatter()
        frmtr.dateFormat = dateFormat
        frmtr.timeZone = TimeZone(identifier: "UTC")
        return frmtr.date(from: self)
    }
    
    func toDateForCal(dateFormat: String) -> Date? {
        
        let frmtr = DateFormatter()
        frmtr.locale = Locale(identifier: "en_US_POSIX")
        frmtr.dateFormat = dateFormat
        frmtr.timeZone = TimeZone(secondsFromGMT: 0)

//        frmtr.timeZone = timeZone
        return frmtr.date(from: self)
    }
    
    
    func toDateDst(dateFormat: String,isDayLight:Bool=true) -> Date? {
        let dayLightOffset = TimeZone.current.daylightSavingTimeOffset()
        let secondsFromUTC = TimeZone.current.secondsFromGMT()
        let timezone =  TimeZone(identifier: "UTC")//TimeZone(secondsFromGMT: secondsFromUTC + Int(dayLightOffset))!
        let frmtr = DateFormatter()
        //frmtr.locale = Locale(identifier: "en_US_POSIX")
        frmtr.dateFormat = dateFormat
//        if isDayLight{
//            frmtr.timeZone = timezone
//        }else{
//            frmtr.timeZone = TimeZone.current
//        }
        return frmtr.date(from: self)
    }
    
    func toDateText(inputDateFormat: String, outputDateFormat: String, timeZone: TimeZone = AppDateFormatter.instance.customCurrentTimeZone) -> String {
        
        if let date = self.toDate(dateFormat: inputDateFormat, timeZone: timeZone) {
            return date.toString(dateFormat: outputDateFormat, timeZone: timeZone)
        } else {
            return ""
        }
    }
    
    func checkIfValid(_ validityExression: ValidityExression) -> Bool {
        
        if validityExression == .password {
            if !NSPredicate(format: "SELF MATCHES %@", ValidityExression.smallLetter.rawValue).evaluate(with: self) {
                return false
            }
            if !NSPredicate(format: "SELF MATCHES %@", ValidityExression.specialCharacter.rawValue).evaluate(with: self) {
                return false
            }
            if !NSPredicate(format: "SELF MATCHES %@", ValidityExression.number.rawValue).evaluate(with: self) {
                return false
            }
            return true
            
        } else {
            let regEx = validityExression.rawValue
            let test = NSPredicate(format: "SELF MATCHES %@", regEx)
            
            return test.evaluate(with: self)
        }
        
    }
    
    func checkIfInvalid(_ validityExression: ValidityExression) -> Bool {
        
        return !self.checkIfValid(validityExression)
    }
    
    ///Capitalize the very first letter of the sentence.
    var capitalizedFirst: String {
        guard !isEmpty else { return self }
        var result = self
        let substr1 = String(self[startIndex]).uppercased()
        result.replaceSubrange(...startIndex, with: substr1)
        return result
    }
    
    func camelCaseToWords() -> String {
        return unicodeScalars.reduce("") {
            if CharacterSet.uppercaseLetters.contains($1) {
                return ($0 + " " + String($1))
            }
            else {
                return $0 + String($1)
            }
        }
    }
    
    func stringByAppendingPathComponent(path: String) -> String {
        
        let nsSt = self as NSString
        return nsSt.appendingPathComponent(path)
    }
    
    func getLastNSubString(number: Int) -> String {
        return String(self.suffix(number))
    }
    
    func index(from: Int) -> Index {
        return self.index(startIndex, offsetBy: from)
    }
    
    func substring(from: Int) -> String {
        let fromIndex = index(from: from)
        return substring(from: fromIndex)
    }
    
    func substring(to: Int) -> String {
        let toIndex = index(from: to)
        return substring(to: toIndex)
    }
    
    func substring(with r: Range<Int>) -> String {
        let startIndex = index(from: r.lowerBound)
        let endIndex = index(from: r.upperBound)
        return substring(with: startIndex..<endIndex)
    }
    
    public var isAlphaNumeric: Bool {
        let hasLetters = rangeOfCharacter(from: .letters, options: .numeric, range: nil) != nil
        let hasNumbers = rangeOfCharacter(from: .decimalDigits, options: .literal, range: nil) != nil
        let comps = components(separatedBy: .alphanumerics)
        return comps.joined(separator: "").count == 0 && hasLetters && hasNumbers
    }
    
    public func contains(_ string: String, caseSensitive: Bool = true) -> Bool {
        if !caseSensitive {
            return range(of: string, options: .caseInsensitive) != nil
        }
        return range(of: string) != nil
    }
    
    public func starts(with prefix: String, caseSensitive: Bool = true) -> Bool {
        if !caseSensitive {
            return lowercased().hasPrefix(prefix.lowercased())
        }
        return hasPrefix(prefix)
    }
}

extension String {
    
    var html2AttributedString: NSAttributedString? {
        return Data(utf8).html2AttributedString
    }
    var html2String: String {
        return html2AttributedString?.string ?? self.removeHTMLTags
    }
}

extension String.Index {
    func distance<S: StringProtocol>(in string: S) -> Int {
        string.distance(from: string.startIndex, to: self)
    }
}

enum ValidityExression: String {
    
    case userName = "^[a-zA-z]{1,}+[a-zA-z0-9!@#$%&*]{2,15}"
    case email = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
    case mobileNumber = "^[0-9]{6,15}$"
    case password = "^(?=.*[0-9])(?=.*[@$!%*#?&])[a-z0-9@$!%*#?&]{8,}$"
    case name = "^[a-zA-Z]{2,15}"
    case webUrl = "((https|http)://)((\\w|-)+)(([.]|[/])((\\w|-)+))+"
    case interest = "/  +/g"
    case capitalLetter = ".*[A-Z]+.*"
    case smallLetter = ".*[a-z]+.*"
    case number = ".*[0-9]+.*"
    case specialCharacter  = ".*[!\"#$%&'()*+,-./:;<=>?@\\[\\\\\\]^_`{|}~]+.*"
    //".*[!&^%$#@()/,;.-]+.*"
}

extension String {
    func indices(of occurrence: String) -> [Int] {
        var indices = [Int]()
        var position = startIndex
        while let range = range(of: occurrence, range: position..<endIndex) {
            let i = distance(from: startIndex,
                             to: range.lowerBound)
            indices.append(i)
            let offset = occurrence.distance(from: occurrence.startIndex,
                                             to: occurrence.endIndex) - 1
            guard let after = index(range.lowerBound,
                                    offsetBy: offset,
                                    limitedBy: endIndex) else {
                                        break
            }
            position = index(after: after)
        }
        return indices
    }
    func getAttributedStr()->NSMutableAttributedString
    {
        if self == LocalizedString.heyUnicorn.localized {
            let attributedString = NSMutableAttributedString(string: LocalizedString.heyUnicorn.localized, attributes: [
                .font: AppFonts.PlayfairDisplay_SemiBold.withSize(38),
                .foregroundColor: AppColors.black
                ])
            attributedString.addAttributes([
            .font: AppFonts.PlayfairDisplay_SemiBold.withSize(38),
            .foregroundColor: AppColors.darkThemeColor
            ], range: NSRange(location: 4, length: 9))
            
            return attributedString
        } else {
            let attributedString = NSMutableAttributedString(string: LocalizedString.Forgotpassword.localized, attributes: [
                .font: AppFonts.PlayfairDisplay_SemiBold.withSize(38),
                .foregroundColor: AppColors.black
                ])
            attributedString.addAttributes([
            .font: AppFonts.PlayfairDisplay_SemiBold.withSize(38),
            .foregroundColor: AppColors.darkThemeColor
            ], range: NSRange(location: 7, length: 10))
            
            return attributedString
        }
    }
    func getAttributedCreateAccountStr()->NSMutableAttributedString
    {
        let attributedString = NSMutableAttributedString(string: LocalizedString.createAccount.localized, attributes: [
            .font: AppFonts.PlayfairDisplay_SemiBold.withSize(32),
            .foregroundColor: AppColors.black
            ])
        attributedString.addAttributes([
        .font: AppFonts.PlayfairDisplay_SemiBold.withSize(32),
        .foregroundColor: AppColors.darkThemeColor
        ], range: NSRange(location: 10, length: 7))
        
        return attributedString
    }
    
    func toLocal(format: DateFormat) -> Date? {
        return CommonFunctions.utcToLocalDate(dateStr: self, format: format)
    }
    
    func toTimeStamp() -> Int {
        guard let date = self.toDate(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) else { return Int(Date().timeIntervalSince1970 * 1000) }
        return Int(date.timeIntervalSince1970)*1000
    }
    
    func convertDateStringToTimestamp() -> Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.timeZone = TimeZone(identifier: "UTC")

        if let date = dateFormatter.date(from: self) {
            return Int(date.timeIntervalSince1970)*1000
        } else {
            print("Invalid date format")
            return Int(Date().timeIntervalSince1970 * 1000)
        }
    }
    
    func convertLocalDateStringToUTCTimestamp() -> Int {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        // Parse local date
        if let localDate = dateFormatter.date(from: self) {
            // Convert local date to UTC
            let utcTimeZone = TimeZone(identifier: "UTC")!
            dateFormatter.timeZone = utcTimeZone
            let utcDate = dateFormatter.string(from: localDate)

            // Parse UTC date
            if let convertedDate = dateFormatter.date(from: utcDate) {
                return Int(convertedDate.timeIntervalSince1970)*1000
            } else {
                print("Error parsing UTC date")
                return Int(Date().timeIntervalSince1970 * 1000)
            }
        } else {
            print("Invalid local date format")
            return Int(Date().timeIntervalSince1970 * 1000)
        }
    }
    
    func toPuurHoursTimeStamp() -> Int {
        guard let date = self.toDatePUURHours(dateFormat: DateFormat.yyyyMMddTHHmmssSSSZ.rawValue) else { return Int(Date().timeIntervalSince1970 * 1000) }
        return Int(date.timeIntervalSince1970)*1000
    }
    
    func height(withConstrainedWidth width: CGFloat, font: UIFont) -> CGFloat {
        let constraintRect = CGSize(width: width, height: .greatestFiniteMagnitude)
        let boundingBox = self.boundingRect(with: constraintRect, options: .usesLineFragmentOrigin, attributes: [NSAttributedString.Key.font: font], context: nil)
        return boundingBox.height
    }
    
}

extension String {
    func before(first delimiter: Character) -> String {
        if let index = firstIndex(of: delimiter) {
            let before = prefix(upTo: index)
            return String(before)
        }
        return ""
    }
    
    func after(first delimiter: Character) -> String {
        if let index = firstIndex(of: delimiter) {
            let after = suffix(from: index).dropFirst()
            return String(after)
        }
        return ""
    }
}

extension String {

    func containsEmoji() -> Bool {
        
        for character in self {
            var shouldCheckNextScalar = false
            for scalar in character.unicodeScalars {
               if shouldCheckNextScalar {
                    if scalar == "\u{FE0F}" { // scalar that indicates that character should be displayed as emoji
                        return true
                    }
                    shouldCheckNextScalar = false
                }
                
                if scalar.properties.isEmoji {
                    if scalar.properties.isEmojiPresentation {
                        return true
                    }
                    shouldCheckNextScalar = true
                }
            }
        }
        
        return false
    }
    
    func hasSpecialCharacters() -> Bool {

        do {
            let regex = try NSRegularExpression(pattern: ".*[^A-Za-z0-9].*", options: .caseInsensitive)
            if let _ = regex.firstMatch(in: self, options: NSRegularExpression.MatchingOptions.reportCompletion, range: NSMakeRange(0, self.count)) {
                return true
            }

        } catch {
            debugPrint(error.localizedDescription)
            return false
        }

        return false
    }
    
    
    
}

