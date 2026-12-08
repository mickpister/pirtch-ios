//
//  APIService+Favorite.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/2/8.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
    
    private struct PirtchFavoriteContext {
        let statusID: PirtchStatus.ID
        let isFavorited: Bool
        let favoritedCount: Int64
    }
    
    public func favorite(
        status: PirtchStatus,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Status> {
        
        // update like state and retrieve like context
        let _status = status.reblog ?? status
        let isFavorited = _status.entity.favourited == true
        let favoritedCount = Int64(_status.entity.favouritesCount)

        let favoriteContext = PirtchFavoriteContext(
            statusID: _status.id,
            isFavorited: isFavorited,
            favoritedCount: favoritedCount
        )

        // request like or undo like
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let response = try await Pirtch.API.Favorites.favorites(
                domain: authenticationBox.domain,
                statusID: favoriteContext.statusID,
                session: session,
                authorization: authenticationBox.userAuthorization,
                favoriteKind: favoriteContext.isFavorited ? .destroy : .create
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        return response
    }
    
    public func favourite(
        actionableStatusID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Status {
        
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let response = try await Pirtch.API.Favorites.favorites(
                domain: authenticationBox.domain,
                statusID: actionableStatusID,
                session: session,
                authorization: authenticationBox.userAuthorization,
                favoriteKind: .create
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        return response.value
    }
    
    public func unfavourite(
        actionableStatusId: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Status {
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let response = try await Pirtch.API.Favorites.favorites(
                domain: authenticationBox.domain,
                statusID: actionableStatusId,
                session: session,
                authorization: authenticationBox.userAuthorization,
                favoriteKind: .destroy
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        return response.value
    }
}

@MainActor extension APIService {
    public func favoritedStatuses(
        limit: Int = onceRequestStatusMaxCount,
        maxID: String? = nil,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let query = Pirtch.API.Favorites.FavoriteStatusesQuery(limit: limit, minID: nil, maxID: maxID)
        
        let response = try await Pirtch.API.Favorites.favoritedStatus(
            domain: authenticationBox.domain,
            session: session,
            authorization: authenticationBox.userAuthorization,
            query: query
        ).singleOutput()

        return response
    }   // end func
}

extension APIService {
    public func favoritedBy(
        actionableStatusID: Pirtch.Entity.Status.ID,
        query: Pirtch.API.Statuses.FavoritedByQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
        let response = try await Pirtch.API.Statuses.favoritedBy(
            session: session,
            domain: authenticationBox.domain,
            statusID: actionableStatusID,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()

        return response
    }   // end func
}
