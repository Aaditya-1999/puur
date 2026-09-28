//
//  PostCommentAPIModel.swift
//  Puur
//
//  Created by Bikramjeet Singh  on 12/06/23.
//

import Foundation

enum MediaType: String {
    
    case image
    case video
    case none
    
    var value: String {
        switch self {
        case .image:
            return "image"
        case .video:
            return "video"
        case .none:
            return ""
        }
    }
    
}

class PostCommentAPIModel {
    
    var isPostComment: Bool
    var parentId: String = ""
    var description: String = ""
    var mediaType: MediaType = .image
    var mediaURL: String = ""
    var thumbURL: String = ""
    var isEdit: Bool = false
    var mainParentId:String = ""
    var mention : [CommentMentionModel] = []
    
    init(isPostComment: Bool,mainParentId:String, parentId: String, description: String, mediaType: MediaType, mediaURL: String, thumbURL: String, isEdit: Bool, mention : [CommentMentionModel]) {
        self.isPostComment = isPostComment
        self.parentId = parentId
        self.description = description
        self.isPostComment = isPostComment
        self.mediaType = mediaType
        self.mediaURL = mediaURL
        self.thumbURL = thumbURL
        self.isEdit = isEdit
        self.mention = mention
        self.mainParentId = mainParentId.isBlank ? parentId : mainParentId
    }
    
    var paramsDictionaryObject: JSONDictionary {
        var dictionary                                          = JSONDictionary()
        if isEdit {
            dictionary[UserInputKey.commentId]                  = self.parentId
        }else {
            dictionary[UserInputKey.isPostComment]              = self.isPostComment
            dictionary[UserInputKey.parentId]                   = self.parentId
            dictionary["mainParentId"]                          = self.mainParentId
        }
        dictionary[UserInputKey.commentDescription]             = self.description
        return dictionary
    }
    
    private var mediaDictionaryObject: JSONDictionary {
        var dictionary = JSONDictionary()
        dictionary[UserInputKey.commentMediaType]               = self.mediaType.value
        dictionary[UserInputKey.mediaURL]                       = self.mediaURL
        if !self.thumbURL.isEmpty {
            dictionary[UserInputKey.mediaThumpURL]                  = self.thumbURL
        }
        return dictionary
    }
    
    private var mentionDictionaryObject: [JSONDictionary] {
        var mentionDictionaryArray: [JSONDictionary] = []
        for data in mention {
            var dictionaryData = JSONDictionary()
            dictionaryData[UserInputKey.userId]               = data.userId
            dictionaryData[UserInputKey.name]                 = data.name
            mentionDictionaryArray.append(dictionaryData)
        }
       return mentionDictionaryArray
    }
    
    
    func finalParamsForPostComment() -> JSONDictionary {
        var dictionary = JSONDictionary()
        dictionary = paramsDictionaryObject
        if self.mediaURL != "" {
            dictionary["media"] = [mediaDictionaryObject]
        }
        if !self.mention.isEmpty {
            dictionary["mention"] = mentionDictionaryObject
        }
        return dictionary
    }
    
    func finalParamsForPostCommentEmptyMedia() -> JSONDictionary {
        var dictionary = JSONDictionary()
        dictionary = paramsDictionaryObject
        if self.mediaURL != "" {
            dictionary["media"] = [mediaDictionaryObject]
        }else {
            dictionary["media"] = []
        }
        if !self.mention.isEmpty {
            dictionary["mention"] = mentionDictionaryObject
        }
        return dictionary
    }
    
}
