//
//  APIService+Reblog.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-3-9.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
    
    private struct PirtchReblogContext {
        let statusID: Pirtch.Entity.Status.ID
        let isReblogged: Bool
        let rebloggedCount: Int64
    }
    
    public func reblog(
        status: PirtchStatus,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Status> {
       
        // update repost state and retrieve repost context
        let _status = status.reblog ?? status
        let isReblogged = _status.entity.reblogged == true
        let rebloggedCount = Int64(_status.entity.reblogsCount)

        let reblogContext = PirtchReblogContext(
            statusID: _status.id,
            isReblogged: isReblogged,
            rebloggedCount: rebloggedCount
        )
        
        // request repost or undo repost
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let response = try await Pirtch.API.Reblog.reblog(
                session: session,
                domain: authenticationBox.domain,
                statusID: reblogContext.statusID,
                reblogKind: reblogContext.isReblogged ? .undoReblog : .reblog(query: Pirtch.API.Reblog.ReblogQuery(visibility: .public)),
                authorization: authenticationBox.userAuthorization
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
                
        let response = try result.get()
        return response
    }
    
    /// If visibility is nil, will use the account's default visibility
    public func boost(
        boostableStatusId: Pirtch.Entity.Status.ID,
        withVisibility visibility: Pirtch.Entity.Source.Privacy? = nil,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Status {
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let defaultVisibility = authenticationBox.authentication.cachedAccount()?.source?.privacy ?? .public
            let response = try await Pirtch.API.Reblog.reblog(
                session: session,
                domain: authenticationBox.domain,
                statusID: boostableStatusId,
                reblogKind: .reblog(query: Pirtch.API.Reblog.ReblogQuery(visibility: visibility ?? defaultVisibility)),
                authorization: authenticationBox.userAuthorization
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        return response.value
    }
    
    public func unboost(
        boostableStatusId: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Status {
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let response = try await Pirtch.API.Reblog.reblog(
                session: session,
                domain: authenticationBox.domain,
                statusID: boostableStatusId,
                reblogKind: .undoReblog,
                authorization: authenticationBox.userAuthorization
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        return response.value
    }
}

extension APIService {
    public func boostedBy(
        actionableStatusID: Pirtch.Entity.Status.ID,
        query: Pirtch.API.Statuses.RebloggedByQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
        let response = try await Pirtch.API.Statuses.boostedBy(
            session: session,
            domain: authenticationBox.domain,
            statusID: actionableStatusID,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()

        return response
    }
}
