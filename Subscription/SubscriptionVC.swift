//
//  SubscriptionVC.swift
//  Puur
//
//  Created by Admin on 01/09/21.
//

import UIKit
import StoreKit


class SubscriptionVC: BaseVC {
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var accountTypeLabel: UILabel!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var unlockButton: UIButton!
    @IBOutlet weak var restoreButton: UIButton!
    @IBOutlet weak var pageControl: UIPageControl!
    @IBOutlet weak var tryPremiumLabel: UILabel!
    @IBOutlet weak var accountTypeCollection: UICollectionView!
    @IBOutlet weak var collectionHeight: NSLayoutConstraint!
    
    
    
    //MARK:- PROPERTIES
    //=================
    var currentScreen: ScreenState? = nil
    var isCameFromPushVC = false
    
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
    
    
    
    
    //MARK:- VIEW LIFE CYCLE
    //======================
    override func viewDidLoad() {
        super.viewDidLoad()
        initailSetUp()
        
    }
    
    
    //MARK:- PRIVATE FUNCTIONS
    //=======================
    private func initailSetUp(){
        collectionviewSetup()
        tryPremiumLabel.textColor = AppColors.battleshipGrey
//        headingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        accountTypeLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        checkUserIsPremimum()
    }
    
    private func collectionviewSetup(){
        accountTypeCollection.delegate = self
        accountTypeCollection.dataSource = self
    }
    
    private func checkUserIsPremimum(){
        if UserModel.main.hasPurchasedSubscription{
            unlockButton.isHidden = true
            restoreButton.isHidden = true
            accountTypeLabel.text = "Current Plan: Premium"
            
            setupLoginAttributedText()
            tryPremiumLabel.font = AppFonts.SourceSansProRegular.withSize(12)
            pageControl.numberOfPages = 1
            tryPremiumLabel.textColor = AppColors.battleshipGrey
        }else{
            AppUserDefaults.save(value: "", forKey: .transactionReceipt)
            AppUserDefaults.save(value: "", forKey: .productID)

            if UserModel.main.isFreeTrialSubscription{
                accountTypeLabel.text = "Current Plan: Premium (Free Trial)"//"Current Plan: Free Trial"
            }else{
                accountTypeLabel.text = "Current Plan: Basic free plan"
            }
            restoreButton.isHidden = true
            
            unlockButton.isHidden = true
            tryPremiumLabel.isHidden = true
            
            tryPremiumLabel.text = "$12.99/monthly.\nCancel anytime, for any reason."
            //"Try Premium 7 days free, then $15.99/monthly.\nCancel anytime, for any reason."
            unlockButton.setTitle("Unlock Basic".uppercased(), for: .normal)
            tryPremiumLabel.font = AppFonts.SourceSansProRegular.withSize(15)
            pageControl.numberOfPages = 2
            tryPremiumLabel.textColor = AppColors.battleshipGrey
        }
    }
}

//MARK:- IBACTIONS
//=================
extension SubscriptionVC {
    @IBAction func backBttonTap(_ sender: UIButton) {
        if let screen = currentScreen {
            switch screen {
            case .myProfile,.GetStarted:
                self.navigationController?.popViewController(animated: true)
            }
        } else {
            if isCameFromPushVC {
//                let vc = MasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                self.navigationController?.pushViewController(vc, animated: true)
            } else {
                pop()
            }
        }
    }
    
    @IBAction func restoreTap(_ sender: UIButton) {
        restorePurchases()
    }
    
    @IBAction func unlockTap(_ sender: UIButton) {
        FlowManager.pushSubscriptionController()
    }
    
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        
        let termsAndConditionsRange = NSRange(location: "PUUR subscription automatically renews unless auto-review is turned off at least 24 hours before the end of the current period ends. Payment is charged to your iTunes account. Manage subscription and switch off auto-renewal in iTunes & App Store Account Setting. ".count, length: "Terms and Privacy".count)
        
        let privacyPolicyRange = (LocalizedString.subscriptionTermsAndPrivacyPolicy.localized as NSString).range(of: "Policy")
        
        if gesture.didTapAttributedTextInLabel(label: tryPremiumLabel, inRange: termsAndConditionsRange) {
            let vc = WebViewVC.instantiate(fromAppStoryboard: .Profile)
            vc.webViewType = .terms
            self.navigationController?.pushViewController(vc, animated: true)
        }
        
        if gesture.didTapAttributedTextInLabel(label: tryPremiumLabel, inRange: privacyPolicyRange) {
            let vc = WebViewVC.instantiate(fromAppStoryboard: .Profile)
            vc.webViewType = .privacyPolicy
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}


//MARK:- Collectionview delegate datasource
//=========================================
extension SubscriptionVC: UICollectionViewDataSource,UICollectionViewDelegate,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if UserModel.main.hasPurchasedSubscription{
            pageControl.isHidden = true
            return 1
        }else{
            pageControl.isHidden = false
            return 2
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = accountTypeCollection.dequeueCell(with: SubscriptionTypeCell.self, for: indexPath)
        cell.populateData(index: UserModel.main.hasPurchasedSubscription ? 1 : indexPath.item)
        self.view.layoutIfNeeded()
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        var height:CGFloat=300
//        let fontSize =  UIFont.preferredFont(forTextStyle: .body)
//        if fontSize.pointSize > 18.0{
//            height = 400
//        }else{
//            height = 300
//        }
        return CGSize(width: (collectionView.frame.width-5), height: height)
    }
    
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        let witdh = scrollView.frame.width - (scrollView.contentInset.left*2)
        let index = scrollView.contentOffset.x / witdh
        let roundedIndex = round(index)
        self.pageControl.currentPage = Int(roundedIndex)
        
        if pageControl.currentPage == 0{
            if UserModel.main.isFreeTrialSubscription{
                accountTypeLabel.text = "Current Plan: Premium (Free Trial)"//"Current Plan: Free Trial"
            }else{
                accountTypeLabel.text = "Current Plan: Basic free plan"
            }
            if UserModel.main.hasPurchasedSubscription{
                restoreButton.isHidden = true
                unlockButton.isHidden = true
                setupLoginAttributedText()
                tryPremiumLabel.font = AppFonts.SourceSansProRegular.withSize(12)
                tryPremiumLabel.textColor = AppColors.battleshipGrey
                
            }else{
                restoreButton.isHidden = true
                unlockButton.isHidden = true
                tryPremiumLabel.isHidden = true
                tryPremiumLabel.text = "$12.99/monthly.\nCancel anytime, for any reason."
                tryPremiumLabel.font = AppFonts.SourceSansProRegular.withSize(15)
                tryPremiumLabel.textColor = AppColors.battleshipGrey
                unlockButton.setTitle("Unlock Basic".uppercased(), for: .normal)
            }
        }else{
            if UserModel.main.isFreeTrialSubscription{
                accountTypeLabel.text = "Current Plan: Premium (Free Trial)"//"Current Plan: Free Trial"
            }else{
                accountTypeLabel.text = "Current Plan: Basic free plan"
            }
          
            if UserModel.main.hasPurchasedSubscription{
                accountTypeLabel.text = "Current Plan: Premimum"
                unlockButton.isHidden = true
                restoreButton.isHidden = true
                setupLoginAttributedText()
                tryPremiumLabel.font = AppFonts.SourceSansProRegular.withSize(12)
                tryPremiumLabel.textColor = AppColors.battleshipGrey
            }else{
                restoreButton.isHidden = true
                unlockButton.isHidden = false
                tryPremiumLabel.isHidden = false
                if UserModel.main.isFreeTrialSubscription{
                    tryPremiumLabel.text = "You’re currently enjoying a 7-day free trial.\nSubscribe for $69.99/year afterward.\nCancel anytime, for any reason."
                }else{
                    tryPremiumLabel.text = "Upgrade to Premium: $12.99/month or $69.99/year. Cancel anytime, no questions asked."
                }
                tryPremiumLabel.font = AppFonts.SourceSansProRegular.withSize(15)
                tryPremiumLabel.textColor = AppColors.battleshipGrey
                unlockButton.setTitle("Unlock Premimum".uppercased(), for: .normal)

            }
            
        }
    }
}

//MARK:- Terms and Condition Label Tapable
//========================================
extension SubscriptionVC{
    private func setupLoginAttributedText() {
        let regularAttr = [ NSAttributedString.Key.font: AppFonts.SourceSansProRegular.withSize(12) ]
        let boldUnderlineAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.font: AppFonts.SourceSansProRegular.withSize(12),
            NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue
        ]
        
        let attributtedTermsString = NSMutableAttributedString(string: LocalizedString.subscriptionTermsAndPrivacyPolicy.localized, attributes: regularAttr)
        
        let range1 = (LocalizedString.subscriptionTermsAndPrivacyPolicy.localized as NSString).range(of: LocalizedString.privacypolicy.localized)
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range1)
        
        let range2 = NSRange(location: "PUUR subscription automatically renews unless auto-review is turned off at least 24 hours before the end of the current period ends. Payment is charged to your iTunes account. Manage subscription and switch off auto-renewal in iTunes & App Store Account Setting. ".count, length: "Terms".count)
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range2)
        
        tryPremiumLabel.attributedText = attributtedTermsString
        tryPremiumLabel.isUserInteractionEnabled = true
        tryPremiumLabel.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel(gesture:))))
        
    }
}

//MARK:- SUBSCRIPTION PLANS
//=========================
extension SubscriptionVC{
    private func yealryPlan(){
        productSubscriptionPlansType = .OneYearPUUR
        checkOut()
    }
    
    private func monthlyPlan(){
        productSubscriptionPlansType = .OneMonthPUUR
        checkOut()
    }
}

// MARK: IN APP PURCHASES INTERNET SCENEARIO HANDLING
//======================================================
extension SubscriptionVC {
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
            } else {
                self.pay()
            }
        }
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
            //            self.subscriptionAcknowledgementToBackend()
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
    
}

// MARK: IN APP PURCHASES ---------------------
//================================================
extension SubscriptionVC {
    
    func getAppReceipt(apiHit : Bool = true , success:@escaping ((_ value:Bool)->Void)){
        
        IAPController.shared.fetchIAPReceipt(sharedSecrete: SHARED_SECRETE, success: { [weak self] (receipt) in
            DispatchQueue.main.async {
                CommonFunctions.hideActivityLoader()
            }
            printDebug("receipt------======------")
            printDebug(receipt)
            guard let _ = self else { return }
            if let latestReceiptInfo = receipt["latest_receipt_info"] as? NSArray, let lastReceipt = latestReceiptInfo.lastObject as? JSONDictionary , let transId = lastReceipt["original_transaction_id"] as? String, let _ = lastReceipt["product_id"] as? String {
                printDebug(transId)
            }
            ///you can verify if any product with given product id is stil valid
       
            if let latestReceiptValue = receipt[latest_Receipt] as? String {
                AppUserDefaults.save(value: latestReceiptValue, forKey: .transactionReceipt)
                AppUserDefaults.save(value: self!.productIdentifier, forKey: .productIdentifier)
                WebServices.purchaseSubscription(params: ["receipt": latestReceiptValue, "productId": self!.productIdentifier],success: { [weak self] (json) in
                    guard self != nil else { return }
                    printDebug(json)
                    var model = UserModel.main
                    model.isSubscription = true
                    UserModel.main = model
                    if UserModel.main.isMasterClassCompleted   {
                        AppDelegate.shared.makeRootToTabBarVC()
                    }  else {
                        // show masterclass
                        let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
                        self!.navigationController?.pushViewController(vc, animated: true)
                    }
                    
                }, failure: { [weak self] (err, code) in
                    guard self != nil else { return }
                    CommonFunctions.showToastWithMessage(err.localizedDescription)
                })
                
            }
        }, failure: { (error) in
            DispatchQueue.main.async {
                CommonFunctions.hideActivityLoader()
            }
            printDebug(error?.localizedDescription ?? "")
            success(false)
        })
    }
    
    private func pay() {
        if iapProducts.isEmpty {
            return
        }
        switch productSubscriptionPlansType {
        case .OneMonthPUUR :
            if iapProducts[0].productIdentifier == AUTO_RENEWABLE_ONE_MONTH_PUUR {
                let product = self.iapProducts[0]
                IAPController.shared.purchaseProduct(product: product, completion: self.purchaseCompletionBlock)
                IAPController.shared.failedPurchasedClosure = {
                }
                IAPController.shared.purchasedClosure = {
                    CommonFunctions.hideActivityLoader()
                    AppUserDefaults.save(value: self.productSubscriptionPlansType.rawValue, forKey: .productID)
                    self.getAppReceipt(success: { (value) in
                        CommonFunctions.hideActivityLoader()
                    })
                }
            }
            productIdentifier = AUTO_RENEWABLE_ONE_MONTH_PUUR
            break
        case .OneYearPUUR :
            if iapProducts[1].productIdentifier == AUTO_RENEWABLE_ONE_YEAR_PUUR {
                let product = self.iapProducts[1]
                IAPController.shared.purchaseProduct(product: product, completion: self.purchaseCompletionBlock)
                IAPController.shared.failedPurchasedClosure = {
                }
                IAPController.shared.purchasedClosure = {
                    CommonFunctions.hideActivityLoader()
                    AppUserDefaults.save(value: self.productSubscriptionPlansType.rawValue, forKey: .productID)
                    self.getAppReceipt(success: { (value) in
                        CommonFunctions.hideActivityLoader()
                    })
                }
            }
            productIdentifier = AUTO_RENEWABLE_ONE_YEAR_PUUR
            break
        }
    }
    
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


//MARK:- CollectionVIewCell
//==========================

class SubscriptionTypeCell: UICollectionViewCell {
    
    //MARK:- IBOUTLETS
    //================
    @IBOutlet weak var subscriptionTypeLabel: UILabel!
    @IBOutlet weak var msg1: UILabel!
    @IBOutlet weak var image1: UIImageView!
    
    @IBOutlet weak var msg2: UILabel!
    @IBOutlet weak var image2: UIImageView!
    
    @IBOutlet weak var msg3: UILabel!
    @IBOutlet weak var image3: UIImageView!
    
    @IBOutlet weak var msg4: UILabel!
    @IBOutlet weak var image4: UIImageView!
    
    @IBOutlet weak var msg5: UILabel!
    @IBOutlet weak var image5: UIImageView!
    
    
    
    //MARK:- PROPERTIES
    //================
    
    //MARK:- CELL LIFE CYCLE
    //======================
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    
    //MARK:- FUNCTIONS
    //===============
    func populateData(index:Int){
        self.contentView.layer.cornerRadius = 10
        msg1.font = AppFonts.SourceSansProRegular.withDefaultSize()
        msg2.font = AppFonts.SourceSansProRegular.withDefaultSize()
        msg3.font = AppFonts.SourceSansProRegular.withDefaultSize()
        msg4.font = AppFonts.SourceSansProRegular.withDefaultSize()
        msg5.font = AppFonts.SourceSansProRegular.withDefaultSize()

        
        msg1.text = "Daily PUUR Tips"
        msg2.text = "24/7 access"
        msg3.text = "Unlimited PUUR Pals globally"
        msg4.text = "Unlimited PUUR: preschedule & on-demand "
        msg5.text = "Showcase your Emotional Intelligence Relational Sophistication Award \"EIRSA\" score"
        if index == 0{
            subscriptionTypeLabel.text = "FREE"
            image1.image = #imageLiteral(resourceName: "icCheckWhite")
            image2.image = #imageLiteral(resourceName: "icCheckWhite")
            image3.image = #imageLiteral(resourceName: "icWhiteCross")
            image4.image = #imageLiteral(resourceName: "icWhiteCross")
            image5.image = #imageLiteral(resourceName: "icWhiteCross")
        }else{
            subscriptionTypeLabel.text = "PREMIUM"
            image1.image = #imageLiteral(resourceName: "icCheckWhite")
            image2.image = #imageLiteral(resourceName: "icCheckWhite")
            image3.image = #imageLiteral(resourceName: "icCheckWhite")
            image4.image = #imageLiteral(resourceName: "icCheckWhite")
            image5.image = #imageLiteral(resourceName: "icCheckWhite")
        }
    }
}
