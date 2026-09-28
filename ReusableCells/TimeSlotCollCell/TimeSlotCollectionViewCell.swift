//
//  TimeSlotCollectionViewCell.swift
//  Puur
//
//  Created by Aashima Anand on 18/12/20.
//

import UIKit


    //TimeSlotCollectionViewCell
class TimeSlotCollectionViewCell: UICollectionViewCell {
        //MARK: IBOUTLETS
    
    @IBOutlet weak var timeLabel: UILabel!
    
        //MARK: PROPERTIES
        //MARK: LIFE CYCLE
    override func awakeFromNib() {
        super.awakeFromNib()
//        timeLabel.backgroundColor = AppColors.rgb35_31_32
//        timeLabel.textColor = AppColors.pureWhite
        timeLabel.font = AppFonts.SourceSansProRegular.withSize(14)
    }
        //MARK: PRIVATE FUNCTIONS
    
    func parseDateToString(startTime:Date) -> String{
        return startTime.toLocalString(dateFormat:  DateFormat.hmmazzz.rawValue)
    }
   
    func configure(time: String) {
        timeLabel.backgroundColor = AppColors.rgb35_31_32
        timeLabel.textColor = AppColors.pureWhite
        timeLabel.font = AppFonts.SourceSansProRegular.withSize(14)
        self.contentView.layer.borderWidth = 0
        self.contentView.layer.borderColor = UIColor.black.cgColor
        self.backgroundColor = .black
        self.contentView.backgroundColor = .black
        timeLabel.text = time
    }
    
    func makeCellSeeMore(){
        timeLabel.textColor = .black
        timeLabel.backgroundColor = .white
        self.contentView.layer.borderWidth = 1
        self.contentView.layer.borderColor = UIColor.black.cgColor
        self.backgroundColor = .white
        self.contentView.backgroundColor = .white
        timeLabel.text = "See more"
    }
        //MARK: IBACTIONS
    }
//MARK: EXTENSIONS

    
