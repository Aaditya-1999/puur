//  RealmManager.swift

import Foundation
import RealmSwift
import SwiftyJSON

@available(iOS 13.0, *)
public class RealmManager {
    
    /// What type of contacts the Realm will deal eg: Phone numbers, emails, or both
    /// - Parameters:
    ///  - case: `phone_` The Realm will deal with the Phone Numbers.
    ///  - case: `email_` The Realm will deal with the emails.
    public enum PhoneDirectoryRequireType {
        case phone_
        case email_
    }
    
    /// Describes the current status of contact Syncing from the Realm.
    /// - Parameters:
    ///   - case: `syncing` the contacts are syncing from the phone directory to the Realm DB.
    ///   - case: `syncingCompleted` the contacts are synced from the phone directory to the Realm DB.
    ///   - case: `permissionError` throws an error before starting syncing if the contact permission is not granted.
    ///   - case: `none_` the contacts are not yet synced.
    ///   - case: `syncingError` when the syncing fails from the phone directory to the Realm DB.
    ///   - case: `syncingToServer` the contacts are syncing from the Realm DB to the server.
    ///   - case: `syncingToServerCompleted` the contacts are synced from the Realm DB to the server.
    ///   - case: `syncingToServerFailed` when the syncing fails from the Realm DB to the Realm DB.
    public enum ContactRealmSynStatus {
        case syncing
        case syncingCompleted
        case syncingError
        case syncingToServer
        case syncingToServerCompleted
        case syncingToServerFailed
        case permissionError
        case none_
    }
    
    /// This is about the contact sync status bwtween Our Server and Realm DB
    /// - Parameters:
    ///  - case: `added` Newly added the item which is not yet synced to the Server
    ///  - case : `updated` Updated  the exis item which is not yet synced to the Server
    ///  - case: `deleted` Deleted item from the Phone Directory and marked as deleted into the Rela Lcoal DB.
    ///  - case: `synced` The item is synced with the Server
    public enum ContactStatus: Int {
        case added = 3
        case updated = 2
        case deleted = 1
        case synced = 0
    }

    //MARK: Variables
    public static let shared = RealmManager()
    public var realmLocal: Realm = try! Realm()
    public var contactRealmSyncStatus: ContactRealmSynStatus = .none_ {
        didSet {
            NotificationCenter.default.post(name: .contactRealmSyncStausChanged, object: nil, userInfo: nil)
        }
    }
    
    //MARK: Initializers
    private init() {
        if #available(iOS 15.0.0, *) {
            NotificationCenter.default.addObserver(self, selector: #selector(addressBookDidChange), name: .CNContactStoreDidChange, object: nil)
        }
    }
    
    //MARK: Deinitializers
    deinit {
        NotificationCenter.default.removeObserver(self, name: .CNContactStoreDidChange, object: nil)
    }
}

@available(iOS 13.0, *)
public extension RealmManager {
    
    /// This method is used to initialize the networking parameters for server transactions.
    /// Eg:
    /// - Post the contacts to the server.
    /// - Update the contacts on the server.
    /// - Delete some or all contacts from the server.
    /// - Fetch contacts from the server.
    func configure(baseUrl: String, endPoint: String, accessToken: String) {
        Networking.shared.baseUrl = baseUrl
        Networking.shared.endPoint = endPoint
        Networking.shared.accessToken = accessToken
    }
    
    /// The local path URL of the Storage(Realm Local DB)
    func printLocalPath() {
        print("Realm Local DB Path:\n" + "\(realmLocal.configuration.fileURL ?? URL(fileURLWithPath: ""))")
    }
}

//MARK: Helping Methods
//=====================
@available(iOS 13.0, *)
extension RealmManager {
    
    /// This returns the object from the realm DB after matching the predicate.
    /// - Parameters:
    ///   - id: This is the Primary key of the object.
    public func fetchParticularContact(id: ObjectId?) -> contacts? {
        guard let id = id else {
            print("ObjectId is not found")
            return nil
        }
        return realmLocal.object(ofType: contacts.self, forPrimaryKey: id)
    }
    
    /// Callback comes when changes occur in CNContactStore (Phone Directory).
    @available(iOS 15.0.0, *)
    @objc private func addressBookDidChange(notification: Notification) {
        Task {
            await self.syncAllContactsToRealm()
        }
    }
}

//MARK: CURD Operation Methods
//============================
@available(iOS 13.0, *)
public extension RealmManager {
    
    /// Fetch all the contacts from the Realm local DB.
    func fetchAllContacts(_ excluded: [ContactStatus] = []) -> [contacts] {
        let allRealmLocalContacts: [contacts] = RealmManager.shared.realmLocal.objects(contacts.self).map({ $0 })
        return allRealmLocalContacts.filter({ eachContact -> Bool in
            if let status = eachContact.status, let contactStatus = ContactStatus(rawValue: status) {
                return !excluded.contains(contactStatus)
            } else {
                return false
            }
        })
    }
    
    /// Adds an item into the Realm local DB.
    func addItem(object: contacts) {
        try! realmLocal.write {
            realmLocal.add(object)
        }
    }
    
    /// Adds multiple items into the Realm local DB.
    func addItems(object: [contacts]) {
        try! realmLocal.write {
            realmLocal.add(object)
        }
    }
    
    /// Update an item into the Realm local DB.
    func updateItem(object: contacts) {
        try! realmLocal.write {
            realmLocal.add(object, update: .modified)
        }
    }
    
    /// Update multiple items into the Realm local DB.
    func updateItems(object: [contacts]) {
        try! realmLocal.write {
            realmLocal.add(object, update: .modified)
        }
    }
    
    /// Delete all the existing items from the Realm local DB.
    func deleteAllObjects() {
        try! realmLocal.write {
            let allContacts = realmLocal.objects(contacts.self)
            realmLocal.delete(allContacts)
            contactRealmSyncStatus = .none_
        }
    }
    
    /// Delete a specific existing item from the Realm local DB.
    func deleteObject(object: contacts, completion: (()-> Void)? = nil) {
        try! realmLocal.write {
            realmLocal.delete(object)
            completion?()
        }
    }
    
    /// Delete multiple specific items from the Realm local DB.
    func deleteObjects(object: [contacts], completion: (()-> Void)? = nil) {
        try! realmLocal.write {
            realmLocal.delete(object)
            completion?()
        }
    }
}

//MARK: SyncAllContactsToRealm
//============================
@available(iOS 13.0, *)
public extension RealmManager {
    
    /// Sync all the contacts to the Realm DB.
    /// Also this works as:
    /// - Initially uploads all contacts
    /// - And then works as:
    ///     - Add new contact
    ///     - Update existing ones
    ///     - Delete if there is no contact existing in the Phone Directory but in the realm it exists.
    @available(iOS 15.0.0, *)
    func syncAllContactsToRealm(error: (()-> Void)? = nil) async {
        
        /// Fetch all the contacts from the  Realm local DB.
        /// Convert them into the `AppContactModel` model
        /// return as Set for further operations
        @Sendable func getRealmContactsSet() -> Set<AppContactModel> {
            let realmServerContacts: [contacts] = self.fetchAllContacts()
            return Set(realmServerContacts.map({ AppContactModel($0) }))
        }
        
        /// Fetch all the contacts from the Device (Phone Directory)
        /// Convert them into `AppContactModel` model
        /// return as Set for further operations
        @Sendable func getPhoneContactsSet() async -> Set<AppContactModel> {
            let phoneContacts = try? await fetchContacts()
            var formattedPhoneContact: [AppContactModel] = []
            ///
            if let phoneContacts = phoneContacts {
                formattedPhoneContact = contacts().getSeparatedEmailPhoneObjects(cnContacts: phoneContacts).map({AppContactModel($0)})
            }
            ///
            return Set(formattedPhoneContact)
        }
        
        /// This is used to delete all contacts from the server based on a condition.
        /// - If the Realm DB is empty, delete all contacts from the server, then start syncing.
        /// - If the Realm DB is not empty, start syncing directly.
        func checkRealmDbIsEmptyOrNot() {
            DispatchQueue.main.async {
                self.contactRealmSyncStatus = .syncing
                if self.fetchAllContacts().isEmpty {
                    self.deleteAllContactsFromServer({ [weak self] in
                        guard let _ = self else { return }
                        startSyncing()
                    }, failure: { [weak self] in
                        guard let self = self else { return }
                        self.contactRealmSyncStatus = .syncingError
                    })
                } else {
                    startSyncing()
                }
            }
        }
        
        /// Syncing the contacts using the intersection to avoid the NxN loop
        /// We have initialized the Realm DB and stored the contacts data into the Realm DB. Instead of returning of list of contacts by closure.
        /// We can fetch the realm contacts by using this LOC-  RealmManager.shared.fetchAllContacts()
        @Sendable func startSyncing() {
            DispatchQueue.main.async {
                Task {
                    var realmContactsSet: Set<AppContactModel> = getRealmContactsSet()
                    var phoneContactSet: Set<AppContactModel> = await getPhoneContactsSet()
                    var realmContactsTempSetToDelete: Set<AppContactModel> = []
                    /// Remove Common Contacts
                    let commonContactsInsideRealmAndPhoneDirectory = realmContactsSet.intersection(phoneContactSet)
                    let _ = commonContactsInsideRealmAndPhoneDirectory.forEach({ eachCommonContact in
                        realmContactsSet.remove(eachCommonContact)
                        phoneContactSet.remove(eachCommonContact)
                    })
                    /// Add, Update & Delete the Contacts
                    phoneContactSet.forEach({ eachPhoneContact in
                        /// Update Existing Item
                        if realmContactsSet.contains(where: { $0.mobileNo == eachPhoneContact.mobileNo }) {
                            realmContactsSet.forEach({ eachRealmContact in
                                /// Update Name
                                if eachPhoneContact.mobileNo == eachRealmContact.mobileNo {
                                    let contact = contacts(eachRealmContact)
                                    contact.name = eachPhoneContact.name
                                    contact.firtsName = eachPhoneContact.firstName?.removingWhitespaces()
                                    contact.lastName = eachPhoneContact.lastName?.removingWhitespaces()
                                    contact.status = ContactStatus.updated.rawValue
                                    self.updateItem(object: contact)
                                    realmContactsTempSetToDelete.insert(eachRealmContact)
                                }
                            })
                        } else {
                            /// Add New Item
                            let object = contacts(eachPhoneContact)
                            object.status = ContactStatus.added.rawValue
                            self.addItem(object: object)
                        }
                    })
                    /// Delete Items: If any exist on RealmDB but not in Phone Directory
                    realmContactsSet.subtracting(realmContactsTempSetToDelete).forEach({ eachDeleteObject in
                        if let object = self.fetchParticularContact(id: contacts(eachDeleteObject)._id) {
                            try? RealmManager.shared.realmLocal.write {
                                object.status = ContactStatus.deleted.rawValue
                            }
                        }
                    })
                    self.contactRealmSyncStatus = .syncingCompleted
                    self.syncRealmDbContactsToServer()
                }
            }
        }
        
        /// Check for the permission and start syncing the contacts
        let status = authorizationStatus()
        switch status {
        case .notDetermined:
            requestAccess { result in
                switch result {
                case .success(_):
                    checkRealmDbIsEmptyOrNot()
                case .failure(_):
                    self.contactRealmSyncStatus = .permissionError
                }
            }
        case .restricted, .denied:
            self.contactRealmSyncStatus = .permissionError
        case .authorized:
            checkRealmDbIsEmptyOrNot()
        @unknown default:
            self.contactRealmSyncStatus = .permissionError
        }
    }
}

@available(iOS 13.0, *)
private extension RealmManager {
    
    /// This method is used to initiate the contact syncing to the server.
    /// - These APIs (Post, Update, Delete) are being called inside a DispatchGroup.
    /// - DispatchGroup helps to execute a callback once all three APIs are completed, whether they succeed or fail.
    func syncRealmDbContactsToServer() {
        let dispatchGroup = DispatchGroup()
        var contactRealmSyncTempStatus: ContactRealmSynStatus? = nil
        contactRealmSyncStatus = .syncingToServer
        /// Post contacts to server
        dispatchGroup.enter()
        postContactToServer(completion: { [weak self] in
            guard let _ = self else { return }
            dispatchGroup.leave()
        }, failure: { [weak self] in
            guard let _ = self else { return }
            contactRealmSyncTempStatus = .syncingToServerFailed
            dispatchGroup.leave()
        })
        
        /// Update contacts on the server
        dispatchGroup.enter()
        updateContactsToServer(success: { [weak self] in
            guard let _ = self else { return }
            dispatchGroup.leave()
        }, failure: { [weak self] in
            guard let _ = self else { return }
            contactRealmSyncTempStatus = .syncingToServerFailed
            dispatchGroup.leave()
        })
        
        /// Delete contacts from the server
        dispatchGroup.enter()
        deleteContactsFromServer(success: { [weak self] in
            guard let _ = self else { return }
            dispatchGroup.leave()
        }, failure: { [weak self] in
            guard let _ = self else { return }
            contactRealmSyncTempStatus = .syncingToServerFailed
            dispatchGroup.leave()
        })
        
        /// Once all three APIs are completed, the callback is invoked within this.
        dispatchGroup.notify(queue: .main) { [weak self] in
            guard let self = self else { return }
            self.contactRealmSyncStatus = contactRealmSyncTempStatus ?? .syncingToServerCompleted
        }
    }
}

//MARK: Server APIs
//=================
@available(iOS 13.0, *)
private extension RealmManager {
    
    func postContactToServer(completion: @escaping (()-> Void), failure: @escaping (()-> Void)) {
        
        /// This method is used to post the contacts to the server in chunks.
        /// Also this works as:
        /// - Mark all the posted contacts' status as synced, which is '0', in the Realm DB.
        /// - Also, assign the contact's unique server ID to the corresponding Realm row for future transactions with the server.
        func postChunksData(newlyAddedContacts: [contacts]) {
            WebServices.postContactToServer(rContacts: newlyAddedContacts, success: { [weak self] json in
                guard let self = self else { return }
                print(json)
                let reponseContactsArray = json[ApiKey.data].arrayValue.map({contacts.init($0)})
                print(reponseContactsArray)
                for sContact in newlyAddedContacts {
                    for serverContact in reponseContactsArray {
                        if sContact.firtsName == serverContact.firtsName && sContact.lastName == serverContact.lastName && sContact.mobileNo == serverContact.mobileNo {
                            let contact = contacts(sContact)
                            contact.contactServer_Id = serverContact.contactServer_Id
                            contact.status = ContactStatus.synced.rawValue
                            self.updateItem(object: contact)
                            break
                        }
                    }
                }
                self.postContactToServer(completion: completion, failure: failure)
            }, failure: { error in
                failure()
                print(error.localizedDescription)
            })
        }
        
        /// Fetch all newly added contacts from the realmDB whose status is marked as '3'.
        let refreshedContacts = self.fetchAllContacts([.deleted, .synced, .updated])
        if refreshedContacts.count == 0 {
            completion()
            return
        } else if refreshedContacts.count <= AppConstants.postContactsLimit {
            postChunksData(newlyAddedContacts: refreshedContacts)
        } else {
            postChunksData(newlyAddedContacts: Array(refreshedContacts.prefix(upTo: AppConstants.postContactsLimit)))
        }
    }
    
    /// This method is used to delete the contacts whose contact unique IDs are passed in as parameters.
    /// Also this works as:
    /// - Delete the corresponding contact rows from the Realm DB upon successful deletion.
    func deleteContactsFromServer(success: @escaping (()-> Void), failure: @escaping (()-> Void)) {
        /// Fetch all deleted contacts from the RealmDB whose status is marked as '1'.
        let deletedContacts = self.fetchAllContacts([.updated, .synced, .added])
        if deletedContacts.isEmpty {
            success()
            return
        }
        var idsArray = [String]()
        for dContact in deletedContacts {
            guard let _id = dContact.contactServer_Id else { return }
            idsArray.append(_id)
        }
        WebServices.deleteContactsFromServer(contactIdArray: idsArray, success: { [weak self] json in
            guard let self = self else { return }
            self.deleteObjects(object: deletedContacts)
            success()
        }, failure: { error in
            failure()
            print(error.localizedDescription)
        })
    }
    
    /// This method is used to delete all contacts from the server.
    func deleteAllContactsFromServer(_ completion: @escaping () -> (), failure: @escaping () -> ()) {
        WebServices.deleteAllContactsFromServer(success: { [weak self] json in
            guard let _ = self else { return }
            completion()
        }, failure: { error in
            failure()
            print(error.localizedDescription)
        })
    }
    
    func updateContactsToServer(success: @escaping (()-> Void), failure: @escaping (()-> Void)) {
        
        /// This method is used to update the contacts on the server, for example, if any contact's name has been changed.
        /// Also this works as:
        /// - Mark all the updated contacts' status as synced, which is '0', in the Realm DB.
        /// - Also, assign the updated values to the corresponding Realm row."
        func updateContacts(params: [JSONDictionary], updatedContact: [contacts]) {
            WebServices.updateContactsToServer(params: params, success: { [weak self] json in
                print(json)
                guard let self = self else { return }
                for uContact in updatedContact {
                    let contact = contacts(uContact)
                    contact.status = ContactStatus.synced.rawValue
                    self.updateItem(object: contact)
                }
                success()
            }, failure: { error in
                failure()
                print(error.localizedDescription)
            })
        }
        
        /// Fetch all updated contacts from the realmDB whose status is marked as '2'.
        let updatedContacts = self.fetchAllContacts([.deleted, .synced, .added])
        if updatedContacts.isEmpty {
            success()
            return
        } else {
            var params = [JSONDictionary]()
            updatedContacts.forEach({ eachUpdatedContact in
                var nestedParams: JSONDictionary = [ApiKey.contactSyncId: eachUpdatedContact.contactServer_Id ?? "",
                                                    ApiKey.firstName: eachUpdatedContact.firtsName ?? ""]
                if let lastName = eachUpdatedContact.lastName, !lastName.isEmpty {
                    nestedParams[ApiKey.lastName] = lastName
                }
                if let email = eachUpdatedContact.email, !email.isEmpty {
                    nestedParams[ApiKey.email] = email
                }
                params.append(nestedParams)
            })
            print(params)
            updateContacts(params: params, updatedContact: updatedContacts)
        }
    }
}

@available(iOS 13.0, *)
public extension RealmManager {
    
    /// Fetch all contacts from the server, this involves pagination.
    func fetchContactsFromServer(page: Int, success: @escaping(JSON) -> Void, failure: @escaping (Error) -> Void) {
        WebServices.fetchContactFromServer(page: page) { (json) in
            success(json)
        } failure: { error in
            print(error.localizedDescription)
            failure(error)
        }
    }
}

//MARK: StringExtension
//=====================
public extension String {
    
    /// This is used to return the ObjectId type of object using string value
    /// And the string value must be 24 hex digits, if not it returns a nil
    var convertToObjectId: ObjectId? {
        try? ObjectId(string: self)
    }
    
    /// This is used to obtain the CountryCode.
    /// Extract the CountryCode from the phone number:
    /// - If the number contains "+":
    ///     - Split the number string into sub-strings, separated by white space.
    ///     - And return the first separated string as the CountryCode
    /// - If it does not contain "+", return the CountryCode according to the Locale region.
    var getCountryCode: String {
        if self.contains("+") {
            let separatedPhoneNumber = self.split(separator: " ")
            if let firstIndexValue = separatedPhoneNumber.first, separatedPhoneNumber.count > 1 {
                return String(firstIndexValue)
            }
        }
        return CountryIsoCodesModel.getCountryCode()
    }
    
    func removingWhitespaces() -> String {
        let spaceSet = CharacterSet.whitespaces
        return self.trimmingCharacters(in: spaceSet)
    }
}
