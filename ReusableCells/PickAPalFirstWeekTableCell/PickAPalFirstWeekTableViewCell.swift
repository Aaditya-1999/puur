//
//  PickAPalFirstWeekTableViewCell.swift
//  Puur
//
//  Created by Aashima Anand on 17/12/20.
//

import UIKit


protocol PickAPalFirstWeekTableViewCellDelegate:class {
    func proceedToSlotBooking(slot:TimeSlotsModel,indexPath:IndexPath)
}
struct PickAPalFirstWeekTableViewCellViewModel {
    let pal: PUURPalModel
}
//PickAPalFirstWeekTableViewCell
class PickAPalFirstWeekTableViewCell: UITableViewCell {
    //MARK: IBOUTLETS
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var profileImgView: UIImageView!
    @IBOutlet weak var ericaStack: UIStackView!
    @IBOutlet weak var ericaImg: UIImageView!
    @IBOutlet weak var palLabel: UILabel!
    @IBOutlet weak var palImg: UIImageView!
    @IBOutlet weak var ratingLabel: UILabel!
    @IBOutlet weak var ratingImg: UIImageView!
    @IBOutlet weak var ericaLabel: UILabel!
    @IBOutlet weak var palStack: UIStackView!
    @IBOutlet weak var ratingStack: UIStackView!
    @IBOutlet weak var bookYourSlotNowLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var lockImageView: UIImageView!
    @IBOutlet weak var unlockBtn: UIButton!
   
    
    //MARK: PROPERTIES
    var isCellLocked = false
    var timeSlots:[TimeSlotsModel] = []
    var newTimeSlots:[PuurSlots] = []
    var indexPath:IndexPath!
    weak var delegate:PickAPalFirstWeekTableViewCellDelegate?
    var userID: String? = ""
    var unlockTap:(()->Void)?
    //MARK: LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
        setUpView()
        setupCollectionView()
    }
    
    func setupCollectionView(){
        collectionView.registerCell(with: TimeSlotCollectionViewCell.self)
        collectionView.delegate = self
        collectionView.dataSource = self
        collectionView.backgroundColor = AppColors.white
    }
    override func layoutSubviews() {
        super.layoutSubviews()
        containerView.layer.shadowColor = UIColor.black.cgColor
        containerView.layer.shadowOpacity = 0.2
        containerView.layer.shadowOffset = CGSize(width: 0, height: 1.5)
        containerView.layer.shadowRadius = 2.2
    }
    
    //MARK: PRIVATE FUNCTIONS
    private func setUpView() {
        setColors()
        setFonts()
        setImages()
    }
    
    private func setColors(){
        nameLabel.textColor = AppColors.rgb35_31_32
        palLabel.textColor = AppColors.rgb35_31_32
        ratingLabel.textColor = AppColors.rgb35_31_32
        ericaLabel.textColor = AppColors.rgb35_31_32
//        bookYourSlotNowLabel.textColor = AppColors.rgb35_31_32
        containerView.backgroundColor = AppColors.white
        self.contentView.backgroundColor = AppColors.appBasicBG

    }
    private func setFonts(){
        nameLabel.font = AppFonts.SourceSansProSemiBold.withSize(17)
        palLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        ratingLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        ericaLabel.font = AppFonts.SourceSansProRegular.withSize(15)
//        bookYourSlotNowLabel.font = AppFonts.PlayfairDisplay_Italic.withSize(17)
    }
    
    private func setImages() {
        ericaImg.image = AppImages.icSmallHeart
        palImg.image = AppImages.icPal
        ratingImg.image = AppImages.icStar
    }
    func configure(with pal: PUURPalModel){
        nameLabel.text = pal.firstName + " " + pal.lastName
        palLabel.text = "\(pal.yourPuurPals ?? 0)"
        userID = pal.id
        
        if  pal.averageRating?.count ?? 0 > 2 {
            ratingLabel.text = pal.averageRating?.substring(to: 3)
        }else{
            ratingLabel.text = pal.averageRating
        }
        
        
        //"\(pal.averageRating ?? 0)" //"4.95"
        self.timeSlots = pal.palSlots
        self.newTimeSlots = pal.timeSlots
        ericaLabel.text = "\(pal.eircaPoints ?? 0)"
//        bookYourSlotNowLabel.text = "         Book your slot now         "
        
        let fullName = "\(pal.firstName) \(pal.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        profileImgView.setImage_kf(imageString: pal.profilePicture, placeHolderImage: placeholderImage, loader: true)
        if !pal.palSlots.isEmpty{
            compareDateWithSubscription(startDate: pal.palSlots[0].startTime)
        }
        collectionView.reloadData()
    }
    
    func compareDateWithSubscription(startDate:String?){
        if AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: startDate){
            unlockCell()
        }else{
            lockCell()
        }
    }
    
    private func unlockCell() {
        isCellLocked = false
        lockImageView.isHidden = true
        unlockBtn.isEnabled = false
    }
    
    private func lockCell() {
        isCellLocked = true
        lockImageView.isHidden = false
        unlockBtn.isEnabled = true
    }
    
    func dataForItem(slot: TimeSlotsModel) -> String {
        guard let dateTime = slot.startTime.toLocal(format: .hhmmazzz) else {
            return ""
        }
        return dateTime.toString(dateFormat: DateFormat.hmmazzz.rawValue)
    }
    
    func dataForPalItem(slot: PuurSlots) -> String {
        guard let dateTime = slot.startTime.toLocal(format: .hhmmazzz) else {
            return ""
        }
        return dateTime.toString(dateFormat: DateFormat.hmmazzz.rawValue)
    }
    //MARK: IBACTIONS
}
//MARK: EXTENSIONS

extension PickAPalFirstWeekTableViewCell:UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return timeSlots.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(with: TimeSlotCollectionViewCell.self, for: indexPath)
        cell.configure(time: dataForItem(slot: timeSlots[indexPath.item]))
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {    
        return CGSize(width: 65, height: collectionView.bounds.height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 9
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if isCellLocked{
            FlowManager.pushSubscriptionController()
        }else{
            ProfileSettingVM.shared.otherUSerID = userID ?? ""
            delegate?.proceedToSlotBooking(slot: timeSlots[indexPath.item],indexPath: self.indexPath)
        }
    }
    
}
//MARK:- IBACTION
//==============
extension PickAPalFirstWeekTableViewCell{
    @IBAction func unlockBtnTap(_ sender: UIButton) {
        guard let unlockTap = unlockTap else { return  }
        unlockTap()
    }
}
