//
//  CreatePostCellClass.swift
//  Puur
//
//  Created by Admin on 20/11/20.
//

import UIKit
import Photos
import AVKit
import IQKeyboardManagerSwift
import Mentions

enum SceneType {
    case Default, mentiontag, hashtag
}

protocol ExpandingCellDelegate: AnyObject {
    func updateCellHeight (indexPath: IndexPath, comment:String)
    func updatetags (mentionIds:[[String:String]],mentionName:[String])
    func updateEdittags (mentionIds:[[String:String]])
    
}
protocol MediaCellDelegate:AnyObject {
    func deleteTapped(index:IndexPath)
    func playTapped(index:IndexPath)
}


class PostTextCell : UITableViewCell, UITextViewDelegate{
    
    @IBOutlet weak var userImageView: UIImageView!
    @IBOutlet weak var userPosttext: MentionTextView!
    @IBOutlet weak var autoCompleteV: UIView!
    @IBOutlet weak var textviewHeight: NSLayoutConstraint!
    @IBOutlet weak var autoCompleteHeight: NSLayoutConstraint!
    
    weak var delegate: ExpandingCellDelegate!
    var cellIndexPath: IndexPath!
    var isMediaAdded: Bool = false
    var mentionIds = [[String:String]]()
    let autoCompleteMgr = MJAutoCompleteManager()
    var mentionModel: MentionModel?
    var tagPersons=[String]()
    var taggedIds=[String]()
    var inputText : String = ""
    var type : SceneType = .Default
    var commentTexxt:String=""
    private var searchText = ""
    private var continuesAt = false
    var preivousString = ""
    
    
    
    var replaceValues: (oldText: String?, range: NSRange?, replacementText: String?) = (nil, nil, nil)
    var mentionManager: MentionManager!
    var deleteType: MentionDeleteType = .delete
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        userPosttext.isScrollEnabled = true
        userPosttext.font = AppFonts.SourceSansProRegular.withSize(17)
        userImageView.round()
        let fullName = "\(UserModel.main.firstName) \(UserModel.main.lastName)"
        let placeholderImage = UIImage.getCharImage(with: fullName.capitalized)
        userImageView.setImage_kf(imageString: UserModel.main.profilepic, placeHolderImage: placeholderImage)
        userImageView.contentMode = .scaleAspectFill
        self.userPosttext.delegate = self
        userPosttext.text = LocalizedString.CreatePostPlaceholder.localized
        userPosttext.textColor = AppColors.placeholderColor
        userPosttext.backgroundColor = UIColor.clear
        userPosttext.smartInsertDeleteType = .no

        autoCompleteHeight.constant = 0
        if UIDevice.height > 870.0{
            textviewHeight.constant = 320
        }else{
            textviewHeight.constant = 300
        }
        
        // Disable auto prediction and auto replacement
        userPosttext.autocorrectionType = .yes
        userPosttext.autocapitalizationType = .none
                    userPosttext.smartQuotesType = .no
                    userPosttext.smartDashesType = .no
        userPosttext.smartInsertDeleteType = .no
        userPosttext.spellCheckingType = .yes
        //XR - 896 ,15 - 852.0, 14 - 844
        // self.userPosttext.autocorrectionType = .no
        
        self.setupAutoCompleteManager()
        
        // Initialize MentionManager
        mentionManager = MentionManager(textView: userPosttext)
        mentionManager.highlightColor = .link
        mentionManager.font = AppFonts.SourceSansProRegular.withSize(17)
    }
    
    func populateData(text:String, isForEdit:Bool=false, tagPersonss:[String],mentions:[Mention]){
        self.userPosttext.backgroundColor = .white
        self.userPosttext.textColor = #colorLiteral(red: 0.137254902, green: 0.1215686275, blue: 0.1254901961, alpha: 1)
        
        if isForEdit{
            var newTextt: String = text
            tagPersons = tagPersonss
            
            // Build an array of mention names for replacement
            var mentionNames: [String] = []
            for word in tagPersonss {
                let cc = word.replacingOccurrences(of: "@", with: "")
                mentionNames.append(cc)
            }
            
            // Sort by length (longest first) to handle multi-word mentions correctly
            mentionNames.sort { $0.count > $1.count }
            
            for nameWithoutAt in mentionNames {
                // Escape the mention name for regex
                let escapedName = NSRegularExpression.escapedPattern(for: nameWithoutAt)
                let pattern = "(?<!\\w)@\(escapedName)"
                
                if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) {
                    let nsString = newTextt as NSString
                    let matches = regex.matches(in: newTextt, options: [], range: NSRange(location: 0, length: nsString.length))
                    
                    // Replace matches in reverse order to preserve indices
                    for match in matches.reversed() {
                        let matchRange = match.range(at: 0)
                        // Replace "@name" with "[name]" - only replace the mention part, not what follows
                        newTextt = (newTextt as NSString).replacingCharacters(in: matchRange, with: "[\(nameWithoutAt)]")
                    }
                }
            }
            
            userPosttext.setMentionText(newTextt,
                                         pattern: .mention,
                                         prefixMention: "")
            
            // Sync with mentionManager
            mentionManager.highlights = userPosttext.highlightUsers
            // Update mentionManager with mention data
            mentionManager.mentionIds = mentions.map { CommentMentionModel(userId: $0.userId, name: "@\($0.name.replacingOccurrences(of: "@", with: ""))") }
            mentionManager.tagPersons = tagPersonss.map { $0.replacingOccurrences(of: "@", with: "") }
            mentionManager.taggedIds = mentions.map { $0.userId }
            
            // CRITICAL FIX: Rebuild mentions from the actual text to ensure mentions followed by letters/numbers are found
            mentionManager.rebuildMentionsFromText(allowFindUnknownMentions: true)
            
            // Sync arrays for backward compatibility
            mentionIds = mentionManager.mentionIds.map { ["userId": $0.userId ?? "", "name": $0.name ?? ""] }
            tagPersons = mentionManager.tagPersons
            taggedIds = mentionManager.taggedIds
            
            delegate.updatetags(mentionIds: mentionIds, mentionName: tagPersons)
            printDebug("Mentionssss \(mentionIds)")
        }else{
            
            if inputText.isBlank{
                self.userPosttext.text = LocalizedString.CreatePostPlaceholder.localized
                self.userPosttext.textColor = AppColors.placeholderColor
            }else{
                var newTextt: String = inputText
                for word in tagPersons {
                    let cc =  word.replace(string: "@", withString:"")
                    newTextt = newTextt.replace(string: cc, withString:"[\(cc)]")
                    newTextt = newTextt.replace(string: "@", withString:"")
                }
                
                userPosttext.setMentionText(newTextt,
                                             pattern: .mention,
                                             prefixMention: "")
            }
        }
    }
    
    private func setupAutoCompleteManager(){
        self.autoCompleteMgr.delegate = self
        self.autoCompleteMgr.dataSource = self
        let atTrigger = MJAutoCompleteTrigger(delimiter: "@")!
        atTrigger.cell = "MentionTVCell"
        self.autoCompleteMgr.add(atTrigger)
        self.autoCompleteMgr.container = self.autoCompleteV
        self.autoCompleteV.isHidden = true
    }
    private func backgroundViewShadows(sView:UIView) {
        sView.layer.cornerRadius = 3.0;
        sView.layer.masksToBounds = false
        sView.layer.shadowOffset = .zero
        sView.layer.shadowColor = UIColor.lightGray.cgColor
        sView.layer.shadowRadius = 8
        sView.layer.shadowOpacity = 0.4
    }
    
    func refresh() {
        mentionManager.refresh()
    }
    
    
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.text == LocalizedString.CreatePostPlaceholder.localized || textView.text == ""{
            textView.text = ""
            textView.textColor = AppColors.placeholderColor
            self.autoCompleteV.isHidden = true
            IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        }
    }
    
    func textViewDidChange(_ textView: UITextView) {
        backgroundViewShadows(sView: autoCompleteV)
        let wasHidden = self.autoCompleteV.isHidden
        self.autoCompleteV.isHidden = (self.type == .Default)
        // Update IQKeyboardManager setting when autocomplete visibility changes
        if wasHidden != self.autoCompleteV.isHidden {
            IQKeyboardManager.shared.shouldResignOnTouchOutside = self.autoCompleteV.isHidden
        }
        self.autoCompleteMgr.processString(textView.text, withSelectedRange: textView.selectedRange)
        self.inputText = textView.text
        self.delegate.updateCellHeight(indexPath: IndexPath(row: 0, section: 0), comment: userPosttext.text)
        
        // Handle mention changes
        if let range = replaceValues.range, let replacementText = replaceValues.replacementText {
            mentionManager.handleTextChange(
                range: range,
                replacementText: replacementText,
                oldText: replaceValues.oldText
            )
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        // For range deletions (e.g., Select All + backspace), preserve native delete behavior
        // so the full selected content is removed instead of just one overlapped mention.
        if text.isEmpty && range.length > 0 {
            replaceValues = (textView.text, range, text)
            return true
        }
        
        // CRITICAL FIX: Handle selection-based editing of mentions
        // When user selects part of a mention, we need to expand the range to include the entire mention
        var finalRange = range
        var finalReplacementText = text
        
        // Check if the selection overlaps with any mention
        for (mentionName, mentionRange) in mentionManager.highlights {
            let mentionStart = mentionRange.location
            let mentionEnd = mentionRange.location + mentionRange.length
            let selectionStart = range.location
            let selectionEnd = range.location + range.length
            
            // Check if selection overlaps with mention
            let overlaps = selectionStart < mentionEnd && selectionEnd > mentionStart
            
            if overlaps {
                // User has selected part of a mention - expand range to include entire mention
                finalRange = mentionRange
                
                if text.isEmpty || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    finalReplacementText = ""
                } else {
                    finalReplacementText = text
                }
                
                // Apply the replacement programmatically
                let currentText = textView.text ?? ""
                let nsString = currentText as NSString
                let newText = nsString.replacingCharacters(in: finalRange, with: finalReplacementText)
                
                if let index = mentionManager.highlights.firstIndex(where: { $0.1 == mentionRange }) {
                    let (mentionName, _) = mentionManager.highlights[index]
                    mentionManager.highlights.remove(at: index)
                    
                    // Remove metadata only if no same-name mention remains highlighted.
                    // This preserves duplicate mentions when only one occurrence is edited/removed.
                    mentionManager.removeMentionMetadataIfUnused(mentionName: mentionName)
                }
                
                // Adjust ranges of other mentions that come after the replaced mention
                let lengthDiff = finalReplacementText.utf16.count - finalRange.length
                if lengthDiff != 0 {
                    mentionManager.highlights = mentionManager.highlights.map { (name, range) in
                        if range.location > finalRange.location {
                            // Mention comes after - shift its location
                            return (name, NSRange(location: max(0, range.location + lengthDiff), length: range.length))
                        }
                        return (name, range)
                    }
                }
                
                // Update text view
                textView.text = newText
                
                // Update cursor position
                let newCursorPosition = finalRange.location + finalReplacementText.utf16.count
                textView.selectedRange = NSRange(location: newCursorPosition, length: 0)
                
                // Store the modified range for handleTextChange
                replaceValues = (currentText, finalRange, finalReplacementText)
                
                // CRITICAL FIX: Sync arrays after removing mention
                tagPersons = mentionManager.tagPersons
                mentionIds = mentionManager.mentionIds.map { ["userId": $0.userId ?? "", "name": $0.name ?? ""] }
                taggedIds = mentionManager.taggedIds
                
                // Update UI
                let updatedText = newText
                let postDescriptionMaxLimit = isMediaAdded ? 2500 : 2500
                
                if updatedText.isEmpty {
                    mentionManager.clear()
                    tagPersons = mentionManager.tagPersons
                    mentionIds = mentionManager.mentionIds.map { ["userId": $0.userId ?? "", "name": $0.name ?? ""] }
                    taggedIds = mentionManager.taggedIds
                }
                
                let finalText = userPosttext.text.count >= 1 ? updatedText : finalReplacementText
                commentTexxt = finalText
                
                mentionManager.refresh()
                
                // Update delegate
                delegate.updateCellHeight(indexPath: IndexPath(row: 0, section: 0), comment: userPosttext.text)
                delegate.updatetags(mentionIds: mentionIds, mentionName: tagPersons)
                
                return false
            }
        }
        
        // No overlap with mentions - proceed with normal behavior
        replaceValues = (textView.text, range, text)
     
        let newText = (textView.text as NSString).replacingCharacters(in: range, with: text)
        let postDescriptionMaxLimit = isMediaAdded ? 2500 : 2500
        if let char = text.cString(using: String.Encoding.utf8) {
            let isBackSpace = strcmp(char, "\\b")
            if isBackSpace == -92 {
                return true
            }
        }
        
        if textView.text.isEmpty{
            mentionManager.clear()
            // Keep arrays in sync for backward compatibility
            tagPersons = mentionManager.tagPersons
            mentionIds = mentionManager.mentionIds.map { ["userId": $0.userId ?? "", "name": $0.name ?? ""] }
            taggedIds = mentionManager.taggedIds
        }
        
        let finalText = userPosttext.text.count >= 1 ? newText : text
        commentTexxt = finalText
        
        return newText.count < postDescriptionMaxLimit
    }
    
    func textViewDidEndEditing(_ textView: UITextView) {
        self.inputText = textView.text
        
        // Extract IDs from mentionManager highlights
        let highlightIDs = Set(mentionManager.highlights.map { $0.0 })
        
        // Filter mentionID array to remove common IDs
        let mentionID = mentionManager.mentionIds.filter { mention in
            let name = (mention.name ?? "").replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
            return highlightIDs.contains(name)
        }.map { ["userId": $0.userId ?? "", "name": $0.name ?? ""] }
        
        print("editedd--> \(mentionID)")
        
        // CRITICAL: Also check for mentions that might have userIds but aren't in highlights
        // This ensures we don't lose userIds during cut/paste operations
        var finalMentionIds = mentionID
        
        // Add any mentions from original mentionIds that have userIds but might not be in highlights
        for originalMention in mentionManager.mentionIds {
            if let originalUserId = originalMention.userId, !originalUserId.isEmpty {
                let originalName = (originalMention.name ?? "").replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
                
                // Check if this mention with userId exists in final array
                let alreadyExists = finalMentionIds.contains {
                    $0["name"] == "@\(originalName)" && $0["userId"] == originalUserId
                }
                
                if !alreadyExists {
                    // Check if the mention exists in text (case-insensitive)
                    let text = textView.text ?? ""
                    if text.lowercased().contains("@\(originalName.lowercased())") {
                        finalMentionIds.append(["userId": originalUserId, "name": "@\(originalName)"])
                    }
                }
            }
        }
        
        if self.inputText.isEmpty{
            userPosttext.text = LocalizedString.CreatePostPlaceholder.localized
            userPosttext.textColor = AppColors.placeholderColor
        }else{
            self.delegate.updateCellHeight(indexPath: IndexPath(row: 0, section: 0), comment: userPosttext.text)
        }
        self.autoCompleteV.isHidden = true
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        if UIDevice.height > 870.0{
            textviewHeight.constant = 320
        }else{
            textviewHeight.constant = 300
        }
        self.autoCompleteV.isHidden = true
        
        self.delegate.updateEdittags(mentionIds: finalMentionIds)
    }
    
    func scrollTextViewToBottom(textView: UITextView) {
        if textView.text.count > 0 {
            let location = textView.text.count - 1
            let bottom = NSMakeRange(location, 1)
            textView.scrollRangeToVisible(bottom)
        }
    }
    
    func adjustUITextViewHeight(textView : UITextView) {
        textView.translatesAutoresizingMaskIntoConstraints = true
        textView.isScrollEnabled = false
        textView.sizeToFit()
    }
}

class AttachmentCell: UITableViewCell {
    
    @IBOutlet weak var attachmentCollView: UICollectionView!
    weak var delegate:MediaCellDelegate?
    
    var uploadedImage: [PostMedia] = []
    var gifCount = 0
    var imageArray : [(asset:PHAsset,image:UIImage,mediaType : Int , mediaUrl : String)] = []
    
    override func awakeFromNib() {
        super.awakeFromNib()
        attachmentCollView.contentInset = UIEdgeInsets(top: 5, left: 15, bottom: 5, right: 15)
        attachmentCollView.delegate = self
        attachmentCollView.dataSource = self
    }
}


extension AttachmentCell : UICollectionViewDelegate , UICollectionViewDataSource, UICollectionViewDelegateFlowLayout,MediaCellDelegate{
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        uploadedImage.count + imageArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PostImageVideoCell", for: indexPath) as? PostImageVideoCell else { return UICollectionViewCell() }
        let updatedIndex = indexPath.item - uploadedImage.count
        cell.count = gifCount
        if indexPath.item < uploadedImage.count {
            if let mediaType = uploadedImage[indexPath.item].mediaType {
                if mediaType == "image", let mediaURL = uploadedImage[indexPath.item].url {
                    cell.postImageview.setImage_kf(imageString: mediaURL, placeHolderImage: AppImages.postPlaceHolder)
                    cell.postImageview.alpha = 1
                    cell.playVideoButton.isHidden = true
                } else {
                    cell.playVideoButton.isHidden = false
                    if let thumbnail = uploadedImage[indexPath.item].thumb {
                        cell.postImageview.setImage_kf(imageString: thumbnail, placeHolderImage: AppImages.postPlaceHolder)
                    }
                    cell.postImageview.alpha = 0.2
                }
            }
        } else {
            cell.postImageview.image = self.imageArray[updatedIndex].image
            if imageArray[updatedIndex].mediaType == 2 && imageArray[updatedIndex].mediaUrl.isEmpty{
                cell.postImageview.alpha = 0.2
                cell.playVideoButton.isHidden = true
                cell.contentView.showImportingLayer()
                cell.layoutIfNeeded()
            }else{
                cell.playVideoButton.isHidden = imageArray[updatedIndex].mediaType == 1 ? true : false
                cell.contentView.removeImportingLayer()
                cell.postImageview.alpha = 1
            }
        }
        cell.delegate = self
        cell.indexPath = indexPath
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: collectionView.bounds.height, height: (collectionView.bounds.height * 0.9))
    }
    
    
    func playTapped(index: IndexPath) {
        if self.imageArray[index.item].mediaType == 2{//video
            delegate?.playTapped(index: index)
        }
    }
    
    func deleteTapped(index: IndexPath) {
        delegate?.deleteTapped(index: index)
    }
    
}

class PostImageVideoCell: UICollectionViewCell {
    @IBOutlet weak var postImageview: UIImageView!
    @IBOutlet weak var playVideoButton: UIButton!
    @IBOutlet weak var deleteButton: UIButton!
    
    var indexPath:IndexPath!
    var count = 0
    weak var delegate:MediaCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        postImageview.contentMode = .scaleAspectFill
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        postImageview.image = nil
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        postImageview.contentMode = .scaleAspectFill
        postImageview.round(radius: 5)
        postImageview.setBorder(width: 0.5, color: .gray)
    }
    
    @IBAction func playVideoTapped(_ sender: UIButton) {
        // let newIndex = IndexPath(row: indexPath.row - count, section: indexPath.section)
        // delegate?.playTapped(index: newIndex)
    }
    
    @IBAction func deleteTapped(_ sender: UIButton) {
        delegate?.deleteTapped(index: indexPath)
    }
    
}


extension PostTextCell: MJAutoCompleteManagerDelegate, MJAutoCompleteManagerDataSource {
    func autoCompleteManager(_ acManager: MJAutoCompleteManager!, itemListFor trigger: MJAutoCompleteTrigger!, with string: String!, callback: MJAutoCompleteListCallback!) {
        if trigger.delimiter == "@"{
            NSObject.cancelPreviousPerformRequests(withTarget: self)
            self.type = .mentiontag
            let spaceCount = string.reduce(0) { $1.isWhitespace && !$1.isNewline ? $0 + 1 : $0 }
            if spaceCount <= 1 {
                self.autoCompleteV.isHidden = false
                // Prevent IQKeyboardManager from dismissing keyboard when user taps the mention list
                IQKeyboardManager.shared.shouldResignOnTouchOutside = false
                self.autoCompleteHeight.constant = 223
                if userPosttext.numberOfLines >= 5{
                    textviewHeight.constant = 80
                    self.scrollTextViewToBottom(textView: userPosttext)
                }
                self.getData(string,taggedPersonId: taggedIds ,callback: callback, itemListFor: trigger)
                self.searchText = string
                printDebug("searchText\(string ?? "")")
            }else{
                self.autoCompleteV.isHidden = true
                self.autoCompleteHeight.constant = 0
                IQKeyboardManager.shared.shouldResignOnTouchOutside = true
            }
        }
    }
    
    func autoCompleteManagerViewWillDisappear(_ acManager: MJAutoCompleteManager!) {
        self.type = .Default
        self.autoCompleteV.isHidden = true
        self.autoCompleteHeight.constant = 0
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        if UIDevice.height > 870.0{
            textviewHeight.constant = 320
        }else{
            textviewHeight.constant = 300
        }    }
    
    func autoCompleteManager(_ acManager: MJAutoCompleteManager!, shouldUpdateToText newText: String!, selectedItem: MJAutoCompleteItem!) {
        if self.type == .mentiontag{
            if let mention = selectedItem.context as? [String: String]{

                
                // Find the range from the last "@" to include any matching text after cursor
                let currentText = userPosttext.text ?? ""
                let currentNsString = currentText as NSString
                let cursorPosition = userPosttext.selectedRange.location
                
                // Find the last "@" before the cursor using NSString
                let textBeforeCursor = (currentText as NSString).substring(to: cursorPosition)
                let lastAtRange = (textBeforeCursor as NSString).range(of: "@", options: .backwards)
                
                if lastAtRange.location != NSNotFound {
                    mentionManager.insertMention(
                        mentionName: mention["fullName"] ?? "",
                        atLocation: lastAtRange.location,
                        cursorPosition: cursorPosition,
                        userId: mention["_id"]
                    )
                } else {
                    // Fallback to original behavior if "@" not found
                    self.userPosttext.insert(to:"\(mention["fullName"] ?? "")", prefixMention: "@")
                    mentionManager.highlights = userPosttext.highlightUsers
                    mentionManager.refresh()
                }
                
                // Sync arrays for backward compatibility
                tagPersons = mentionManager.tagPersons
                mentionIds = mentionManager.mentionIds.map { ["userId": $0.userId ?? "", "name": $0.name ?? ""] }
                taggedIds = mentionManager.taggedIds
                
            }
            
        }
        for trigger in self.autoCompleteMgr.triggers{
            if let trig = trigger as? MJAutoCompleteTrigger{
                trig.autoCompleteItemList = []
            }
        }
        
        self.userPosttext.font = AppFonts.SourceSansProRegular.withSize(17)
        self.userPosttext.becomeFirstResponder()
        self.type = .Default
        self.autoCompleteV.isHidden = true
        self.autoCompleteHeight.constant = 0
        IQKeyboardManager.shared.shouldResignOnTouchOutside = true
        
        // Sync arrays for backward compatibility
        tagPersons = mentionManager.tagPersons
        mentionIds = mentionManager.mentionIds.map { ["userId": $0.userId ?? "", "name": $0.name ?? ""] }
        taggedIds = mentionManager.taggedIds
        
        delegate.updatetags(mentionIds: mentionIds, mentionName: tagPersons)
    }
    
    
    func getData(_ searchString: String, taggedPersonId:[String], callback: MJAutoCompleteListCallback!, itemListFor trigger: MJAutoCompleteTrigger!) {
        switch self.type {
        case .mentiontag:
            let param: JSONDictionary = [
                ApiKey.mentionSearch: searchString,
                ApiKey.pageNo: 1,
                ApiKey.limit: 80
            ]
            WebServices.commonGetAPI(parameters: param, endPoint: .mentionUser) { [weak self] json in
                guard let self = self else { return }
                printDebug("json-->\(json)")
                var ids:[String]=[""]
                //                taggedPersonId.removeAll()
                let list = json[ApiKey.data]["list"].arrayValue.filter { !ids.contains(($0["_id"] ).rawValue as! String) }
                if list.isEmpty{
                    self.autoCompleteV.isHidden = true
                    self.autoCompleteHeight.constant = 0
                    IQKeyboardManager.shared.shouldResignOnTouchOutside = true
                    return
                }
                self.mentionModel?.data?.list?.append(contentsOf: list.map { MentionList($0) })
                
                var mentionItems = [MJAutoCompleteItem]()
                mentionItems.removeAll()
                
                for tag in list{
                    let item = MJAutoCompleteItem()
                    item.autoCompleteString = tag["fullName"].stringValue
                    if let tagDict = tag.dictionaryObject{
                        item.context = tagDict
                    }
                    mentionItems.append(item)
                }
                DispatchQueue.main.async {
                    trigger.autoCompleteItemList = mentionItems
                    callback(mentionItems)
                }
            } failure: { error in
                self.autoCompleteV.isHidden = true
                IQKeyboardManager.shared.shouldResignOnTouchOutside = true
                printDebug(error.localizedDescription)
            }
        default:
            return
        }
    }
    
    func apply(string: NSMutableAttributedString, word: String) -> NSMutableAttributedString {
        let paragraphStyle1 = NSMutableParagraphStyle()
        paragraphStyle1.alignment = .center
        paragraphStyle1.lineSpacing = 6.0
        let attributes : [ NSAttributedString.Key : Any ] = [.font : AppFonts.SourceSansProRegular.withSize(17),
                                                             .foregroundColor : UIColor.black,
                                                             .backgroundColor : AppColors.tagbackGround]
        
        let nsString = string.string as NSString
        var searchRange = NSRange(location: 0, length: nsString.length)
        
        while searchRange.location != NSNotFound {
            searchRange = nsString.range(of: word, options: [], range: searchRange)
            
            if searchRange.location != NSNotFound {
                // Ensure the searchRange is within the bounds of the string
                guard NSMaxRange(searchRange) <= nsString.length else {
                    break
                }
                
                // Apply the changes to the attributed string
                string.addAttributes(attributes, range: searchRange)
                
                // Move the search range to the next character after the current match
                searchRange = NSRange(location: NSMaxRange(searchRange), length: nsString.length - NSMaxRange(searchRange))
            }
        }
        
        return string
    }
    
    func applyNormal(string: NSMutableAttributedString, word: String) -> NSMutableAttributedString {
        let paragraphStyle1 = NSMutableParagraphStyle()
        paragraphStyle1.alignment = .center
        paragraphStyle1.lineSpacing = 6.0
        let attributes : [ NSAttributedString.Key : Any ] = [.font : AppFonts.SourceSansProRegular.withSize(17),
                                                             .foregroundColor : UIColor.black,
                                                             .backgroundColor : UIColor.clear]
        
        let nsString = string.string as NSString
        var searchRange = NSRange(location: 0, length: nsString.length)
        
        while searchRange.location != NSNotFound {
            searchRange = nsString.range(of: word, options: [], range: searchRange)
            
            if searchRange.location != NSNotFound {
                // Ensure the searchRange is within the bounds of the string
                guard NSMaxRange(searchRange) <= nsString.length else {
                    break
                }
                
                // Apply the changes to the attributed string
                string.addAttributes(attributes, range: searchRange)
                
                // Move the search range to the next character after the current match
                searchRange = NSRange(location: NSMaxRange(searchRange), length: nsString.length - NSMaxRange(searchRange))
            }
        }
        
        return string
    }
    
    
}
