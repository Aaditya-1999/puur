//  WebServices.swift

import SwiftyJSON

enum AppConstants {
    
    static var postContactsLimit: Int { return 2500 }
    static var getContactsLimit: Int { return 1000 }
}

enum ApiKey {
    
    static var firstName: String { return "firstName" }
    static var mobileNo: String { return "mobileNo" }
    static var countryCode: String { return "countryCode" }
    static var contactIds: String { return "contactIds" }
    static var authorization: String { return "authorization" }
    static var data: String { return "data" }
    static var apiKey: String { return "api_key" }
    static var apiKeyValue: String { return "1234" }
    static var acceptLanguage: String { return "accept-language" }
    static var acceptLanguageValue: String { return "en" }
    static var _contentType: String { return "content-Type" }
    static var contentTypeValue: String { return "application/json; charset=utf-8" }
    static var platform: String { return "platform" }
    static var platformValue: String { return "2" }
    static var timezone: String { return "timezone" }
    static var offset: String { return "offset" }
    static var Bearer: String { return "Bearer " }
    static var page: String { return "pageNo" }
    static var limit: String { return "limit" }
    static var _id: String { return "_id" }
    static var contactSyncId: String { return "contactSyncId" }
    static var contactUserId: String { return "contactUserId" }
    static var created: String { return "created" }
    static var deviceId: String { return "deviceId" }
    static var email: String { return "email" }
    static var isAppUser: String { return "isAppUser" }
    static var name: String { return "name" }
    static var lastName: String { return "lastName" }
    static var profilePicture: String { return "profilePicture" }
    static var status: String { return "status" }
    static var userId: String { return "userId " }
}

enum WebServices {}

private extension WebServices {
    
    /// This is a private method used to get the array of `JSONDictionary`.
    /// - Parameters:
    ///   - contacts: This is an array of `contacts` that will be converted into `[JSONDictionary]`
    static func convertToJsonString(contacts: [contacts]) -> [JSONDictionary] {
        var contactsJson = [JSONDictionary]()
        contacts.forEach({ rContact in
            var jsonObject = [ApiKey.firstName: rContact.firtsName ?? "",
                              ApiKey.mobileNo: rContact.mobileNo ?? "",
                              ApiKey.countryCode: rContact.countryCode ?? ""]
            if !(rContact.lastName ?? "").isEmpty {
                jsonObject[ApiKey.lastName] = rContact.lastName ?? ""
            }
            contactsJson.append(jsonObject)
        })
        return contactsJson
    }
}

extension WebServices {
    
    /// This is a web service method used to post the contacts to the server.
    /// - Parameters:
    ///   - rContacts: This is an array of `contacts` that is going to be posted to the server.
    ///   - success: This is an @escaping closure that will be called with the `JSON` response, when the API responds successfully.
    ///   - failure: This is an @escaping closure that will be executed with the `Error`, when the API responds with a failure.
    static func postContactToServer(rContacts: [contacts], success: @escaping (JSON) -> Void, failure: @escaping (Error) -> Void) {
        let params: JSONDictionary = [ApiKey.data: convertToJsonString(contacts: rContacts)]
        Networking.shared.executeRequest(parameters: params, method: .post, success: { jsonData in
            success(JSON(jsonData))
        }, failure: { error, _ in
            failure(error)
        })
    }
    
    /// This is a web service method used to update existing contacts on the server.
    /// - Parameters:
    ///   - params: This is an array of `JSONDictionary`, where each dictionary has a type of [String: Any], containing the contacts that need to be updated on the server.
    ///   - success: This is an @escaping closure that will be called with the `JSON` response, when the API responds successfully.
    ///   - failure: This is an @escaping closure that will be executed with the `Error`, when the API responds with a failure.
    static func updateContactsToServer(params: [JSONDictionary], success: @escaping (JSON) -> Void, failure: @escaping (Error) -> Void) {
        Networking.shared.executeRequest(parametersArray: params, method: .put, success: { jsonData in
            success(JSON(jsonData))
        }, failure: { error, _ in
            failure(error)
        })
    }
    
    /// This is a web service method used to delete contacts from the server.
    /// - Parameters:
    ///   - contactIdArray: This is an array of `String`, where each element represents the contactServerId.
    ///   - success: This is an @escaping closure that will be called with the `JSON` response, when the API responds successfully.
    ///   - failure: This is an @escaping closure that will be executed with the `Error`, when the API responds with a failure.
    static func deleteContactsFromServer(contactIdArray: [String], success: @escaping (JSON) -> Void, failure: @escaping (Error) -> Void) {
        let params: JSONDictionary = [ApiKey.contactIds: contactIdArray]
        Networking.shared.executeRequest(parameters: params, method: .delete, success: { jsonData in
            success(JSON(jsonData))
        }, failure: { error, _ in
            failure(error)
        })
    }
    
    /// This is a web service method used to delete-all contacts from the server.
    /// - Parameters:
    ///   - success: This is an @escaping closure that will be called with the `JSON` response, when the API responds successfully.
    ///   - failure: This is an @escaping closure that will be executed with the `Error`, when the API responds with a failure.
    static func deleteAllContactsFromServer(success: @escaping (JSON) -> Void, failure: @escaping (Error) -> Void) {
        Networking.shared.executeRequest(endPointAppend: Networking.shared.deleteAllAppendEndpoint, parameters: [:], method: .delete, success: { jsonData in
            success(JSON(jsonData))
        }, failure: { error, _ in
            failure(error)
        })
    }
    
    /// This is a web service method used to fetch contacts from the server.
    /// - Parameters:
    ///   - page: This is the `Int` value that indicates the specific page of contacts to be retrieved.
    ///   - success: This is an @escaping closure that will be called with the `JSON` response, when the API responds successfully.
    ///   - failure: This is an @escaping closure that will be executed with the `Error`, when the API responds with a failure.
    static func fetchContactFromServer(page: Int, success: @escaping (JSON) -> Void, failure: @escaping (Error) -> Void) {
        let params: JSONDictionary = [ApiKey.page: page, ApiKey.limit: AppConstants.getContactsLimit]
        Networking.shared.executeRequest(queryParameters: params, method: .get, success: { jsonData in
            success(JSON(jsonData))
        }, failure: { error, _ in
            failure(error)
        })
    }
}
