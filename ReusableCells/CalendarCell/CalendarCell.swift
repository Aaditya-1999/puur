//
//  CalendarCell.swift
//  Puur
//
//  Created by Admin on 08/12/20.
//

import UIKit
import FloatRatingView

class CalendarCell: UITableViewCell {
    
    @IBOutlet weak var stateMarkerView: UIView!
    @IBOutlet weak var strippyLinesImageView: UIImageView!
    @IBOutlet weak var profileImage: UIImageView!
    @IBOutlet weak var timeLabel: UILabel!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var callingView: UIStackView!
    @IBOutlet weak var invitationView: UIStackView!
    @IBOutlet weak var ratingView: UIStackView!
    @IBOutlet weak var ratingBtn: UIButton!
    @IBOutlet weak var acceptButton: UIButton!
    @IBOutlet weak var editButton: UIButton!
    @IBOutlet weak var declineButton: UIButton!
    @IBOutlet weak var ratingBtnView: UIView!
    @IBOutlet weak var msgBtn: UIButton!
    @IBOutlet weak var callBtn: UIButton!
    @IBOutlet weak var editBtn: UIButton!
    @IBOutlet weak var crossBtn: UIButton!
    @IBOutlet weak var ratigCountView: FloatRatingView!
    
    @IBOutlet weak var invitationAcceptBtn: UIButton!
    
    @IBOutlet weak var invitationRejectBtn: UIButton!
    @IBOutlet weak var invitationEditBtn: UIButton!
    @IBOutlet weak var profileBtn: UIButton!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var invitationMsgBtn: UIButton!
    @IBOutlet weak var editWidth: NSLayoutConstraint!
    @IBOutlet weak var rateBtnWidth: NSLayoutConstraint!
    @IBOutlet weak var invitationmsgwidth: NSLayoutConstraint!
    @IBOutlet weak var msgWidthConstant: NSLayoutConstraint!
    
    var timeCount:Int = 0
    var timer: Timer?
    var repeatTimer: Timer?
    var didTapOnButton: ((UIButton)->())?
    
    fileprivate lazy var dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = "hh:mm a"
        return formatter
    }()
    
    fileprivate lazy var dateFormatter2: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.dateFormat = DateFormat.eeeeMMMd.rawValue
        return formatter
    }()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        stateMarkerView.backgroundColor =  #colorLiteral(red: 0.2588235294, green: 0.5137254902, blue: 1, alpha: 1)
        //AppColors.calendarCellColor
        callBtn.isEnabled = false
        profileImage.cornerRadius = profileImage.height / 2
        ratingBtn.cornerRadius = ratingBtn.height / 2
//        ratingLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
        msgWidthConstant.constant = 30

    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        repeatTimer?.invalidate()
        timer?.invalidate()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    @IBAction func acceptEditButtonAction(_ sender: UIButton) {
        let buttonArray = [acceptButton,editButton,declineButton]
        buttonArray.forEach{
            $0?.isSelected = false
        }
        sender.isSelected = true
    }
    
    @IBAction func buttonTap(_ sender: UIButton) {
        didTapOnButton?(sender)
    }
    
    
    
    func startDateFromatter(startDate:Date,firstDate:Date) -> String{
        
        printDebug("format")
        let timezone = TimeZone.current
        let calendar = NSCalendar.autoupdatingCurrent
        var date = Date()
        if timezone.isDaylightSavingTime(for: firstDate) &&  !timezone.isDaylightSavingTime(for: startDate) {
            date = calendar.date(byAdding:.hour, value: -1, to: startDate) ?? Date()
        } else if timezone.isDaylightSavingTime(for: startDate) && !timezone.isDaylightSavingTime(for: firstDate){
            date = calendar.date(byAdding:.hour, value: +1, to: startDate) ?? Date()
        }else{
            date = calendar.date(byAdding:.hour, value: 0, to: startDate) ?? Date()
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        formatter.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        let myString = formatter.string(from: date)
        let yourDate = formatter.date(from: myString)
        formatter.dateFormat = "hh:mm a"
        let myStringDate = formatter.string(from: yourDate!)
        return myStringDate
    }
    
    func endDateFromatter(endDate:Date,firstDate:Date) -> String{
        let timezone = TimeZone.current
        let calendar = NSCalendar.autoupdatingCurrent
        var date = Date()
        if timezone.isDaylightSavingTime(for: firstDate) &&  !timezone.isDaylightSavingTime(for: endDate) {
            date = calendar.date(byAdding:.hour, value: -1, to: endDate) ?? Date()
        } else if timezone.isDaylightSavingTime(for: endDate) && !timezone.isDaylightSavingTime(for: firstDate){
            date = calendar.date(byAdding:.hour, value: +1, to: endDate) ?? Date()
        }else{
            date = calendar.date(byAdding:.hour, value: 0, to: endDate) ?? Date()
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        formatter.timeZone = AppDateFormatter.instance.customCurrentTimeZone
        let myString = formatter.string(from: date)
        let yourDate = formatter.date(from: myString)
        formatter.dateFormat = "hh:mm a"
        let myStringDate = formatter.string(from: yourDate!)
        return myStringDate
    }
    
    
    
    func setupBlackColors(button1: UIButton, button2: UIButton, button3: UIButton) {
        button1.backgroundColor = AppColors.rgb35_31_32
        button1.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
        button1.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(13)
        button1.cornerRadius = button1.height / 2
        
        button2.backgroundColor = AppColors.rgb35_31_32
        button2.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
        button2.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(13)
        button2.cornerRadius = button1.height / 2
        
        button3.backgroundColor = AppColors.rgb35_31_32
        button3.setTitleColor(AppColors.whiteLoaderBkgroundColor, for: .normal)
        button3.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(13)
        button3.cornerRadius = button1.height / 2
    }
    
    func setupRedColors(button1: UIButton, button2: UIButton, button3: UIButton) {
        button1.contentHorizontalAlignment = .left
        button1.backgroundColor = AppColors.clear
        button1.setTitleColor(AppColors.coralPink, for: .normal)
        button1.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(13)
        button1.cornerRadius = button1.height / 2
        
        button2.contentHorizontalAlignment = .left
        button2.backgroundColor = AppColors.clear
        button2.setTitleColor(AppColors.coralPink, for: .normal)
        button2.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(13)
        button2.cornerRadius = button1.height / 2
        
        button3.contentHorizontalAlignment = .left
        button3.backgroundColor = AppColors.clear
        button3.setTitleColor(AppColors.coralPink, for: .normal)
        button3.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(13)
        button3.cornerRadius = button1.height / 2
    }
    
    func configureData(listArray: [PUURModel], indexPath: IndexPath){
        let imgStr = UserModel.main.uid == listArray[indexPath.row].from ? listArray[indexPath.row].palProfilePicture : listArray[indexPath.row].userProfilePicture
        
        let name = UserModel.main.uid == listArray[indexPath.row].from ? listArray[indexPath.row].palName : listArray[indexPath.row].userName
        
        let placeholderImage = UIImage.getCharImage(with: name.capitalized)
        
        profileImage.setImage_kf(imageString: imgStr, placeHolderImage: placeholderImage)
        
        let attributeString: NSMutableAttributedString =  NSMutableAttributedString(string: name)
        attributeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: listArray[indexPath.row].status == .conflict ? 1 : 0, range: NSMakeRange(0, attributeString.length))
        nameLabel.attributedText = attributeString
       
        nameLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        timeLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        ratingLabel.font = AppFonts.SourceSansProRegular.withSize(16)
        ratingBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(16)

        
        let timeString = dateFormatter2.string(from: listArray[indexPath.row].startTime1 ?? Date()) + " . " + dateFormatter.string(from: listArray[indexPath.row].startTime1 ?? Date()) + " - " + dateFormatter.string(from: listArray[indexPath.row].endTime1 ?? Date())
        
        let attributeTimeString: NSMutableAttributedString =  NSMutableAttributedString(string: timeString)
        attributeTimeString.addAttribute(NSAttributedString.Key.strikethroughStyle, value: listArray[indexPath.row].status == .conflict ? 1 : 0, range: NSMakeRange(0, attributeTimeString.length))
        
        timeLabel.attributedText = attributeTimeString
        strippyLinesImageView.isHidden = true
        stateMarkerView.isHidden = true
        
        switch listArray[indexPath.row].status{
        case .accepted:
            callingView.isHidden = false
            invitationView.isHidden = true
            ratingView.isHidden = true
            ratingBtnView.isHidden = true
            rateBtnWidth.constant = 0
            //  repeatTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
            self.enableCallBtn(startTime: listArray[indexPath.row].startTime ?? Date())
            //   }
            if listArray[indexPath.row].isAsapPuur {
                editBtn.setImage(nil, for: .normal)
                crossBtn.setImage(UIImage(named:"icCross2"),for:.normal)
                editBtn.isEnabled = false
                crossBtn.isEnabled = true
                editBtn.isHidden = true
                msgBtn.isHidden = false
            }else if listArray[indexPath.row].isPuurISession {
                msgBtn.isHidden = true
                msgWidthConstant.constant = 0
                editBtn.isHidden = false
                editBtn.setImage(UIImage(named:"icEdit"),for:.normal)
            }else{
                editBtn.setImage(UIImage(named:"icEdit"),for:.normal)
                crossBtn.setImage(UIImage(named:"icCross2"),for:.normal)
                editBtn.isEnabled = true
                crossBtn.isEnabled = true
                editBtn.isHidden = false
                msgBtn.isHidden = false
            }
            break
            
        case .invited:
            callingView.isHidden = true
            invitationView.isHidden = false
            ratingView.isHidden = true
            ratingBtnView.isHidden = true
            rateBtnWidth.constant = 0
            strippyLinesImageView.isHidden = false
            stateMarkerView.isHidden = false
            invitationAcceptBtn.isHidden = UserModel.main.uid == listArray[indexPath.row].from ? true : false
            
        case .completed:
            var isdeleted = false
            if let ratingArray = listArray[indexPath.row].ratingDetails.filter({$0.from == UserModel.main.uid}).first{
                isdeleted = ratingArray.isDeleted
            }
            
            if listArray[indexPath.row].completedBy == "Auto" || isdeleted {
                ratigCountView.isHidden = true
                callingView.isHidden = true
                invitationView.isHidden = true
                ratingLabel.textColor = AppColors.rgb35_31_32
                ratingLabel.text = "Rating unavailable"
                ratingView.isHidden = false
                ratingBtnView.isHidden = true
                rateBtnWidth.constant = 0
                msgBtn.isHidden = false
            }else if listArray[indexPath.row].isPuurISession{
                ratigCountView.isHidden = true
                callingView.isHidden = true
                invitationView.isHidden = true
                ratingLabel.textColor = AppColors.rgb35_31_32
                ratingLabel.text = "Completed"
                ratingView.isHidden = false
                ratingBtnView.isHidden = true
                rateBtnWidth.constant = 0
                msgBtn.isHidden = true
            }else{
                ratigCountView.isHidden = false
                callingView.isHidden = true
                invitationView.isHidden = true
                ratingLabel.textColor = AppColors.rgb35_31_32
                ratingLabel.text = "Your rating"
                let ratingArray = listArray[indexPath.row].ratingDetails.filter({$0.from == UserModel.main.uid}).first
                if ratingArray == nil {
                    ratingView.isHidden = true
                    ratingBtnView.isHidden = false
                    rateBtnWidth.constant = 97
                    ratingBtn.isEnabled = true
                    setupRateView(count: 0)
                }
                else {
                    ratingBtnView.isHidden = true
                    rateBtnWidth.constant = 0
                    ratingView.isHidden = false
                    ratigCountView.isHidden = false
                    setupRateView(count: ratingArray?.rating.count ?? 0)
                }
            }
        case .initiated:
            callingView.isHidden = false
            invitationView.isHidden = true
            ratingView.isHidden = true
            ratingBtnView.isHidden = true
            rateBtnWidth.constant = 0
            //  repeatTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { timer in
            self.enableCallBtn(startTime: listArray[indexPath.row].startTime ?? Date())
            //  }
            if listArray[indexPath.row].isAsapPuur {
                editBtn.setImage(nil, for: .normal)
                //crossBtn.setImage(nil, for: .normal)
                crossBtn.setImage(UIImage(named:"icCross2"),for:.normal)
                editBtn.isEnabled = false
                crossBtn.isEnabled = true
                editBtn.isHidden = true
            }else if listArray[indexPath.row].isPuurISession {
                msgBtn.isHidden = true
                msgWidthConstant.constant = 0
                editBtn.isHidden = false
                editBtn.setImage(UIImage(named:"icEdit"),for:.normal)
            }else{
                editBtn.setImage(UIImage(named:"icEdit"),for:.normal)
                crossBtn.setImage(UIImage(named:"icCross2"),for:.normal)
                editBtn.isEnabled = true
                crossBtn.isEnabled = true
                editBtn.isHidden = false
            }
            break
            
        case .expired:
            ratigCountView.isHidden = true
            callingView.isHidden = true
            invitationView.isHidden = true
            ratingLabel.textColor = AppColors.purplebrown
            ratingView.isHidden = false
            ratingBtnView.isHidden = true
            rateBtnWidth.constant = 0
            ratingLabel.text = "Expired"
            
            break
            
        case .declined:
            ratigCountView.isHidden = true
            callingView.isHidden = true
            invitationView.isHidden = true
            ratingLabel.textColor = AppColors.purplebrown
            ratingView.isHidden = false
            ratingBtnView.isHidden = true
            rateBtnWidth.constant = 0
            ratingLabel.text = "Declined"
            break
            
            
        case .palDidNotShowUp :
            callingView.isHidden = true
            invitationView.isHidden = true
            ratingView.isHidden = true//false
            setupRateView(count: 0)
            ratingBtnView.isHidden = true
            rateBtnWidth.constant = 0
            
        case .conflict:
            callingView.isHidden = true
            invitationView.isHidden = true
            ratingView.isHidden = false
            ratingBtnView.isHidden = true
            rateBtnWidth.constant = 0
            ratigCountView.isHidden = true
            ratingLabel.textColor = AppColors.coralPink
            strippyLinesImageView.isHidden = false
            stateMarkerView.isHidden = false
            ratingLabel.text = "Conflict: please choose another time"
            break
            
        default:
            break
        }
        
    }
    
    
    @objc func runTimeCode() {
        timeCount -= 1
        if timeCount == 0 {
            timer?.invalidate()
            repeatTimer?.invalidate()
            timer = nil
            callBtn.isEnabled = false
        }
    }
    
    func setupRateView(count : Int) {
        ratigCountView.editable = false
        ratigCountView.emptyImage = #imageLiteral(resourceName: "icInactiveStar")
        ratigCountView.fullImage = #imageLiteral(resourceName: "icRating")
        ratigCountView.rating = Double(count)
    }
    
    private func enableCallBtn(startTime: Date) {
        let timeDiff = Date().minutesFrom(startTime)
        let minDiff = Date().minutesFrom(startTime)
        if timeDiff >= 0{
            let maxDate = startTime.plus(hours: 8)
            if Date() > maxDate {
                callBtn.isEnabled = false
                self.repeatTimer?.invalidate()
            }else if minDiff >= 0{
                callBtn.isEnabled = true
            }
        }else{
            callBtn.isEnabled = false
            editBtn.isEnabled = true
            editBtn.isHidden = false
            crossBtn.isEnabled = true
        }
    }
    
}
