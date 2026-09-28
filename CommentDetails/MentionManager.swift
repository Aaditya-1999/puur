//
//  MentionManager.swift
//  Puur
//
//  Custom mention handler that manages all mention-related operations
//

import UIKit

/// Manages mention detection, highlighting, and validation for UITextView
class MentionManager {
    
    // MARK: - Properties
    
    weak var textView: UITextView?
    
    /// Array of (mentionName, NSRange) tuples for highlighting
    var highlights: [(String, NSRange)] = []
    
    /// Array of mention models with userId and name
    var mentionIds: [CommentMentionModel] = []
    
    /// Array of mention names (without @) for tracking
    var tagPersons: [String] = []
    
    /// Array of user IDs for tracking
    var taggedIds: [String] = []
    
    /// Highlight color for mentions
    var highlightColor: UIColor = .link
    
    /// Font for mentions
    var font: UIFont = AppFonts.SourceSansProRegular.withSize(17)
    
    /// Flag to skip cleanup immediately after mention insertion
    var skipCleanupOnNextChange = false
    
    /// Cache of recently cut mentions with their userIds (for cut-paste operations)
    /// Key: lowercase mention name, Value: CommentMentionModel with userId
    private var recentlyCutMentions: [String: CommentMentionModel] = [:]
    
    // MARK: - Initialization
    
    init(textView: UITextView) {
        self.textView = textView
    }
    
    // MARK: - Public Methods
    
    /// Inserts a mention with Google Chat-like behavior
    /// - Parameters:
    ///   - mentionName: The name of the mention (without @)
    ///   - atLocation: The location where "@" was typed
    ///   - cursorPosition: Current cursor position
    ///   - userId: Optional user ID for the mention
    func insertMention(mentionName: String, atLocation: Int, cursorPosition: Int, userId: String? = nil) {
        guard let textView = textView else { return }
        
        let currentText = textView.text ?? ""
        let currentNsString = currentText as NSString
        
        // Calculate replacement range: "@" + partial autocomplete text (if any)
        let partialTextLength = cursorPosition - (atLocation + 1)
        let rangeToReplace = NSRange(location: atLocation, length: 1 + partialTextLength)
        
        // Determine if space is needed after mention
        let textAfterCursor = cursorPosition < currentNsString.length ? currentNsString.substring(from: cursorPosition) : ""
        let needsSpace = !textAfterCursor.isEmpty && !textAfterCursor.hasPrefix(" ")
        // UI CHANGE: Insert mention name WITHOUT "@" symbol (only the name is displayed)
        let replacementText = needsSpace ? "\(mentionName) " : mentionName
        
        // Adjust existing highlights for text replacement
        let lengthDiff = replacementText.utf16.count - rangeToReplace.length
        adjustHighlightsForReplacement(range: rangeToReplace, lengthDifference: lengthDiff)
        
        // Replace text
        let mutableText = NSMutableString(string: currentText)
        mutableText.replaceCharacters(in: rangeToReplace, with: replacementText)
        textView.text = mutableText as String
        
        // Update cursor position
        let newCursorPosition = atLocation + replacementText.utf16.count
        textView.selectedRange = NSRange(location: newCursorPosition, length: 0)
        
        // Calculate the mention range (without "@" since we're not displaying it)
        let mentionRangeLength = replacementText.utf16.count
        let newMentionRange = NSRange(location: atLocation, length: mentionRangeLength)
        
        // Add the new mention highlight
        highlights.append((mentionName, newMentionRange))
        highlights.sort(by: { $0.1.location < $1.1.location })
        
        // Add to tracking arrays
        if !tagPersons.contains(where: { $0.lowercased() == mentionName.lowercased() }) {
            tagPersons.append(mentionName)
            if let userId = userId {
                taggedIds.append(userId)
            }
            mentionIds.append(CommentMentionModel(userId: userId ?? "", name: "@\(mentionName)"))
        }
        
        // Set flag to skip cleanup on next change
        skipCleanupOnNextChange = true
        
        // Force text view to update its layout
        textView.layoutIfNeeded()
        
        // Refresh immediately to apply highlighting
        refresh()
        
        // Also refresh async as backup
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            self.skipCleanupOnNextChange = true
            self.refresh()
        }
    }
    
    /// Handles text change in the text view
    /// Call this AFTER the text has been changed in the text view
    /// - Parameters:
    ///   - range: The range of text that was replaced
    ///   - replacementText: The text that was inserted
    ///   - oldText: The text before replacement (optional, for paste detection)
    func handleTextChange(range: NSRange, replacementText: String, oldText: String? = nil) {
        guard let textView = textView else { return }
        
        let shouldSkipCleanup = skipCleanupOnNextChange
        
        defer {
            skipCleanupOnNextChange = false
            // Refresh but skip cleanup since highlights were already validated in handleTextInsertion
            // This prevents flickering when typing before mentions
            refresh(skipCleanup: true)
        }
        
        let currentText = textView.text ?? ""
        let currentNsString = currentText as NSString
        
        // IMPORTANT: Process text changes FIRST, then validate
        // This ensures ranges are adjusted before validation
        // Only clean up BEFORE if we're not inserting text (i.e., deletion or other operations)
        if replacementText.utf16.count > 0 {
            // Text insertion - adjust highlights first, then validate
            handleTextInsertion(range: range, replacementText: replacementText, currentText: currentText, currentNsString: currentNsString)
            
            // After adjusting, clean up invalid highlights (but only if not skipping cleanup)
            if !shouldSkipCleanup {
                let beforeCount = highlights.count
                highlights = highlights.filter { (mentionName, highlightRange) in
                    return isValidHighlight(mentionName: mentionName, range: highlightRange, in: currentNsString)
                }
                let afterCount = highlights.count
            }
        } else {
            // Text deletion - adjust ranges first, then validate
            // This prevents valid mentions from being removed due to temporary range mismatches
            handleTextDeletion(range: range, currentText: currentText, currentNsString: currentNsString)
            
            // After adjusting ranges, validate highlights (but only if not skipping cleanup)
            // This ensures ranges are correct before validation
            if !shouldSkipCleanup {
                let beforeCount = highlights.count
                highlights = highlights.filter { (mentionName, highlightRange) in
                    return isValidHighlight(mentionName: mentionName, range: highlightRange, in: currentNsString)
                }
                let afterCount = highlights.count
            }
        }
    }
    
    /// Refreshes the highlighting in the text view
    /// - Parameter skipCleanup: If true, skips cleanup of highlights (used when highlights were just adjusted)
    func refresh(skipCleanup: Bool = false) {
        guard let textView = textView else { return }
        
        let selectedRange = textView.selectedRange
        let currentText = textView.text ?? ""
        let currentNsString = currentText as NSString
        
        // Create attributed text
        // CRITICAL FIX: Always create fresh attributed text from current text to ensure proper color reset
        // Don't reuse existing attributed text as it may have incorrect colors
        let attributedText = NSMutableAttributedString(string: currentText)
        
        // Ensure all text is black by default before applying mention highlights
        let fullRange = NSRange(location: 0, length: currentText.utf16.count)
        attributedText.addAttributes([.font: self.font, .foregroundColor: UIColor.black], range: fullRange)
        
        // Clean up invalid highlights (unless skipping cleanup)
        // IMPORTANT: When typing, highlights are already validated in handleTextInsertion
        // Only do cleanup here if explicitly requested (e.g., after paste or explicit refresh)
        let shouldCleanup = !skipCleanup && !skipCleanupOnNextChange
        if shouldCleanup {
            highlights = highlights.filter { (mentionName, highlightRange) in
                guard highlightRange.location + highlightRange.length <= currentNsString.length else {
                    return false
                }
                
                let rangeText = currentNsString.substring(with: highlightRange)
                
                // UI CHANGE: Mentions can be with "@" (old format) or without "@" (new format)
                let expectedMentionTextWithAt = "@\(mentionName)"
                let expectedMentionTextWithoutAt = mentionName
                let expectedLengthWithAt = expectedMentionTextWithAt.utf16.count
                let expectedLengthWithoutAt = expectedMentionTextWithoutAt.utf16.count
                
                let trimmedRangeText = rangeText.trimmingCharacters(in: .whitespacesAndNewlines)
                
                // Check if text matches (case-insensitive) - try both formats
                let textMatchesWithAt = trimmedRangeText.lowercased() == expectedMentionTextWithAt.lowercased()
                let textMatchesWithoutAt = trimmedRangeText.lowercased() == expectedMentionTextWithoutAt.lowercased()
                let textMatches = textMatchesWithAt || textMatchesWithoutAt
                
                // Determine which format we're using
                let isFormatWithAt = rangeText.hasPrefix("@")
                let expectedMentionText = isFormatWithAt ? expectedMentionTextWithAt : expectedMentionTextWithoutAt
                let expectedLength = isFormatWithAt ? expectedLengthWithAt : expectedLengthWithoutAt
                
                // CRITICAL FIX: If text matches, accept it regardless of what follows
                // This matches the behavior in display views where mentions are highlighted
                // even when followed by letters, numbers, punctuation, etc.
                if textMatches {
                    // Text matches the mention name - this is a valid mention
                    // Don't check what follows - allow letters, numbers, punctuation, etc.
                    return true
                }
                
                // Text doesn't match - reject this highlight
                return false
            }
        } else {
            // When skipping cleanup, still validate ranges are in bounds
            highlights = highlights.filter { (mentionName, highlightRange) in
                return highlightRange.location + highlightRange.length <= currentNsString.length
            }
        }
        
        // Apply highlighting to valid mentions
        // UI CHANGE: Mentions are now displayed WITHOUT "@" symbol, so we match against just the mention name
        for (mentionName, highlightRange) in highlights {
            // CRITICAL: Add bounds check to prevent crashes from invalid ranges
            guard highlightRange.location >= 0,
                  highlightRange.length >= 0,
                  highlightRange.location < currentNsString.length,
                  highlightRange.location + highlightRange.length <= currentText.utf16.count else {
                continue
            }
            
            if highlightRange.location + highlightRange.length <= currentText.utf16.count {
                let rangeText = currentNsString.substring(with: highlightRange)
                
                // UI CHANGE: Mentions can have "@" prefix (old format) or not (new format)
                // Check both formats for backward compatibility
                let expectedMentionTextWithAt = "@\(mentionName)"
                let expectedMentionTextWithoutAt = mentionName
                let expectedLengthWithAt = expectedMentionTextWithAt.utf16.count
                let expectedLengthWithoutAt = expectedMentionTextWithoutAt.utf16.count
                
                // Handle space insertion before/after mentions
                let trimmedText = rangeText.trimmingCharacters(in: .whitespacesAndNewlines)
                
                // Check if text matches with "@" (old format) or without "@" (new format)
                let textMatchesWithAt = trimmedText.lowercased() == expectedMentionTextWithAt.lowercased()
                let textMatchesWithoutAt = trimmedText.lowercased() == expectedMentionTextWithoutAt.lowercased()
                
                // CRITICAL FIX: Be lenient when range includes leading/trailing spaces
                if textMatchesWithAt || textMatchesWithoutAt {
                    // Text matches (case-insensitive), so this is a valid mention
                    // Apply highlighting regardless of exact range length
                    attributedText.addAttributes([
                        .foregroundColor: highlightColor,
                        .font: font
                    ], range: highlightRange)
                    continue
                }
                
                // Also handle partial matches with spaces
                let rangeWithoutLeadingSpaces = rangeText.trimmingCharacters(in: .whitespaces)
                let matchesWithAt = rangeWithoutLeadingSpaces.lowercased() == expectedMentionTextWithAt.lowercased()
                let matchesWithoutAt = rangeWithoutLeadingSpaces.lowercased() == expectedMentionTextWithoutAt.lowercased()
                
                if matchesWithAt || matchesWithoutAt {
                    // Apply highlighting
                    attributedText.addAttributes([
                        .foregroundColor: highlightColor,
                        .font: font
                    ], range: highlightRange)
                    continue
                }
                
                // Check for mention with trailing space
                let rangeWithPossibleSpace = rangeText
                let mentionWithSpaceWithAt = expectedMentionTextWithAt + " "
                let mentionWithSpaceWithoutAt = expectedMentionTextWithoutAt + " "
                
                if rangeWithPossibleSpace.lowercased() == mentionWithSpaceWithAt.lowercased() ||
                    rangeWithPossibleSpace.lowercased() == expectedMentionTextWithAt.lowercased() ||
                    rangeWithPossibleSpace.lowercased() == mentionWithSpaceWithoutAt.lowercased() ||
                    rangeWithPossibleSpace.lowercased() == expectedMentionTextWithoutAt.lowercased() {
                    // Apply highlighting
                    attributedText.addAttributes([
                        .foregroundColor: highlightColor,
                        .font: font
                    ], range: highlightRange)
                    continue
                }
                
                // FIX: Check if the mention exists within the range text (with or without "@")
                let searchText = rangeText.lowercased()
                let searchMentionWithAt = expectedMentionTextWithAt.lowercased()
                let searchMentionWithoutAt = expectedMentionTextWithoutAt.lowercased()
                
                if searchText.contains(searchMentionWithAt) || searchText.contains(searchMentionWithoutAt) {
                    // The mention text is contained within the range
                    // Try to find it with "@" first, then without
                    let mentionToFind = rangeText.contains("@") ? expectedMentionTextWithAt : expectedMentionTextWithoutAt
                    if let mentionRangeInText = rangeText.range(of: mentionToFind, options: .caseInsensitive) {
                        let startPos = rangeText.distance(from: rangeText.startIndex, to: mentionRangeInText.lowerBound)
                        let actualHighlightRange = NSRange(
                            location: highlightRange.location + startPos,
                            length: mentionToFind.utf16.count
                        )
                        
                        // Update the highlight range to be precise
                        if let index = highlights.firstIndex(where: { $0.0 == mentionName && $0.1 == highlightRange }) {
                            highlights[index].1 = actualHighlightRange
                        }
                        
                        // Apply highlighting to the precise range
                        attributedText.addAttributes([
                            .foregroundColor: highlightColor,
                            .font: font
                        ], range: actualHighlightRange)
                    }
                }
            }
        }
        
        // Always update attributed text to apply highlighting
        textView.attributedText = attributedText
        
        // CRITICAL: Restore cursor position immediately (synchronously) to prevent cursor jumps
        // Don't use async here as it causes cursor to jump to end then back
        textView.selectedRange = selectedRange
    }
    
    /// Rebuilds mentions from text (for paste operations)
    /// - Parameter allowFindUnknownMentions: If true, also finds mentions not in mentionIds
    func rebuildMentionsFromText(allowFindUnknownMentions: Bool = false) {
        guard let textView = textView else { return }
        
        let currentText = textView.text ?? ""
        let currentNsString = currentText as NSString
        var newHighlights: [(String, NSRange)] = []
        
        // CRITICAL FIX: Preserve existing mentions with their userIds FIRST
        // This ensures we don't lose userId information during rebuild
        var preservedMentions: [String: CommentMentionModel] = [:] // [lowercaseName: CommentMentionModel]
        
        // Build a map of existing mentions for quick lookup
        for mention in mentionIds {
            if let storedName = mention.name?.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces) {
                let lowercasedName = storedName.lowercased()
                preservedMentions[lowercasedName] = mention
            }
        }
        
        // CRITICAL FIX: Also include recently cut mentions in preservedMentions
        // This allows pasted mentions to be matched with their userIds
        debugPrint("""
        🔍 [MentionDebug] Before adding cut mentions to preservedMentions
        - recentlyCutMentionsCount: \(recentlyCutMentions.count)
        - recentlyCutMentionsKeys: \(Array(recentlyCutMentions.keys))
        - preservedMentionsCount: \(preservedMentions.count)
        - preservedMentionsKeys: \(Array(preservedMentions.keys))
        """)
        
        for (lowercaseName, mentionModel) in recentlyCutMentions {
            if preservedMentions[lowercaseName] == nil {
                preservedMentions[lowercaseName] = mentionModel
                debugPrint("""
                ✅ [MentionDebug] Added cut mention to preservedMentions
                - lowercaseName: \(lowercaseName)
                - userId: \(mentionModel.userId ?? "nil")
                - name: \(mentionModel.name ?? "nil")
                """)
            } else {
                debugPrint("""
                ⚠️ [MentionDebug] Cut mention already in preservedMentions
                - lowercaseName: \(lowercaseName)
                """)
            }
        }
        
        // Declare foundMentionNames outside the if/else so it's accessible for logging
        var foundMentionNames: Set<String> = []
        
        if !allowFindUnknownMentions {
            // Only preserve existing highlights WITH their userId information
            for (mentionName, existingRange) in highlights {
                if existingRange.location + existingRange.length <= currentNsString.length {
                    let rangeText = currentNsString.substring(with: existingRange)
                    // UI CHANGE: Mentions can be with "@" (old) or without "@" (new)
                    let expectedTextWithAt = "@\(mentionName)"
                    let expectedTextWithoutAt = mentionName
                    
                    if rangeText.lowercased() == expectedTextWithAt.lowercased() ||
                        rangeText.lowercased() == expectedTextWithoutAt.lowercased() {
                        // CRITICAL FIX: Always accept mentions that match the text, regardless of what follows
                        // This matches the behavior in display views where mentions are highlighted
                        // even when followed by letters, numbers, punctuation, etc.
                        let isValidMention = true
                        
                        if isValidMention {
                            newHighlights.append((mentionName, existingRange))
                        }
                    }
                }
            }
        } else {
            // IMPORTANT: First, find all mentions from existing mentionIds to preserve userIds
            // This ensures that when pasting, we preserve the userId information
            
            // CRITICAL FIX: Use preservedMentions map instead of iterating through mentionIds
            // This ensures we preserve userIds even if the mention appears multiple times
            for (lowercaseName, mentionModel) in preservedMentions {
                let storedName = (mentionModel.name ?? "").replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
                guard !storedName.isEmpty else { continue }
                
                let escapedName = NSRegularExpression.escapedPattern(for: storedName)
                // UI CHANGE: Search for mentions with "@" (old format) or without "@" (new format)
                // Try both patterns to handle backward compatibility
                // CRITICAL FIX: Match mentions regardless of what follows (like display views do)
                // Use negative lookbehind to ensure @ is not part of a word character before it
                let searchPatternWithAt = "(?<!\\w)@\(escapedName)"
                let searchPatternWithoutAt = "(?<!\\w)\(escapedName)"
                
                var allMatches: [NSTextCheckingResult] = []
                
                // Search for mentions with "@"
                if let exactRegex = try? NSRegularExpression(pattern: searchPatternWithAt, options: [.caseInsensitive]) {
                    let matches = exactRegex.matches(in: currentText, options: [], range: NSRange(location: 0, length: currentNsString.length))
                    allMatches.append(contentsOf: matches)
                }
                
                // Search for mentions without "@" (new format)
                if let exactRegex = try? NSRegularExpression(pattern: searchPatternWithoutAt, options: [.caseInsensitive]) {
                    let matches = exactRegex.matches(in: currentText, options: [], range: NSRange(location: 0, length: currentNsString.length))
                    allMatches.append(contentsOf: matches)
                }
                
                let exactMatches = allMatches
                
                for exactMatch in exactMatches {
                    let exactRange = exactMatch.range(at: 0)
                    
                    let hasOverlap = newHighlights.contains { existingRange in
                        let existing = existingRange.1
                        return (exactRange.location >= existing.location && exactRange.location < existing.location + existing.length) ||
                        (existing.location >= exactRange.location && existing.location < exactRange.location + exactRange.length)
                    }
                    guard !hasOverlap else { continue }
                    
                    // CRITICAL FIX: Always accept mentions found by regex, regardless of what follows
                    // This matches the behavior in display views where mentions are highlighted
                    // even when followed by letters, numbers, punctuation, etc.
                    let isValidMention = true
                    
                    if isValidMention {
                        newHighlights.append((storedName, exactRange))
                        foundMentionNames.insert(storedName.lowercased())
                    }
                }
            }
            
            // Also find unknown mentions when pasting (mentions not in mentionIds)
            // This handles cases where text is copied from another source
            findUnknownMentions(in: currentText, currentNsString: currentNsString, existingHighlights: &newHighlights, skipKnownMentions: foundMentionNames)
        }
        
        // Update tracking arrays
        // IMPORTANT: Preserve userId information when pasting mentions
        // When pasting, we need to match found mentions with existing mentionIds to preserve userIds
        var updatedMentionIds: [CommentMentionModel] = []
        var updatedTagPersons: [String] = []
        var updatedTaggedIds: [String] = []
        
        for (mentionName, _) in newHighlights {
            let lowercaseName = mentionName.lowercased()
            
            // CRITICAL FIX: First check preserved mentions (from existing mentionIds and recently cut mentions)
            if let existingMention = preservedMentions[lowercaseName] {
                // Found existing mention with userId - preserve it
                if !updatedTagPersons.contains(where: { $0.lowercased() == mentionName.lowercased() }) {
                    updatedTagPersons.append(mentionName)
                    updatedMentionIds.append(existingMention) // Preserve the mention with userId
                    if let userId = existingMention.userId, !userId.isEmpty {
                        updatedTaggedIds.append(userId)
                    }
                    // Remove from recentlyCutMentions since it's been restored
                    recentlyCutMentions.removeValue(forKey: lowercaseName)
                }
            } else {
                // Unknown mention - only add if it looks like a valid name
                // Reject short lowercase words that are likely random text
                let isShortLowercase = mentionName.count < 4 && mentionName == mentionName.lowercased()
                let hasUppercase = mentionName.rangeOfCharacter(from: CharacterSet.uppercaseLetters) != nil
                
                // Only add if it has uppercase letters (real name) or is long enough
                if !isShortLowercase && (hasUppercase || mentionName.count >= 4) {
                    if !updatedTagPersons.contains(where: { $0.lowercased() == mentionName.lowercased() }) {
                        updatedTagPersons.append(mentionName)
                        // For unknown mentions found in pasted text, create a mention model
                        // Even if userId is empty, we need to add it to mentionIds so it can be displayed
                        // The server will handle validation, but we need it for display purposes
                        let newMention = CommentMentionModel(userId: "", name: "@\(mentionName)")
                        updatedMentionIds.append(newMention)
                        // Don't add empty userId to taggedIds to prevent server errors
                    }
                }
            }
        }
        
        // CRITICAL FIX: Check if we missed any preserved mentions
        // This can happen if a mention's name has changed case or formatting
        for (lowercaseName, mentionModel) in preservedMentions {
            let alreadyAdded = updatedMentionIds.contains {
                ($0.name?.replacingOccurrences(of: "@", with: "").lowercased() ?? "") == lowercaseName
            }
            
            if !alreadyAdded, let originalName = mentionModel.name?.replacingOccurrences(of: "@", with: "") {
                // Try to find this mention in the text with different case/spacing
                let escapedName = NSRegularExpression.escapedPattern(for: originalName)
                // CRITICAL FIX: Match mentions regardless of what follows (like display views do)
                // Use negative lookbehind to ensure @ is not part of a word character before it
                let searchPattern = "(?<!\\w)@\(escapedName)"
                
                if let regex = try? NSRegularExpression(pattern: searchPattern, options: [.caseInsensitive]) {
                    let matches = regex.matches(in: currentText, options: [], range: NSRange(location: 0, length: currentNsString.length))
                    
                    for match in matches {
                        let matchRange = match.range(at: 0)
                        let matchedText = currentNsString.substring(with: matchRange)
                        let matchedName = matchedText.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
                        
                        // Check if this is already in newHighlights
                        let alreadyHighlighted = newHighlights.contains { $0.0.lowercased() == matchedName.lowercased() }
                        
                        if !alreadyHighlighted {
                            newHighlights.append((matchedName, matchRange))
                            updatedTagPersons.append(matchedName)
                            updatedMentionIds.append(mentionModel)
                            if let userId = mentionModel.userId, !userId.isEmpty {
                                updatedTaggedIds.append(userId)
                            }
                        }
                    }
                }
            }
        }
        
        // Update the arrays
        mentionIds = updatedMentionIds
        tagPersons = updatedTagPersons
        taggedIds = updatedTaggedIds
        
        highlights = newHighlights
        highlights.sort(by: { $0.1.location < $1.1.location })
        refresh()
    }
    
    /// Clears all mentions
    func clear() {
        highlights.removeAll()
        mentionIds.removeAll()
        tagPersons.removeAll()
        taggedIds.removeAll()
        refresh()
    }
    
    /// Removes mention metadata only when no highlighted occurrence remains.
    /// This protects duplicate mentions: removing one occurrence should not
    /// remove tracking data if another mention with the same name is still present.
    func removeMentionMetadataIfUnused(mentionName: String) {
        let normalized = mentionName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !normalized.isEmpty else { return }
        
        let hasRemainingOccurrence = highlights.contains {
            $0.0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == normalized
        }
        
        guard !hasRemainingOccurrence else { return }
        
        if let tagIndex = tagPersons.firstIndex(where: {
            $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() == normalized
        }) {
            tagPersons.remove(at: tagIndex)
            if tagIndex < mentionIds.count {
                mentionIds.remove(at: tagIndex)
            }
            if tagIndex < taggedIds.count {
                taggedIds.remove(at: tagIndex)
            }
        }
    }
    
    /// Stores mention context (name + userId) for the given selection. Call when user copies or cuts
    /// so that on paste we can restore userIds. Replaces any previous copied/cut context.
    func storeMentionContextForSelection(range: NSRange) {
        recentlyCutMentions.removeAll()
        let selStart = range.location
        let selEnd = range.location + range.length
        for (mentionName, highlightRange) in highlights {
            let hStart = highlightRange.location
            let hEnd = highlightRange.location + highlightRange.length
            let overlaps = selStart < hEnd && selEnd > hStart
            guard overlaps else { continue }
            let lowercaseName = mentionName.lowercased()
            if let model = mentionIds.first(where: { ($0.name?.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces).lowercased() ?? "") == lowercaseName }) {
                recentlyCutMentions[lowercaseName] = model
            }
        }
    }
    
    /// Clears the temporary copied/cut mention context. Call when navigating away from the comment screen.
    func clearCopiedOrCutContext() {
        recentlyCutMentions.removeAll()
    }
    
    // MARK: - Private Methods
    
    private func handleTextInsertion(range: NSRange, replacementText: String, currentText: String, currentNsString: NSString) {
        // Detect paste operation (both copy and cut)
        let pasteboardText = UIPasteboard.general.string ?? ""
        let isLargeInsertion = replacementText.utf16.count > 3
        let matchesPasteboard = !pasteboardText.isEmpty &&
        (replacementText.contains(pasteboardText) || pasteboardText.contains(replacementText))
        let isPasteOperation = isLargeInsertion || matchesPasteboard
        // Build a map of mention names to their userIds before adjustment
        var mentionUserIdMap: [String: String] = [:] // [mentionName: userId]
        for (index, mentionName) in tagPersons.enumerated() {
            if index < mentionIds.count {
                let mention = mentionIds[index]
                // Use the mention name from mentionIds to ensure consistency
                let nameFromMention = mention.name?.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces) ?? mentionName
                mentionUserIdMap[nameFromMention.lowercased()] = mention.userId ?? ""
                if mention.userId == nil || mention.userId?.isEmpty == true {
                    debugPrint("""
                           🪲 [MentionDebug] mentionUserIdMap building EMPTY userId
                           - mentionName: \(mentionName)
                           - nameFromMention: \(nameFromMention)
                           - mentionIdsIndex: \(index)
                           """)
                }
            } else if index < taggedIds.count {
                // Fallback to taggedIds array
                mentionUserIdMap[mentionName.lowercased()] = taggedIds[index]
            }
        }
        // Adjust highlights for text insertion
        var adjustedHighlights: [(String, NSRange)] = []
        
        for (mentionName, oldRange) in highlights {
            let mentionStart = oldRange.location
            let mentionEnd = oldRange.location + oldRange.length
            let insertStart = range.location
            let insertEnd = range.location + range.length
            
            // CRITICAL FIX: When insertEnd == mentionStart, it's considered "before" not "overlap"
            // This handles cases like typing a comma right before a mention
            let overlaps = insertStart < mentionEnd && insertEnd > mentionStart
            let isExactlyBefore = insertEnd == mentionStart
            
            if overlaps && !isExactlyBefore {
                let isCompletelyInside = insertStart > mentionStart && insertEnd < mentionEnd
                
                // CRITICAL FIX: When user selects part of a mention and types/deletes,
                // we need to remove the entire mention, not just the highlight
                // Check if selection overlaps with mention (user selected part of mention)
                let selectionOverlapsMention = insertStart < mentionEnd && insertEnd > mentionStart
                
                if isCompletelyInside || selectionOverlapsMention {
                    // Text inserted inside mention or selection overlaps mention - remove entire mention
                    // The text view will handle the replacement, we just remove the highlight
                    continue
                } else if insertEnd <= mentionStart {
                    // Insertion before mention - shift forward
                    let lengthDiff = replacementText.utf16.count - range.length
                    let newLocation = max(0, oldRange.location + lengthDiff)
                    
                    // UI CHANGE: Mentions can be with "@" (old format) or without "@" (new format)
                    let expectedTextWithAt = "@\(mentionName)"
                    let expectedTextWithoutAt = mentionName
                    
                    // Try to find mention with "@" first, then without "@"
                    var foundRange: NSRange? = nil
                    var foundLength: Int = 0
                    
                    // Try with "@"
                    if newLocation + expectedTextWithAt.utf16.count <= currentNsString.length {
                        let actualText = currentNsString.substring(with: NSRange(location: newLocation, length: expectedTextWithAt.utf16.count))
                        if actualText.lowercased() == expectedTextWithAt.lowercased() {
                            foundRange = NSRange(location: newLocation, length: expectedTextWithAt.utf16.count)
                            foundLength = expectedTextWithAt.utf16.count
                        }
                    }
                    
                    // Try without "@" if not found
                    if foundRange == nil && newLocation + expectedTextWithoutAt.utf16.count <= currentNsString.length {
                        let actualText = currentNsString.substring(with: NSRange(location: newLocation, length: expectedTextWithoutAt.utf16.count))
                        if actualText.lowercased() == expectedTextWithoutAt.lowercased() {
                            foundRange = NSRange(location: newLocation, length: expectedTextWithoutAt.utf16.count)
                            foundLength = expectedTextWithoutAt.utf16.count
                        }
                    }
                    
                    if let newRange = foundRange {
                        // Exact match found at new location
                        var finalRange = newRange
                        
                        // Check for trailing space
                        if finalRange.location + finalRange.length < currentNsString.length {
                            let charAfter = currentNsString.substring(with: NSRange(location: finalRange.location + finalRange.length, length: 1))
                            if charAfter == " " {
                                finalRange.length += 1 // Include trailing space
                            }
                        }
                        
                        adjustedHighlights.append((mentionName, finalRange))
                    } else {
                        // FIX: Even if not exact match, try to find the mention in a broader search
                        let searchStart = max(0, newLocation - 5)
                        let searchEnd = min(currentNsString.length, newLocation + max(expectedTextWithAt.utf16.count, expectedTextWithoutAt.utf16.count) + 10)
                        
                        // CRITICAL FIX: Ensure searchEnd >= searchStart to prevent negative length (which wraps to huge number)
                        guard searchEnd >= searchStart else {
                            // If we can't find it, preserve the shifted range
                            let newRange = NSRange(location: newLocation, length: oldRange.length)
                            if newRange.location + newRange.length <= currentNsString.length {
                                adjustedHighlights.append((mentionName, newRange))
                            }
                            continue
                        }
                        
                        let searchRange = NSRange(location: searchStart, length: searchEnd - searchStart)
                        
                        if searchRange.location + searchRange.length <= currentNsString.length {
                            let searchText = currentNsString.substring(with: searchRange)
                            
                            // Try both formats
                            var foundMentionRange: Range<String.Index>? = nil
                            var foundMentionLength: Int = 0
                            
                            if let mentionRangeInSearch = searchText.range(of: expectedTextWithAt, options: .caseInsensitive) {
                                foundMentionRange = mentionRangeInSearch
                                foundMentionLength = expectedTextWithAt.utf16.count
                            } else if let mentionRangeInSearch = searchText.range(of: expectedTextWithoutAt, options: .caseInsensitive) {
                                foundMentionRange = mentionRangeInSearch
                                foundMentionLength = expectedTextWithoutAt.utf16.count
                            }
                            
                            if let mentionRangeInSearch = foundMentionRange {
                                let mentionStartInSearch = searchText.distance(from: searchText.startIndex, to: mentionRangeInSearch.lowerBound)
                                let actualLocation = searchStart + mentionStartInSearch
                                
                                var newRange = NSRange(location: actualLocation, length: foundMentionLength)
                                
                                // Check for trailing space
                                if newRange.location + newRange.length < currentNsString.length {
                                    let charAfter = currentNsString.substring(with: NSRange(location: newRange.location + newRange.length, length: 1))
                                    if charAfter == " " {
                                        newRange.length += 1 // Include trailing space
                                    }
                                }
                                
                                adjustedHighlights.append((mentionName, newRange))
                            } else {
                                // If we can't find it, preserve the shifted range as-is
                                // The validation later will filter it out if invalid
                                let newRange = NSRange(location: newLocation, length: oldRange.length)
                                if newRange.location + newRange.length <= currentNsString.length {
                                    adjustedHighlights.append((mentionName, newRange))
                                }
                            }
                        }
                    }
                } else if insertStart >= mentionEnd {
                    // Insertion after mention - keep unchanged
                    if oldRange.location + oldRange.length <= currentNsString.length {
                        adjustedHighlights.append((mentionName, oldRange))
                    }
                } else {
                    // Partial overlap - remove to be safe
                    continue
                }
            } else {
                // No overlap (or exactly before)
                if insertEnd <= mentionStart || isExactlyBefore {
                    // Before mention - shift forward (same logic as above)
                    let lengthDiff = replacementText.utf16.count - range.length
                    let newLocation = max(0, oldRange.location + lengthDiff)
                    
                    // UI CHANGE: Mentions can be with "@" (old format) or without "@" (new format)
                    let expectedTextWithAt = "@\(mentionName)"
                    let expectedTextWithoutAt = mentionName
                    
                    // Try to find mention with "@" first, then without "@"
                    var foundRange: NSRange? = nil
                    var foundLength: Int = 0
                    
                    // Try with "@"
                    if newLocation + expectedTextWithAt.utf16.count <= currentNsString.length {
                        let actualText = currentNsString.substring(with: NSRange(location: newLocation, length: expectedTextWithAt.utf16.count))
                        if actualText.lowercased() == expectedTextWithAt.lowercased() {
                            foundRange = NSRange(location: newLocation, length: expectedTextWithAt.utf16.count)
                            foundLength = expectedTextWithAt.utf16.count
                        }
                    }
                    
                    // Try without "@" if not found
                    if foundRange == nil && newLocation + expectedTextWithoutAt.utf16.count <= currentNsString.length {
                        let actualText = currentNsString.substring(with: NSRange(location: newLocation, length: expectedTextWithoutAt.utf16.count))
                        if actualText.lowercased() == expectedTextWithoutAt.lowercased() {
                            foundRange = NSRange(location: newLocation, length: expectedTextWithoutAt.utf16.count)
                            foundLength = expectedTextWithoutAt.utf16.count
                        }
                    }
                    
                    if let newRange = foundRange {
                        // Exact match found at new location
                        var finalRange = newRange
                        
                        // Check for trailing space
                        if finalRange.location + finalRange.length < currentNsString.length {
                            let charAfter = currentNsString.substring(with: NSRange(location: finalRange.location + finalRange.length, length: 1))
                            if charAfter == " " {
                                finalRange.length += 1 // Include trailing space
                            }
                        }
                        
                        adjustedHighlights.append((mentionName, finalRange))
                    } else {
                        // Look for the mention in a broader search
                        let searchStart = max(0, newLocation - 5)
                        let searchEnd = min(currentNsString.length, newLocation + max(expectedTextWithAt.utf16.count, expectedTextWithoutAt.utf16.count) + 10)
                        
                        // CRITICAL FIX: Ensure searchEnd >= searchStart to prevent negative length (which wraps to huge number)
                        guard searchEnd >= searchStart else {
                            // If we can't find it, preserve the shifted range
                            let newRange = NSRange(location: newLocation, length: oldRange.length)
                            if newRange.location + newRange.length <= currentNsString.length {
                                adjustedHighlights.append((mentionName, newRange))
                            }
                            continue
                        }
                        
                        let searchRange = NSRange(location: searchStart, length: searchEnd - searchStart)
                        
                        if searchRange.location + searchRange.length <= currentNsString.length {
                            let searchText = currentNsString.substring(with: searchRange)
                            
                            // Find the mention in the search text - try both formats
                            var foundMentionRange: Range<String.Index>? = nil
                            var foundMentionLength: Int = 0
                            
                            if let mentionRangeInSearch = searchText.range(of: expectedTextWithAt, options: .caseInsensitive) {
                                foundMentionRange = mentionRangeInSearch
                                foundMentionLength = expectedTextWithAt.utf16.count
                            } else if let mentionRangeInSearch = searchText.range(of: expectedTextWithoutAt, options: .caseInsensitive) {
                                foundMentionRange = mentionRangeInSearch
                                foundMentionLength = expectedTextWithoutAt.utf16.count
                            }
                            
                            if let mentionRangeInSearch = foundMentionRange {
                                let mentionStartInSearch = searchText.distance(from: searchText.startIndex, to: mentionRangeInSearch.lowerBound)
                                let actualLocation = searchStart + mentionStartInSearch
                                
                                var newRange = NSRange(location: actualLocation, length: foundMentionLength)
                                
                                // Check for trailing space
                                if newRange.location + newRange.length < currentNsString.length {
                                    let charAfter = currentNsString.substring(with: NSRange(location: newRange.location + newRange.length, length: 1))
                                    if charAfter == " " {
                                        newRange.length += 1 // Include trailing space
                                    }
                                }
                                
                                adjustedHighlights.append((mentionName, newRange))
                            } else {
                                // If we can't find it, try to preserve the mention by searching more broadly
                                // CRITICAL FIX: Don't just use oldRange.length - search for the actual mention
                                let searchStart = max(0, newLocation - 10)
                                let searchEnd = min(currentNsString.length, newLocation + max(expectedTextWithAt.utf16.count, expectedTextWithoutAt.utf16.count) + 20)
                                
                                guard searchEnd >= searchStart else {
                                    // If search range is invalid, skip this mention (it will be rebuilt if valid)
                                    continue
                                }
                                
                                let searchRange = NSRange(location: searchStart, length: searchEnd - searchStart)
                                if searchRange.location + searchRange.length <= currentNsString.length {
                                    let searchText = currentNsString.substring(with: searchRange)
                                    
                                    // Try to find the mention in the broader search
                                    var foundMentionRange: Range<String.Index>? = nil
                                    var foundMentionLength: Int = 0
                                    
                                    if let mentionRangeInSearch = searchText.range(of: expectedTextWithoutAt, options: .caseInsensitive) {
                                        foundMentionRange = mentionRangeInSearch
                                        foundMentionLength = expectedTextWithoutAt.utf16.count
                                    } else if let mentionRangeInSearch = searchText.range(of: expectedTextWithAt, options: .caseInsensitive) {
                                        foundMentionRange = mentionRangeInSearch
                                        foundMentionLength = expectedTextWithAt.utf16.count
                                    }
                                    
                                    if let mentionRangeInSearch = foundMentionRange {
                                        let mentionStartInSearch = searchText.distance(from: searchText.startIndex, to: mentionRangeInSearch.lowerBound)
                                        let actualLocation = searchStart + mentionStartInSearch
                                        
                                        var newRange = NSRange(location: actualLocation, length: foundMentionLength)
                                        
                                        // Check for trailing space
                                        if newRange.location + newRange.length < currentNsString.length {
                                            let charAfter = currentNsString.substring(with: NSRange(location: newRange.location + newRange.length, length: 1))
                                            if charAfter == " " {
                                                newRange.length += 1
                                            }
                                        }
                                        
                                        adjustedHighlights.append((mentionName, newRange))
                                    } else {
                                        // If still not found, preserve the shifted range with original length
                                        // The lenient validation will handle it
                                        let newRange = NSRange(location: newLocation, length: oldRange.length)
                                        if newRange.location + newRange.length <= currentNsString.length {
                                            adjustedHighlights.append((mentionName, newRange))
                                        }
                                    }
                                } else {
                                    // If search range is invalid, preserve shifted range
                                    let newRange = NSRange(location: newLocation, length: oldRange.length)
                                    if newRange.location + newRange.length <= currentNsString.length {
                                        adjustedHighlights.append((mentionName, newRange))
                                    }
                                }
                            }
                        }
                    }
                } else {
                    // After mention - keep unchanged
                    if oldRange.location + oldRange.length <= currentNsString.length {
                        adjustedHighlights.append((mentionName, oldRange))
                    }
                }
            }
        }
        
        // Apply lenient validation when typing before mentions
        // This prevents flickering when ranges are slightly off
        let beforeFilterCount = adjustedHighlights.count
        highlights = adjustedHighlights.filter { (mentionName, highlightRange) in
            // CRITICAL: Validate range bounds to prevent crashes
            guard highlightRange.location >= 0,
                  highlightRange.length >= 0,
                  highlightRange.location < currentNsString.length,
                  highlightRange.location + highlightRange.length <= currentNsString.length else {
                return false
            }
            
            // When typing before mentions, be very lenient
            // This is the key fix - don't be too strict during text insertion
            if skipCleanupOnNextChange {
                return true
            }
            
            // CRITICAL FIX: During text insertion, be very lenient with validation
            // This prevents valid mentions from being removed when typing before/after them
            // Just check if the mention name exists in the text at that location (with some tolerance)
            if highlightRange.location + highlightRange.length <= currentNsString.length {
                let rangeText = currentNsString.substring(with: highlightRange)
                let trimmedText = rangeText.trimmingCharacters(in: .whitespacesAndNewlines)
                
                let expectedTextWithAt = "@\(mentionName)"
                let expectedTextWithoutAt = mentionName
                
                // Check if trimmed text matches either format
                let matchesWithAt = trimmedText.lowercased() == expectedTextWithAt.lowercased()
                let matchesWithoutAt = trimmedText.lowercased() == expectedTextWithoutAt.lowercased()
                
                if matchesWithAt || matchesWithoutAt {
                    // Text matches exactly, allow it (with lenient length check for trailing spaces)
                    let expectedLength = matchesWithAt ? expectedTextWithAt.utf16.count : expectedTextWithoutAt.utf16.count
                    let rangeLength = highlightRange.length
                    
                    // Be lenient: allow range to be +/- 5 characters from expected
                    // This covers trailing spaces and minor adjustments
                    if rangeLength >= expectedLength - 5 && rangeLength <= expectedLength + 5 {
                        return true
                    }
                }
                
                // CRITICAL FIX: Be very lenient - check if the mention name exists in the range text
                // This handles cases where there's a comma, space, or other character before/after
                // This is especially important when typing before a mention
                let rangeTextLower = rangeText.lowercased()
                let mentionNameLower = mentionName.lowercased()
                
                // Check if mention name exists in range (allows for punctuation/spaces before/after)
                if rangeTextLower.contains(mentionNameLower) {
                    // The mention name exists in the range - this is valid even if there are extra characters
                    // But verify it's not just a partial match (e.g., "Alex" matching "Alexa")
                    // Check if the mention appears as a complete word or at the start/end
                    let mentionIndex = rangeTextLower.range(of: mentionNameLower)
                    if let index = mentionIndex {
                        let beforeChar = index.lowerBound > rangeTextLower.startIndex ? 
                            rangeTextLower[rangeTextLower.index(before: index.lowerBound)] : nil
                        let afterChar = index.upperBound < rangeTextLower.endIndex ? 
                            rangeTextLower[rangeTextLower.index(after: index.upperBound)] : nil
                        
                        // Allow if mention is at start/end of range, or surrounded by non-letter characters
                        let isAtStart = index.lowerBound == rangeTextLower.startIndex
                        let isAtEnd = index.upperBound == rangeTextLower.endIndex
                        let beforeIsNonLetter = beforeChar == nil || !CharacterSet.letters.contains(beforeChar!.unicodeScalars.first!)
                        let afterIsNonLetter = afterChar == nil || !CharacterSet.letters.contains(afterChar!.unicodeScalars.first!)
                        
                        if isAtStart || isAtEnd || (beforeIsNonLetter && afterIsNonLetter) {
                            return true
                        }
                    }
                }
                
                // Also check with @ format
                if rangeTextLower.contains(expectedTextWithAt.lowercased()) ||
                   rangeTextLower.contains(expectedTextWithoutAt.lowercased()) {
                    return true
                }
            }
            
            return false
        }
        
        // After adjusting highlights, ensure userIds are preserved
        var updatedTagPersons: [String] = []
        var updatedTaggedIds: [String] = []
        var updatedMentionIds: [CommentMentionModel] = []
        
        for (mentionName, _) in highlights {
            let lowercaseName = mentionName.lowercased()
            let userId = mentionUserIdMap[lowercaseName] ?? ""
            if userId == nil || userId.isEmpty == true {
                debugPrint("""
                    🪲 [MentionDebug] userId LOST during handleTextInsertion
                    - mentionName: \(mentionName)
                    - lowercaseKey: \(lowercaseName)
                    - isPasteOperation: \(isPasteOperation)
                    - mentionUserIdMapKeys: \(Array(mentionUserIdMap.keys))
                    """)
            }
            
            let safeUserId = userId
            if !updatedTagPersons.contains(where: { $0.lowercased() == lowercaseName }) {
                updatedTagPersons.append(mentionName)
                updatedTaggedIds.append(safeUserId)
                updatedMentionIds.append(CommentMentionModel(userId: safeUserId, name: "@\(mentionName)"))
            }
        }
        
        // Update arrays
        tagPersons = updatedTagPersons
        taggedIds = updatedTaggedIds
        mentionIds = updatedMentionIds
        
        // Handle paste operation
        if isPasteOperation {
            debugPrint("""
                    📋 [MentionDebug] Paste detected BEFORE rebuild
                    - text: \(self.textView?.text ?? "")
                    - tagPersons: \(self.tagPersons)
                    - taggedIds: \(self.taggedIds)
                    - mentionIds: \(self.mentionIds.map { "\($0.name ?? ""):\($0.userId ?? "nil")" })
                    """)
            DispatchQueue.main.async { [weak self] in
                guard let self = self else { return }
                self.rebuildMentionsFromText(allowFindUnknownMentions: true)
            }
        }
    }
    
    
    private func handleTextDeletion(range: NSRange, currentText: String, currentNsString: NSString) {
        var newHighlights: [(String, NSRange)] = []
        var mentionsToRemove: [String] = []
        
        var mentionUserIdMap: [String: String] = [:] // [mentionName: userId]
        for (index, mentionName) in tagPersons.enumerated() {
            if index < mentionIds.count {
                let mention = mentionIds[index]
                // Use the mention name from mentionIds to ensure consistency
                let nameFromMention = mention.name?.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces) ?? mentionName
                mentionUserIdMap[nameFromMention.lowercased()] = mention.userId ?? ""
            } else if index < taggedIds.count {
                // Fallback to taggedIds array
                mentionUserIdMap[mentionName.lowercased()] = taggedIds[index]
            }
        }
        
        for (mentionName, oldRange) in highlights {
            if range.location >= oldRange.location + oldRange.length {
                // Deletion after mention - keep unchanged
                newHighlights.append((mentionName, oldRange))
            } else if range.location >= oldRange.location && range.location < oldRange.location + oldRange.length {
                // Deletion inside mention - remove entire mention
                // CRITICAL FIX: When user selects part of mention and hits backspace,
                // we want to remove the whole mention, not just the selected part
                mentionsToRemove.append(mentionName)
                continue
            } else {
                // Deletion before mention
                if range.location + range.length > oldRange.location {
                    // Overlaps with mention - remove entire mention
                    // CRITICAL FIX: When selection overlaps with mention, remove whole mention
                    mentionsToRemove.append(mentionName)
                    continue
                } else {
                    // Shift mention backward
                    let newLocation = max(0, oldRange.location - range.length)
                    let newRange = NSRange(location: newLocation, length: oldRange.length)
                    
                    // CRITICAL FIX: Verify the mention still exists at the new location
                    // After shifting, the mention might not be at the exact location anymore
                    // Search for it in a broader range to find the actual location
                    let expectedTextWithAt = "@\(mentionName)"
                    let expectedTextWithoutAt = mentionName
                    var foundRange: NSRange? = nil
                    
                    // Search in a broader range around the expected location
                    let searchStart = max(0, newLocation - 5)
                    let searchEnd = min(currentNsString.length, newLocation + max(expectedTextWithAt.utf16.count, expectedTextWithoutAt.utf16.count) + 10)
                    
                    guard searchEnd >= searchStart else {
                        // If search range is invalid, preserve the shifted range
                        // The lenient validation will handle it
                        newHighlights.append((mentionName, newRange))
                        continue
                    }
                    
                    let searchRange = NSRange(location: searchStart, length: searchEnd - searchStart)
                    if searchRange.location + searchRange.length <= currentNsString.length {
                        let searchText = currentNsString.substring(with: searchRange)
                        
                        // Try to find the mention in the search text
                        var foundMentionRange: Range<String.Index>? = nil
                        var foundMentionLength: Int = 0
                        
                        if let mentionRangeInSearch = searchText.range(of: expectedTextWithoutAt, options: .caseInsensitive) {
                            foundMentionRange = mentionRangeInSearch
                            foundMentionLength = expectedTextWithoutAt.utf16.count
                        } else if let mentionRangeInSearch = searchText.range(of: expectedTextWithAt, options: .caseInsensitive) {
                            foundMentionRange = mentionRangeInSearch
                            foundMentionLength = expectedTextWithAt.utf16.count
                        }
                        
                        if let mentionRangeInSearch = foundMentionRange {
                            let mentionStartInSearch = searchText.distance(from: searchText.startIndex, to: mentionRangeInSearch.lowerBound)
                            let actualLocation = searchStart + mentionStartInSearch
                            
                            var finalRange = NSRange(location: actualLocation, length: foundMentionLength)
                            
                            // Check for trailing space
                            if finalRange.location + finalRange.length < currentNsString.length {
                                let charAfter = currentNsString.substring(with: NSRange(location: finalRange.location + finalRange.length, length: 1))
                                if charAfter == " " {
                                    finalRange.length += 1
                                }
                            }
                            
                            newHighlights.append((mentionName, finalRange))
                        } else {
                            // If not found, preserve the shifted range - lenient validation will handle it
                            newHighlights.append((mentionName, newRange))
                        }
                    } else {
                        // If search range is invalid, preserve the shifted range
                        newHighlights.append((mentionName, newRange))
                    }
                }
            }
        }
        
        highlights = newHighlights
        
        // Remove from tracking arrays
        var updatedTagPersons: [String] = []
        var updatedTaggedIds: [String] = []
        var updatedMentionIds: [CommentMentionModel] = []
        
        // CRITICAL FIX: Before removing mentions, cache them for potential paste operations
        // This preserves userId information when text is cut and then pasted back.
        // Use case-insensitive, trimmed name match so we find the model even if tagPersons/highlights differ slightly.
        for mentionName in mentionsToRemove {
            let normalized = mentionName.trimmingCharacters(in: .whitespaces).lowercased()
            // Find CommentMentionModel by name match (don't rely on tagPersons.firstIndex which can fail on spacing/case)
            guard let mention = mentionIds.first(where: { model in
                let n = (model.name ?? "").replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces).lowercased()
                return n == normalized
            }) else { continue }
            recentlyCutMentions[normalized] = mention
            debugPrint("""
            ✂️ [MentionDebug] Cached CUT mention
            - name: \(mentionName)
            - lowercaseKey: \(normalized)
            -             userId: \(mention.userId ?? "nil")
            """)
        }
        // Removal from tagPersons/mentionIds/taggedIds is done below by rebuilding from remaining highlights
        
        // Rebuild arrays from remaining highlights, preserving userIds
        for (mentionName, _) in highlights {
            let lowercaseName = mentionName.lowercased()
            let userId = mentionUserIdMap[lowercaseName] ?? ""
            
            if !updatedTagPersons.contains(where: { $0.lowercased() == lowercaseName }) {
                updatedTagPersons.append(mentionName)
                updatedTaggedIds.append(userId)
                updatedMentionIds.append(CommentMentionModel(userId: userId, name: "@\(mentionName)"))
            }
        }
        
        // Update arrays
        tagPersons = updatedTagPersons
        taggedIds = updatedTaggedIds
        mentionIds = updatedMentionIds
        
    }
    
    private func adjustHighlightsForReplacement(range: NSRange, lengthDifference: Int) {
        highlights = highlights.compactMap { (name, oldRange) in
            if oldRange.location >= range.location + range.length {
                // After replacement - shift forward
                return (name, NSRange(location: oldRange.location + lengthDifference, length: oldRange.length))
            } else if oldRange.location + oldRange.length <= range.location {
                // Before replacement - keep unchanged
                return (name, oldRange)
            }
            // Overlaps with replacement - skip (will be replaced)
            return nil
        }
    }
    
    private func isValidHighlight(mentionName: String, range: NSRange, in nsString: NSString) -> Bool {
        // CRITICAL: Validate range bounds to prevent crashes
        guard range.location >= 0,
              range.length >= 0,
              range.location < nsString.length,
              range.location + range.length <= nsString.length else {
            return false
        }
        
        let rangeText = nsString.substring(with: range)
        
        // FIX: Trim whitespace first to handle spaces before/after mention
        let trimmedText = rangeText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        let expectedMentionTextWithAt = "@\(mentionName)"
        let expectedMentionTextWithoutAt = mentionName
        
        // Check if text matches (case-insensitive, ignoring surrounding whitespace)
        // Try both formats
        let textMatchesWithAt = trimmedText.lowercased() == expectedMentionTextWithAt.lowercased()
        let textMatchesWithoutAt = trimmedText.lowercased() == expectedMentionTextWithoutAt.lowercased()
        let textMatches = textMatchesWithAt || textMatchesWithoutAt
        
        // FIX: Be more lenient - allow for spaces in the range
        // The range might include a leading space if inserted before the mention
        let rangeWithoutLeadingSpaces = rangeText.trimmingLeadingSpaces()
        let matchesWithAt = rangeWithoutLeadingSpaces.lowercased() == expectedMentionTextWithAt.lowercased()
        let matchesWithoutAt = rangeWithoutLeadingSpaces.lowercased() == expectedMentionTextWithoutAt.lowercased()
        let textMatchesWithLeadingSpaces = matchesWithAt || matchesWithoutAt
        
        // Also check if the mention exists within the range text (for multiple spaces)
        let mentionExistsInRange = rangeText.lowercased().contains(expectedMentionTextWithAt.lowercased()) ||
                                   rangeText.lowercased().contains(expectedMentionTextWithoutAt.lowercased())
        
        // CRITICAL FIX: After deletion, ranges might be shifted and not match exactly
        // Check if the mention name exists in the text at/near the range location
        // This is especially important when other text is deleted and ranges shift
        let mentionNameLower = mentionName.lowercased()
        let rangeTextLower = rangeText.lowercased()
        let mentionNameExistsInRange = rangeTextLower.contains(mentionNameLower)
        
        // If mention name exists in range, verify it's a valid match (not just partial)
        if mentionNameExistsInRange {
            // Check if it's at the start or end of range, or surrounded by non-letter characters
            if let mentionIndex = rangeTextLower.range(of: mentionNameLower) {
                let isAtStart = mentionIndex.lowerBound == rangeTextLower.startIndex
                let isAtEnd = mentionIndex.upperBound == rangeTextLower.endIndex
                
                // If at start/end, it's likely valid
                if isAtStart || isAtEnd {
                    return true
                }
                
                // Check surrounding characters
                let beforeChar = mentionIndex.lowerBound > rangeTextLower.startIndex ? 
                    rangeTextLower[rangeTextLower.index(before: mentionIndex.lowerBound)] : nil
                let afterChar = mentionIndex.upperBound < rangeTextLower.endIndex ? 
                    rangeTextLower[rangeTextLower.index(after: mentionIndex.upperBound)] : nil
                
                let beforeIsNonLetter = beforeChar == nil || !CharacterSet.letters.contains(beforeChar!.unicodeScalars.first!)
                let afterIsNonLetter = afterChar == nil || !CharacterSet.letters.contains(afterChar!.unicodeScalars.first!)
                
                if beforeIsNonLetter && afterIsNonLetter {
                    return true
                }
            }
        }
        
        // CRITICAL FIX: Also check if the mention exists in the text at the range location
        // This handles cases where the range might be slightly off after deletion or editing
        // For example, when deleting/editing text near a mention, ranges might shift
        // but the mention should still be valid if it exists at that location in the text
        if range.location + range.length <= nsString.length {
            // Check if mention name exists at the start of the range (allowing for leading characters)
            // Be more lenient - check a wider range to account for shifts
            let searchRangeLength = min(range.length + 10, nsString.length - range.location)
            let searchStart = max(0, range.location - 5)
            let searchLength = min(searchRangeLength + 5, nsString.length - searchStart)
            let textAtRangeStart = nsString.substring(with: NSRange(location: searchStart, length: searchLength))
            let textAtRangeStartLower = textAtRangeStart.lowercased()
            
            // Check both with and without @ prefix
            let mentionNameWithAt = "@\(mentionNameLower)"
            
            if textAtRangeStartLower.contains(mentionNameLower) || textAtRangeStartLower.contains(mentionNameWithAt) {
                // Verify it's a complete word match
                var mentionToFind = mentionNameLower
                if let atIndex = textAtRangeStartLower.range(of: mentionNameWithAt) {
                    mentionToFind = mentionNameWithAt
                } else if let nameIndex = textAtRangeStartLower.range(of: mentionNameLower) {
                    mentionToFind = mentionNameLower
                }
                
                if let mentionIndex = textAtRangeStartLower.range(of: mentionToFind) {
                    let mentionStartInText = textAtRangeStartLower.distance(from: textAtRangeStartLower.startIndex, to: mentionIndex.lowerBound)
                    let actualLocation = searchStart + mentionStartInText
                    
                    // If mention is found within reasonable distance of the range location, it's valid
                    // Allow up to 10 characters difference to account for text editing shifts
                    let distanceFromRangeStart = abs(actualLocation - range.location)
                    if distanceFromRangeStart <= 10 {
                        // Also verify the character after the mention is not a letter (to ensure it's a complete mention)
                        let mentionEndInActualText = actualLocation + mentionToFind.utf16.count
                        if mentionEndInActualText < nsString.length {
                            let charAfter = nsString.substring(with: NSRange(location: mentionEndInActualText, length: 1))
                            // Allow punctuation, spaces, etc. Only reject if there's a letter
                            if charAfter.rangeOfCharacter(from: .letters) == nil {
                                return true
                            }
                        } else {
                            // End of string - valid
                            return true
                        }
                    }
                }
            }
        }
        
        // Be lenient when ranges are being adjusted (after deletion or insertion)
        // This prevents valid mentions from being removed due to temporary mismatches
        if skipCleanupOnNextChange {
            return mentionExistsInRange || mentionNameExistsInRange
        }
        
        // For normal validation, check exact match or match with leading spaces
        // Also allow if the mention exists in the range (for trailing spaces after deletion)
        return textMatches || textMatchesWithLeadingSpaces || mentionExistsInRange || mentionNameExistsInRange
    }
    
    private func findUnknownMentions(in currentText: String, currentNsString: NSString, existingHighlights: inout [(String, NSRange)], skipKnownMentions: Set<String> = []) {
        let mentionPattern = "@([\\w\\d\\sㄱ-ㅎㅏ-ㅣ가-힣.]+?)(?=@|$|\\n)"
        guard let regex = try? NSRegularExpression(pattern: mentionPattern, options: [.caseInsensitive]) else { return }
        
        let matches = regex.matches(in: currentText, options: [], range: NSRange(location: 0, length: currentNsString.length))
        
        for match in matches {
            guard match.numberOfRanges > 1 else { continue }
            
            let fullMentionRange = match.range(at: 0)
            let mentionNameRange = match.range(at: 1)
            
            guard mentionNameRange.location != NSNotFound else { continue }
            
            let atLocation = fullMentionRange.location
            
            let isAlreadyCovered = existingHighlights.contains { existingRange in
                let existing = existingRange.1
                return atLocation >= existing.location && atLocation < existing.location + existing.length
            }
            
            if isAlreadyCovered {
                continue
            }
            
            let potentialMentionText = currentNsString.substring(with: mentionNameRange)
            
            // Skip if this mention name is already known (from mentionIds)
            // This prevents duplicate processing and ensures we preserve userIds
            let mentionNameLower = potentialMentionText.trimmingCharacters(in: .whitespaces).lowercased()
            if !skipKnownMentions.isEmpty {
                // Check if any word in the potential mention matches a known mention
                let words = potentialMentionText.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
                if let firstWord = words.first, skipKnownMentions.contains(firstWord.lowercased()) {
                    continue
                }
            }
            let words = potentialMentionText.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            
            if words.isEmpty {
                continue
            }
            
            var validWords: [String] = []
            var hasUppercaseWord = false
            
            for (index, word) in words.enumerated() {
                let trimmedWord = word.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !trimmedWord.isEmpty else { continue }
                
                let firstChar = trimmedWord.prefix(1)
                let isUppercase = firstChar == firstChar.uppercased() && firstChar != firstChar.lowercased()
                let isLowercase = trimmedWord == trimmedWord.lowercased()
                
                if isUppercase {
                    // Uppercase word - definitely part of name
                    validWords.append(trimmedWord)
                    hasUppercaseWord = true
                } else {
                    // Lowercase word
                    if validWords.isEmpty {
                        // First word is lowercase - include it (could be a single-word mention like "@dmk")
                        validWords.append(trimmedWord)
                    } else if hasUppercaseWord {
                        // We already have uppercase words (like "Arjuns", "Singh", "New")
                        // Any lowercase word after uppercase words is probably NOT part of the mention
                        // This prevents "kjnerv", "kje", "rv" from being included after "@Arjuns Singh New"
                        break
                    } else {
                        // We have lowercase words but no uppercase yet - might be part of name
                        validWords.append(trimmedWord)
                    }
                }
            }
            
            guard !validWords.isEmpty else { continue }
            
            let mentionName = validWords.joined(separator: " ").trimmingCharacters(in: .whitespaces)
            
            // STRICT VALIDATION: Only accept mentions that look like real names
            // Reject single lowercase words that are short (likely random text like "kjevr", "akjevr")
            if !mentionName.isEmpty {
                // If it's a single word and all lowercase, it must be at least 4 characters
                // This prevents random short words from being treated as mentions
                if validWords.count == 1 && mentionName == mentionName.lowercased() {
                    if mentionName.count < 4 {
                        // Too short to be a real mention - skip it
                        continue
                    }
                }
                
                // If it has multiple words but all are lowercase, reject it
                // Real names typically have at least one uppercase word
                if validWords.count > 1 && !hasUppercaseWord {
                    // Multiple words but all lowercase - probably not a real mention
                    continue
                }
                let correctedFullMentionRange = NSRange(location: atLocation, length: 1 + mentionName.utf16.count)
                
                if correctedFullMentionRange.location + correctedFullMentionRange.length <= currentNsString.length {
                    let rangeText = currentNsString.substring(with: correctedFullMentionRange)
                    
                    if rangeText.hasPrefix("@") {
                        let rangeName = rangeText.replacingOccurrences(of: "@", with: "").trimmingCharacters(in: .whitespaces)
                        
                        if rangeName.lowercased() == mentionName.lowercased() {
                            let endPos = correctedFullMentionRange.location + correctedFullMentionRange.length
                            
                            // STRICT validation: Check that there's NO letter immediately after the mention name
                            // This prevents extra words from being included (e.g., "@Arjuns Singh New kjnerv")
                            var isValidMention: Bool
                            if endPos >= currentNsString.length {
                                isValidMention = true // End of string - valid
                            } else {
                                let charAfter = currentNsString.substring(with: NSRange(location: endPos, length: 1))
                                if charAfter == "@" {
                                    isValidMention = true // Another mention follows
                                } else if charAfter.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                    isValidMention = true // Whitespace follows
                                } else if charAfter.rangeOfCharacter(from: .letters) != nil {
                                    // Letter found immediately after mention - this means extra text is included
                                    // This prevents "kjnerv kje rv" from being included after "@Arjuns Singh New"
                                    isValidMention = false
                                } else {
                                    isValidMention = true // Punctuation or other non-letter
                                }
                            }
                            
                            // ADDITIONAL CHECK: For the last mention, ensure we don't include extra words after it
                            // This is especially important for cut-paste operations where the last mention might be at the end
                            if isValidMention && endPos < currentNsString.length {
                                // Check if there's text after the mention
                                let textAfter = currentNsString.substring(from: endPos).trimmingCharacters(in: .whitespacesAndNewlines)
                                if !textAfter.isEmpty {
                                    // There's text after - verify it doesn't start with a word that could be part of the mention
                                    // Get the last word of the mention
                                    let mentionWords = mentionName.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
                                    if let lastMentionWord = mentionWords.last {
                                        let wordsAfter = textAfter.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
                                        if let firstWordAfter = wordsAfter.first {
                                            // Check if last word of mention is lowercase and short, and there's text after
                                            let lastWordLower = lastMentionWord.lowercased()
                                            let isLastWordLowercase = lastMentionWord == lastWordLower && lastMentionWord.count <= 4
                                            
                                            if isLastWordLowercase && !wordsAfter.isEmpty {
                                                // Last word is short lowercase - might be incorrectly included
                                                // Reject this mention to be safe
                                                isValidMention = false
                                            }
                                        }
                                    }
                                }
                            }
                            
                            if isValidMention {
                                let hasOverlap = existingHighlights.contains { existingRange in
                                    let existing = existingRange.1
                                    return (correctedFullMentionRange.location >= existing.location && correctedFullMentionRange.location < existing.location + existing.length) ||
                                    (existing.location >= correctedFullMentionRange.location && existing.location < correctedFullMentionRange.location + correctedFullMentionRange.length)
                                }
                                
                                if !hasOverlap {
                                    existingHighlights.append((mentionName, correctedFullMentionRange))
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

extension String {
    func trimmingLeadingSpaces() -> String {
        guard let index = firstIndex(where: { !CharacterSet(charactersIn: String($0)).isSubset(of: .whitespaces) }) else {
            return self
        }
        return String(self[index...])
    }
}
