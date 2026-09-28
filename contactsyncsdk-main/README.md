# Contacts Syncing

A Swift library for Contacts Syncing.

- [Contacts Syncing](#Contacts Syncing)
  - [Requirements](#requirements)
  - [Installation](#installation)
    - [Swift Package Manager](#swift-package-manager)
  - [Get started](#get-started)
    - [async-await](#async-await)
      - [Requests access to the user's contacts](#requests-access-to-the-users-contacts)
      - [Request the current authorization status](#request-the-current-authorization-status)
      - [Fetch all contacts from device](#fetch-all-contacts-from-device)
      - [Fetch contacts matching a name.](#fetch-contacts-matching-a-name)
      - [Fetch contacts matching an email address.](#fetch-contacts-matching-an-email-address)
      - [Fetch contacts matching a phone number.](#fetch-contacts-matching-a-phone-number)
      - [To fetch contacts matching contact identifiers.](#to-fetch-contacts-matching-contact-identifiers)
      - [To fetch contacts matching group identifier](#to-fetch-contacts-matching-group-identifier)
      - [find the contacts in the specified container.](#find-the-contacts-in-the-specified-container)
      - [Fetch a contact with a given identifier.](#fetch-a-contact-with-a-given-identifier)
      - [Add contact to the contact store.](#add-contact-to-the-contact-store)
      - [Update contact to the contact store.](#update-contact-to-the-contact-store)
      - [Delete contact to the contact store.](#delete-contact-to-the-contact-store)
      - [Adds a group to the contact store.](#adds-a-group-to-the-contact-store)
      - [Fetches all groups in the contact store.](#fetches-all-groups-in-the-contact-store)
      - [Updates an existing group in the contact store.](#updates-an-existing-group-in-the-contact-store)
      - [Deletes a group from the contact store.](#deletes-a-group-from-the-contact-store)
      - [Find the contacts that are members in the specified group.](#find-the-contacts-that-are-members-in-the-specified-group)
      - [Add a new member to a group.](#add-a-new-member-to-a-group)
      - [Removes a contact as a member of a group.](#removes-a-contact-as-a-member-of-a-group)
    - [closures](#closures)
      - [Requests access to the user's contacts](#requests-access-to-the-users-contacts-1)
      - [Fetch all contacts from device](#fetch-all-contacts-from-device-1)
      - [Fetch contacts matching a name.](#fetch-contacts-matching-a-name-1)
      - [Fetch contacts matching an email address.](#fetch-contacts-matching-an-email-address-1)
      - [Fetch contacts matching a phone number.](#fetch-contacts-matching-a-phone-number-1)
      - [Fetch contacts matching contact identifiers.](#fetch-contacts-matching-contact-identifiers)
      - [Fetch contacts matching group identifier](#fetch-contacts-matching-group-identifier)
      - [Find the contacts in the specified container.](#find-the-contacts-in-the-specified-container-1)
      - [Fetch a contact with a given identifier.](#fetch-a-contact-with-a-given-identifier-1)
      - [Adds the specified contact to the contact store.](#adds-the-specified-contact-to-the-contact-store)
      - [Updates an existing contact in the contact store.](#updates-an-existing-contact-in-the-contact-store)
      - [Deletes a contact from the contact store.](#deletes-a-contact-from-the-contact-store)
      - [Fetches all groups matching the specified predicate.](#fetches-all-groups-matching-the-specified-predicate)
      - [Adds a group to the contact store.](#adds-a-group-to-the-contact-store-1)
      - [Updates an existing group in the contact store.](#updates-an-existing-group-in-the-contact-store-1)
      - [Deletes a group from the contact store.](#deletes-a-group-from-the-contact-store-1)
      - [Find the contacts that are members in the specified group.](#find-the-contacts-that-are-members-in-the-specified-group-1)
      - [Add a new member to a group.](#add-a-new-member-to-a-group-1)
      - [Removes a contact as a member of a group.](#removes-a-contact-as-a-member-of-a-group-1)

## Requirements

- iOS 11.0+
- Xcode 13.0+

## Installation

### Swift Package Manager

The [Swift Package Manager](https://swift.org/package-manager/) is a tool for automating the distribution of Swift code and is integrated into the `swift` compiler. It is in early development, but Contacts Syncing does support its use on supported platforms.

Once you have your Swift package set up, adding Contacts Syncing as a dependency is as easy as adding it to the `dependencies` value of your `Package.swift`.

```swift
dependencies: [
    .package(url: "", .upToNextMajor(from: ""))
]
```

## Steps to Integrate...
``` swift
    1.   Drag and Drop this SDK named "contactsyncsdk-main" into the Folder Navigator of the Project.
    2.   Import "ContactsSyncing" into ViewController to get access of the SDK:
            import ContactsSyncing
    3.   Initialize and configure the webservices using baseUrl, endpoint and accessToken in the AppDelegate.
            RealmManager.shared.configure(baseUrl: "baseUrl", endPoint: "endpoint", accessToken: "accessToken")
    3.a. Start Contact Syncing
            RealmManager.shared.syncAllContactsToRealm() 
    3.b. Add Notification Observer code, if contact permission is DENIED:
            NotificationCenter.default.addObserver(self, selector: #selector(didContactRealmSyncStausChanged), name: .contactRealmSyncStausChanged, object: nil)
    3.c. InDeinit Call the Remove Observer Code
    4.   Observe the Status of "didContactRealmSyncStausChanged" function:
            switch RealmManager.shared.contactRealmSyncStatus {
                case .syncing:
                    // Do as per requirement & UI handling
                case .syncingCompleted:
                    // Do as per requirement & UI handling
                case .permissionError:
                    // Do as per requirement & UI handling
                // This is the case when the user synced the contacts for the first time
                case .none_:
                    // Do as per requirement & UI handling
            }
    5.   If the status of "didContactRealmSyncStausChanged" is ".none_" then start syncing contacts:
            case .none_:
                RealmManager.shared.syncAllContactsToRealm()
    6.   To get the current syncing status call:
            RealmManager.shared.contactRealmSyncStatus
    7.   To fetch contacts from Realm DB with excluded parameter with values: [.added, .updated, .deleted,  .synced]:
            RealmManager.shared.fetchAllContacts() // by default it is [.deleted]
            RealmManager.shared.fetchAllContacts([.added, .updated])
    8.   To delete contacts from Realm DB whose status are deleted:
            RealmManager.shared.deleteObject(object: RealmManager.shared.fetchAllContacts(_ excluded: [.added, .synced, .updated]), completion: nil)
    9.   Install Realm Studio for the GUI of the DataBase.
   10.   To get the URL for the local Realm-DataBase GUI:
            RealmManager.shared.printLocalPath()
            Select the URL from the console and then show in finder to open in the realm Studio.
```

## Get started


### async-await

#### Requests access to the user's contacts
```swift
let access = try await requestAccess()
```

#### Request the current authorization status
```swift
let status = authorizationStatus()
print(status == CNAuthorizationStatus.authorized)
```

#### Fetch all contacts from device
```swift
let contacts = try await fetchContacts()
```

#### Fetch contacts matching a name.
```swift
let contacts = try await fetchContacts(matchingName: "DummyName")
```


#### Fetch contacts matching an email address.
```swift
let contacts = try await fetchContacts(matchingEmailAddress: "dummyEmail@gmail.com")
```

#### Fetch contacts matching a phone number.
```swift
let contacts = try await fetchContacts(matching: CNPhoneNumber(stringValue: "+911234567890"))
```

#### To fetch contacts matching contact identifiers.
```swift
let contacts = try await fetchContacts(withIdentifiers: ["id1", "id2" ... ])
```

#### To fetch contacts matching group identifier
```swift
let contacts = try await fetchContacts(withGroupIdentifier: "")
```

#### find the contacts in the specified container.
```swift
let contacts = try await fetchContacts(withContainerIdentifier: "")
```

#### Fetch a contact with a given identifier.
```swift
let contact = try await fetchContact(withIdentifier: "")
```

#### Add contact to the contact store.
```swift
let contact = CNMutableContact()
contact.givenName = "DummyName"
try addContact(contact)
```

#### Update contact to the contact store.
```swift
guard let contact = contact.mutableCopy() as? CNMutableContact else {
    return
}
contact.givenName = "DummyName"
try updateContact(contact)
```

#### Delete contact to the contact store.
```swift
guard let contact = contact.mutableCopy() as? CNMutableContact else {
    return
}
try deleteContact(contact)
```

#### Adds a group to the contact store.
```swift
try addGroup("My Group")
```

#### Fetches all groups in the contact store.
```swift
let groups = try await fetchGroups()
```

#### Updates an existing group in the contact store.
```swift
guard let group = group.mutableCopy() as? CNMutableGroup else {
    return
}
try updateGroup(group)
```

#### Deletes a group from the contact store.
```swift
try deleteGroup(group)
```

#### Find the contacts that are members in the specified group.
```swift
let contacts = try fetchContacts(in: "My Group")
```

#### Add a new member to a group.
```swift
try addContact(contact, to: group)
```

#### Removes a contact as a member of a group.
```swift
try deleteContact(contact, from: group)
```

### closures

#### Requests access to the user's contacts
```swift
requestAccess { result in
    switch result {
    case let .success(bool):
        print(bool)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Fetch all contacts from device
```swift
fetchContacts { result in
    switch result {
    case let .success(contacts):
        print(contacts)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Fetch contacts matching a name.
```swift
fetchContacts(matchingName: "DummyName") { result in
    switch result {
    case let .success(contacts):
        print(contacts)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Fetch contacts matching an email address.
```swift
fetchContacts(matchingEmailAddress: "dummyEmail@gmail.com") { result in
    switch result {
    case let .success(contacts):
        print(contacts)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Fetch contacts matching a phone number.
```swift
fetchContacts(matching: CNPhoneNumber(stringValue: "+911234567890")) { result in
    switch result {
    case let .success(contacts):
        print(contacts)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Fetch contacts matching contact identifiers.
```swift
fetchContacts(withIdentifiers: []) { result in
    switch result {
    case let .success(contacts):
        print(contacts)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Fetch contacts matching group identifier
```swift
fetchContacts(withGroupIdentifier: "") { result in
    switch result {
    case let .success(contacts):
        print(contacts)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Find the contacts in the specified container.
```swift
fetchContacts(withContainerIdentifier: "") { result in
    switch result {
    case let .success(contacts):
        print(contacts)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Fetch a contact with a given identifier.
```swift
fetchContact(withIdentifier: "") { result in
    switch result {
    case let .success(contact):
        print(contact)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Adds the specified contact to the contact store.
```swift
let contact = CNMutableContact()
contact.givenName = "DummyName"
addContact(contact) { result in
    switch result {
    case let .success(contact):
        print(contact)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Updates an existing contact in the contact store.
```swift
guard let contact = contact.mutableCopy() as? CNMutableContact else {
    return
}
contact.givenName = "DummyName"
updateContact(contact) { result in
    switch result {
    case let .success(contact):
        print(contact)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Deletes a contact from the contact store.
```swift
guard let contact = contact.mutableCopy() as? CNMutableContact else {
    return
}
deleteContact(contact) { result in
    switch result {
    case let .success(contact):
        print(contact)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Fetches all groups matching the specified predicate.
```swift
fetchGroups() { result in
    switch result {
    case let .success(groups):
        print(groups)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Adds a group to the contact store.
```swift
addGroup("My Group") { result in
    switch result {
    case let .success(group):
        print(group)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Updates an existing group in the contact store.
```swift
guard let group = group.mutableCopy() as? CNMutableGroup else {
    return
}
updateGroup(group) { result in
    switch result {
    case let .success(group):
        print(group)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Deletes a group from the contact store.
```swift
guard let group = group.mutableCopy() as? CNMutableGroup else {
    return
}
deleteGroup(group) { result in
    switch result {
    case let .success(group):
        print(group)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Find the contacts that are members in the specified group.
```swift
fetchContacts(in: "My Group") { result in
    switch result {
    case let .success(contacts):
        print(contacts)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Add a new member to a group.
```swift
addContact(contact, to: group) { result in
    switch result {
    case let .success(contact):
        print(contact)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#### Removes a contact as a member of a group.
```swift
removeContact(contact, from: group) { result in
    switch result {
    case let .success(contact):
        print(contact)
    case let .failure(error):
        print(error.localizedDescription)
    }
}
```

#RealmDB

##ContactSyncRealmModel - File

#### Creating a class contacts which is inherited from Object class of Realm.
```swift
public class contacts: Object {
}
```

#### Creating a initializer of the contacts class.
```swift
    init(contactId: String, email: String? = "", mobileNo: String? = "", name: String? = nil) {}
```

#### Creating a initializer of the contacts class to take data from Local App Model.
```swift
    init(_ appContactModel: AppContactModel) {}
```

#### Get separate Email & Contacts.
```swift
public func getSeparatedEmailPhoneObjects(cnContact: CNContact) -> [contacts] {
        var formattedContacts: [contacts] = []
       // Get Phone Contact Number , Identifier & Name
        cnContact.phoneNumbers.forEach({ eachPhone in
            let object = contacts(contactId: cnContact.identifier, mobileNo: eachPhone.value.stringValue, name: "\(cnContact.givenName + " " + cnContact.familyName)")
            formattedContacts.append(object)
        })
        // Get Email, Identifier & Name
        cnContact.emailAddresses.forEach({ eachEmail in
         let object = contacts(contactId: cnContact.identifier,  email: eachEmail.value.description, name: "\(cnContact.givenName + " " + //cnContact.familyName)")
           formattedContacts.append(object)
        })
        return formattedContacts
}
```

#### Creating a structure AppContactModel locally
```swift
struct AppContactModel: Codable, Hashable {
}
```

#### Creating a initializer of the AppContactModel structure.
```swift
    init(_ contact: contacts) {
}
```

##RealmManager - File

#### Creating a class RealmManager to contain all Realm database handling and functionality.
```swift
    public class RealmManager {
}
```

#### Creating a enum ContactSynStatus for realmDB Synced data status
```swift
public enum ContactSynStatus {
    case syncing
    case syncingCompleted
    case errorSyncing
    case none_
}
```


#### Get a configuration local path to open in RealmStudio by which user can see the GUI of RealmDB
```swift
    realmLocal.configuration.fileURL
```

#### Get the data into realmLocal object from the database with the matching predicate
```swift
    realmLocal.object(ofType: contacts.self, forPrimaryKey: id)
```

#### if a Contact is Changed in the Mobile contact directory than the call will get triggered
```swift
        @objc func addressBookDidChange(notification: Notification) {
        Task {
            await self.syncAllContactsToRealm()
        }
    }
```

#### Fetching a data from local variables of Realm from the database and returning the contacts Array.
```swift
    let allRealmLocalContacts: [contacts] = RealmManager.shared.realmLocal.objects(contacts.self).map({ $0 })
    return allRealmLocalContacts
```

#### Fetch all contacts from the Realm DB with excluded parameter with values: [.added, .updated, .deleted, .synced]
```swift
    let allRealmLocalContacts: [contacts] = RealmManager.shared.realmLocal.objects(contacts.self).map({ $0 })
    return allRealmLocalContacts.filter({ eachContact -> Bool in
        if let status = eachContact.status, let contactStatus = ContactStatus(rawValue: status) {
            return !excluded.contains(contactStatus)
        } else {
            return false
        }
    })
```
  
#### Adding a single item or the Array list to the Realm database
```swift
    try! realmLocal.write {
        realmLocal.add(object)
    }
```

#### Updating a single item or the Array list to the Realm database
```swift
    try! realmLocal.write {
        realmLocal.add(object, update: .modified)
    }
```

#### Deleting the Single/All objects from the Realm DB
```swift
    try! realmLocal.write {
        let allContacts = realmLocal.objects(contacts.self)
            realmLocal.delete(allContacts)
    }
```

#### Fetch all the contacts from the Realm local DB. Convert them into `AppContactModel` model return as Set for futher operations
```swift
    let realmServerContacts: [contacts] = self.fetchAllContacts()
    return Set(realmServerContacts.map({ AppContactModel($0) }))
```

#### Fetch all the contacts from the Device (Phone Directory). Convert them into `AppContactModel` model return as Set for futher operations.
```swift
let phoneContacts = try? await fetchContacts()
var formattedPhoneContact: [AppContactModel] = []
            ///
if let phoneContacts = phoneContacts {
    formattedPhoneContact = contacts().getSeparatedEmailPhoneObjects(cnContacts: phoneContacts).map({AppContactModel($0)})
}
            ///
return Set(formattedPhoneContact)
```
    
#### Syncing all new contact, deleted contact & updated contact and syncing it with the database
```swift
    syncContactsToRealm()
```

#### Get a CountryCode using abbreviation of Country Region, eg: India -> IN -> +91
```swift
    static func getCountryCode(_ abbreviation: String) -> String {
        return "+" + (isoCodes[abbreviation] ?? defaultCode)
    }
```

#### Get a CountryCode using Locale abbreviation of Country Region, eg: India -> IN -> +91
```swift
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
```

#### Extension: Get a CountryCode, Returns the country code if possibly extracted from the phone number; otherwise, use the above methods to obtain it.
```swift
    if self.contains("+") {
        let separatedPhoneNumber = self.split(separator: " ")
        if let firstIndexValue = separatedPhoneNumber.first, separatedPhoneNumber.count > 1 {
                return String(firstIndexValue)
            }
    }
    return CountryIsoCodesModel.getCountryCode()
```

#### Extension: Fetch contacts from the server and get the data according to the current page.
```swift
    RealmManager.shared.fetchContactsFromServer(page: 1, success: {
    
    }, failure: {
    
    })
```

##SWAGGER LINK -
#### https://hapino-contactsync.appskeeper.in/contact-sync/documentation#/contactSync/putContactsync

##ACCELERATOR INTEGRATION VIDEO LINK -
#### https://drive.google.com/file/d/1BXCktD1Px0Ow_FSRsnKtJstQSaJKucpF/view?usp=drive_link

##DEMO PROJECT INTEGRATION VIDEO LNIK -
#### https://drive.google.com/file/d/1W77vuz499vPoxk2fb8B2FhswOQXlz6TJ/view?usp=drive_link

#### Extension: Post contacts to the server
```swift
    WebServices.postContactToServer(rContacts: newlyAddedContacts, success: {

    }, failure: { error in

    })
```

#### Extension: Update contacts to the server
```swift
    WebServices.updateContactsToServer(params: params, success: {

    }, failure: { error in

    })
```

#### Extension: Delete all contacts from the server
```swift
    WebServices.deleteAllContactsFromServer(success: {

    }, failure: { error in

    })
```

#### Extension: Delete contacts from the server
```swift
    WebServices.deleteContactsFromServer(contactIdArray: [String], success: {

    }, failure: { error in

    })
```

#### Extension: Get contacts from the server
```swift
    WebServices.fetchContactFromServer(page: page) {

    }, failure: { error in

    })
```
