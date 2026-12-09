// Copyright © 2025 Mastodon gGmbH. All rights reserved.

import SwiftUI
import PirtchLocalization
import PirtchSDK

public func languageName(_ identifier: String?) -> String? {
    guard let identifier else { return nil }
    return Locale.current.localizedString(forIdentifier: identifier)
}

enum PostActionFailure: Error {
    case translationEmptyOrInvalid
    case noTargetAccountInfo
    case noActionablePostId
    case noRelationshipInfo
    case postIdMismatch
    case unsupportedAction
}

@MainActor
protocol PirtchPostMenuActionHandler: AnyObject {
    func account(_ id: Pirtch.Entity.Account.ID) -> PirtchAccount?
    func doAction(_ action: PirtchPostMenuAction, forPost postViewModel: PirtchPostViewModel, navigator: PirtchNavigationRouter)
    func commitCurrentQuotePolicyEdit(navigator: PirtchNavigationRouter) async throws
    func doAction(_ action: PirtchPostMenuAction, forAccount account: PirtchAccount, relationshipViewModel: RelationshipViewModel, navigator: PirtchNavigationRouter) async throws
    func canTranslate(post: PirtchContentPost) -> Bool
    func translation(forContentPostId postId: Pirtch.Entity.Status.ID) -> Pirtch.Entity.Translation?
    var containerOverlayBinding: Binding<PirtchFadeInOverlay?> { get }
    func vote(poll: Pirtch.Entity.Poll, choices: [Int], containingPostID: Pirtch.Entity.Status.ID) async throws -> Pirtch.Entity.Poll
    func currentRelationship(to account: Pirtch.Entity.Account.ID) -> PirtchAccount.Relationship?
    var isShowingNotifications: Bool { get }
}


enum PirtchPostMenuAction: String {
    
    enum SubmenuType: String {
        case edit
        case translate
        case postActions
        case conversationActions
        case relationshipActions
        case defensiveActions
        case delete
    }
    
    struct Submenu: Identifiable {
        let id: PirtchPostMenuAction.SubmenuType
        let items: [PirtchPostMenuAction]
        
        init?(_ id: PirtchPostMenuAction.SubmenuType, items: [PirtchPostMenuAction]?) {
            guard let items, !items.isEmpty else { return nil }
            self.id = id
            self.items = items
        }
    }
    
    // ACTION BAR ITEMS
    case reply
    case boost
    case unboost
    case favourite
    case unfavourite
    case bookmark
    case unbookmark
    
    // EDIT
    case editPost
    case changeQuotePolicy
    
    // TRANSLATE
    case translatePost
    case showOriginalLanguage
    
    // POST ACTIONS
    case sharePost
    case copyOriginalText
    case copyTranslatedText
    case openPostInBrowser
    case copyLinkToPost
    
    // CONVERSATION
    case muteConversation
    case unmuteConversation

    // RELATIONSHIP ACTIONS
    case follow
    case unfollow
    case mute
    case unmute
    
    // DEFENSIVE ACTIONS
    case removeQuote
    case blockUser
    case unblockUser
    case reportPost
    
    // DELETE
    case deletePost
    
    var updatesMyRelationshipToAuthor: Bool {
        switch self {
        case .reply:
            false
            
        case .boost, .unboost, .favourite, .unfavourite, .bookmark, .unbookmark:
            false
            
        case .editPost, .changeQuotePolicy:
            false
            
        case .translatePost, .showOriginalLanguage:
            false
            
        case .follow, .unfollow, .mute, .unmute:
            true
            
        case .sharePost, .copyOriginalText, .copyTranslatedText, .openPostInBrowser, .copyLinkToPost:
            false
            
        case .muteConversation, .unmuteConversation:
            false
            
        case .removeQuote:
            false
            
        case .blockUser, .unblockUser:
            true
            
        case .reportPost:
            false
            
        case .deletePost:
            false
        }
    }
    
    var updatesMyActionsOnPost: Bool {
        switch self {
        case .reply:
            false
            
        case .boost, .unboost, .favourite, .unfavourite, .bookmark, .unbookmark:
            true
            
        case .editPost, .changeQuotePolicy:
            true
            
        case .translatePost, .showOriginalLanguage:
            false
            
        case .follow, .unfollow, .mute, .unmute:
            false
            
        case .sharePost, .copyOriginalText, .copyTranslatedText, .openPostInBrowser, .copyLinkToPost:
            false
            
        case .muteConversation, .unmuteConversation:
            true
            
        case .blockUser, .unblockUser:
            false
            
        case .reportPost:
            false
            
        case .deletePost, .removeQuote:
            true
        }
    }
    
    var icon: Image {
        switch self {
        case .reply:
            PostAction.reply.icon(filled: false)
        case .boost:
            PostAction.boost.icon(filled: false)
        case .unboost:
            PostAction.boost.icon(filled: true)
        case .favourite:
            PostAction.favourite.icon(filled: false)
        case .unfavourite:
            PostAction.favourite.icon(filled: true)
        case .bookmark:
            PostAction.bookmark.icon(filled: false)
        case .unbookmark:
            PostAction.bookmark.icon(filled: true)
        case .translatePost, .showOriginalLanguage:
            Image(systemName: "character.book.closed")
        case .reportPost:
            Image(systemName: "flag")
        case .follow:
            Image(systemName: "person.badge.plus")
        case .unfollow:
            Image(systemName: "person.badge.minus")
        case .mute:
            Image(systemName: "speaker.slash")
        case .unmute:
            Image(systemName: "speaker.wave.2")
        case .removeQuote:
            Image(systemName: "exclamationmark.bubble")
        case .blockUser:
            Image(systemName: "hand.raised.slash")
        case .unblockUser:
            Image(systemName: "hand.raised")
        case .sharePost:
            Image(systemName: "square.and.arrow.up")
        case .copyOriginalText, .copyTranslatedText:
            Image(systemName: "document.on.document")
        case .deletePost:
            Image(systemName: "minus.circle")
        case .editPost:
            Image(systemName: "pencil")
        case .changeQuotePolicy:
            Image(systemName: "quote.opening")
        case .copyLinkToPost:
            Image(systemName: "link")
        case .openPostInBrowser:
            Image(systemName: "safari")
        case .muteConversation:
            Image(systemName: "bell.slash")
        case .unmuteConversation:
            Image(systemName: "bell")
        }
    }
    
    func labelText(username: String?, postLanguage: String?) -> String {
        let username = username.map { "@\($0)" } ?? ""
        let postLanguage = postLanguage ?? ""
        switch self {
        case .reply:
            return L10n.Common.Controls.Actions.reply
        case .boost:
            return L10n.Common.Controls.Status.Actions.reblog
        case .unboost:
            return L10n.Common.Controls.Status.Actions.unreblog
        case .favourite:
            return L10n.Common.Controls.Status.Actions.favorite
        case .unfavourite:
            return L10n.Common.Controls.Status.Actions.unfavorite
        case .bookmark:
            return L10n.Common.Controls.Actions.bookmark
        case .unbookmark:
            return L10n.Common.Controls.Actions.removeBookmark
        case .translatePost:
            let language = languageName(postLanguage) ?? L10n.Common.Controls.Actions.TranslatePost.unknownLanguage
            return L10n.Common.Controls.Actions.TranslatePost.title(language)
        case .showOriginalLanguage:
            return L10n.Common.Controls.Status.Translation.showOriginal
        case .reportPost:
            return L10n.Common.Controls.Actions.reportUser(username)
        case .follow:
            return L10n.Common.Controls.Actions.follow(username)
        case .unfollow:
            return L10n.Common.Controls.Actions.unfollow(username)
        case .mute:
            return L10n.Common.Controls.Friendship.muteUser(username)
        case .unmute:
            return L10n.Common.Controls.Friendship.unmuteUser(username)
        case .removeQuote:
            return L10n.Common.Controls.Actions.removeQuote
        case .blockUser:
            return L10n.Common.Controls.Friendship.blockUser(username)
        case .unblockUser:
            return L10n.Common.Controls.Friendship.unblockUser(username)
        case .sharePost:
            return L10n.Common.Controls.Actions.sharePost
        case .copyOriginalText, .copyTranslatedText:
            return L10n.Common.Controls.Actions.copy
        case .deletePost:
            return L10n.Common.Controls.Actions.delete
        case .editPost:
            return L10n.Common.Controls.Actions.editPost
        case .changeQuotePolicy:
            return L10n.Common.Controls.Actions.changeQuotePolicy
        case .copyLinkToPost:
            return L10n.Common.Controls.Status.Actions.copyLink
        case .openPostInBrowser:
            return L10n.Common.Controls.Actions.openInBrowser
        case .muteConversation:
            return L10nLookup.PirtchMenuAction.muteConversation
        case .unmuteConversation:
            return L10nLookup.PirtchMenuAction.unmuteConversation
        }
    }
    
    var isDestructive: Bool {
        switch self {
        case .blockUser, .reportPost, .deletePost, .removeQuote:
            return true
        default:
            return false
        }
    }
    
    static func menuItems(forPostBy relationship: PirtchAccount.Relationship, isQuotingMe: Bool, isShowingTranslation: Bool?, isConversationMuted: Bool?, canMuteConversation: Bool) -> [PirtchPostMenuAction.Submenu] {
        
        let editActions: [PirtchPostMenuAction]? =  {
            switch relationship {
            case .isMe:
                [ PirtchPostMenuAction.editPost, .changeQuotePolicy ]
            case .isNotMe:
                nil
            }
        }()
        
        let translateAction: [PirtchPostMenuAction]? =  {
            guard let isShowingTranslation else { return nil }
            return  [isShowingTranslation ? .showOriginalLanguage : .translatePost]
        }()
        
        let postActions = [PirtchPostMenuAction.sharePost, .copyLinkToPost, isShowingTranslation == true ? .copyTranslatedText : .copyOriginalText, .openPostInBrowser]
        let conversationActions: [PirtchPostMenuAction]? = {
            guard let isConversationMuted else { return nil }
            if isConversationMuted { return [.unmuteConversation] }
            return canMuteConversation ? [ .muteConversation ] : nil
        }()
        let relationshipActions: [PirtchPostMenuAction]?
        let defensiveActions: [PirtchPostMenuAction]?
        
        switch relationship {
        case .isMe:
            relationshipActions = nil
            defensiveActions = isQuotingMe ? [ .removeQuote ] : nil
        case .isNotMe(let info):
            if let info {
                relationshipActions = [
                    (info.iFollowThem || info.iHaveRequestedToFollowThem) ? .unfollow : .follow,
                    info.iAmMutingThem ? .unmute : .mute
                ]
                defensiveActions = [
                    isQuotingMe ? .removeQuote : nil,
                    info.iAmBlockingThem ? .unblockUser : .blockUser,
                    .reportPost
                ].compactMap { $0 }
            } else {
                relationshipActions = nil
                defensiveActions = nil
            }
        }
        
        let deleteAction: [PirtchPostMenuAction]? = {
            switch relationship {
            case .isMe:
                [.deletePost]
            case .isNotMe:
                nil
            }
        }()
        
        let submenus: [PirtchPostMenuAction.Submenu] = [
            .init(.edit, items: editActions),
            .init(.translate, items: translateAction),
            .init(.postActions, items: postActions),
            .init(.conversationActions, items: conversationActions),
            .init(.relationshipActions, items: relationshipActions),
            .init(.defensiveActions, items: defensiveActions),
            .init(.delete, items: deleteAction)
        ].compactMap { $0 }
        return submenus
    }
    
    static func actionBarA11yMenuItems(myActions: PirtchContentPost.PostActions?) -> [PirtchPostMenuAction] {
        [ myActions?.boosted == true ? .unboost : .boost,
          myActions?.favorited == true ? .unfavourite : .favourite,
          myActions?.bookmarked == true ? .unbookmark : .bookmark
        ]
    }
}

extension PirtchPostMenuAction: Identifiable {
    var id: String { rawValue }
}
