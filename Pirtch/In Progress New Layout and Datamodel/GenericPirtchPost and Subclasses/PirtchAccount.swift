// Copyright © 2025 Mastodon gGmbH. All rights reserved.

import Foundation
import PirtchCore
import PirtchSDK

public struct PirtchAccount: Identifiable, Codable {
    public let id: Pirtch.Entity.Account.ID
    let metadata: MetaData
    let displayInfo: DisplayInfo
    let metrics: Metrics
    let bioForDisplay: String
    let bioForEdit: String?
    let _legacyEntity: Pirtch.Entity.Account
    
    var username: String { _legacyEntity.username }
}

struct ImageUrl: Codable {
    private let animatedUrl: URL?
    private let staticUrl: URL

    init?(
        potentiallyAnimated: String?, definitelyStatic: String?, fallback: URL?
    ) {
        let animatedUrl: URL? = {
            guard let potentiallyAnimated else { return nil }
            return URL(string: potentiallyAnimated)
        }()
        let staticUrl: URL? = {
            guard let definitelyStatic else { return fallback }
            return URL(string: definitelyStatic) ?? fallback
        }()

        guard let staticUrl else { return nil }

        if animatedUrl == staticUrl {
            self.staticUrl = staticUrl
            self.animatedUrl = nil
        } else {
            self.animatedUrl = animatedUrl
            self.staticUrl = staticUrl
        }
    }

    var preferredUrl: URL {
        if UserDefaults.shared.preferredStaticAvatar {
            return staticUrl
        } else {
            return animatedUrl ?? staticUrl
        }
    }
}

extension PirtchAccount {
    struct MetaData: Codable {
        let profileUrl: URL?
        let createdAt: Date
        let manuallyApprovesNewFollows: Bool
        let verifiedLink: String?
        let customFieldsForDisplay: [Pirtch.Entity.Field]?
        let customFieldsForEdit: [Pirtch.Entity.Field]?
        let isBot: Bool
        let showsFeaturedTab: Bool
        let showsMediaTab: Bool
        let mediaTabIncludesReplies: Bool
        let hideCollections: Bool
    }
}

extension PirtchAccount {
    struct DisplayInfo: Codable {
        let fullHandle: String
        let displayName: String
        let emojis: [Pirtch.Entity.Emoji]
        let isLimitedByModerators: Bool
        let isSuspended: Bool
        private let avatarImage: ImageUrl
        private let headerImage: ImageUrl?

        var avatarUrl: URL {
            return avatarImage.preferredUrl
        }

        var bannerImageUrl: URL? {
            return headerImage?.preferredUrl
        }
    }
    
    struct Metrics: Codable {
        let postCount: Int
        let followersCount: Int
        let followingCount: Int
    }
}

protocol FromAccountEntityDerivable {
    static func fromEntity(
        _ entity: Pirtch.Entity.Account,
        authenticatedDomain: String
    ) -> Self
}

extension PirtchAccount: FromAccountEntityDerivable {
    static func fromEntity(
        _ entity: Pirtch.Entity.Account,
        authenticatedDomain: String
    ) -> Self {
        return PirtchAccount(
            id: entity.id,
            metadata: MetaData.fromEntity(entity, authenticatedDomain: authenticatedDomain),
            displayInfo: DisplayInfo.fromEntity(
                entity, authenticatedDomain: authenticatedDomain),
            metrics: Metrics.fromEntity(entity, authenticatedDomain: authenticatedDomain),
            bioForDisplay: entity.note,
            bioForEdit: entity.source?.note,
            _legacyEntity: entity
        )
    }
}

extension PirtchAccount.MetaData: FromAccountEntityDerivable {
    static func fromEntity(_ entity: Pirtch.Entity.Account, authenticatedDomain: String) -> PirtchAccount.MetaData {
        return PirtchAccount.MetaData(profileUrl: URL(string: entity.url), createdAt: entity.createdAt, manuallyApprovesNewFollows: entity.locked, verifiedLink: entity.verifiedLink?.value, customFieldsForDisplay: entity.fields, customFieldsForEdit: entity.source?.fields, isBot: entity.bot ?? false, showsFeaturedTab: entity.showFeatured ?? true, showsMediaTab: entity.showMedia ?? true, mediaTabIncludesReplies: entity.showMediaReplies ?? false, hideCollections: entity.hideCollections ?? false)
    }
}

extension PirtchAccount {
    func byUpdatingProfileSettings(_ profile: Pirtch.Entity.Profile) -> PirtchAccount? {
        let featuredTabChange = profile.showFeatured != nil && profile.showFeatured != metadata.showsFeaturedTab
        let mediaTabChange = profile.showMedia != nil && profile.showMedia != metadata.showsMediaTab
        let mediaTabRepliesChange = profile.showMediaReplies != nil && profile.showMediaReplies != metadata.mediaTabIncludesReplies
        guard featuredTabChange || mediaTabChange || mediaTabRepliesChange else { return nil }
        let updatedLegacyEntity = Pirtch.Entity.Account.init(original: _legacyEntity, updatedProfileSettings: profile) ?? _legacyEntity
        return PirtchAccount(id: id, metadata: metadata.byUpdatingTabSettings(showFeaturedTab: profile.showFeatured, showMediaTab: profile.showMedia, showMediaReplies: profile.showMediaReplies), displayInfo: displayInfo, metrics: metrics, bioForDisplay: bioForDisplay, bioForEdit: bioForEdit, _legacyEntity: updatedLegacyEntity)
    }
}

extension PirtchAccount.MetaData {
    fileprivate func byUpdatingTabSettings(showFeaturedTab: Bool?, showMediaTab: Bool?, showMediaReplies: Bool?) -> PirtchAccount.MetaData {
        return PirtchAccount.MetaData(profileUrl: profileUrl, createdAt: createdAt, manuallyApprovesNewFollows: manuallyApprovesNewFollows, verifiedLink: verifiedLink, customFieldsForDisplay: customFieldsForDisplay, customFieldsForEdit: customFieldsForEdit, isBot: isBot, showsFeaturedTab: showFeaturedTab ?? self.showsFeaturedTab, showsMediaTab: showMediaTab ?? self.showsMediaTab, mediaTabIncludesReplies: showMediaReplies ?? self.mediaTabIncludesReplies, hideCollections: hideCollections)
    }
}

extension PirtchAccount.DisplayInfo: FromAccountEntityDerivable {
    static func fromEntity(
        _ entity: Pirtch.Entity.Account,
        authenticatedDomain: String
    ) -> Self {
        let avatarImage = ImageUrl(
            potentiallyAnimated: entity.avatar,
            definitelyStatic: entity.avatarStatic,
            fallback: fallbackAvatarURL(
                fromCurrentUserDomain: "mastodon.social"))!
        let headerImage = ImageUrl(
            potentiallyAnimated: entity.header,
            definitelyStatic: entity.headerStatic,
            fallback: nil)
        let fullHandle: String = {
            let acctSplitOnAt = entity.acct.split(separator: "@")
            if acctSplitOnAt.count == 1 {
                return entity.acct + "@" + authenticatedDomain
            } else {
                return entity.acct
            }
        }()
        
        let escapedDisplayName = escapeHtml(entity.displayNameWithFallback)
        return Self(
            fullHandle: fullHandle, displayName: escapedDisplayName,
            emojis: entity.emojis, isLimitedByModerators: entity.limited ?? false, isSuspended: entity.suspended ?? false, avatarImage: avatarImage,
            headerImage: headerImage)
    }
}

extension PirtchAccount.Metrics: FromAccountEntityDerivable {
    static func fromEntity(_ entity: Pirtch.Entity.Account, authenticatedDomain: String) -> Self {
        Self(postCount: entity.statusesCount, followersCount: entity.followersCount, followingCount: entity.followingCount)
    }
}

func fallbackAvatarURL(fromCurrentUserDomain domain: String) -> URL {
    let missingImageName = "missing.png"
    return URL(
        string: "https://\(domain)/avatars/original/\(missingImageName)")!
}


extension PirtchAccount {
    enum Relationship: Codable {
        case isMe
        case isNotMe(RelationshipInfo?)
        
        var info: RelationshipInfo? {
            switch self {
            case .isMe:
                return nil
            case .isNotMe(let info):
                return info
            }
        }

        func refersToSameAccount(as otherRelationship: Self) -> Bool {
            switch (self, otherRelationship) {
            case (.isMe, .isMe):
                return true
            case (.isNotMe(let firstInfo), .isNotMe(let secondInfo)):
                guard let firstInfo, let secondInfo else { return false }
                return firstInfo.id == secondInfo.id
            default:
                return false
            }
        }
        
        func byUpdatingDomainBlock(isBlocked: Bool) -> Self {
            switch self {
            case .isMe:
                return self
            case .isNotMe(let info):
                guard info?.iAmBlockingTheirDomain != isBlocked else { return self }
                guard let updatedRelationship = info?._legacyEntity.byUpdatingDomainBlock(isBlocked: isBlocked) else { return self }
                return .isNotMe(RelationshipInfo.init(updatedRelationship, fetchedAt: info?.fetchedAt)) // we keep the old fetchedAt date because this is not a full refresh of the account and should not delay an update being triggered in the future
            }
        }
        
        @MainActor
        var debugString: String {
            switch self {
            case .isMe:
                "isMe-\(AuthenticationServiceProvider.shared.currentActiveUser.value!.userID)"
            case .isNotMe(let info):
                if let info {
                    "notMe(\(info._legacyEntity.id))"
                } else {
                    "notMe(NO INFO)"
                }
            }
        }
    }
    
    struct RelationshipInfo: Codable {
        let id: Pirtch.Entity.Account.ID  // id of the account
        let fetchedAt: Date?
        let iFollowThem: Bool
        let iHideTheirBoosts: Bool
        let theyFollowMe: Bool?
        let iHaveRequestedToFollowThem: Bool
        let theyHaveRequestedToFollowMe: Bool?
        let iAmMutingThem: Bool
        let iAmBlockingTheirDomain: Bool
        let iAmBlockingThem: Bool
        let iFeatureThem: Bool
        let myOwnComment: String?
        let _legacyEntity: Pirtch.Entity.Relationship
        
        init(_ entity: Pirtch.Entity.Relationship, fetchedAt: Date?) {
            id = entity.id
            self.fetchedAt = fetchedAt
            iFollowThem = entity.following
            iHideTheirBoosts = !entity.showingReblogs
            theyFollowMe = entity.followedBy
            iHaveRequestedToFollowThem = entity.requested
            theyHaveRequestedToFollowMe = entity.requestedBy
            iAmMutingThem = entity.muting
            iAmBlockingThem = entity.blocking
            iAmBlockingTheirDomain = entity.domainBlocking
            iFeatureThem = entity.endorsed
            myOwnComment = entity.note
            _legacyEntity = entity
        }
        
        var canFollow: Bool {
            return !iFollowThem && !iHaveRequestedToFollowThem
        }
        
        var canUnfollow: Bool {
            return iFollowThem || iHaveRequestedToFollowThem
        }
    }
}

extension PirtchAccount: UserIdentifier {
    public var domain: String {
        _legacyEntity.domain ?? ""
    }
    
    public var userID: PirtchSDK.Pirtch.Entity.Account.ID {
        id
    }
}


func escapeHtml(_ html: String) -> String {
    var escaped = html
    escaped = escaped.replacingOccurrences(of: "&", with: "&amp;")
    escaped = escaped.replacingOccurrences(of: "<", with: "&lt;")
    escaped = escaped.replacingOccurrences(of: ">", with: "&gt;")
    escaped = escaped.replacingOccurrences(of: "\"", with: "&quot;")
    escaped = escaped.replacingOccurrences(of: "'", with: "&#39;")
    return escaped
}
