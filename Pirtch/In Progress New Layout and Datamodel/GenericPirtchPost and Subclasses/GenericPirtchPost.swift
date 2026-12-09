// Copyright © 2025 Mastodon gGmbH. All rights reserved.

import Foundation
import PirtchSDK

public class GenericPirtchPost: Codable {
    let id: Pirtch.Entity.Status.ID
    let metaData: PostMetadata
    let _legacyEntity: Pirtch.Entity.Status
    
    init(id: Pirtch.Entity.Status.ID, metaData: PostMetadata, _legacyEntity: Pirtch.Entity.Status) {
        self.id = id
        self.metaData = metaData
        self._legacyEntity = _legacyEntity
    }
}

extension GenericPirtchPost {
    struct PostMetrics: Codable {
        let boostCount: Int
        let favoriteCount: Int
        let replyCount: Int
    }
}

extension GenericPirtchPost {
    struct PostActions: Codable {
        var favorited: Bool
        var boosted: Bool
        var muted: Bool
        var bookmarked: Bool
        var pinnedByMe: Bool?
    }
}

extension GenericPirtchPost {
    public struct PostContent: Codable {
        let editedAt: Date?
        let language: String?
        let htmlWithEntities: HtmlWithEntities?
        let plainText: String?
        let attachment: PostAttachment?
        let contentWarned: ContentWarned
        let filtered: [Pirtch.Entity.ServerFilterResult]?
        let metrics: PostMetrics
        let myActions: PostActions

        struct HtmlWithEntities: Codable {
            let html: String?
            let mentions: [Pirtch.Entity.Mention]
            let collections: [Pirtch.Entity.Collection]
            let tags: [Pirtch.Entity.Tag]
            let emojis: [Pirtch.Entity.Emoji]
        }

        enum ContentWarned: Codable {
            case nothingToWarn
            case warnAll(reasons: [String])
            case warnMediaAttachmentOnly
        }
    }
    
    enum PostAttachment: Codable {
        case media([Pirtch.Entity.Attachment])
        case poll(Pirtch.Entity.Poll)
        case pollOptions(Pirtch.Entity.StatusEdit.Poll)
        case linkPreviewCard(Pirtch.Entity.Card)
    }
}
    
extension GenericPirtchPost {
    struct PostMetadata: Codable {
        let author: PirtchAccount
        let uriForFediverse: String
        let url: String?
        let privacyLevel: PrivacyLevel?
        let createdAt: Date
        let application: Pirtch.Entity.Application?
    }

    enum PrivacyLevel: Codable {
        case loudPublic
        case quietPublic
        case followersOnly
        case mentionedOnly
    }

    struct InReplyToDetails: Codable {
        let postID: Pirtch.Entity.Status.ID
        let accountID: Pirtch.Entity.Account.ID
    }
}

// MARK: -

protocol FromStatusEntityDerivable {
    static func fromStatus(_ status: Pirtch.Entity.Status, authenticatedDomain: String) -> Self
}

protocol FromStatusEntityDerivableOptional {
    static func fromStatus(_ status: Pirtch.Entity.Status) -> Self?
}

extension GenericPirtchPost.PostMetrics: FromStatusEntityDerivable {
    static func fromStatus(_ status: Pirtch.Entity.Status, authenticatedDomain: String) -> Self {
        return Self(
            boostCount: status.reblogsCount,
            favoriteCount: status.favouritesCount,
            replyCount: status.repliesCount ?? 0)
    }
}

extension GenericPirtchPost.PostActions: FromStatusEntityDerivable {
    static func fromStatus(_ status: Pirtch.Entity.Status, authenticatedDomain: String) -> Self {
        return Self(
            favorited: status.favourited ?? false,
            boosted: status.reblogged ?? false, muted: status.muted ?? false,
            bookmarked: status.bookmarked ?? false, pinnedByMe: status.pinned)
    }
}

extension GenericPirtchPost.PostContent: FromStatusEntityDerivable {
    static func fromStatus(_ status: Pirtch.Entity.Status, authenticatedDomain: String) -> Self {
        return Self(
            editedAt: status.editedAt, language: status.language,
            htmlWithEntities: GenericPirtchPost.PostContent.HtmlWithEntities
                .fromStatus(status, authenticatedDomain: authenticatedDomain), plainText: status.text,
            attachment: GenericPirtchPost.PostAttachment.fromStatus(status),
            contentWarned: GenericPirtchPost.PostContent.ContentWarned.fromStatus(
                status, authenticatedDomain: authenticatedDomain), filtered: status.filtered,
            metrics: GenericPirtchPost.PostMetrics.fromStatus(status, authenticatedDomain: authenticatedDomain),
            myActions: GenericPirtchPost.PostActions.fromStatus(status, authenticatedDomain: authenticatedDomain))
    }
}

extension GenericPirtchPost.PostContent.HtmlWithEntities: FromStatusEntityDerivable {
    static func fromStatus(_ status: Pirtch.Entity.Status, authenticatedDomain: String) -> Self {
        return Self(
            html: status.content?.strippingQuoteInline, mentions: status.mentions, collections: status.collections ?? [], tags: status.tags,
            emojis: status.emojis)
    }
}

extension GenericPirtchPost.PostAttachment: FromStatusEntityDerivableOptional
{
    static func fromStatus(_ status: Pirtch.Entity.Status) -> Self? {
        if let attachedPoll = status.poll {
            return .poll(attachedPoll)
        } else if let card = status.card {
            return .linkPreviewCard(card)
        } else if let media = status.mediaAttachments, !media.isEmpty {
            return .media(media)
        } else {
            return nil
        }
    }
}

extension GenericPirtchPost.PostContent.ContentWarned: FromStatusEntityDerivable {
    static func fromStatus(_ status: Pirtch.Entity.Status, authenticatedDomain: String) -> Self {
        switch (status.sensitive, status.spoilerText) {
        case (false, nil):
            return .nothingToWarn
        case (true, nil):
            return .warnMediaAttachmentOnly
        case (true, _):
            guard let reason = status.spoilerText, !reason.isEmpty else { return .warnMediaAttachmentOnly }
            return .warnAll(reasons: [reason])
        case (_, _):
            guard let reason = status.spoilerText, !reason.isEmpty else { return .nothingToWarn }
            return .warnAll(reasons: [reason])
        }
    }
}

extension GenericPirtchPost.PostMetadata: FromStatusEntityDerivable {
    static func fromStatus(_ status: Pirtch.Entity.Status, authenticatedDomain: String) -> Self {
        return Self(
            author: PirtchAccount.fromEntity(status.account, authenticatedDomain: authenticatedDomain), uriForFediverse: status.uri,
            url: status.url,
            privacyLevel: GenericPirtchPost.PrivacyLevel.fromStatus(status),
            createdAt: status.createdAt, application: status.application)
    }
}

extension GenericPirtchPost.PrivacyLevel: FromStatusEntityDerivableOptional {
    static func fromStatus(_ status: Pirtch.Entity.Status) -> Self? {
        switch status.visibility {
        case .public:
            return .loudPublic
        case .unlisted:
            return .quietPublic
        case .private:
            return .followersOnly
        case .direct:
            return .mentionedOnly
        case ._other(let string):
            assertionFailure("unexpected privacy level \(string)")
            return nil
        case .none:
            return nil
        }
    }
}

extension GenericPirtchPost.InReplyToDetails: FromStatusEntityDerivableOptional {
    static func fromStatus(_ status: Pirtch.Entity.Status) -> Self? {
        guard let post = status.inReplyToID,
            let account = status.inReplyToAccountID
        else { return nil }
        return GenericPirtchPost.InReplyToDetails(postID: post, accountID: account)
    }
}

// MARK: - From StatusEditDerivable
protocol FromStatusEditDerivable {
    static func fromStatusEdit(_ statusEdit: Pirtch.Entity.StatusEdit, actualStatus: PirtchContentPost, authenticatedDomain: String) -> Self?
}

extension PirtchBasicPost: FromStatusEditDerivable {
    static func fromStatusEdit(_ statusEdit: Pirtch.Entity.StatusEdit, actualStatus: PirtchContentPost, authenticatedDomain: String) -> Self? {
        let quoted: PirtchQuotedPost? = {
            guard let quote = statusEdit.quote else { return nil }
            return PirtchQuotedPost(quoted: quote, authenticatedDomain: authenticatedDomain)
        }()
        
        guard let content = PostContent.fromStatusEdit(statusEdit,  actualStatus: actualStatus, authenticatedDomain: authenticatedDomain), let metaData = PostMetadata.fromStatusEdit(statusEdit, actualStatus: actualStatus, authenticatedDomain: authenticatedDomain) else { return nil }
        
        return PirtchBasicPost(id: "edit-\(actualStatus.id)-\(statusEdit.createdAt.timeIntervalSince1970 )", metaData: metaData, content: content, inReplyTo: nil, attachment: PostAttachment.fromStatusEdit(statusEdit, actualStatus: actualStatus, authenticatedDomain: authenticatedDomain), quoted: quoted, _legacyEntity: actualStatus._legacyEntity) as? Self
    }
}

extension GenericPirtchPost.PostMetadata: FromStatusEditDerivable {
    static func fromStatusEdit(_ statusEdit: Pirtch.Entity.StatusEdit, actualStatus: PirtchContentPost, authenticatedDomain: String) -> Self? {
        return Self(
            author: PirtchAccount.fromEntity(statusEdit.account, authenticatedDomain: authenticatedDomain), uriForFediverse: actualStatus.metaData.uriForFediverse,
            url: nil,
            privacyLevel: actualStatus.metaData.privacyLevel,
            createdAt: statusEdit.createdAt, application: nil)
    }
}

extension GenericPirtchPost.PostContent: FromStatusEditDerivable {
    static func fromStatusEdit(_ statusEdit: Pirtch.Entity.StatusEdit, actualStatus: PirtchContentPost, authenticatedDomain: String) -> Self? {
        guard let contentWarned = GenericPirtchPost.PostContent.ContentWarned.fromStatusEdit(
            statusEdit, actualStatus: actualStatus, authenticatedDomain: authenticatedDomain) else { return nil }
        return Self(
            editedAt: statusEdit.createdAt, language: actualStatus.content.language,
            htmlWithEntities: GenericPirtchPost.PostContent.HtmlWithEntities
                .fromStatusEdit(statusEdit, actualStatus: actualStatus, authenticatedDomain: authenticatedDomain), plainText: nil,
            attachment: GenericPirtchPost.PostAttachment.fromStatusEdit(statusEdit, actualStatus: actualStatus, authenticatedDomain: authenticatedDomain),
            contentWarned: contentWarned, filtered: nil,
            metrics: actualStatus.content.metrics,
            myActions: actualStatus.content.myActions)
    }
}

extension GenericPirtchPost.PostContent.HtmlWithEntities: FromStatusEditDerivable {
    static func fromStatusEdit(_ statusEdit: Pirtch.Entity.StatusEdit, actualStatus: PirtchContentPost, authenticatedDomain: String) -> Self? {
        return Self(
            html: statusEdit.content.strippingQuoteInline, mentions: [], collections: [], tags: [],
            emojis: statusEdit.emojis)
    }
}

extension GenericPirtchPost.PostAttachment: FromStatusEditDerivable {
    static func fromStatusEdit(_ statusEdit: Pirtch.Entity.StatusEdit, actualStatus: PirtchContentPost, authenticatedDomain: String) -> Self? {
        if let attachedPoll = statusEdit.poll {
            return .pollOptions(attachedPoll)
        } else if let media = statusEdit.mediaAttachments, !media.isEmpty {
            return .media(media)
        } else {
            return nil
        }
    }
}

extension GenericPirtchPost.PostContent.ContentWarned: FromStatusEditDerivable {
    static func fromStatusEdit(_ statusEdit: Pirtch.Entity.StatusEdit, actualStatus: PirtchContentPost, authenticatedDomain: String) -> Self? {
        switch (statusEdit.sensitive, statusEdit.spoilerText) {
        case (false, nil):
            return .nothingToWarn
        case (true, nil):
            return .warnMediaAttachmentOnly
        case (true, _):
            guard let reason = statusEdit.spoilerText, !reason.isEmpty else { return .warnMediaAttachmentOnly }
            return .warnAll(reasons: [reason])
        case (_, _):
            guard let reason = statusEdit.spoilerText, !reason.isEmpty else { return .nothingToWarn }
            return .warnAll(reasons: [reason])
        }
    }
}
