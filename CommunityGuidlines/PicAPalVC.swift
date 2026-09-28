//
//  PicAPalVC.swift
//  Puur
//
//  Created by Admin on 21/11/20.
//

import UIKit

class PicAPalVC: BaseVC {
    
    //MARK:- Outlets
    //===============
    @IBOutlet weak var palCollectionView: UICollectionView!
    @IBOutlet weak var connectCollectionView: UICollectionView!
    @IBOutlet weak var outerView: UIView!
    @IBOutlet weak var palCollectionViewHeight: NSLayoutConstraint!
    @IBOutlet weak var yourPuurPalLabel: UILabel!
    @IBOutlet weak var moreToConnectPalLabel: UILabel!
    @IBOutlet weak var sepratorView: UIImageView!
    @IBOutlet weak var noPalsLabel: UILabel!
    @IBOutlet weak var pickApalLabel: UILabel!
    
    var puurPalData : PuurPalDetailModel = PuurPalDetailModel()
    var viewModel = UserProfileViewModel()
    var repeatValue : Repeat = .na
    var finalTime : Date = Date()
    var selectedShift:DayState = .Flexible
    var view1Model = PuurTimeViewModel()
    
    //MARK:- View Life Cycle Method
    //==============================
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        printDebug("...... \(finalTime)")
    }
    
    //MARK:- IBActions
    //==================
    @IBAction func backTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: false)
    }
    
}

//MARK:- Private Functions
//=========================
extension PicAPalVC {
    private func initialSetup() {
        registerCells()
        setupCollectionView()
        outerView.cornerRadius = 13
        yourPuurPalLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        moreToConnectPalLabel.font = AppFonts.SourceSansProRegular.withSize(15)
        pickApalLabel.font = AppFonts.PlayfairDisplay_Bold.withSize(30)
    }
    
    private func registerCells() {
        palCollectionView.registerCell(with: PickAPalCell.self)
        connectCollectionView.registerCell(with: PickAPalCell.self)
    }
    
    private func setupCollectionView() {
        palCollectionView.delegate = self
        palCollectionView.dataSource = self
        connectCollectionView.delegate = self
        connectCollectionView.dataSource = self
    }
}

//MARK:- Extension For Collection view methods
extension PicAPalVC : UICollectionViewDelegate, UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        printDebug(puurPalData.pals.count)
        printDebug(puurPalData.yourPuurPals.count)
        if (puurPalData.pals.count == 0 && puurPalData.yourPuurPals.count == 0) {
            noPalsLabel.isHidden = false
            moreToConnectPalLabel.isHidden = true
            palCollectionViewHeight.constant = 0
            yourPuurPalLabel.isHidden = true
            sepratorView.isHidden = true
        }
        else {
            noPalsLabel.isHidden = true
            yourPuurPalLabel.text = puurPalData.yourPuurPals.count == 0 ? "Available Pals to Connect" : "Your PUUR Pals"
            moreToConnectPalLabel.isHidden = puurPalData.yourPuurPals.count == 0
            palCollectionViewHeight.constant = puurPalData.yourPuurPals.count == 0 ? 0 : 250
            sepratorView.isHidden = puurPalData.yourPuurPals.count == 0
        }
        return collectionView == connectCollectionView ? puurPalData.pals.count : puurPalData.yourPuurPals.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let pickAPalCell = collectionView.dequeueCell(with: PickAPalCell.self, for: indexPath)
        pickAPalCell.drawShadow(ofColor: AppColors.rgb177_180_194_opacity_3, radius: 5, offset: .zero, opacity: 0.3, cornerRadius: 1)
        collectionView == connectCollectionView ? pickAPalCell.configureData(data: puurPalData.pals[indexPath.row], date: self.finalTime) : pickAPalCell.configureData(data: puurPalData.yourPuurPals[indexPath.row], date: self.finalTime)
        if (collectionView == connectCollectionView){
            pickAPalCell.didProfileTap = {[weak self] in
                guard let self = self else{return}
                let startTime = self.finalTime.timeIntervalSince1970 * 1000
                let date = Calendar.current.date(byAdding: .minute, value: 15, to: self.finalTime)
                let endTime = (date?.timeIntervalSince1970 ?? 0) * 1000
                let params : JSONDictionary = [ApiKey.selectedTimeSlot : [ApiKey.startTime : startTime, ApiKey.endTime : endTime] , ApiKey.palId : self.puurPalData.pals[indexPath.row].id, ApiKey.repeatPuur : self.repeatValue.rawValue]
                ProfileSettingVM.shared.setDataForPUURBooking(dict: params)
                let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
                vc.userId = self.puurPalData.pals[indexPath.row].id
                vc.viewModel.slotsShift = self.selectedShift
                vc.viewModel.date = self.finalTime
                vc.viewModel.showChangeDate = true
                vc.viewModel.viewType = .CompleteProfile//.OnlySlots
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
            pickAPalCell.didTap = {[weak self] in
                let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
                self?.navigationController?.pushViewController(subscriptionVC, animated: true)

            }
        }else{
            pickAPalCell.didProfileTap = {[weak self] in
                guard let self = self else{return}
                let startTime = self.finalTime.timeIntervalSince1970 * 1000
                let date = Calendar.current.date(byAdding: .minute, value: 15, to: self.finalTime)
                let endTime = (date?.timeIntervalSince1970 ?? 0) * 1000
                let params : JSONDictionary = [ApiKey.selectedTimeSlot : [ApiKey.startTime : startTime, ApiKey.endTime : endTime] , ApiKey.palId : self.puurPalData.yourPuurPals[indexPath.row].id, ApiKey.repeatPuur : self.repeatValue.rawValue]
                ProfileSettingVM.shared.setDataForPUURBooking(dict: params)
                let vc = UserProfileVC.instantiate(fromAppStoryboard: .Share)
                vc.viewModel.viewType = .CompleteProfile//.OnlySlots
                vc.viewModel.slotsShift = self.selectedShift
                vc.viewModel.date = self.finalTime
                vc.viewModel.showChangeDate = true
                vc.userId = self.puurPalData.yourPuurPals[indexPath.row].id
                self.navigationController?.pushViewController(vc, animated: true)
            }
            
            pickAPalCell.didTap = {[weak self] in
                let subscriptionVC = SubscriptionController.instantiate(fromAppStoryboard: .Login)
                self?.navigationController?.pushViewController(subscriptionVC, animated: true)

            }
        }
        return pickAPalCell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 145 , height: 210)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 33, bottom: 0, right: 33)
    }
    
}
