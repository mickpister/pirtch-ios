//
//  APIService+PaginationLinks.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 11/17/25.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
    
    public func statuses(
        fromUrl url: URL,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let response = try await Pirtch.API.Timeline.statuses(
            session: session,
            url: url,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()

        return response
    }
    
    public func accounts(
        fromUrl url: URL,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
        let response = try await Pirtch.API.Timeline.accounts(
            session: session,
            url: url,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
    public func hashtags(
        fromUrl url: URL,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Tag]> {
        let response = try await Pirtch.API.Timeline.hashtags(
            session: session,
            url: url,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
    public func links(
        fromUrl url: URL,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Card]> {
        let response = try await Pirtch.API.Timeline.links(
            session: session,
            url: url,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
    public func suggestionAccounts(
        fromUrl url: URL,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.V2.SuggestionAccount]> {
        let response = try await Pirtch.API.Timeline.suggestionAccounts(
            session: session,
            url: url,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }

    public func ungroupedNotifications(
        fromUrl url: URL,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Notification]> {
        let response = try await Pirtch.API.Timeline.ungroupedNotifications(
            session: session,
            url: url,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
    public func groupedNotifications(
        fromUrl url: URL,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.GroupedNotificationsResults> {
        let response = try await Pirtch.API.Timeline.groupedNotifications(
            session: session,
            url: url,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
    public func notificationRequests(
        fromUrl url: URL,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.NotificationRequest]> {
        let response = try await Pirtch.API.Timeline.notificationRequests(
            session: session,
            url: url,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
}
