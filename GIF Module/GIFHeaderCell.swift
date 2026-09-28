//
//  HeaderCell.swift
//  Example
//
//  Created by Appinventiv on 5/19/2023.
//  Copyright © Appinventiv. All rights reserved.
//

import UIKit

class GIFHeaderCell: UICollectionReusableView {
    static let id: String = "HeaderCell"
    static let textColor: UIColor = UIColor(white: 0.5, alpha: 1.0)
    
    var title: String? {
        didSet {
            textLabel.text = title
        }
    }
    
    let textLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textAlignment = .left
        return label
    }()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        addSubview(textLabel)
        textLabel.leftAnchor.constraint(equalTo: leftAnchor).isActive = true
        textLabel.topAnchor.constraint(equalTo: topAnchor).isActive = true
        textLabel.heightAnchor.constraint(equalTo: heightAnchor).isActive = true
        textLabel.textColor = GIFHeaderCell.textColor
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        title = ""
    }
}
