//
//  SocketIOManager.swift
//  Puur
//
//  Created by Appinventi  on 18/04/23.
//

import Foundation
import SocketIO
import SwiftyJSON
struct SocketKeys {
    
    static let authorization    =       "authorization"
    static let connected        =       "connected"
    static let state            =       "state"
    static let response         =       "response"
    static let ping             =       "ping"
    static let pong             =       "pong"
    static let header           =       "header"
    static let sendMsg          =       "new_message"
    static let readdMsg         =       "message_read"
    static let missedCall       =       "missed_call"
    static let unblockedUser    =       "unblocked_user"
    
}

enum SocketCodes: Int{
    case SocketSuccess = 200
}

class SocketIOManager:NSObject {
    
    var socket:  SocketIOClient?
    private var manager: SocketManager?
    static let shared = SocketIOManager()
    
    ///SOCKECT INIT
    ///============
    private override init() {
        super.init()
        self.initializeSocket()
    }
    
    private func initializeSocket() {
        let socketSerialQueue = DispatchQueue(label: "socketSerialQueue", qos: .userInteractive)
        let baseUrl = URL(string: socketBaseURL)!
        printDebug(baseUrl)
        let token = AppUserDefaults.value(forKey: .accessToken).stringValue
        let param = [ApiKey.authorization: token]
        printDebug(param)
        self.manager = SocketManager(socketURL: baseUrl,
                                     config: [.log(false),
                                              .connectParams(param),
                                              .forcePolling(true),
                                              .reconnects(true),
                                              .reconnectAttempts(10),
                                              .reconnectWait(10),
                                              .reconnectWaitMax(30),
                                              .forceNew(true),
                                              .handleQueue(socketSerialQueue)])
        self.socket = manager?.defaultSocket
    }
    
    func establishConnection() {
        socket?.connect()
    }
    
    func closeConnection() {
        socket?.removeAllHandlers()
        socket?.disconnect()
    }
    
    static var isSocketConnected: Bool {
        return SocketIOManager.shared.socket?.status == SocketIOStatus.connected ? true : false
    }
    
    func connectSocket(completion: @escaping(Bool) -> () ) {
            closeConnection()
            self.socket?.on(clientEvent: .connect) {[weak self] (data, ack) in
                printDebug("socket connected")
                self?.socket?.removeAllHandlers()
                completion(true)
            }
            socket?.connect()
        }

}

extension SocketIOManager {
    
    //MARK:- SEND_MESSAGE_EMIT
    //=======================
    func emitCallState(params:JSONDictionary, acknowledgement:@escaping (_ status: JSON) -> Void) {
        let ack = self.socket?.emitWithAck(SocketKeys.state, params)
        printDebug(params)
        ack?.timingOut(after: 1, callback: { (data) in
            printDebug("*emitCallStateSucess*")
            printDebug(data)
            acknowledgement(JSON(data))
        })
        
//        self.socket?.emit(SocketKeys.state, params)
    }
    
    
    func emitPongState(params:JSONDictionary, acknowledgement:@escaping (_ status: JSON) -> Void) {
        let ack = self.socket?.emitWithAck(SocketKeys.pong, params)
        printDebug(params)
        ack?.timingOut(after: 1, callback: { (data) in
           // printDebug("*emitSucess*")
            //printDebug(data)
            acknowledgement(JSON(data))
        })
    }
    
    func emitCallStatee(params:JSONDictionary, acknowledgement:@escaping (_ status: JSON) -> Void) {
        let ack = self.socket?.emitWithAck(SocketKeys.state, params)
        printDebug(params)
        ack?.timingOut(after: 0, callback: { (data) in
            printDebug("*emitcallStateeeeSucess*")
            printDebug(data)
            acknowledgement(JSON(data))
        })
    }
    
    func emitSocketForHeaderPerson(acknowledgement:@escaping (_ status: [HeaderPersonListModel]) -> Void) {
        let ack = self.socket?.emitWithAck(SocketKeys.header, [])
        ack?.timingOut(after: 0, callback: { (data) in
            printDebug("*emitHeaderSucess*")
            
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: data.first ?? Data())
                let decoder = JSONDecoder()
                let addComments = try decoder.decode([HeaderPersonListModel].self, from: jsonData)
                acknowledgement(addComments)
            } catch {
                print(error)
            }

        })
    }
    
    
    func emitSendMessage(params:JSONDictionary, acknowledgement:@escaping (_ status: JSON) -> Void) {
        let ack = self.socket?.emitWithAck(SocketKeys.sendMsg, params)
        printDebug(params)
        ack?.timingOut(after: 0, callback: { (data) in
            printDebug("*emitSendMsgSucess*")
            printDebug(data)
            acknowledgement(JSON(data))
        })
    }
    
    func emitMissedCall(params:JSONDictionary, acknowledgement:@escaping (_ status: JSON) -> Void) {
        let ack = self.socket?.emitWithAck(SocketKeys.missedCall, params)
        printDebug(params)
        ack?.timingOut(after: 0, callback: { (data) in
            printDebug("*emitMissedSucess*")
            printDebug(data)
            acknowledgement(JSON(data))
        })
    }
    
    func emitReadMessage(params:JSONDictionary, acknowledgement:@escaping (_ status: JSON) -> Void) {
        let ack = self.socket?.emitWithAck(SocketKeys.readdMsg, params)
        printDebug(params)
        ack?.timingOut(after: 0, callback: { (data) in
            printDebug("*emitReadSucess*")
            printDebug(data)
            acknowledgement(JSON(data))
        })
    }
    
    
    func emitBlockUser(params:JSONDictionary, acknowledgement:@escaping (_ status: JSON) -> Void) {
        let ack = self.socket?.emitWithAck(SocketKeys.unblockedUser, params)
        printDebug(params)
        ack?.timingOut(after: 0, callback: { (data) in
            printDebug("*emitUbBlockedSucess*")
            printDebug(data)
            acknowledgement(JSON(data))
        })
    }
    
    func listenSocketForHeaderPerson(_ completionHandler: @escaping(_ data: [HeaderPersonListModel]) -> Void) {
        self.socket?.on("header_person") {data, ack in
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: data.first ?? Data())
                let decoder = JSONDecoder()
                let addComments = try decoder.decode([HeaderPersonListModel].self, from: jsonData)
                completionHandler(addComments)
            } catch {
                print(error)
            }
        }
    }
    
    


}

extension SocketIOManager {
    /// Method to listen Receive response
    func listenCallState(_ completionHandler: @escaping(_ count: CallListnerModel) -> Void) {
        self.socket?.on(SocketKeys.response, callback: { data, ack in
            let json = JSON(data).array?.first ?? JSON()
       //     printDebug("Data:------>>> \(json)")
        //    ack.with(["acknowledge":true])
        //    ack.with(1)
            //completionHandler(CallListnerModel(json))
        })
    }
    
    
    func listenPingState(_ completionHandler: @escaping(_ count: CallListnerModel) -> Void) {
        self.socket?.on(SocketKeys.ping, callback: { data, ack in
            let json = JSON(data).array?.first ?? JSON()
           // printDebug("Data:------>>> \(CallListnerModel(json))")
           // ack.with(["acknowledge":true])
            //completionHandler(CallListnerModel(json))
        })
    }
    
    func listenMsg(_ completionHandler: @escaping(_ success: Bool) -> Void) {
        self.socket?.on(SocketKeys.sendMsg, callback: { data, ack in
            let json = JSON(data).array?.first ?? JSON()
            printDebug(json)
            ack.with(["acknowledge":true])
            completionHandler((json["isNewMessage"].boolValue))
        })
    }
    
    func listenUnBlocked(_ completionHandler: @escaping(_ success: String, _ blockStatus:Bool) -> Void) {
        self.socket?.on(SocketKeys.unblockedUser, callback: { data, ack in
            let json = JSON(data).array?.first ?? JSON()
           // printDebug(json)
            ack.with(["acknowledge":true])
            completionHandler(json["opponentId"].stringValue, json["blockedUser"].boolValue)
        })
    }
}



class SocketParser {

    static func convert<T: Decodable>(data: Any) throws -> T {
        let jsonData = try JSONSerialization.data(withJSONObject: data)
        let decoder = JSONDecoder()
        do{
           let  _ = try decoder.decode(T.self, from: jsonData)
            
        }catch{
            printDebug("error in parsing")
        }
        return try decoder.decode(T.self, from: jsonData)
    }

}
