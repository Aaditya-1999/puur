//
//  RatingVC.swift
//  Puur
//
//  Created by Admin on 08/12/20.
//

import UIKit
import FloatRatingView

class RatingVC: BaseVC {
    
    //MARK:- IBOutlets
    //==================
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var buttonStackView: UIStackView!
    @IBOutlet weak var startEndTimeButton: ButtonWithLeftAlignedImage!
    @IBOutlet weak var adviceButton: ButtonWithLeftAlignedImage!
    @IBOutlet weak var backgroundButton: ButtonWithLeftAlignedImage!
    @IBOutlet weak var guidlineButton: ButtonWithLeftAlignedImage!
    @IBOutlet weak var listeningButton: ButtonWithLeftAlignedImage!
    @IBOutlet weak var ratingView: FloatRatingView!
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var infoButton: UIButton!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var msgLabell: UILabel!
    @IBOutlet weak var subheadingLabel: UILabel!
    @IBOutlet weak var mainHeadingLAbel: UILabel!
    
    
    
    
    //MARK:- Varibles
    //=================
    var puurData : PUURModel = PUURModel()
    private var rate: [Rating] = []{
        didSet {
            updateAppearance()
        }
    }
    private var count = 0
    var ericaCount:Int = 0
    private var dropDown: LanguageOptionsPopOverView!
    
    //MARK:- View Life Cycle Methods
    //================================
    override func viewDidLoad() {
        super.viewDidLoad()
        printDebug("RATINGGGGGGGGGGGGGGGG VC")
        submitButton.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(18)
        msgLabell.font = AppFonts.SourceSansProRegular.withSize(16)
        mainHeadingLAbel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
        ratingLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        subheadingLabel.font = AppFonts.SourceSansProRegular.withSize(17)
        let roomId = [UserModel.main.uid == puurData.from ? puurData.to : puurData.from,UserModel.main.uid].sorted().joined(separator: "_")
        ChatHelper.getMessage(forPuurId: puurData.puurId, roomId:roomId , completion: { (msgId) in
            let msgid = msgId ?? ""
            if !msgid.isEmpty {
                ChatHelper.updatePuurSateOfMessage(roomId: roomId, messageId: msgid, puurStatus: PUURStatus.completed.rawValue)
                
            }
        })
        setTextAndImages()
        setupRateView(count: count)
        dropDown = LanguageOptionsPopOverView()
        dropDown.onDismiss = { [weak self] in
            guard let self = self else { return }
            self.dropDown.isOpen = false
        }
        setupColors()
        let scrollViewTap = UITapGestureRecognizer(target: self, action: #selector(scrollViewTapped))
        scrollView.addGestureRecognizer(scrollViewTap)
        self.navigationController?.interactivePopGestureRecognizer?.delegate = self
        let screenSize = UIScreen.main.bounds
        let screenHeight = screenSize.height
        if screenHeight > 750 {
            // can scroll more
            msgLabell.text = "Your ratings help us all improve"
        } else {
            msgLabell.textAlignment = .center
            msgLabell.text = "Your ratings help us all improve\nScroll down to submit 👇🏻"
        }
        AppDelegate.shared.puurData = nil
    }
    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        return false
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        if dropDown != nil {
            dropDown.hide()
        }
    }
    
    @objc func scrollViewTapped() {
        if dropDown.isOpen && dropDown != nil {
            dropDown.hide()
        }
    }
    //MARK:- IBActions
    //==================
    @IBAction func startAndEndButtonAction(_ sender: ButtonWithLeftAlignedImage) {
        count = sender.isSelected ? count - 1 : count + 1
        sender.isSelected ? rate.removeObject(.startEndTime) : rate.append(.startEndTime)
        if dropDown.isOpen {
            dropDown.hide()
            return
        }
        printDebug(count)
    }
    
    @IBAction func adviceButtonAction(_ sender: ButtonWithLeftAlignedImage) {
        count = sender.isSelected ? count - 1 : count + 1
        sender.isSelected ? rate.removeObject(.advice) : rate.append(.advice)
        if dropDown.isOpen {
            dropDown.hide()
            return
        }
        printDebug(count)
    }
    
    @IBAction func backgroundButtonAction(_ sender: ButtonWithLeftAlignedImage) {
        count = sender.isSelected ? count - 1 : count + 1
        sender.isSelected ? rate.removeObject(.background) : rate.append(.background)
        if dropDown.isOpen {
            dropDown.hide()
            return
        }
        printDebug(count)
    }
    
    @IBAction func guidlineButtonAction(_ sender: ButtonWithLeftAlignedImage) {
        count = sender.isSelected ? count - 1 : count + 1
        sender.isSelected ? rate.removeObject(.guidline) : rate.append(.guidline)
        if dropDown.isOpen {
            dropDown.hide()
            return
        }
        printDebug(count)
    }
    
    @IBAction func listeningButtonaction(_ sender: ButtonWithLeftAlignedImage) {
        count = sender.isSelected ? count - 1 : count + 1
        sender.isSelected ? rate.removeObject(.listening) : rate.append(.listening)
        if dropDown.isOpen {
            dropDown.hide()
            return
        }
        printDebug(count)
    }
    
    @IBAction func infoButtonAction(_ sender: UIButton) {
        if dropDown.isOpen {
            dropDown.hide()
            return
        }
        let frame = CGRect(x: guidlineButton.frame.origin.x + (guidlineButton.frame.size.width / 2) - 35,
                           y: guidlineButton.frame.origin.y + buttonStackView.frame.origin.y - 35,
                           width: guidlineButton.frame.size.width / 2 + 35, height: 116)
        
        let dataSource = ["No interruptions", "No sound gesture","No ”venting”"]
        printDebug("guidlineButton.frame.origin.y \(guidlineButton.frame.origin.y + buttonStackView.frame.origin.y )")
        dropDown.show(frame, dataSource, buttonStackView)
    }
    
    @IBAction func croosBtnTap(_ sender: UIButton) {
        if let navvc = AppDelegate.shared.getNavigationController {
            navvc.popToRootViewController(animated: true)
        }else {
            AppDelegate.shared.makeRootToTabBarVC()
        }
    }
    
    @IBAction func palNotShowBtnTap(_ sender: UIButton) {
        let vc = NoShowVC.instantiate(fromAppStoryboard: .NoShowAndLessRating)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    @IBAction func submitRatingBtnClick(_ sender: UIButton) {
        if !AppNetworking.isConnected() {
            CommonFunctions.showToastWithMessage(LocalizedString.PleaseCheckInternetConnection.localized)
            return
        }
        var rateArr : [Int] = []
        for value in rate {
            rateArr.append(value.rawValue)
        }
        let toId = UserModel.main.uid == puurData.from ? puurData.to : puurData.from
        WebServices.submitRating(params: [ApiKey.puurId: self.puurData.id, ApiKey.to: toId, ApiKey.rating: rateArr],success: { [weak self] (json) in
            guard self != nil else { return }
            printDebug(json)
            AnalyticsManager.shared.trackEvent(name: "RatingSaved", parameters: [
                "Userid": UserModel.main.uid,
                "Name":"\(UserModel.main.firstName) \(UserModel.main.lastName)"
            ])
            let vc = RatingConfirmationVC.instantiate(fromAppStoryboard: .Calendar)
            vc.puurData = self?.puurData ?? PUURModel()
            vc.count = rateArr.count
            vc.ericaCount = self?.ericaCount ?? 0
            self?.navigationController?.pushViewController(vc, animated: true)
        }, failure: { [weak self] (err, code) in
            guard self != nil else { return }
            CommonFunctions.showToastWithMessage(err.localizedDescription)
        })
    }
}

//MARK:- Extension For Private Functions
//========================================
extension RatingVC {
    private func setTextAndImages() {
        
        let imgStr = self.puurData.to == UserModel.main.uid ? self.puurData.userProfilePicture : self.puurData.palProfilePicture
        profileImage.setImage_kf(imageString: imgStr, placeHolderImage: #imageLiteral(resourceName: "ic-placeholder"))
        profileImage.cornerRadius = profileImage.height / 2
        
        let puurUserRating = self.puurData.userAvgRating.count > 2 ? self.puurData.userAvgRating.substring(to: 3) : self.puurData.userAvgRating
       
        ratingLabel.text = self.puurData.to == UserModel.main.uid ? "\(puurUserRating)" : self.puurData.palAvgRating.count > 2 ? self.puurData.palAvgRating.substring(to: 3) : self.puurData.palAvgRating
    
        startEndTimeButton.setTitle(LocalizedString.honoredstartendtime.localized, for: .normal)
        startEndTimeButton.setImage(AppImages.icHonoredStart, for: .normal)
       
        
        adviceButton.setTitle(LocalizedString.noUnsolicitedAdvice.localized, for: .normal)
        adviceButton.setImage(AppImages.icNoUnsolicited, for: .normal)
        
        backgroundButton.setTitle(LocalizedString.quietBackground.localized, for: .normal)
        backgroundButton.setImage(AppImages.icQuietBackground, for: .normal)
        
        guidlineButton.setTitle(LocalizedString.followedGuidelines.localized, for: .normal)
        guidlineButton.setImage(AppImages.icFollowedGuidlines, for: .normal)
        
        listeningButton.setTitle(LocalizedString.bodyListening.localized, for: .normal)
        listeningButton.setImage(AppImages.icBodyListening, for: .normal)
        infoButton.setImage(AppImages.iconInfo, for: .normal)
        submitButton.setTitle(LocalizedString.submit.localized, for: .normal)
        submitButton.titleLabel?.font = AppFonts.SourceSansProSemiBold.withSize(15)
    }
    
    private func setupColors() {
        submitButton.tintColor = AppColors.whiteLoaderBkgroundColor
        submitButton.backgroundColor = AppColors.rgb35_31_32
        ratingView.backgroundColor = AppColors.clear
    }
    
    private func updateAppearance() {
        startEndTimeButton.isSelected = rate.contains(.startEndTime)
        adviceButton.isSelected = rate.contains(.advice)
        backgroundButton.isSelected = rate.contains(.background)
        guidlineButton.isSelected = rate.contains(.guidline)
        listeningButton.isSelected = rate.contains(.listening)
        setupRateView(count: count)
    }
    
    func setupRateView(count : Int) {
        ratingView.editable = false
        ratingView.emptyImage = #imageLiteral(resourceName: "icInactiveStar")
        ratingView.fullImage = #imageLiteral(resourceName: "icRating")
        ratingView.rating = Double(count)
    }
    
}


extension UIButton {
    func moveImageLeftTextCenter(imagePadding: CGFloat = 30.0){
        guard let imageViewWidth = self.imageView?.frame.width else{return}
        guard let titleLabelWidth = self.titleLabel?.intrinsicContentSize.width else{return}
        self.contentHorizontalAlignment = .left
        imageEdgeInsets = UIEdgeInsets(top: 0.0, left: imagePadding - imageViewWidth / 2, bottom: 0.0, right: 0.0)
        titleEdgeInsets = UIEdgeInsets(top: 0.0, left: (bounds.width - titleLabelWidth) / 2 - imageViewWidth, bottom: 0.0, right: 0.0)
    }
}
