import XCTest
@testable import ContactsSyncing

final class ContactsSyncingTests: XCTestCase {
#if compiler(>=5.5) && canImport(_Concurrency)
    @available(iOS 15.0.0, *)
    func testRequestAccess() async {
        do {
            let bool = try await requestAccess()
            XCTAssertEqual(bool, true)
        } catch {
            XCTFail(error.localizedDescription)
        }
    }
#endif
    
    func testAuthorizationStatus() {
        XCTAssertEqual(authorizationStatus(), CNAuthorizationStatus.authorized)
    }
    
    func testRequestAccessClosures() {
        let e = expectation(description: "testRequestAccessClosures")
        
        requestAccess { result in
            switch result {
            case let .success(bool):
                XCTAssertEqual(bool, true)
            case let .failure(error):
                XCTFail(error.localizedDescription)
            }
            
            e.fulfill()
        }
        
        waitForExpectations(timeout: 1.0) { error in
            if let error = error {
                XCTFail(error.localizedDescription)
            }
        }
    }
    
#if compiler(>=5.5) && canImport(_Concurrency)
    @available(iOS 15.0.0, *)
    func testFetchContacts() async {
        do {
            let contacts = try await fetchContacts()
            XCTAssertEqual(contacts.count >= 0, true)
        } catch {
            XCTFail(error.localizedDescription)
        }
    }
#endif
    
    func testFetchContactsClosures() {
        let e = expectation(description: "testRequestAccessClosures")
        
        fetchContacts { result in
            switch result {
            case let .success(contacts):
                XCTAssertEqual(contacts.count >= 0, true)
            case let .failure(error):
                XCTFail(error.localizedDescription)
            }
            
            e.fulfill()
        }
        
        waitForExpectations(timeout: 1.0) { error in
            if let error = error {
                XCTFail(error.localizedDescription)
            }
        }
    }
    
    func testAddAndRemoveContact() async {
        do {
            let newContact = CNMutableContact()
            newContact.givenName = "Appinventiv"
            try addContact(newContact)
            XCTAssertEqual(try fetchContacts(matchingName: "Appinventiv").count == 1, true)
            // Delete after adding new contact
            let getNewlyAddedContact = try fetchContacts(matchingName: "Appinventiv").first
            try deleteContact(getNewlyAddedContact!)
            let getContact = try fetchContacts(matchingName: "Appinventiv")
            XCTAssertEqual(getContact.count == 0, true)
        } catch {
            XCTFail(error.localizedDescription)
        }
    }
    
    func testUpdateContact() throws {
        let contact = CNMutableContact()
        contact.givenName = "Appinventiv"
        try addContact(contact)
        XCTAssertEqual(try fetchContacts(matchingName: "Appinventiv").count, 1)
        contact.givenName = "Appinventiv Technology"
        XCTAssertEqual(try fetchContacts(matchingName: "Appinventiv Technology").count, 0)
        try updateContact(contact)
        XCTAssertEqual(try fetchContacts(matchingName: "Appinventiv Technology").count, 1)
        contact.givenName = "Appinventiv Technology"
        try deleteContact(contact)
    }
    
    func testFetchContactMatchingEmailAddress() throws {
        let contact = CNMutableContact()
        contact.givenName = "Appinventiv"
        contact.emailAddresses = [CNLabeledValue(label: "Email Address", value: "appinventiv@appinventiv.com")]
        try addContact(contact)
         try fetchContacts(matchingEmailAddress: "appinventiv@appinventiv.com") { result in
            switch result {
            case .success(contact):
                XCTAssertTrue(true)
                try deleteContact(contact)
            case .failure(_):
                XCTAssertFalse(true, "Newly added contact not available")
            }
        }
        try deleteContact(contacts)
    }
}
