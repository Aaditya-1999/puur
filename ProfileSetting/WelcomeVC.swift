//
//  WelcomeVC.swift
//  Puur
//
//  Created by Admin on 12/11/20.
//

import UIKit

class WelcomeVC: BaseVC {
    //MARK:- IBOUTLETS
    //===============

    @IBOutlet weak var welcomeLabel: UILabel!
    @IBOutlet weak var beginBtn: UIButton!
    @IBOutlet weak var letsbeginLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var headingLabel: UILabel!
    @IBOutlet weak var messageLabel: UILabel!
    
    
    //MARK:- PROPERTIES
    //=================
    let titleMsg = "✨ Welcome to your premium trial! Enjoy 7 days of PUUR's premium features. Upgrade anytime for as low as $5.83/month."
    let underLineText = "premium features. Upgrade"
    
    //MARK:- View Life Cycle Method
    //===============
    override func viewDidLoad() {
        super.viewDidLoad()
        setColors()
        setFonts()
        setTexts()
        setupLoginAttributedTexts()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        DispatchQueue.main.async {
            VideoDownloader.shared.download()
        }
    }
    
    //MARK:- Private functions
    //===============
    private func setColors() {
        welcomeLabel.textColor = AppColors.rgb35_31_32
        beginBtn.setTitleColor(AppColors.pureWhite, for: .normal)
        beginBtn.backgroundColor = AppColors.rgb35_31_32
        view.backgroundColor = AppColors.appBasicBG
        letsbeginLabel.textColor = AppColors.rgb49_50_53
        descriptionLabel.textColor = AppColors.rgb49_50_53
        headingLabel.textColor = AppColors.rgb35_31_32
    }
    private func setFonts() {
        welcomeLabel.font = AppFonts.SourceSansProBold.withSize(12)
        beginBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
        letsbeginLabel.font = AppFonts.SourceSansProRegular.withSize(18)
        descriptionLabel.font = AppFonts.SourceSansProRegular.withSize(18)
        headingLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
    }
    private func setTexts() {
        //descriptionLabel.isHidden = true
        welcomeLabel.text = LocalizedString.welcome.localized.uppercased()
        beginBtn.setTitle("HOW TO PUUR", for: .application)
        letsbeginLabel.text = LocalizedString.letsUsBeginPUURMasterClass.localized
//        descriptionLabel.text = LocalizedString.welcomeDescription.localized
        descriptionLabel.attributedText = setupAttributedText(optionsText: LocalizedString.welcomeDescription.localized)
        let name = UserModel.main.firstName
        headingLabel.text = LocalizedString.weAreGladYouAreHere.localized + "\(name.isEmpty ? "!" : ", \(name)!")"
    }
    //MARK:- IBAction
    //=================
    @IBAction func beginAction(_ sender: UIButton) {
        WebServices.updateUser(parameters: [ApiKey.isWelcomed: true], loader: false, success: { (json) in
            AppUserDefaults.save(value: true, forKey: .isWelcomed)
        }) { (err, code) in
            
        }
        //let vc = MasterClassVC.instantiate(fromAppStoryboard: .HomePage)
        let vc = NewMasterClassVC.instantiate(fromAppStoryboard: .HomePage)
        self.navigationController?.pushViewController(vc, animated: true)
    }
}


extension WelcomeVC{
    private func setupLoginAttributedText() {
        let regularAttr = [ NSAttributedString.Key.font: AppFonts.SourceSansProSemiBold.withSize(17) ]
        let boldUnderlineAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.font: AppFonts.SourceSansProSemiBold.withSize(17),
            NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue
        ]
        
        let attributtedTermsString = NSMutableAttributedString(string: titleMsg, attributes: regularAttr)
        
        let range1 = (titleMsg as NSString).range(of: underLineText)
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range1)
        
        messageLabel.attributedText = attributtedTermsString
        messageLabel.isUserInteractionEnabled = true
        messageLabel.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabel(gesture:))))
        
    }
    
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
                
        let privacyPolicyRange = (titleMsg as NSString).range(of: underLineText)
        
        if gesture.didTapAttributedTextInLabel(label: messageLabel, inRange: privacyPolicyRange) {
            let vc = SubscriptionController.instantiate(fromAppStoryboard: .Login)
            vc.isCameFromPushVC = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}


extension WelcomeVC {
    private func setupLoginAttributedTexts() {

        let text = "✨ Welcome to your premium trial! Enjoy 7 days of PUUR's premium features. Upgrade anytime for as low as $5.83/month."
        
        let regularAttr = [ NSAttributedString.Key.font: AppFonts.SourceSansProSemiBold.withSize(17) ]
        let boldUnderlineAttributes: [NSAttributedString.Key : Any] = [
            NSAttributedString.Key.font: AppFonts.SourceSansProSemiBold.withSize(17),
            NSAttributedString.Key.underlineStyle: NSUnderlineStyle.single.rawValue
        ]

        let attributtedTermsString = NSMutableAttributedString(string: text, attributes: regularAttr)

        let range1 = (text as NSString).range(of: "Upgrade anytime")
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range1)

        let range2 = NSRange(location: "✨ Welcome to your premium trial! Enjoy 7 days of PUUR's ".count, length: "premium features.".count)
        attributtedTermsString.addAttributes(boldUnderlineAttributes, range: range2)

        messageLabel.attributedText = attributtedTermsString
        messageLabel.isUserInteractionEnabled = true
        messageLabel.addGestureRecognizer(UITapGestureRecognizer(target:self, action: #selector(tapLabesl(gesture:))))

    }

    @objc func tapLabesl(gesture: UITapGestureRecognizer) {

        let termsAndConditionsRange = NSRange(location: "✨ Welcome to your premium trial! Enjoy 7 days of PUUR's ".count, length: "premium features.".count)

        let privacyPolicyRange = NSRange(location: "✨ Welcome to your premium trial! Enjoy 7 days of PUUR's premium features. ".count, length: "Upgrade anytime".count)

        if gesture.didTapAttributedTextInLabel(label: messageLabel, inRange: termsAndConditionsRange) {
            let vc = SubscriptionController.instantiate(fromAppStoryboard: .Login)
            //vc.isCameFromPushVC = true
            vc.currentScreen = .GetStarted
            self.navigationController?.pushViewController(vc, animated: true)

        }

        if gesture.didTapAttributedTextInLabel(label: messageLabel, inRange: privacyPolicyRange) {
            let vc = SubscriptionController.instantiate(fromAppStoryboard: .Login)
            //vc.isCameFromPushVC = true
            self.navigationController?.pushViewController(vc, animated: true)

        }
    }
    
    func setupAttributedText(optionsText: String) -> NSAttributedString {

        let attributedString = NSMutableAttributedString(string: optionsText)

        let fontSize: CGFloat = 18
        let boldFont = AppFonts.SourceSansProSemiBold.withSize(fontSize)

        let boldWords = [
            "medical-grade"
        ]

        for word in boldWords {
            let range = (optionsText as NSString).range(of: word)
            if range.location != NSNotFound {
                attributedString.addAttribute(.font, value: boldFont, range: range)
                attributedString.addAttribute(.foregroundColor, value: UIColor.black, range: range)
            }
        }

        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.alignment = .left
        paragraphStyle.lineSpacing = 0

        attributedString.addAttribute(
            .paragraphStyle,
            value: paragraphStyle,
            range: NSRange(location: 0, length: attributedString.length)
        )

        return attributedString
    }
}
