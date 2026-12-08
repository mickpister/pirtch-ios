//
//  APIService+Notification.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/4/13.
//

import Combine
import Foundation
import PirtchSDK

extension APIService {
    
    public enum PirtchNotificationScope: String, Hashable, CaseIterable {
        case everything
        case mentions
    }

    public func notifications(
        olderThan maxID: Pirtch.Entity.Status.ID?,
        fromAccount accountID: String? = nil,
        scope: PirtchNotificationScope?,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Notification]> {
        let authorization = authenticationBox.userAuthorization

        let types: [Pirtch.Entity.NotificationType]?
        let excludedTypes: [Pirtch.Entity.NotificationType]?

        switch scope {
        case .everything:
            types = [.follow, .followRequest, .mention, .reblog, .favourite, .poll, .status, .moderationWarning]
            excludedTypes = nil
        case .mentions:
            types = [.mention]
            excludedTypes = [.follow, .followRequest, .reblog, .favourite, .poll]
        case nil:
            types = nil
            excludedTypes = nil
        }

        let query = Pirtch.API.Notifications.Query(
            maxID: maxID,
            types: types,
            excludeTypes: excludedTypes,
            supportedTypes: Pirtch.Entity.NotificationType.supportedTypes,
            accountID: accountID
        )
        
        let response = try await Pirtch.API.Notifications.getNotifications(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authorization
        ).singleOutput()
        
        return response
    }
    
    public func groupedNotifications(
        olderThan maxID: Pirtch.Entity.Notification.ID?,
        newerThan minID: Pirtch.Entity.Notification.ID?,
        fromAccount accountID: String? = nil,
        scope: PirtchNotificationScope?,
        excludingAdminTypes: [Pirtch.Entity.NotificationType]?,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.GroupedNotificationsResults> {
        let authorization = authenticationBox.userAuthorization
        
        let types: [Pirtch.Entity.NotificationType]?
        let excludedTypes: [Pirtch.Entity.NotificationType]?
        
        switch scope {
        case .everything:
            types = nil
            excludedTypes = excludingAdminTypes
        case .mentions:
            types = [.mention]
            excludedTypes = nil
        case nil:
            types = nil
            excludedTypes = nil
        }
        
        let query = Pirtch.API.Notifications.GroupedQuery(
            maxID: maxID,
            minID: minID,
            types: types,
            excludeTypes: excludedTypes,
            supportedTypes: Pirtch.Entity.NotificationType.supportedTypes,
            accountID: accountID
        )
        
        let response = try await Pirtch.API.Notifications.getGroupedNotifications(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authorization)
        
        return response
    }
}

extension APIService {
    
    public func notification(
        notificationID: Pirtch.Entity.Notification.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Notification> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Notifications.getNotification(
            session: session,
            domain: domain,
            notificationID: notificationID,
            authorization: authorization
        ).singleOutput()
        
        return response
    }

}

//MARK: - Notification Policy

extension APIService {
    public func notificationPolicy(authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Response.Content<Pirtch.Entity.NotificationPolicy> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization

        let response = try await Pirtch.API.Notifications.getNotificationPolicy(session: session, domain: domain, authorization: authorization)

        return response
    }

    public func updateNotificationPolicy(
        authenticationBox: PirtchAuthenticationBox,
        forNotFollowing: Pirtch.Entity.NotificationPolicy.NotificationFilterAction,
        forNotFollowers: Pirtch.Entity.NotificationPolicy.NotificationFilterAction,
        forNewAccounts: Pirtch.Entity.NotificationPolicy.NotificationFilterAction,
        forPrivateMentions: Pirtch.Entity.NotificationPolicy.NotificationFilterAction,
        forLimitedAccounts: Pirtch.Entity.NotificationPolicy.NotificationFilterAction
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.NotificationPolicy> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        let query = Pirtch.API.Notifications.UpdateNotificationPolicyQuery(forNotFollowing: forNotFollowing, forNotFollowers: forNotFollowers, forNewAccounts: forNewAccounts, forPrivateMentions: forPrivateMentions, forLimitedAccounts: forLimitedAccounts)

        let response = try await Pirtch.API.Notifications.updateNotificationPolicy(
            session: session,
            domain: domain,
            authorization: authorization,
            query: query
        )

        return response
    }
}

//MARK: - Notification Requests

extension APIService {
    public func notificationRequests(authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Response.Content<[Pirtch.Entity.NotificationRequest]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization

        let response = try await Pirtch.API.Notifications.getNotificationRequests(session: session, domain: domain, authorization: authorization)

        return response
    }

    public func acceptNotificationRequest(authenticationBox: PirtchAuthenticationBox, id: String) async throws -> Pirtch.Response.Content<[String: String]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization

        let response = try await Pirtch.API.Notifications.acceptNotificationRequest(id: id, session: session, domain: domain, authorization: authorization)
        return response
    }

    public func dismissNotificationRequest(authenticationBox: PirtchAuthenticationBox, id: String) async throws -> Pirtch.Response.Content<[String: String]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization

        let response = try await Pirtch.API.Notifications.dismissNotificationRequest(id: id, session: session, domain: domain, authorization: authorization)
        return response
    }
}
