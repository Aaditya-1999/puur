//
//  SlotCell.swift
//  PUUR
//
//  Created by Admin on 17/03/21.
//

import UIKit

protocol SlotCellProtocol:AnyObject {
    func refreshCellHeight()
    func slotBook(slot: TimeSlotsModel)
}

class SlotCell: UITableViewCell {
    
    @IBOutlet weak var holderview:UIView!
    @IBOutlet weak var changeDateBtn: UIButton!
    @IBOutlet weak var slotCollectionView: UICollectionView!
    @IBOutlet weak var collectionHeight: NSLayoutConstraint!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var lockImageView: UIImageView!
    @IBOutlet weak var changeDateView: UIStackView!
    @IBOutlet weak var pickLabel: UILabel!
    weak var delegate:SlotCellProtocol?
    
    var isLocked = false
    var showChangeDate = true{
        didSet{
            changeDateView.isHidden = !showChangeDate
        }
    }
    var allAvailableSlots:[TimeSlotsModel] = []{
        didSet{
            slotCollectionView.reloadData()
            manageNoContent()
        }
    }
    var userIsAI = false
    
    var date: Date = Date(){
        didSet{
            compareDateWithSubscription(startDate: date)
        }
    }
    var collapseView = true{
        didSet{
            changeHeight()
        }
    }
    var didTap: (()->())?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        slotCollectionView.registerCell(with: TimeSlotCollectionViewCell.self)
        slotCollectionView.delegate = self
        slotCollectionView.dataSource = self
        slotCollectionView.isScrollEnabled = false
        dateLabel.font = AppFonts.SourceSansProSemiBold.withSize(17)
        pickLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        changeDateBtn.titleLabel?.font = AppFonts.SourceSansProRegular.withSize(15)
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
   //     holderview.drawShadow(ofColor: .blue, radius: 3, offset: CGSize(width: 0, height: 3), opacity: 0.12, cornerRadius: nil)
//        holderview.drawShadow(radius: 3, offset: CGSize(width: 0, height: 3), opacity: 0.12, cornerRadius: nil)

    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    @IBAction func changeDateButton(_ sender: UIButton) {
        self.didTap?()
    }

    func parseDateToString(startTime:Date) -> String{
        return startTime.toLocalString(dateFormat:  DateFormat.hmmazzz.rawValue)
    }
    
    func manageNoContent(){
        if allAvailableSlots.isEmpty{
            slotCollectionView.showNoContent(message: "No slots found for this date")
        }else{
            slotCollectionView.removeNoContent()
        }
    }
    
    func compareDateWithSubscription(startDate:Date?){
        if AppDateFormatter.instance.isDateUnderSubscriptionPeriod(date: startDate){
            unlockCell()
        }else{
            lockCell()
        }
    }
    
    private func unlockCell() {
        lockImageView.isHidden = true
        isLocked = false
    }
    
    private func lockCell() {
        lockImageView.isHidden = false
        isLocked = true
    }
}

// MARK: UICollectionViewDelegate, datasource
extension SlotCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return ((allAvailableSlots.count > 8) && collapseView) ? 8 : allAvailableSlots.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueCell(with: TimeSlotCollectionViewCell.self, for: indexPath)
        if collapseView && (allAvailableSlots.count > 8) && indexPath.item == 7{
            cell.makeCellSeeMore()
        }else{
            cell.configure(time: parseDateToString(startTime: allAvailableSlots[indexPath.item].startTime1 ?? Date()))
        }
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let width = (collectionView.width - 27) / 4
        let height = width * 0.45
        return CGSize(width: width, height: height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 12
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 9
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collapseView && (allAvailableSlots.count > 8) && indexPath.item == 7{
            collapseView = false
            UIView.animate(withDuration: 0.0) {
                collectionView.reloadData()
            } completion: { (completed) in
                let totalRows = (self.allAvailableSlots.count/4) + 3
                let heightOfSingleSlot = (((collectionView.width - 27) / 4) * 0.55)
               // var minus:CGFloat = 70
                if totalRows > 2{
//                    minus = totalRows == 23 ? 40 : 50
                    self.collectionHeight.constant = (CGFloat(totalRows) * heightOfSingleSlot) //- minus
                }else{
                    self.collectionHeight.constant = (CGFloat(totalRows) * heightOfSingleSlot)
                }
                self.delegate?.refreshCellHeight()
                
            }
        }else{
            //Proceed to slot booking
            if !isLocked{
                let slot = allAvailableSlots[indexPath.item]
                self.delegate?.slotBook(slot: slot)
            }else{
                FlowManager.pushSubscriptionController()
            }            
        }
    }
    
    
    func changeHeight(){
        let totalRows = collapseView ? 2 : (self.allAvailableSlots.count/4) + 3
        let heightOfSingleSlot = (((slotCollectionView.width - 27) / 4) * 0.55)
 //       var minus:CGFloat = 70
        if totalRows > 2{
//            minus = totalRows == 23 ? 40 : 50
            self.collectionHeight.constant = (CGFloat(totalRows) * heightOfSingleSlot) //- minus
        }else{
            self.collectionHeight.constant = (CGFloat(totalRows) * heightOfSingleSlot)
        }
        self.delegate?.refreshCellHeight()
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 1) {
            self.manageNoContent()
        }
        
    }
}
