//
//  LanguageOptionsPopOverView.swift
//  ABP Live
//
//  Created by aditya ahuja on 01/06/20.
//  Copyright © 2020 Admin. All rights reserved.
//

import Foundation
import UIKit

class LanguageOptionsPopOverView: UIView {

    // MARK: Variables
        
    private var options: [String] = [] {
        didSet {
            mainTableView.reloadData()
        }
    }
    var rowHeight: CGFloat = 35 {
        didSet {
            mainTableView.reloadData()
        }
    }
    
    var showSeparators = true
    var showImages = true
    var optionArray = ["No interruptions", "No sound gesture","No ’’venting”"]
//    var textType: TextType = .attributedForLanguage
    
    var rowSelect: ((Int, String) -> ())?
    var onDismiss: (() -> ())?
    var isOpen: Bool = false
    private var tapGesture: UITapGestureRecognizer?
    
    // MARK: IBOutlets
    @IBOutlet weak var contentView: UIView!
    @IBOutlet weak var mainTableView: UITableView! {
        didSet {
            mainTableView.delegate = self
            mainTableView.dataSource = self
            mainTableView.registerCell(with: OptionsTableCell.self)
            mainTableView.contentInset = UIEdgeInsets(top: 20, left: 5, bottom: 18, right: 5)
        }
    }
    
    // MARK: View Life Cycle
    override init(frame: CGRect)
    {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder aDecoder: NSCoder) {
        super.init(coder: aDecoder)
        commonInit()
    }
    
    
    private func commonInit()
    {
//        Bundle.main.loadCustomNib(self)
        Bundle.main.loadNibNamed("LanguageOptionsPopOverView", owner: self)
        contentView.frame = self.bounds
        addSubview(contentView!)
        setupViews()
    }
    
    // MARK: Functions
    private func setupViews() {
        mainTableView.isScrollEnabled = false
//        self.round(radius: 15)
//        self.borderColor = AppColors.GrayCB
//        self.borderWidth = 1
//        self.addShadow()
    }
    
    private func addTapGesture(on view: UIView) {
        tapGesture = UITapGestureRecognizer(target: self, action: #selector(superViewTapped(_:)))
        view.addGestureRecognizer(tapGesture!)
    }
    
    @objc private func superViewTapped(_ recognizer: UITapGestureRecognizer) {
        let loc = recognizer.location(in: superview)
        if self.frame.contains(loc) {
            if let cellIndex = mainTableView.indexPathForRow(at: recognizer.location(in: self)) {
                self.rowSelect?(cellIndex.row, options[cellIndex.row])
            }
        }
        onDismiss?()
        superview?.removeGestureRecognizer(recognizer)
        self.removeFromSuperview()
    }
    
    func show(_ anchorViewFrame: CGRect,_ options: [String],_ onView: UIView) {
        self.isOpen = true
        self.addTapGesture(on: onView)
        self.options = options
        self.frame = anchorViewFrame
//        self.frame.origin.y += anchorViewFrame.height + 1
        self.height = CGFloat(options.count) * rowHeight + 40
//        self.height = anchorViewFrame.height
//        var textWidth: CGFloat = 0
//        options.forEach { (option) in
//            let optTextWidth = option.widthOfText(20, font: AppFonts.Cambay_Regular.withSize(20))
//            if optTextWidth > textWidth {
//                textWidth = optTextWidth
//            }
//        }
//        textWidth += 50
//        self.width = textWidth
        self.frame.origin.x = (anchorViewFrame.origin.x + anchorViewFrame.width) - self.width
        mainTableView.reloadData()
        self.alpha = 0
        onView.addSubview(self)
        UIView.animate(withDuration: 0.3) {
            self.alpha = 1
        }
    }
    
    func hide() {
        self.isOpen = false
        if let gesture = tapGesture {
            superview?.removeGestureRecognizer(gesture)
        }
        self.removeFromSuperview()
        onDismiss?()
    }
}

extension LanguageOptionsPopOverView: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        optionArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        dequeueOptionsCell(tableView, indexPath)
    }
    
    private func dequeueOptionsCell(_ tableView: UITableView,_ indexPath: IndexPath) -> OptionsTableCell {
        
        let optionCell = tableView.dequeueCell(with: OptionsTableCell.self)
//        optionCell.setText(options[indexPath.row], textType)
//        if indexPath.row == 0{
//            optionCell.dropDownIconImgView.isHidden = false
//        }
//        if showSeparators {
//            optionCell.separatorView.isHidden = (indexPath.row == options.count - 1)
//        } else {
//            optionCell.separatorView.isHidden = true
//        }
//        optionCell.mainImgView.isHidden = !showImages
        optionCell.infoLabel.text = optionArray[indexPath.row]
        return optionCell
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        rowSelect?(indexPath.row, options[indexPath.row])
        if let gesture = tapGesture {
            superview?.removeGestureRecognizer(gesture)
        }
        self.removeFromSuperview()
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        rowHeight
    }
    
}
