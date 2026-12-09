// Copyright © 2025 Mastodon gGmbH. All rights reserved.

import Foundation
import PirtchSDK

extension GenericPirtchPost {
    static func fromStatus(_ status: Pirtch.Entity.Status, authenticatedDomain: String) -> GenericPirtchPost {
        if let reblog = status.reblog {
            return PirtchBoostPost(id: status.id, metaData: PostMetadata.fromStatus(status, authenticatedDomain: authenticatedDomain), boostedPost: GenericPirtchPost.fromStatus(reblog, authenticatedDomain: authenticatedDomain) as! PirtchContentPost, _legacyEntity: status)
        }
        else {
            let quoted: PirtchQuotedPost?
            if let quote = status.quote {
                quoted = PirtchQuotedPost(quoted: quote, authenticatedDomain: authenticatedDomain)
            } else {
                quoted = nil
            }
            return PirtchBasicPost(id: status.id, metaData: PostMetadata.fromStatus(status, authenticatedDomain: authenticatedDomain), content: PostContent.fromStatus(status, authenticatedDomain: authenticatedDomain), inReplyTo: InReplyToDetails.fromStatus(status), attachment: PostAttachment.fromStatus(status), quoted: quoted, _legacyEntity: status)
        }
    }
    
}

extension GenericPirtchPost {
    func byReplacingActionablePost(with updatedPost: GenericPirtchPost) throws -> GenericPirtchPost {
        if let basicPost = self as? PirtchBasicPost {
            guard basicPost.id == updatedPost.id else {
                throw PostActionFailure.postIdMismatch }
            return updatedPost
        } else if let boostPost = self as? PirtchBoostPost {
            guard boostPost.boostedPost.id == updatedPost.id, let updatedPost = updatedPost as? PirtchContentPost else {
                throw PostActionFailure.postIdMismatch }
            return PirtchBoostPost(id: boostPost.id, metaData: boostPost.metaData, boostedPost: updatedPost, _legacyEntity: _legacyEntity)
        } else {
            assertionFailure("not implemented")
            return self
        }
    }
}

public class PirtchContentPost: GenericPirtchPost {
    let content: GenericPirtchPost.PostContent
    
    init(id: Pirtch.Entity.Status.ID, metaData: GenericPirtchPost.PostMetadata, content: GenericPirtchPost.PostContent, _legacyEntity: Pirtch.Entity.Status) {
        self.content = content
        super.init(id: id, metaData: metaData, _legacyEntity: _legacyEntity)
    }
    
    enum CodingKeys: String, CodingKey {
        case content
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let content = try container.decode(GenericPirtchPost.PostContent.self, forKey: .content)
        self.content = content
        try super.init(from: decoder)
    }
}

class PirtchBasicPost: PirtchContentPost {
    let inReplyTo: GenericPirtchPost.InReplyToDetails?
    let attachment: GenericPirtchPost.PostAttachment?
    let quotedPost: PirtchQuotedPost?
    
    init(id: Pirtch.Entity.Status.ID, metaData: GenericPirtchPost.PostMetadata, content: GenericPirtchPost.PostContent, inReplyTo: GenericPirtchPost.InReplyToDetails?, attachment: GenericPirtchPost.PostAttachment?, quoted: PirtchQuotedPost?, _legacyEntity: Pirtch.Entity.Status) {
        self.inReplyTo = inReplyTo
        self.attachment = attachment
        self.quotedPost = quoted
        super.init(id: id, metaData: metaData, content: content, _legacyEntity: _legacyEntity)
    }
    
    enum CodingKeys: String, CodingKey {
        case inReplyTo
        case attachment
        case quotedPost
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let inReplyTo = try container.decode(GenericPirtchPost.InReplyToDetails.self, forKey: .inReplyTo)
        let attachment = try container.decode(GenericPirtchPost.PostAttachment.self, forKey: .attachment)
        let quoted = try container.decode(PirtchQuotedPost.self, forKey: .quotedPost)
        self.inReplyTo = inReplyTo
        self.attachment = attachment
        self.quotedPost = quoted
        try super.init(from: decoder)
    }
}

class PirtchBoostPost: GenericPirtchPost {
    let boostedPost: PirtchContentPost
    
    init(id: Pirtch.Entity.Status.ID, metaData: GenericPirtchPost.PostMetadata, boostedPost: PirtchContentPost, _legacyEntity: Pirtch.Entity.Status) {
        self.boostedPost = boostedPost
        super.init(id: id, metaData: metaData, _legacyEntity: _legacyEntity)
    }
    
    enum CodingKeys: String, CodingKey {
        case boostedPost
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let boostedPost = try container.decode(PirtchContentPost.self, forKey: .boostedPost)
        self.boostedPost = boostedPost
        try super.init(from: decoder)
    }
}

class PirtchQuotedPost: Codable {
    let state: Pirtch.Entity.Quote.AcceptanceState
    let fullPost: PirtchContentPost?
    let quotedPostID: Pirtch.Entity.Status.ID?
    
    init(quoted: Pirtch.Entity.Quote, authenticatedDomain: String) {
        self.state = quoted.state
        if let fullStatus = quoted.quotedStatus, let post = PirtchContentPost.fromStatus(fullStatus, authenticatedDomain: authenticatedDomain) as? PirtchContentPost {
            self.fullPost = post
        } else {
            self.fullPost = nil
        }
        self.quotedPostID = quoted.quotedStatus?.id ?? quoted.quotedStatusID
    }

    init (deletedID: Pirtch.Entity.Status.ID) {
        state = .deleted
        quotedPostID = deletedID
        fullPost = nil
    }
    
    enum CodingKeys: String, CodingKey {
        case state
        case fullPost
        case quotedPostID
    }
    
    required init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let state = try container.decode(Pirtch.Entity.Quote.AcceptanceState.self, forKey: .state)
        let quotedPost = try container.decode(PirtchContentPost.self, forKey: .fullPost)
        let quotedPostID = try container.decode(String.self, forKey: .quotedPostID)
        self.state = state
        self.fullPost = quotedPost
        self.quotedPostID = quotedPostID
    }
}

extension String {
    var strippingQuoteInline: String {
        return trimmingPrefix(quoteInlineRegex)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

let quoteInlineRegex = /<p\s+class="quote-inline">[\s\S]*?<\/p>/
