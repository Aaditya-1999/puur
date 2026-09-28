//
//  BaseVC.swift  
//  Created by Admin on 18/06/20.
//

import UIKit
import IQKeyboardManagerSwift 
import AVFoundation
import CallKit
import FirebaseAnalytics

class BaseVC: UIViewController {
    ///To Check Internet Connection
    enum Connection: String {
        case wifi, cellular, noConnection, none
    }
    enum LeftNavType {
        case back, none
    }
    enum NavBarType {
        case normal, lookUp, clearBackground, none
    }
    
    enum NoDataFoundCase {
        case noData
        case other
    }
    
    // MARK: - Variables
    //===================
    private var returnKeyHandler: IQKeyboardReturnKeyHandler?
    let reachability = try! Reachability()
    var connection: Connection = .none
    let screenWidth = UIScreen.main.bounds.width
    let screenHeight = UIScreen.main.bounds.height
    
    
    
    var backButtonTapHandler: (() -> Void)?
    
    // MARK: - Life Cycle
    //===================
    override func viewDidLoad() {
        super.viewDidLoad()
        defaultSetup()
        self.setNeedsStatusBarAppearanceUpdate()
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        navigationController?.interactivePopGestureRecognizer?.delegate = self
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }
    
    
    @objc func declineCall(_ notification: NSNotification) {
        let userId = notification.userInfo?["id"] as? String ?? ""
        printDebug(" >>> get call decline in observer method at BaseVC")
        AppDelegate.shared.providerDelegate.endAllOngoingCall(uuid: globalCallUUID ?? UUID(),to: userId)
        AppDelegate.shared.callManagers.endCall(uuid: globalCallUUID ?? UUID()) { error in
            if error == nil {
            }
        }
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .default
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        //self.view.endEditing(true)
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self, name: .decline, object: nil)
        NotificationCenter.default.removeObserver(self, name: .completed, object: nil)
        
        NotificationCenter.default.removeObserver(self, name: UIScreen.capturedDidChangeNotification, object: nil)

        NotificationCenter.default.removeObserver(self, name: UIApplication.userDidTakeScreenshotNotification, object: nil)

    }
}

// MARK: - Extension for Methods
//=======================================
extension BaseVC: UIGestureRecognizerDelegate {
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
}
extension BaseVC {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        CommonFunctions.hideActivityLoader()
        return true
    }
    //To setup IQkeybord Manager
    func defaultSetup() {
        self.navigationController?.setNavigationBarHidden(true, animated: false)
        returnKeyHandler = IQKeyboardReturnKeyHandler(controller: self)
        returnKeyHandler?.lastTextFieldReturnKeyType = .done
        
//                NotificationCenter.default.addObserver(self, selector: #selector(checkForScreenCapture),
//                                                       name: UIScreen.capturedDidChangeNotification, object: nil)
//                NotificationCenter.default.addObserver(self, selector: #selector(checkForScreenShotTaken), name: UIApplication.userDidTakeScreenshotNotification, object: nil)

    }
    
    @objc func checkForScreenCapture() {
        if UIScreen.main.isCaptured {
            // Do something when screen is captured (e.g., blur sensitive content)
            print("Screen is being captured!")
            // For example, you could hide sensitive content:
            self.view.isHidden = true
            self.view.alpha = 0.0
        } else {
            // Show content again if screen capture stops
            self.view.isHidden = false
            self.view.alpha = 1.0
        }
    }
    
    @objc func checkForScreenShotTaken() {
            print("Screen is being captured!")
            // For example, you could hide sensitive content:
        self.view.preventScreenshot()
    }
}


// MARK: - Internet Connetion Reachability
//=================================================================================
extension BaseVC {
    
    // To check Internet Connectivity
    @objc func reachabilityChanged(note: Notification) {
        
        let reachability = note.object as! Reachability
        
        switch reachability.connection {
        case .wifi:
            connection = .wifi
            self.showNetworkChnageeAlert(network: "Changed to Wifi")
        case .cellular:
            connection = .cellular
            self.showNetworkChnageeAlert(network: "Changed to Cellular")
        case .unavailable:
            connection = .noConnection
        case .none:
            connection = .none
        }
    }
}


// Navigation related
extension BaseVC {
    /// Call this function to set title to native navigation bar, back button image...
    /// - Parameters:
    ///   - title: Title of navigation bar
    ///   - leftNavButtonImage: back button image, default value is nil
    ///   - shouldHideBackButton: true for hiding back button, by default its false
    func setNavigationBar(title: String, leftNavButtonImage: UIImage? = nil, shouldHideBackButton: Bool = false) {
        setTitle(with: title)
        if !shouldHideBackButton {
            addBackButtonToNav(image: leftNavButtonImage)
        }
    }
    
    private func addBackButtonToNav(image: UIImage?) {
        let backBTN = UIBarButtonItem(image: image ?? AppImages.icBack,
                                      style: .plain,
                                      target: self,
                                      action: #selector(backButtonTap))
        backBTN.tintColor = AppColors.black
        navigationItem.leftBarButtonItem = backBTN
    }
    
    @objc private func backButtonTap() {
        self.view.endEditing(true)
        if let _ = backButtonTapHandler {
            backButtonTapHandler?()
        } else {
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    private func setTitle(with navTitle: String) {
        navigationItem.title = navTitle
        navigationController?.navigationBar.barTintColor = UIColor.white
        navigationController?.navigationBar.titleTextAttributes = [
            .font : AppFonts.PlayfairDisplay_Regular.withSize(20),
            .foregroundColor: AppColors.navTitleColor
        ]
    }
}

extension BaseVC{
    func showNetworkChnageeAlert(network:String){
        let refreshAlert = UIAlertController(title: "\(network) Network ", message: "", preferredStyle: UIAlertController.Style.alert)
        refreshAlert.addAction(UIAlertAction(title: "Ok", style: .default, handler: { (action: UIAlertAction!) in
            printDebug("Handle Ok logic here")
        }))
        AppDelegate.shared.window?.rootViewController?.present(refreshAlert, animated: true, completion: nil)
    }
}
//MARK: - FacebookLikeReactionDelegate
extension BaseVC: FacebookLikeReactionDelegate {
    func selectedReaction(reaction: Reactionss, index: Int) {
        emoPress?(reaction, index)
    }
}
