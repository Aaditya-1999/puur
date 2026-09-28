//
//  ViewController.swift
//  Puur
//
//  Created by Appinventiv on 04/11/20.
//

import UIKit
import StoreKit

enum ProductSubscriptionPlansType : String {
    case OneMonthPUUR
    case OneYearPUUR
}

enum ScreenState {
    case myProfile
    case GetStarted
}
class SubscriptionController: BaseVC {
    
    //MARK:- Variable
    //===============
    @IBOutlet weak var monthlyView: UIView!
    @IBOutlet weak var yearlyView: UIView!
    @IBOutlet weak var yearlyLbl: UILabel!
    @IBOutlet weak var yearlyPriceLbl: UILabel!
    @IBOutlet weak var yearlyBilledLbl: UILabel!
    @IBOutlet weak var monthlyLbl: UILabel!
    @IBOutlet weak var monthlyPriceLbl: UILabel!
    @IBOutlet weak var monthlyBilledLbl: UILabel!
    @IBOutlet weak var unlimitedPuurPalLabel: UILabel!
    @IBOutlet weak var Puur24Label: UILabel!
    @IBOutlet weak var backgroundView: UIView!
    @IBOutlet weak var belovedEverywhereLabel: UILabel!
    @IBOutlet weak var termsAndConditionLabel: UILabel!
    
    //MARK:- IAP Variables
    //===============================
    var productSubscriptionPlansType : ProductSubscriptionPlansType = .OneMonthPUUR
    fileprivate var iapProducts = [SKProduct]()
    //MARK: Set of all product identifiers available to be sold.
    var iapProductIdentifiers:Set<String>!
    
    //MARK: When purchase completes, this completion block will be called and an individual set for purchased product identifiers, restored product identifiers and failed product identifiers will be received.
    let purchaseCompletionBlock:((_ purchasedPID:Set<String>,_ restoredPID:Set<String>,_ failedPID:Set<String>)->Void) = {
        
        (purchasedPID,restoredPID,failedPID) in
        printDebug("purchasedPID \(purchasedPID)")
        printDebug("restoredPID \(restoredPID)")
        printDebug("failedPID \(failedPID)")
    }
    private var noInternet : Bool = false
    var productIdentifier : String = ""
    
    
    
    var currentScreen: ScreenState? = nil
    
    var isCameFromPushVC = false
    
    let unlimitedPuurText = LocalizedString.UnlimitedPUURPals.localized
    let puur24FeelConnectText = LocalizedString.Puur247FeelconnectedtoMsg.localized
    let belovedEveryWhereText = LocalizedString.belovedEveryWhereBelongToACommunityMsg.localized
    
    // MARK: - View Cycle
    //============================
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupLoginAttributedText()
        setupAttributedText(label: unlimitedPuurPalLabel, text: unlimitedPuurText, attributedText: LocalizedString.UnLimitedPUUR.localized)
        setupAttributedText(label: Puur24Label, text: puur24FeelConnectText, attributedText: LocalizedString.PUUR247.localized)
        setupAttributedText(label: belovedEverywhereLabel, text: belovedEveryWhereText, attributedText: LocalizedString.belovedEverywhere.localized)
        if self.iapProducts.isEmpty { self.fetchAvailableProduct() }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        self.applyCurvedPath(givenView: self.backgroundView,curvedPercent: 0.15)
        monthlyView.drawShadow()
        yearlyView.drawShadow()
        
    }
    // MARK: - IBActions
    //============================
    @IBAction func crossTapped(_ sender: UIButton) {
        if let screen = currentScreen {
            switch screen {
            case .myProfile,.GetStarted:
                self.navigationController?.popViewController(animated: true)
            }
        } else {
            if isCameFromPushVC {
                // let vc = MasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                AppUserDefaults.save(value: true, forKey: .isWelcomed)
                self.navigationController?.pushViewController(vc, animated: true)
            } else {
                pop()
            }
        }
    }
    
    @IBAction func monthlyPurchaseTapped(_ sender: UIButton) {
        monthlyView.backgroundColor = AppColors.blackFive
        yearlyView.backgroundColor = AppColors.white
        monthlyLbl.textColor = AppColors.white
        monthlyPriceLbl.textColor = AppColors.white
        monthlyBilledLbl.textColor = AppColors.white
        yearlyPriceLbl.textColor = AppColors.blackFive
        yearlyLbl.textColor = AppColors.blackFive
        yearlyBilledLbl.textColor = AppColors.blackFive
        
        productSubscriptionPlansType = .OneMonthPUUR
        checkOut()
    }
    
    @IBAction func yearlyPurchaseTapped(_ sender: UIButton) {
        yearlyView.backgroundColor = AppColors.blackFive
        monthlyView.backgroundColor = AppColors.white
        monthlyLbl.textColor = AppColors.blackFive
        monthlyPriceLbl.textColor = AppColors.blackFive
        monthlyBilledLbl.textColor = AppColors.blackFive
        yearlyPriceLbl.textColor = AppColors.white
        yearlyLbl.textColor = AppColors.white
        yearlyBilledLbl.textColor = AppColors.white
        productSubscriptionPlansType = .OneYearPUUR
        checkOut()
    }
    
    
    func hideViewIfIdMatches(id: String, view: UIView) {
        let blockedIds: Set<String> = [
            "62b2ba20e48a0de809eafdae",
            "62bc642e778274f804a95ac4",
            "637dbc9efa03863f00e5fd65",
            "63a4d7cdc906ea48f70a812e",
            "637e44d7f22741704e31da98",
            "63fee359ef2f400a6feaddc1",
            "62b006318c9abd32bf57d99b",
            "62b2ba20e48a0de809eafdae"
        ]
        
        if blockedIds.contains(id) {
            view.isHidden = true
        } else {
            view.isHidden = false
        }
    }
}


// MARK: IN APP PURCHASES INTERNET SCENEARIO HANDLING
//======================================================
extension SubscriptionController {
    private func addObservers() {
        NotificationCenter.default.addObserver(self, selector: #selector(notReachableNetwork), name: .networkNotReachable, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(reachableNetwork), name: .networkReachable, object: nil)
    }
    
    private func removeObserver() {
        NotificationCenter.default.removeObserver(self, name: .networkNotReachable, object: nil)
        NotificationCenter.default.removeObserver(self, name: .networkReachable, object: nil)
    }
    @objc private func stopLoader() {
        CommonFunctions.hideActivityLoader()
    }
    @objc func reachableNetwork() {
        noInternet = false
    }
    
    @objc func notReachableNetwork() {
        CommonFunctions.showToastWithMessage("No Internet")
        noInternet = true
    }
    private func checkOut() {
        if noInternet {
            CommonFunctions.showToastWithMessage("No Internet")
            return
        }
        if (AppUserDefaults.value(forKey: .transactionReceipt).stringValue.isEmpty && AppUserDefaults.value(forKey: .productID).stringValue.isEmpty) {
            self.pay()
        } else {
            if AppUserDefaults.value(forKey: .productID).stringValue == productSubscriptionPlansType.rawValue {
                self.productIdentifier = AppUserDefaults.value(forKey: .productIdentifier).stringValue
                makeUserSubscriber()
            } else {
                self.pay()
            }
        }
    }
    
    
    private func makeUserSubscriber(){
        var model = UserModel.main
        model.isSubscription = true
        model.isFreeTrialSubscription = false                
        UserModel.main = model
        AppDelegate.shared.makeRootToTabBarVC()
    }
    
    private func openAlertWhenAlreadyPurchasedWithDifferentUser() {
        let alertController = UIAlertController (title: "", message: "", preferredStyle: .alert)
        
        let settingsAction = UIAlertAction(title: "Settings", style: .default) { (_) -> Void in
            
            guard let settingsUrl = URL(string: UIApplication.openSettingsURLString) else {
                return
            }
            
            if UIApplication.shared.canOpenURL(settingsUrl) {
                UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                    //Action for after opening settings from app
                })
            }
        }
        alertController.addAction(settingsAction)
        
        let loginAction = UIAlertAction(title: "Go to Login", style: .default) { (_) -> Void in
            
        }
        
        alertController.addAction(loginAction)
        
        present(alertController, animated: true, completion: nil)
    }
    
    private func openAlertWhenUpgradingFromApp() {
        let alertController = UIAlertController (title: "", message: "LS.pleaseGo", preferredStyle: .alert)
        
        let settingsAction = UIAlertAction(title: "Settings", style: .default) { (_) -> Void in
            
            guard let settingsUrl = URL(string:manageSubscriptionsSettingUrl) else {
                return
            }
            
            
            if UIApplication.shared.canOpenURL(settingsUrl) {
                UIApplication.shared.open(settingsUrl, completionHandler: { (success) in
                    //Action for after opening settings from app
                })
            }
        }
        alertController.addAction(settingsAction)
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .default) { (_) -> Void in
            
        }
        
        alertController.addAction(cancelAction)
        
        present(alertController, animated: true, completion: nil)
    }
    
    private func showAlertRetry(string : String) {
        let alert = UIAlertController(title: "" , message: string, preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .default, handler: nil))
        alert.addAction(UIAlertAction(title: "Retry", style: .default, handler: { action in
        }))
        AppDelegate.shared.window?.rootViewController?.present(alert, animated: true, completion: nil)
    }
    
    private func showAlertRetryPlansGetting(string : String) {
        let title = string == FETCH_PRODUCT_ERROR ? "" : "Something Went Wrong"
        let alert = UIAlertController(title: title , message: string, preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .default, handler: nil))
        alert.addAction(UIAlertAction(title: "Retry", style: .default, handler: { action in
            
        }))
        AppDelegate.shared.window?.rootViewController?.present(alert, animated: true, completion: nil)
    }
    
    
    private func setupAttributedText(label: UILabel!, text: String, attributedText: String) {
        label.text = text
        label.textColor =  UIColor.black
        let underlineAttriString = NSMutableAttributedString(string: text)
        let range1 = (text as NSString).range(of: attributedText)
        underlineAttriString.addAttribute(NSAttributedString.Key.font, value: UIFont.init(name: AppFonts.SourceSansProSemiBold.rawValue, size: 15)!, range: range1)
        underlineAttriString.addAttribute(NSAttributedString.Key.foregroundColor, value: AppColors.blackThree, range: range1)
        label.attributedText = underlineAttriString
    }
    
    private func setupLoginAttributedText() {
        let regularAttr = [ NSAttributedString.Key.font: AppFonts.SourceSansProRegular.withSize(10) ]
        let boldUnderlineAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.font: AppFonts.SourceSansProRegular.withSize(10),
            NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue
        ]
        
        let attributtedTermsString = NSMutableAttributedString(string: LocalizedString.subscriptionTermsAndPrivacyPolicy.localized, attributes: regularAttr)
        
        let range1 = (LocalizedString.subscriptionTermsAndPrivacyPolicy.localized as NSString).range(of: LocalizedString.privacypolicy.localized)
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range1)
        
        let range2 = NSRange(location: "PUUR subscription automatically renews unless auto-review is turned off at least 24 hours before the end of the current period ends. Payment is charged to your iTunes account. Manage subscription and switch off auto-renewal in iTunes & App Store Account Setting. ".count, length: "Terms".count)
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range2)

        termsAndConditionLabel.attributedText = attributtedTermsString
        termsAndConditionLabel.isUserInteractionEnabled = true
        termsAndConditionLabel.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel(gesture:))))
        
    }

    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        
        let termsAndConditionsRange = NSRange(location: "PUUR subscription automatically renews unless auto-review is turned off at least 24 hours before the end of the current period ends. Payment is charged to your iTunes account. Manage subscription and switch off auto-renewal in iTunes & App Store Account Setting. ".count, length: "Terms and Privacy".count)
        
        let privacyPolicyRange = (LocalizedString.subscriptionTermsAndPrivacyPolicy.localized as NSString).range(of: "Policy")
        
        if gesture.didTapAttributedTextInLabel(label: termsAndConditionLabel, inRange: termsAndConditionsRange) {
            let vc = WebViewVC.instantiate(fromAppStoryboard: .Profile)
            vc.webViewType = .autoRenewal
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
        if gesture.didTapAttributedTextInLabel(label: termsAndConditionLabel, inRange: privacyPolicyRange) {
            let vc = WebViewVC.instantiate(fromAppStoryboard: .Profile)
            vc.webViewType = .privacyPolicy
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }

}

// MARK: IN APP PURCHASES ---------------------
//================================================
extension SubscriptionController {
    
    func getAppReceipt(apiHit : Bool = true , success:@escaping ((_ value:Bool)->Void)){
        
        IAPController.shared.fetchIAPReceipt(sharedSecrete: SHARED_SECRETE, success: { [weak self] (receipt) in
            printDebug("receipt------======------")
            printDebug(receipt)
            guard let self else { return }
            if let latestReceiptInfo = receipt["latest_receipt_info"] as? NSArray, let lastReceipt = latestReceiptInfo.lastObject as? JSONDictionary , let transId = lastReceipt["original_transaction_id"] as? String, let _ = lastReceipt["product_id"] as? String {
                printDebug(transId)
            }
            ///you can verify if any product with given product id is stil valid
            if let latestReceiptValue = receipt[latest_Receipt] as? String {
                AppUserDefaults.save(value: latestReceiptValue, forKey: .transactionReceipt)
                AppUserDefaults.save(value: self.productIdentifier, forKey: .productIdentifier)
                WebServices.purchaseSubscription(params: ["receipt": latestReceiptValue, "productId": self.productIdentifier],success: { [weak self] (json) in
                    guard self != nil else { return }
                    printDebug(json)
                    DispatchQueue.main.async {
                        CommonFunctions.hideActivityLoader()
                    }
                    var model = UserModel.main
                    model.isSubscription = true
                    model.isFreeTrialSubscription = false
                    UserModel.main = model
                    if UserModel.main.isMasterClassCompleted   {
                        AppDelegate.shared.makeRootToTabBarVC()
                    }  else {
                        // show masterclass
//                        let vc = MasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                        let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                        self!.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                }, failure: { [weak self] (err, code) in
                    guard self != nil else { return }
                    DispatchQueue.main.async {
                        CommonFunctions.hideActivityLoader()
                    }
                    CommonFunctions.showToastWithMessage(err.localizedDescription)
                })
                
            }else{
                CommonFunctions.hideActivityLoader()
                self.pop()
            }
        }, failure: { (error) in
            DispatchQueue.main.async {
                CommonFunctions.hideActivityLoader()
            }
            printDebug(error?.localizedDescription ?? "")
            success(false)
        })
    }
    
//    private func pay() {
//        if iapProducts.isEmpty {
//            return
//        }
//        CommonFunctions.showActivityLoader()
//        switch productSubscriptionPlansType {
//        case .OneMonthPUUR :
//            if iapProducts[0].productIdentifier == AUTO_RENEWABLE_ONE_MONTH_PUUR || iapProducts[1].productIdentifier == AUTO_RENEWABLE_ONE_MONTH_PUUR{
//              
////                let product = self.iapProducts[0]
//                let product = iapProducts[0].productIdentifier == AUTO_RENEWABLE_ONE_MONTH_PUUR ? self.iapProducts[0] : self.iapProducts[1]
//
//            
//                IAPController.shared.purchaseProduct(product: product, completion: self.purchaseCompletionBlock)
//               
//                IAPController.shared.failedPurchasedClosure = {
//                    CommonFunctions.hideActivityLoader()
//                }
//                
//                IAPController.shared.purchasedClosure = {
//                    AppUserDefaults.save(value: self.productSubscriptionPlansType.rawValue, forKey: .productID)
//                    self.getAppReceipt(success: { (value) in
//                        CommonFunctions.hideActivityLoader()
//                        printDebug("NON_RENEWABLE_ONE_DAY_ONE_MILE Product has been purchased")
//                    })
//                }
//            }else{
//               printDebug("caseee")
//            }
//            productIdentifier = AUTO_RENEWABLE_ONE_MONTH_PUUR
//            break
//        case .OneYearPUUR :
//            if iapProducts[1].productIdentifier == AUTO_RENEWABLE_ONE_YEAR_PUUR || iapProducts[0].productIdentifier == AUTO_RENEWABLE_ONE_YEAR_PUUR{
////                let product = self.iapProducts[1]
//                let product = iapProducts[0].productIdentifier == AUTO_RENEWABLE_ONE_YEAR_PUUR ? self.iapProducts[0] : self.iapProducts[1]
//
//         
//                IAPController.shared.purchaseProduct(product: product, completion: self.purchaseCompletionBlock)
//                
//                IAPController.shared.failedPurchasedClosure = {
//                    CommonFunctions.hideActivityLoader()
//                }
//                
//                IAPController.shared.purchasedClosure = {
//                    AppUserDefaults.save(value: self.productSubscriptionPlansType.rawValue, forKey: .productID)
//                    self.getAppReceipt(success: { (value) in
//                        CommonFunctions.hideActivityLoader()
//                        printDebug("NON_RENEWABLE_ONE_DAY_THREE_MILE Product has been purchased")
//                    })
//                }
//            }
//            productIdentifier = AUTO_RENEWABLE_ONE_YEAR_PUUR
//            break
//        }
//    }
    
    
//======
//    private func pay() {Y
//        if iapProducts.isEmpty {
//            printDebug("⚠️ iapProducts is empty. Cannot proceed with purchase.")
//            return
//        }
//
//        CommonFunctions.showActivityLoader()
//
//        switch productSubscriptionPlansType {
//        case .OneMonthPUUR:
//            guard let product = iapProducts.first(where: { $0.productIdentifier == AUTO_RENEWABLE_ONE_MONTH_PUUR }) else {
//                CommonFunctions.hideActivityLoader()
//                printDebug("❌ Matching product not found.")
//                return
//            }
//
//            // Step 1: Fetch and validate receipt
//            IAPController.shared.fetchIAPReceipt(forceRefresh: true, sharedSecrete: SHARED_SECRETE, success: { receipt in
//                guard let receiptDict = receipt as? [String: Any] else {
//                    CommonFunctions.hideActivityLoader()
//                    CommonFunctions.showToastWithMessage("Invalid receipt format")
//                    printDebug("❌ Failed to cast receipt to [String: Any]")
//                    return
//                }
//
//                let result = IAPController.shared.verifyProduct(
//                    type: .autoRenewable,
//                    productId: AUTO_RENEWABLE_ONE_MONTH_PUUR,
//                    receipt: receiptDict
//                )
//
//                switch result {
//                case .purchased(let expiryDate, _):
//                    if let expiry = expiryDate, expiry > Date() {
//                        CommonFunctions.hideActivityLoader()
//                        let formattedDate = DateFormatter.localizedString(from: expiry, dateStyle: .medium, timeStyle: .short)
//                        CommonFunctions.showToastWithMessage("Subscription is already active until \(formattedDate)")
//                        printDebug("✅ Subscription is active until \(formattedDate)")
//                        return
//                    }
//                case .expired(let expiryDate, _):
//                    printDebug("⏰ Subscription expired at \(expiryDate). Proceeding to purchase.")
//                case .notPurchased:
//                    printDebug("🆕 Subscription not purchased. Proceeding to purchase.")
//                }
//
//                // Step 2: Start purchase
//                printDebug("🛒 Initiating purchase...")
//                IAPController.shared.purchaseProduct(product: product, completion: self.purchaseCompletionBlock)
//
//                IAPController.shared.failedPurchasedClosure = {
//                    CommonFunctions.hideActivityLoader()
//                    printDebug("❌ Purchase failed or cancelled.")
//                }
//
//                IAPController.shared.purchasedClosure = {
//                    AppUserDefaults.save(value: self.productSubscriptionPlansType.rawValue, forKey: .productID)
//                    self.getAppReceipt(success: { _ in
//                        CommonFunctions.hideActivityLoader()
//                        printDebug("✅ Purchase complete and receipt updated.")
//                    })
//                }
//
//            }, failure: { error in
//                CommonFunctions.hideActivityLoader()
//                CommonFunctions.showToastWithMessage("Receipt validation failed. Please try again.")
//                printDebug("❌ Receipt fetch/validation failed: \(error?.localizedDescription ?? "Unknown error")")
//            })
//
//            productIdentifier = AUTO_RENEWABLE_ONE_MONTH_PUUR
//        case .OneYearPUUR:
//            break;
//        }
//    }
    
    private func pay() {
        guard !iapProducts.isEmpty else {
            printDebug("⚠️ iapProducts is empty. Cannot proceed.")
            return
        }

        CommonFunctions.showActivityLoader()

        // Determine selected product info
        var targetProductID: String
        switch productSubscriptionPlansType {
        case .OneMonthPUUR:
            targetProductID = AUTO_RENEWABLE_ONE_MONTH_PUUR
        case .OneYearPUUR:
            targetProductID = AUTO_RENEWABLE_ONE_YEAR_PUUR
        }

        // Look up correct SKProduct
        guard let product = iapProducts.first(where: { $0.productIdentifier == targetProductID }) else {
            CommonFunctions.hideActivityLoader()
            printDebug("❌ Product with identifier \(targetProductID) not found in iapProducts.")
            return
        }

        // Save productIdentifier for later
        productIdentifier = targetProductID

        // Step 1: Fetch and validate receipt
        IAPController.shared.fetchIAPReceipt(forceRefresh: true, sharedSecrete: SHARED_SECRETE, success: { receipt in
            guard let receiptDict = receipt as? [String: Any] else {
                CommonFunctions.hideActivityLoader()
                CommonFunctions.showToastWithMessage("Invalid receipt format")
                printDebug("❌ Failed to cast receipt to [String: Any]")
                return
            }

            let result = IAPController.shared.verifyProduct(
                type: .autoRenewable,
                productId: targetProductID,
                receipt: receiptDict
            )

            switch result {
            case .purchased(let expiryDate, _):
                if let expiry = expiryDate, expiry > Date() {
                    CommonFunctions.hideActivityLoader()
                    let formattedDate = DateFormatter.localizedString(from: expiry, dateStyle: .medium, timeStyle: .short)
                    CommonFunctions.showToastWithMessage("Subscription is already active until \(formattedDate)")
                    printDebug("✅ Subscription is active until \(formattedDate)")
                    return
                }
            case .expired(let expiryDate, _):
                printDebug("⏰ Subscription expired at \(expiryDate). Proceeding to purchase.")
            case .notPurchased:
                printDebug("🆕 No active subscription. Proceeding to purchase.")
            }

            // Step 2: Initiate purchase
            printDebug("🛒 Initiating purchase for \(targetProductID)...")
            IAPController.shared.purchaseProduct(product: product, completion: self.purchaseCompletionBlock)

            IAPController.shared.failedPurchasedClosure = {
                CommonFunctions.hideActivityLoader()
                printDebug("❌ Purchase failed or cancelled.")
            }

            IAPController.shared.purchasedClosure = {
                AppUserDefaults.save(value: self.productSubscriptionPlansType.rawValue, forKey: .productID)
                self.getAppReceipt(success: { _ in
                    CommonFunctions.hideActivityLoader()
                    printDebug("✅ Purchase completed and receipt refreshed for \(targetProductID)")
                })
            }

        }, failure: { error in
            CommonFunctions.hideActivityLoader()
            CommonFunctions.showToastWithMessage("Receipt validation failed. Please try again.")
            printDebug("❌ Receipt fetch failed: \(error?.localizedDescription ?? "Unknown error")")
        })
    }



    //====
    
    private func fetchAvailableProduct() {
        iapProductIdentifiers = [AUTO_RENEWABLE_ONE_MONTH_PUUR
                                 ,AUTO_RENEWABLE_ONE_YEAR_PUUR ]
        
        CommonFunctions.showActivityLoader()
        IAPController.shared.fetchAvailableProducts(productIdentifiers: iapProductIdentifiers, success: { [weak self] (products) in
            DispatchQueue.main.async {
                CommonFunctions.hideActivityLoader()
            }
            guard let _self = self else {
                return
            }
            
            _self.iapProducts = products
            
            
            for product in _self.iapProducts {
                switch product.productIdentifier {
                case AUTO_RENEWABLE_ONE_MONTH_PUUR :
                    printDebug(product.productIdentifier)
                    break
                default :
                    printDebug(product.productIdentifier)
                }
            }
            
        }, failure: {
            [weak self] (error) in
            
            guard let _self = self else {
                return
            }
            
            if let err = error {
                DispatchQueue.main.async {
                    CommonFunctions.hideActivityLoader() 
                    let alertController = UIAlertController(title: FETCH_PRODUCT_ERROR, message: err.localizedDescription, preferredStyle: .alert)
                    let alertAction = UIAlertAction(title: OK, style: .destructive, handler: { (action) in
                        self?.dismiss(animated: true, completion: nil)
                    })
                    alertController.addAction(alertAction)
                    _self.present(alertController, animated: true, completion: nil)
                }
            }
        })
    }
    
    private func restorePurchases() {
        IAPController.shared.failedPurchasedClosure = {
            
        }
        
        IAPController.shared.restoreIAPProducts(success: { [weak self] (pID, rID, fID) in
            guard let _self = self else { return }
            if rID.count > 0 {
                _self.getAppReceipt(success: { (value) in } )
            }
        },failure: {
            [weak self] (error) in
            if let err = error{
                let alertController = UIAlertController(title: RESTORE_ERROR, message: err.localizedDescription, preferredStyle: .alert)
                let alertAction = UIAlertAction(title: OK, style: .cancel, handler: nil)
                alertController.addAction(alertAction)
                self?.present(alertController, animated: true, completion: nil)
            }
        })
    }
    
    func pathCurvedForView(givenView: UIView, curvedPercent:CGFloat) ->UIBezierPath
    {
        let arrowPath = UIBezierPath()
        arrowPath.move(to: CGPoint(x:0, y:0))
        arrowPath.addLine(to: CGPoint(x:givenView.bounds.size.width, y:0))
        arrowPath.addLine(to: CGPoint(x:givenView.bounds.size.width, y:givenView.bounds.size.height - (givenView.bounds.size.height*curvedPercent)))
        arrowPath.addQuadCurve(to: CGPoint(x:0, y:givenView.bounds.size.height - (givenView.bounds.size.height*curvedPercent)), controlPoint: CGPoint(x:givenView.bounds.size.width/2, y:givenView.bounds.size.height))
        arrowPath.addLine(to: CGPoint(x:0, y:0))
        arrowPath.close()
        
        return arrowPath
    }
    
    func applyCurvedPath(givenView: UIView,curvedPercent:CGFloat) {
        guard curvedPercent <= 1 && curvedPercent >= 0 else{
            return
        }        
        let shapeLayer = CAShapeLayer(layer: givenView.layer)
        shapeLayer.path = self.pathCurvedForView(givenView: givenView,curvedPercent: curvedPercent).cgPath
        shapeLayer.frame = givenView.bounds
        shapeLayer.masksToBounds = true
        givenView.layer.mask = shapeLayer
    }
    
}
