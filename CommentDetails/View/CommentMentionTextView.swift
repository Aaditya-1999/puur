//
//  CommentMentionTextView.swift
//  Puur
//
//  Subclass of MentionTextView that notifies when the user copies or cuts
//  so we can store mention context (name + userId) for paste restoration.
//

import UIKit
import Mentions

/// Comment input text view that detects copy/cut and notifies for mention-context storage.
final class CommentMentionTextView: MentionTextView {

    /// Called after copy or cut with ("copy"|"cut", selectedRange). Set by PuurCommentDetailsVC.
    var onCopyOrCutSelection: ((_ action: String, _ range: NSRange) -> Void)?

    override func copy(_ sender: Any?) {
        super.copy(sender)
        let range = selectedRange
        if range.length > 0 {
            onCopyOrCutSelection?("copy", range)
            // #region agent log
            let logPath = "/Users/user/Documents/purr/.cursor/debug.log"
            if !FileManager.default.fileExists(atPath: logPath) { FileManager.default.createFile(atPath: logPath, contents: nil) }
            if let fh = FileHandle(forUpdatingAtPath: logPath) {
                fh.seekToEndOfFile()
                let payload: [String: Any] = ["location": "CommentMentionTextView.swift:copy", "message": "Copy detected", "data": ["action": "copy", "rangeLoc": range.location, "rangeLen": range.length], "timestamp": Int64(Date().timeIntervalSince1970 * 1000), "hypothesisId": "H1", "runId": "run1"]
                if let json = try? JSONSerialization.data(withJSONObject: payload), let line = String(data: json, encoding: .utf8) { fh.write((line + "\n").data(using: .utf8)!) }
                try? fh.close()
            }
            // #endregion
        }
    }

    override func cut(_ sender: Any?) {
        let range = selectedRange
        // Store mention context BEFORE super.cut so text/highlights are still present
        if range.length > 0 {
            onCopyOrCutSelection?("cut", range)
        }
        super.cut(sender)
        if range.length > 0 {
            // #region agent log
            let logPath = "/Users/user/Documents/purr/.cursor/debug.log"
            if !FileManager.default.fileExists(atPath: logPath) { FileManager.default.createFile(atPath: logPath, contents: nil) }
            if let fh = FileHandle(forUpdatingAtPath: logPath) {
                fh.seekToEndOfFile()
                let payload: [String: Any] = ["location": "CommentMentionTextView.swift:cut", "message": "Cut detected", "data": ["action": "cut", "rangeLoc": range.location, "rangeLen": range.length], "timestamp": Int64(Date().timeIntervalSince1970 * 1000), "hypothesisId": "H1", "runId": "run1"]
                if let json = try? JSONSerialization.data(withJSONObject: payload), let line = String(data: json, encoding: .utf8) { fh.write((line + "\n").data(using: .utf8)!) }
                try? fh.close()
            }
            // #endregion
        }
    }
}
