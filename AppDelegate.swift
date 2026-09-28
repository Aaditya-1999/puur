//
//  AppDelegate.swift
//  Puur
//
//  Created by Appinventiv on 04/11/20.
//

import UIKit
import FBSDKCoreKit
import GoogleSignIn
import IQKeyboardManagerSwift
import UserNotifications
import PushKit
import CallKit
import Firebase
import SwiftyJSON
import BackgroundTasks
import FBSDKLoginKit
import FirebaseDatabase
import Branch
import StoreKit
import AVFoundation

@UIApplicationMain
class AppDelegate: UIResponder, UIApplicationDelegate {
    
    //MARK:- POPERTIES
    //================
    var window: UIWindow?
    var puurData : PUURModel? = nil
    var isCallHandled: Bool = false
    var currentRoomId = ""
    var providerDelegate : ProviderCallDelegate!
    let callManagers = CallManagers()
    var bgIdentifier:UIBackgroundTaskIdentifier = .invalid
    var isBlackBannerHandled:Bool=false
    static var shared: AppDelegate {
        if let appDelegate = UIApplication.shared.delegate as? AppDelegate {
            return appDelegate
        }
        fatalError("invalid access of AppDelegate")
    }
    
    var getNavigationController: UINavigationController? {
        // root view controller should be tab bar controller
        // the selected tab is a navigation controller
        get {
            if let tabBarController = self.window?.rootViewController as? UITabBarController, let navVC = tabBarController.selectedViewController as? UINavigationController {
                return navVC
            } else {
                return self.window?.rootViewController as? UINavigationController
            }
        }
    }
    
    func application( _ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? ) -> Bool {
        
        ApplicationDelegate.shared.application(application, didFinishLaunchingWithOptions: launchOptions)
        UIApplication.shared.setMinimumBackgroundFetchInterval(UIApplication.backgroundFetchIntervalMinimum)
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.becomeKey()
        window?.makeKeyAndVisible()
        initBranch(launchOptions: launchOptions)
        setUpFirebase()
        registerForPushNotifications()
        routeToInitialVC()
        setUpGoogleSignIn()
        AWSS3Manager.setupAmazonS3(withPoolID: AppConstants.s3PoolApiKey.rawValue)
        SKPaymentQueue.default().add(IAPController.shared)
        self.registerUserNotifications()
        ConnectionManager.sharedInstance.observeReachability()
        //PUURCalendar.instance.instanciate()
        setupIQKeyboard()
        configureAudioSession()
        printDebug("APP IS LAUNCHED ")
        cehckForceUpadteAPI()
        setupVoip()
        self.providerDelegate = ProviderCallDelegate(callManager: callManagers)
        self.registerBackgroundTask()
        AppUserDefaults.save(value: "", forKey: .lastSelectedDateincal)
        return true
    }
    
    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers, .duckOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("Failed to configure audio session: \(error)")
        }
    }
    
    func applicationWillEnterForeground(_ application: UIApplication) {
        self.endBackgroundTaskIfActive()
        // PUURCalendar.instance.checkForChangesInCalendar()
    }
    
    func applicationDidEnterBackground(_ application: UIApplication){
        self.registerBackgroundTask()
    }
    
    func applicationWillTerminate(_ application: UIApplication) {
        AppUserDefaults.save(value: false, forKey: .ongoingCall)
        AppUserDefaults.save(value: false, forKey: .newCallreceived)
        SocketIOManager.shared.closeConnection()
    }
    
    //  terminate app background processing
    func application(_ application: UIApplication, performFetchWithCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        if application.backgroundRefreshStatus == .available {
            //           let id = AppUserDefaults.value(forKey: .channelName).stringValue
            //            FirebaseCallsController.shared.saveCall(channelId: id, dict: ["callStatus":"killed"])
        }
    }
    
    
    private func registerBackgroundTask() {
        self.bgIdentifier = UIApplication.shared.beginBackgroundTask(expirationHandler: { [weak self] in
            printDebug(" >>> PUUR iOS has signaled time has expired")
            self?.endBackgroundTaskIfActive()
        })
    }
    
    func endBackgroundTaskIfActive() {
        let isBackgroundTaskActive = self.bgIdentifier != .invalid
        if isBackgroundTaskActive {
            printDebug(" >>> Background task ended.")
            UIApplication.shared.endBackgroundTask(self.bgIdentifier)
            self.bgIdentifier = .invalid
        }
    }
    
    func registerBackgroundTaskIdentifiers() {
        // Declared at the "Permitted background task scheduler identifiers" in info.plist
        let backgroundAppRefreshTaskSchedulerIdentifier = "com.puur.backgroundAppRefreshIdentifier"
        //let backgroundProcessingTaskSchedulerIdentifier = "com.puur.backgroundProcessingIdentifier"
        
        // Use the identifier which represents your needs
        BGTaskScheduler.shared.register(forTaskWithIdentifier: backgroundAppRefreshTaskSchedulerIdentifier, using: nil) { (task) in
            printDebug(" >>> BackgroundAppRefreshTaskScheduler is executed NOW!")
            printDebug(" >>> Background time remaining: \(UIApplication.shared.backgroundTimeRemaining)s")
            task.expirationHandler = {
                task.setTaskCompleted(success: false)
            }
            
            // Do some data fetching and call setTaskCompleted(success:) asap!
            let isFetchingSuccess = true
            task.setTaskCompleted(success: isFetchingSuccess)
        }
    }
    
    func submitBackgroundTasks() {
        // Declared at the "Permitted background task scheduler identifiers" in info.plist
        let backgroundAppRefreshTaskSchedulerIdentifier = "com.puur.backgroundAppRefreshIdentifier"
        let timeDelay = 10.0
        
        do {
            let backgroundAppRefreshTaskRequest = BGAppRefreshTaskRequest(identifier: backgroundAppRefreshTaskSchedulerIdentifier)
            backgroundAppRefreshTaskRequest.earliestBeginDate = Date(timeIntervalSinceNow: timeDelay)
            try BGTaskScheduler.shared.submit(backgroundAppRefreshTaskRequest)
            printDebug(" >>> Submitted task request")
        } catch {
            printDebug(" >>> Failed to submit BGTask")
        }
    }
    
    private func handleAppRefresh(task: BGProcessingTask) {
        //scheduleAppRefresh()
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        queue.addOperation {
            if UserModel.main.isCalendarSynced{
                CommonFunctions.fetchDataForCalendarListing()
            }
        }
        task.expirationHandler = {
            queue.cancelAllOperations()
        }
        let lastOperation = queue.operations.last
        lastOperation?.completionBlock = {
            task.setTaskCompleted(success: !(lastOperation?.isCancelled ?? false))
        }
    }
    
    private func setupIQKeyboard() {
        IQKeyboardManager.shared.enable = true
        DispatchQueue.mainQueueAsync {
            IQKeyboardManager.shared.enableAutoToolbar = false
            IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        }
    }
    
    func setUpFirebase() {
        if let options = FirebaseOptions(contentsOfFile: firebasePlistFile){
            FirebaseApp.configure(options: options)
        }
        Database.database().isPersistenceEnabled = false
        Database.database().reference().keepSynced(true)
        Messaging.messaging().delegate = self
    }
    private func setUpGoogleSignIn() {
        GoogleLoginViewModel.shared.configure(withClientId: AppConstants.googleClientId.rawValue)
    }
    
    func applicationDidBecomeActive(_ application: UIApplication) {
        // Restart any tasks that were paused (or not yet started) while the application was inactive. If the application was previously in the background, optionally refresh the user interface.
        UIApplication.shared.applicationIconBadgeNumber = 0
        if !AppUserDefaults.value(forKey: .accessToken).stringValue.isEmpty{
            SocketIOManager.shared.establishConnection()
        }
    }
    
    
    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
        return Branch.getInstance().continue(userActivity)
    }
    
    func application( _ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey : Any] = [:]) -> Bool {
        
        
        if let hostType = DeepLinkType(rawValue: "\(url.host ?? "")\(url.path)") {
            if hostType == .postShare {
                // Extract PostID and Redirect user to specific post from here....
                if !UserModel.main.uid.isEmpty {
                    // means user is logged In
                } else {
                    // Save PostID of user and on login success redirect user to particular post
                }
            }
        } else {
            // Managing for Facebook and Google signIn redirection
            if url.scheme?.lowercased() == AppConstants.fbScheme.rawValue {
                ApplicationDelegate.shared.application(
                    app,
                    open: url,
                    sourceApplication: options[UIApplication.OpenURLOptionsKey.sourceApplication] as? String,
                    annotation: options[UIApplication.OpenURLOptionsKey.annotation]
                )
            } else if url.absoluteString.contains("post@post") {
                let id = url.absoluteString.components(separatedBy: "post=").last
                //open postDetails
                if let postId = id{
                    self.pushCommentDetailsVC(postID:  postId)
                }
            }
            else if url.absoluteString.contains(s: "invite@user"){
                let id = url.absoluteString.components(separatedBy: "user=").last
                if let userId = id{
                    FlowManager.pushChatVC(receiverID: userId, notificationType: .other)
                }
            }else if url.absoluteString.contains(s: "user@user"){
                let id = url.absoluteString.components(separatedBy: "user=").last
                if let userId = id{
                    if !UserModel.main.uid.isEmpty {
                        FlowManager.openUserProfile(userId: userId, profileMode: .CompleteProfile)
                    }
                }
            }else if url.absoluteString.contains(s: "recommendation"){
                if !UserModel.main.uid.isEmpty {
                    FlowManager.pushRecommendationController()
                }
            }
            else {
                return GoogleLoginViewModel.shared.handleUrl(url)
            }
        }
    
        return Branch.getInstance().application(app, open: url, options: options)

    }
    
    
    func application(_ application: UIApplication, open url: URL, sourceApplication: String?, annotation: Any) -> Bool {
        ApplicationDelegate.shared.application(application, open: url, sourceApplication: sourceApplication, annotation: annotation)
    }
    
    func application(_ application: UIApplication, handleOpen url: URL) -> Bool {
        return true
    }
    
    
    
    func logoutUser() {
        SocketIOManager.shared.closeConnection()
        DispatchQueue.main.async {
            UNUserNotificationCenter.current().removeAllDeliveredNotifications()
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
        AppUserDefaults.removeAllValues()
        UserModel.main = UserModel(JSON([:]))
        AppUserDefaults.save(value: false, forKey: .isNexmoUserConnected)
        let loginManager = LoginManager()
        loginManager.logOut()
        try! Auth.auth().signOut()
        GIDSignIn.sharedInstance().signOut()
        PuurCalling.instance.stopLitseningToVOIP()
        let vc = LandingViewController.instantiate(fromAppStoryboard: .Main)
        DispatchQueue.main.async {
            let nav = UINavigationController(rootViewController: vc)
            AppDelegate.shared.window?.rootViewController = nav
            AppDelegate.shared.window?.makeKeyAndVisible()
        }
        
    }
    func logoutUserforPopup() {
        SocketIOManager.shared.closeConnection()
        DispatchQueue.main.async {
            UNUserNotificationCenter.current().removeAllDeliveredNotifications()
            UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
            UIApplication.shared.applicationIconBadgeNumber = 0
        }
        AppUserDefaults.removeAllValues()
        UserModel.main = UserModel(JSON([:]))
        AppUserDefaults.save(value: false, forKey: .isNexmoUserConnected)
        let loginManager = LoginManager()
        loginManager.logOut()
        try! Auth.auth().signOut()
        GIDSignIn.sharedInstance().signOut()
        PuurCalling.instance.stopLitseningToVOIP()
        let vc = LandingViewController.instantiate(fromAppStoryboard: .Main)
        DispatchQueue.main.async {
            let nav = UINavigationController(rootViewController: vc)
            AppDelegate.shared.window?.rootViewController = nav
            AppDelegate.shared.window?.makeKeyAndVisible()
            self.showUpdatePoPUp()
        }
        
    }
    
    func makeRootToTabBarVC() {
        let tabBarVC = MainTabBarController.instantiate(fromAppStoryboard: .HomePage)
        self.window?.rootViewController = tabBarVC
    }
    //MARK:- Set initial VC for users
    //===============================
    private func routeToInitialVC() {
        
        if !UserModel.main.uid.isEmpty {
            //            PuurCalling.instance.start()
            if UserModel.main.isMobileNumberVerified || UserModel.main.isEmailVerified  {
                if UserModel.main.isWelcomed {
                    moveToHomeVC()
                } else {
                    makeRootVCOnWindow(to: WelcomeVC.instantiate(fromAppStoryboard: .ProfileSetting))
                }
            } else {
                // means user has not verified...
                logoutUser()
            }
        } else {
            // User if not logged in....
            moveToLandingVC()
        }
    }
    
    private func moveToLandingVC(){
        makeRootVCOnWindow(to: LandingViewController.instantiate(fromAppStoryboard: .Main))
        //        moveToTestingScreen()
    }
    
    func makeRootVCOnWindow(to controller: UIViewController) {
        let navVC = UINavigationController(rootViewController: controller)
        self.window?.rootViewController = navVC
    }
    
    private func moveToHomeVC() {
        makeRootToTabBarVC()
    }
    
    private func moveToOTPVerificationScreen() {
        WebServices.saveAccessToken(token: UserModel.main.token)
        let emailVerificationVC = EmailVerificationOTPVC.instantiate(fromAppStoryboard: .ProfileSetting)
        emailVerificationVC.email = UserModel.main.email
        emailVerificationVC.isOnboardEmail = true
        makeRootVCOnWindow(to: emailVerificationVC)
    }
    
    private func moveToTestingScreen() {
        let testVC = SlotConfirmationVC.instantiate(fromAppStoryboard: .Congratulation)
        makeRootVCOnWindow(to: testVC)
    }
    
    /// Can be called to push any view controller, only call if requirement is high
    /// - Parameter controller: View controller to be put on root
    func resetRootViewController() {
        
        if UserModel.main.uid.isEmpty {
            // means user is not logged in...
            moveToLandingVC()
        } else {
            if let tabBarVC = self.window?.rootViewController as? MainTabBarController {
                tabBarVC.selectedIndex = 0
            } else {
                makeRootToTabBarVC()
            }
        }
        
    }
}

extension AppDelegate: MessagingDelegate{
    
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        printDebug("FCMTOKEN==== \(String(describing: fcmToken))")
        DeviceDetail.deviceToken = fcmToken ?? ""
        let userId = UserModel.main.uid
        guard !userId.isEmpty else { return }
        ChatHelper.updateDeviceToken(userId: userId, deviceToken: fcmToken ?? "")
    }
    func application(application: UIApplication,
                     didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        Messaging.messaging().apnsToken = deviceToken
    }
    
    func messaging(_ messaging: Messaging, didRefreshRegistrationToken fcmToken: String) {
        
        printDebug("FCMTOKEN Refresh token==== \(String(describing: fcmToken))")
        DeviceDetail.deviceToken = fcmToken
        let userId = UserModel.main.uid
        guard !userId.isEmpty else { return }
        ChatHelper.updateDeviceToken(userId: userId, deviceToken: fcmToken )
    }
}

//MARK:- Push Notification related and incoming call....
extension AppDelegate {
    func getNotificationSettings() {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            guard settings.authorizationStatus == .authorized else { return }
            DispatchQueue.main.async {
                UIApplication.shared.registerForRemoteNotifications()
            }
        }
    }
    
    func showUpdatePoPUp() {
        let alert = UIAlertController(title:LocalizedString.updateAvailable.localized,
                                      message: LocalizedString.updateMsg.localized,
                                      preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: LocalizedString.update.localized, style: UIAlertAction.Style.default, handler: { action in
            guard let url = URL(string: AppConstants.AppStoreUrl) else {
                return
            }
            if #available(iOS 10.0, *) {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            } else {
                UIApplication.shared.openURL(url)
            }
        }))
        UIApplication.getTopViewController()?.present(alert, animated: true, completion: nil)
    }
    
    func cehckForceUpadteAPI(){
        WebServices.forceUpdate(params: ["platform":"2"]) { [weak self] json in
           guard let self else { return }
            printDebug(json)
            let updatedVersion = json["data"]["version"].stringValue
            let currentVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? ""
            printDebug("\(currentVersion)->\(updatedVersion)")
            if updatedVersion.compare(currentVersion, options: .numeric) == .orderedDescending {
//                self.logoutUserforPopup()
                self.showUpdatePoPUp()
            }
        } failure: { err, code in
            CommonFunctions.showToastWithMessage(err.localizedDescription)
        }
    }
    
    private func setupVoip() {
        let registry = PKPushRegistry(queue: DispatchQueue.main)
        registry.delegate = self
        registry.desiredPushTypes = [PKPushType.voIP]
    }
    
    func displayIncomingCall(uuid: UUID, handle: String, hasVideo: Bool = false,pic:String,id:String,puurData:PUURModel, completion: ((NSError?) -> Void)?) {
        self.providerDelegate.reportIncomingCall(uuid: uuid, handle: handle, hasVideo: hasVideo,id: id ,pic:pic,puurData: puurData,completion: completion)
    }
    
}
//BRANCH work
extension AppDelegate{
    func initBranch(launchOptions: [UIApplication.LaunchOptionsKey: Any]?) {
        Branch.getInstance().initSession(launchOptions: launchOptions) { params, error in
            guard error == nil else {
                print("Branch session error: \(error!.localizedDescription)")
                return
            }
            
            guard let data = params as? [String: AnyObject] else {
                print("Branch: Invalid parameters format.")
                return
            }
            
            printDebug("Deep link data: \(data)")
            printDebug("LinkData: \(String(describing: data["+non_branch_link"]))")
            
            if let urlString = data["+non_branch_link"] as? String,
               let url = URL(string: urlString) {
                self.redirectToParticularScreen(url: url)
            } else {
                print("Invalid or missing non_branch_link URL.")
            }
        }
    }
    
    
    func redirectToParticularScreen(url: URL) {
        guard !UserModel.main.uid.isEmpty else { return }
        
        let urlString = url.absoluteString
        
        switch true {
        case urlString.contains("POST&post"):
            if let postId = urlString.components(separatedBy: "post=").last {
                FlowManager.postDetails(postID: postId)
            }
            
        case urlString.contains("INVITE&user"), urlString.contains("USER&user"):
            if let userId = urlString.components(separatedBy: "user=").last {
                FlowManager.openUserProfile(userId: userId, profileMode: .CompleteProfile)
            }
            
        case urlString.contains("RECOMMENDATION"):
            FlowManager.pushRecommendationController()
            
        default:
            break
        }
    }
    
}


//------
//1. https://1awk1.app.link/sample-link?type=POST&post=637dbd9dfa03863f00e5fdec
//2. https://1awk1.app.link/sample-link?type=INVITE&user=637e44d8f22741704e31dafe
//3. https://1awk1.app.link/sample-link?type=USER&user=637e44d8f22741704e31dafe
//4. https://1awk1.app.link/sample-link?type=RECOMMENDATION
//------
