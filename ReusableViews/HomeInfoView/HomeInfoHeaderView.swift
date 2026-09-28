//
//  HomeInfoHeaderView.swift
//  Puur
//
//  Created by Deepak on 11/02/21.
//

import UIKit
import KDCircularProgress

enum HomeInfoHeaderViewState {
    
    case masterClassNotCompleted
    case setUpPreferencesLater
    case acceptSeniorPalLater
    case remainingPuurCounter
    
    var getTitle: String {
        get {
            switch self {
            case .masterClassNotCompleted:
                return LocalizedString.masterClassNotCompletedTitle.localized
            case .setUpPreferencesLater:
                return LocalizedString.setUpPreferencesLaterTitle.localized
            case .acceptSeniorPalLater:
                return LocalizedString.acceptSeniorPalLaterTitle.localized
            case .remainingPuurCounter:
                return LocalizedString.remainingCommunityCounter.localized
            }
        }
    }
    
    var getBody: String {
        get {
            switch self {
            case .masterClassNotCompleted:
                return LocalizedString.masterClassNotCompletedBody.localized
            case .setUpPreferencesLater:
                return LocalizedString.setUpPreferencesLaterBody.localized
            case .acceptSeniorPalLater:
                return LocalizedString.acceptSeniorPalLaterBody.localized
            case .remainingPuurCounter:
                return LocalizedString.remainingCommunityCounterBody.localized
            }
        }
    }
    
}


class HomeInfoHeaderView: UITableViewHeaderFooterView {
    
    //MARK:- IBOutlets =================================================
    @IBOutlet private weak var outerLeftView: UIView!
    @IBOutlet private weak var outerRightView: UIView!
    @IBOutlet private weak var imageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var descriptionLabel: UILabel!
    @IBOutlet private weak var counterLabel: UILabel!
    @IBOutlet private weak var rightArrowImage: UIImageView!

    var headerTapHandler: (() -> Void)?
    let progress = KDCircularProgress(frame: CGRect(x: 0, y: 0, width: 60, height: 60))

    
    // Use this to manage headerView states
    var headerState: HomeInfoHeaderViewState = .masterClassNotCompleted {
        didSet {
            titleLabel.text = headerState.getTitle.uppercased()
            outerLeftView.isHidden = headerState == .remainingPuurCounter ? false : true
            if headerState == .remainingPuurCounter {
                showProgressCircle()
            }
            setDEscriptionText()
        }
    }
    
    override func awakeFromNib() {
        super.awakeFromNib()
        titleLabel.font = AppFonts.SourceSansProRegular.withSize(12)
        counterLabel.font = AppFonts.SourceSansProRegular.withSize(23)
        progress.center = CGPoint(x: outerLeftView.center.x + 5, y: outerLeftView.center.y - outerLeftView.height / 8)
//        rightArrowImage.isHidden = 6 - (6 - UserModel.main.remainToCompletePuurCounter + UserModel.main.totalBookedPuurCounter) <= 0
        rightArrowImage.isHidden = 3 - (3 - UserModel.main.remainToCompletePuurCounter + UserModel.main.totalBookedPuurCounter) <= 0
        setDEscriptionText()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
//        rightArrowImage.isHidden = 6 - (6 - UserModel.main.remainToCompletePuurCounter + UserModel.main.totalBookedPuurCounter) <= 0
        rightArrowImage.isHidden = 3 - (3 - UserModel.main.remainToCompletePuurCounter + UserModel.main.totalBookedPuurCounter) <= 0
        setDEscriptionText()
    }
    
    func setDEscriptionText() {
//        descriptionLabel.text = headerState == .remainingPuurCounter ? 3 - (3 - UserModel.main.remainToCompletePuurCounter + UserModel.main.totalBookedPuurCounter) <= 0 ? "Only \(UserModel.main.remainToCompletePuurCounter) PUUR away from community access" : "Do \(UserModel.main.remainToCompletePuurCounter) more PUUR i to unlock community access" : headerState.getBody
        
        let message: String

        if headerState == .remainingPuurCounter {
            let remain = UserModel.main.remainToCompletePuurCounter
            let total = UserModel.main.totalBookedPuurCounter
            let shouldShowOnlyText = (3 - (3 - remain + total)) <= 0

            if shouldShowOnlyText {
                message = "Only \(remain) PUUR away from community access"
                descriptionLabel.text = message
            } else {
                // Build attributed string with "i" in green
                let baseText = "Do \(remain) more PUUR i to unlock community access"
                let attributedText = NSMutableAttributedString(string: baseText)

                if let iRange = baseText.range(of: "i") {
                    let nsRange = NSRange(iRange, in: baseText)
                    attributedText.addAttribute(.foregroundColor, value: AppColors.puuriColor, range: nsRange)
                }

                descriptionLabel.attributedText = attributedText
            }
        } else {
            descriptionLabel.text = headerState.getBody
        }

        
        
        
        
    }
    
    func showProgressCircle() {
        progress.startAngle = 270
        progress.progressThickness = 0.25
        progress.trackThickness = 0.05
        progress.clockwise = true
        progress.roundedCorners = false
        progress.glowAmount = 0
        progress.trackColor = AppColors.appBasicBG
        progress.set(colors: AppColors.appBasicBG)
//        progress.angle = Double(60 * (6 - UserModel.main.remainToCompletePuurCounter))
//        counterLabel.text = "\(6 - UserModel.main.remainToCompletePuurCounter)"
        progress.angle = Double(120 * (3 - UserModel.main.remainToCompletePuurCounter))
        counterLabel.text = "\(3 - UserModel.main.remainToCompletePuurCounter)"
        outerLeftView.addSubview(progress)
    }
    
    @IBAction func headerViewAction(_ sender: UIButton) {
        if 3 - (3 - (UserModel.main.remainToCompletePuurCounter + UserModel.main.totalBookedPuurCounter)) > 0 {
            guard let headerTapHandler else {
                printDebug("oop")
                return
            }
            headerTapHandler()
        }else{
            printDebug("NoNo")
            
        }
    }
    
    
}
