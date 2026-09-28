

import Foundation

final class Call {

    // MARK: Metadata Properties
    enum CallType {
        case ring
        case accept
        case none
    }

    let uuid: UUID
    let isOutgoing: Bool
    let handle: String
    let userId: String
    let firstname: String
    let hasVideo: Bool
    let prfileImage: String
    var jobTitle: String = ""
    var specilitiesName: String = ""
    
    // MARK: Call State Properties

    var connectingDate: Date? {
        didSet {
            stateDidChange?()
            hasStartedConnectingDidChange?()
        }
    }
    var connectDate: Date? {
        didSet {
            stateDidChange?()
            hasConnectedDidChange?()
        }
    }
    var endDate: Date? {
        didSet {
            stateDidChange?()
            hasEndedDidChange?()
        }
    }
    var isOnHold = false {
        didSet {
            stateDidChange?()
        }
    }

    // MARK: State change callback blocks

    var stateDidChange: (() -> Void)?
    var hasStartedConnectingDidChange: (() -> Void)?
    var hasConnectedDidChange: (() -> Void)?
    var hasEndedDidChange: (() -> Void)?

    // MARK: Derived Properties
    var hasStartedConnecting: Bool {
        get {
            return connectingDate != nil
        }
        set {
            connectingDate = newValue ? Date() : nil
        }
    }
    var hasConnected: Bool {
        get {
            return connectDate != nil
        }
        set {
            connectDate = newValue ? Date() : nil
        }
    }
    var hasEnded: Bool {
        get {
            return endDate != nil
        }
        set {
            endDate = newValue ? Date() : nil
        }
    }
    var duration: TimeInterval {
        guard let connectDate = connectDate else {
            return 0
        }

        return Date().timeIntervalSince(connectDate)
    }
    
    var startCallCompletion: ((Bool) -> Void)?

    // MARK: Initialization

    init(uuid: UUID,
         isOutgoing: Bool = false,
         handle: String,
         firstname: String,
         userId: String,
         hasVideo: Bool,
         prfileImage: String,
         jobTitle: String,
         specilitiesName: String) {
        
        self.uuid                       = uuid
        self.isOutgoing                 = isOutgoing
        self.handle                     = handle
        self.userId                     = userId
        self.firstname                  = firstname
        self.hasVideo                   = hasVideo
        self.prfileImage                = prfileImage
        self.jobTitle                   = jobTitle
        self.specilitiesName            = specilitiesName
    }

    // MARK: Actions
    func start(completion: ((_ success: Bool) -> Void)?) {
        startCallCompletion = completion
    }

    func answer() {
        
        hasStartedConnecting = true
        
        let caller = Caller(name: handle,
                            identifier: userId,
                            hasVideo: hasVideo,
                            type: "calling",
                            callerImage : self.prfileImage,
                            jobTitle: self.jobTitle,
                            specilitiesName: self.specilitiesName)
        
//        AppDelegate.shared.connectCall()
//        AppDelegate.shared.moveToCallScreen(with: caller, isAccepted: true)
        
    }

    func end() {
        hasEnded = true
        if !AppDelegate.shared.isCallHandled {return}
        AppDelegate.shared.callDisconnected()
    }
}
