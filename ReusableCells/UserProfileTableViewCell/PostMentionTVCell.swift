//
//  PostMentionTVCell.swift
//  Puur
//
//  Created by appinventiv on 09/06/23.
//

import UIKit

class PostMentionTVCell: UITableViewCell {

    @IBOutlet weak var stackContaier: UIStackView!
    @IBOutlet weak var postLable: UILabel!
    @IBOutlet weak var postImage: UIImageView!
    @IBOutlet weak var postUnderline: UIView!
    @IBOutlet weak var mentionLable: UILabel!
    @IBOutlet weak var mentionImage: UIImageView!
    @IBOutlet weak var mentionUnderline: UIView!
    
    var setSelectionType: ((_ isPostSelected: Bool) -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    //    self.stackContaier.drawShadow(radius: 3, offset: CGSize(width: 0, height: 3), opacity: 0.18, cornerRadius: nil)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func prepareCell(isPostsSelected: Bool) {
        self.setSelection(forPost: isPostsSelected)
    }
    
}

//MARK: - Extension Post and Mention Handling
extension PostMentionTVCell {
    
    private func setSelection(forPost: Bool) {
        self.postUnderline.isHidden = !forPost
        self.postImage.image = !forPost ? AppImages.unselPost : AppImages.selPost
        self.postLable.font = forPost ? AppFonts.SourceSansProSemiBold.withSize(16) : AppFonts.SourceSansProRegular.withSize(16)
        self.postLable.textColor = forPost ? #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 1) : #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.6)
        self.mentionUnderline.isHidden = forPost
        self.mentionImage.image = forPost ? AppImages.unselMention : AppImages.selMention
        self.mentionLable.font = !forPost ? AppFonts.SourceSansProSemiBold.withSize(16) : AppFonts.SourceSansProRegular.withSize(16)
        self.mentionLable.textColor = forPost ? #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 0.6) : #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 1)

    }
    
    @IBAction func postTapped(_ sender: UIButton) {
        self.setSelection(forPost: true)
        self.setSelectionType?(true)
    }
    
    @IBAction func mentionTapped(_ sender: UIButton) {
        self.setSelection(forPost: false)
        self.setSelectionType?(false)
    }
    
}
