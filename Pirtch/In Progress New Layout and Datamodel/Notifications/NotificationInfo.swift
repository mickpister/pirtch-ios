// Copyright © 2025 Mastodon gGmbH. All rights reserved.

import Foundation
import PirtchCore
import PirtchSDK

protocol NotificationInfo {
    var id: String { get }
    var newestNotificationID: String { get }
    var oldestNotificationID: String { get }
    var typeFromServer: Pirtch.Entity.NotificationType { get }
    var isGrouped: Bool { get }
    var notificationsCount: Int { get }
    var authorsCount: Int { get }
    var primaryAuthorAccount: Pirtch.Entity.Account? { get }
    var authorAvatarUrls: [URL] { get }
    func availableRelationshipButton() async -> RelationshipButtonType?
    func fetchRelationshipButton() async -> RelationshipButtonType?
    var adminReport: Pirtch.Entity.Report? { get }
    var relationshipSeveranceEvent: Pirtch.Entity.RelationshipSeveranceEvent?
    { get }
}

enum GroupedNotificationType {
    // TODO: update to use StatusViewModel rather than Status
    case follow(from: NotificationSourceAccounts)  // Someone followed you
    case followRequest(from: Pirtch.Entity.Account)  // Someone requested to follow you
    case mention(Pirtch.Entity.Status?)  // Someone mentioned you in their status
    case reblog(Pirtch.Entity.Status?)  // Someone boosted one of your statuses
    case quote(Pirtch.Entity.Status?)  // Someone quoted one of your statuses
    case quotedUpdate(Pirtch.Entity.Status?)  // Someone edited a post that you quoted
    case favourite(Pirtch.Entity.Status?)  // Someone favourited one of your statuses
    case addedToCollection(Pirtch.Entity.Collection?) // Someone added you to a Collection
    case collectionUpdated(Pirtch.Entity.Collection?) // Someone updated a Collection you are in
    case poll(Pirtch.Entity.Status?)  // A poll you have voted in or created has ended
    case status(Pirtch.Entity.Status?)  // Someone you enabled notifications for has posted a status
    case update(Pirtch.Entity.Status?)  // A status you interacted with has been edited
    case adminSignUp  // Someone signed up (optionally sent to admins)
    case adminReport(Pirtch.Entity.Report?, URL?)  // A new report has been filed
    case severedRelationships(Pirtch.Entity.RelationshipSeveranceEvent?, URL?)  // Some of your follow relationships have been severed as a result of a moderation or block event
    case moderationWarning(Pirtch.Entity.AccountWarning?, URL?)  //  A moderator has taken action against your account or has sent you a warning

    case needsImplementation(Pirtch.Entity.NotificationFallback)  // The server has sent a notification that we have not implemented native display for. Plan to update the app to include anything received this way as a full-fledged notification type.
    
    case _other(String)
}

extension GroupedNotificationType {
    var attachedCollection: Pirtch.Entity.Collection? {
        switch self {
        case .collectionUpdated(let collection), .addedToCollection(let collection):
            return collection
        default:
            return nil
        }
    }
}

struct GroupedNotificationInfo: Identifiable {
    func availableRelationshipElement() async -> RelationshipElement? {
        return relationshipElement
    }

    func fetchRelationshipElement() async -> RelationshipElement {
        return relationshipElement
    }

    let id: String
    let timestamp: Date?
    let oldestNotificationID: String
    let newestNotificationID: String

    let groupedNotificationType: GroupedNotificationType

    let sourceAccounts: NotificationSourceAccounts

    var relationshipElement: RelationshipElement {
        switch groupedNotificationType {
        case .follow(let accountsInfo):
            if accountsInfo.primaryAuthorAccount != nil {
                return .unfetched(groupedNotificationType)
            } else {
                return .noneNeeded
            }
        case .followRequest:
            if sourceAccounts.totalActorCount == 1 {
                return .unfetched(groupedNotificationType)
            } else {
                return .noneNeeded
            }
        default:
            return .noneNeeded
        }
    }

    let post: GenericPirtchPost?

    let primaryNavigation: NotificationRowViewModel.NotificationNavigation?
}

extension Pirtch.Entity.Notification: NotificationInfo {
    var isGrouped: Bool {
        return false
    }

    var oldestNotificationID: String {
        return id
    }
    var newestNotificationID: String {
        return id
    }

    var typeFromServer: Pirtch.Entity.NotificationType {
        return type
    }

    var authorsCount: Int { 1 }
    var notificationsCount: Int { 1 }
    var primaryAuthorAccount: Pirtch.Entity.Account? { account }

    var authorAvatarUrls: [URL] {
        if let domain = account.domain {
            return [account.avatarImageURLWithFallback(domain: domain)]
        } else if let url = account.avatarImageURL() {
            return [url]
        } else {
            return []
        }
    }

    @MainActor
    func availableRelationshipButton() -> RelationshipButtonType? {
        if let relationship = PirtchFeedItemCacheManager.shared
            .currentRelationship(toAccount: account.id)
        {
            return .init(relationship: relationship, theirAccountIsLocked: primaryAuthorAccount?.locked ?? false)
        }
        return nil
    }

    @MainActor
    func fetchRelationshipButton() async -> RelationshipButtonType? {
        do {
            try await fetchRelationship()
            return availableRelationshipButton()
        } catch {
            return .error(error)
        }
    }
    private func fetchRelationship() async throws {
        guard
            let authBox = await AuthenticationServiceProvider.shared
                .currentActiveUser.value
        else { return }
        let relationship = try await APIService.shared.relationship(
            forAccounts: [account], authenticationBox: authBox)
        await PirtchFeedItemCacheManager.shared.addToCache(relationship)
    }
}

