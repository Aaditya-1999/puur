//  ContactSyncRModel.swift

import Foundation
import RealmSwift
import SwiftyJSON

public extension Notification.Name {
    /// Notification for when the status of contact Realm sync changes
    static let contactRealmSyncStausChanged = Notification.Name("contactRealmSyncStausChanged")
}

public class contacts: Object {
    
    //MARK: Variables
    @Persisted (primaryKey: true) public var _id: ObjectId?
    @Persisted var contactUserId: ObjectId?
    @Persisted var contactServer_Id: String? = nil
    @Persisted var countryCode: String? = nil
    @Persisted var deviceId: String? = nil
    @Persisted var isAppUser: Bool? = nil
    @Persisted public var status: Int? = nil
    @Persisted var userId: ObjectId?
    @Persisted public var profilePicture: String? = nil
    @Persisted public var mobileNo: String?
    @Persisted public var name: String?
    @Persisted public var firtsName: String?
    @Persisted public var lastName: String? = nil
    @Persisted public var email: String? = nil
    var created: Int? = Int(Date().timeIntervalSince1970) * 1000
    var platform: String? = nil
    
    //MARK: Methods
    public override class func primaryKey() -> String? {
        return "_id"
    }
    
    //MARK: Initializers
    override init() {}
    
    init(contactId: String, email: String? = "", mobileNo: String? = "", firstName: String? = nil, lastName: String? = nil) {
        super.init()
        self._id = ObjectId.generate()
        self.contactUserId = ObjectId.generate()
        self.email = email
        self.mobileNo = mobileNo
        self.firtsName = (firstName ?? "").isEmpty ? "#" : firstName?.removingWhitespaces()
        self.lastName = lastName?.removingWhitespaces()
        self.name = (self.firtsName ?? "") + " " + (self.lastName ?? "")
        self.countryCode = mobileNo?.getCountryCode
        self.userId = ObjectId.generate()
    }
    
    init(_ appContactModel: AppContactModel) {
        super.init()
        self._id = appContactModel._id?.convertToObjectId
        self.contactUserId = appContactModel._id?.convertToObjectId
        self.countryCode = appContactModel.countryCode
        self.created = appContactModel.created
        self.deviceId = appContactModel.deviceId
        self.email = appContactModel.email
        self.isAppUser = appContactModel.isAppUser
        self.mobileNo = appContactModel.mobileNo
        self.name = appContactModel.name
        self.firtsName = appContactModel.firstName
        self.lastName = appContactModel.lastName
        self.platform = appContactModel.platform
        self.profilePicture = appContactModel.profilePicture
        self.status = appContactModel.status
        self.userId = appContactModel._id?.convertToObjectId
        self.contactServer_Id = appContactModel.contactServer_Id
    }
    
    init(_ contacts: contacts) {
        super.init()
        self._id = contacts._id
        self.contactUserId = contacts.contactUserId
        self.countryCode = contacts.countryCode
        self.created = contacts.created
        self.deviceId = contacts.deviceId
        self.email = contacts.email
        self.isAppUser = contacts.isAppUser
        self.mobileNo = contacts.mobileNo
        self.name = contacts.name
        self.firtsName = contacts.firtsName
        self.lastName = contacts.lastName
        self.platform = contacts.platform
        self.profilePicture = contacts.profilePicture
        self.status = contacts.status
        self.userId = contacts.userId
        self.contactServer_Id = contacts.contactServer_Id
    }
    
    public init(_ json: JSON) {
        self.contactServer_Id = json[ApiKey._id].stringValue
        self.countryCode = json[ApiKey.countryCode].stringValue
        self.name = json[ApiKey.name].stringValue
        self.firtsName = json[ApiKey.firstName].stringValue
        self.lastName = json[ApiKey.lastName].stringValue
        self.mobileNo = json[ApiKey.mobileNo].stringValue
    }
}

//MARK: Public Methods
//====================
public extension contacts {
    
    /// Return the `[contacts]` model with each PhoneNumber and Email of the `CNContact`.
    /// - Parameters:
    ///  -  cnContact: This is the `CNContact` type of model which takes as input in this method and returns the `[contacts]` model
    ///  - items: Array of `PhoneDirectoryRequireType` returns the `[contacts]` according to the `PhoneDirectoryRequireType` eg:
    ///     - `[phone_]` returns only phone numbers
    ///     - `[email_]` return only emails
    ///     - `[phone_, email_]` return both phone numbers and emails
    @available(iOS 13.0, *)
    func getSeparatedEmailPhoneObjects(cnContact: CNContact, items: [RealmManager.PhoneDirectoryRequireType] = [.phone_]) -> [contacts] {
        var formattedContacts: [contacts] = []
        if items.contains(.phone_) {
            cnContact.phoneNumbers.forEach({ eachPhone in
                let object = contacts(contactId: cnContact.identifier,
                                      mobileNo: eachPhone.value.stringValue,
                                      firstName: "\(cnContact.givenName)",
                                      lastName : "\(cnContact.familyName)")
                formattedContacts.append(object)
            })
        }
        if items.contains(.email_) {
            cnContact.emailAddresses.forEach({ eachEmail in
                let object = contacts(contactId: cnContact.identifier,
                                      email: eachEmail.value.description,
                                      firstName: "\(cnContact.givenName)",
                                      lastName : "\(cnContact.familyName)")
                formattedContacts.append(object)
            })
        }
        return formattedContacts
    }
    
    /// Return the `[contacts]` model with each PhoneNumber and Email of the `[CNContact]`.
    /// - Parameters:
    ///  -  cnContact: This is the array of `CNContact` type of model which takes as input in this method and returns the `[contacts]` model
    ///  - items: Array of `PhoneDirectoryRequireType` returns the `[contacts]` according to the `PhoneDirectoryRequireType` eg:
    ///     - `[phone_]` returns only phone numbers
    ///     - `[email_]` return only emails
    ///     - `[phone_, email_]` return both phone numbers and emails
    @available(iOS 13.0, *)
    func getSeparatedEmailPhoneObjects(cnContacts: [CNContact], items: [RealmManager.PhoneDirectoryRequireType] = [.phone_]) -> [contacts] {
        var formattedContacts: [contacts] = []
        cnContacts.forEach({ eachContact in
            if items.contains(.phone_) {
                eachContact.phoneNumbers.forEach({ eachPhone in
                    let object = contacts(contactId: eachContact.identifier,
                                          mobileNo: eachPhone.value.stringValue,
                                          firstName: "\(eachContact.givenName)",
                                          lastName : "\(eachContact.familyName)")
                    formattedContacts.append(object)
                })
            }
            if items.contains(.email_) {
                eachContact.emailAddresses.forEach({ eachEmail in
                    let object = contacts(contactId: eachContact.identifier,
                                          email: eachEmail.value.description,
                                          firstName: "\(eachContact.givenName)",
                                          lastName : "\(eachContact.familyName)")
                    formattedContacts.append(object)
                })
            }
        })
        return formattedContacts
    }
}

//MARK: AppContactModel
//=====================
/// This is a structure used to find the intersection between the phone directory and realm contacts
/// Convert the `contacts` into `AppContactModel` and find the intersected contacts
struct AppContactModel: Codable, Hashable {
    
    //MARK: Variables
    var _id: String? = ObjectId.generate().stringValue
    var contactUserId: String? = ObjectId.generate().stringValue
    var countryCode: String?
    var created: Int?
    var deviceId: String?
    var email: String?
    var isAppUser: Bool?
    var mobileNo: String?
    var name: String?
    var firstName: String?
    var lastName: String?
    var platform: String?
    var profilePicture: String?
    var status: Int?
    var userId: String? = ObjectId.generate().stringValue
    var isSelected: Bool = false
    var contactType: String?
    var chatId: String?
    var broadCastId: String?
    var completeNumber: String = ""
    var isGroup: Bool = false
    var about: String?
    var displayName: String = ""
    var contactServer_Id: String = ""
    
    //MARK: Initializers
    init(_ contact: contacts) {
        _id = contact._id?.stringValue
        contactUserId = contact.contactUserId?.stringValue
        countryCode = contact.countryCode
        created = contact.created
        deviceId = contact.deviceId
        email = contact.email
        isAppUser = contact.isAppUser
        mobileNo = contact.mobileNo
        name = contact.name
        firstName = contact.firtsName
        lastName = contact.lastName
        platform = contact.platform
        profilePicture = contact.profilePicture
        status = contact.status
        userId = contact.userId?.stringValue
        displayName = contact.name ?? ""
        contactServer_Id = contact.contactServer_Id ?? ""
    }
    
    /// This is used to define the comparison criteria between `AppContactModel` objects and it returns the Bool value
    /// Comparision criteria are defined, mobileNo and name must be the same
    /// eg: `AppContactModelObjectOne` == `AppContactModelObjectTwo`
    /// So if mobileNo and name are the same in both objects it will return `true`
    /// - Parameters:
    ///  - lhs is object one eg: AppContactModelObjectOne
    ///  - rhs is object two eg: AppContactModelObjectTwo
    static func == (lhs: Self, rhs: Self) -> Bool {
        return ((lhs.mobileNo ?? "") + (lhs.name ?? "")) == ((rhs.mobileNo ?? "") + (rhs.name ?? ""))
    }
    
    /// This method is used to define the criteria to compare the objects while intersecting the Sets of contacts
    func hash(into hasher: inout Hasher) {
        hasher.combine((mobileNo ?? "") + (name ?? ""))
    }
}

//MARK: CountryIsoCodesModel
//==========================
/// This is a structure that contains the ISO codes of countries.
public struct CountryIsoCodesModel {
    
    static let defaultCode: String = "+91"
    static let countryCodeJsonPath: String = "contactsyncsdk-main/Sources/ContactsSyncing/RealmDB/CountryData"
    static let countryCodeJsonExtension: String = "json"
    static var isoCodes: [String: String] = [:]
    
    /// This method returns the CountryCode according to the abbreviation of the country.
    /// - Parameters:
    ///  - abbreviation: This is a region (country) identifier according to which the country code will be returned.
    static func getCountryCode(_ abbreviation: String) -> String {
        /// If 'isoCodes' is empty, initialize it by extracting the country code JSON
        if isoCodes.isEmpty {
            setupIsoDict()
        }
        return "+" + (isoCodes[abbreviation] ?? defaultCode)
    }
    
    /// This method returns the CountryCode according to the locale of the region.
    /// Please change the default country code as per the requirement or functionality.
    /// eg: change "return defaultCode" to "UserModel.main.countryCode"
    static func getCountryCode() -> String {
        if #available(iOS 16, *) {
            if let abbreviation = Locale.current.region?.identifier {
                return CountryIsoCodesModel.getCountryCode(abbreviation)
            }
        } else {
            if let abbreviation = ((Locale.current as NSLocale).object(forKey: .countryCode)) as? String {
                return CountryIsoCodesModel.getCountryCode(abbreviation)
            }
        }
        return CountryIsoCodesModel.defaultCode
    }
    
    /// This method is used to extract the country codes from the JSON into a dictionary.
    static func setupIsoDict() {
        if let fileUrl = Bundle.main.url(forResource: countryCodeJsonPath, withExtension: countryCodeJsonExtension) {
            do {
                let jsonData = try Data(contentsOf: fileUrl)
                if let jsonDict = try JSONSerialization.jsonObject(with: jsonData, options: []) as? [String: String] {
                    isoCodes = jsonDict
                }
            } catch {
                print("Error decoding JSON: \(error)")
            }
        }
    }
}
