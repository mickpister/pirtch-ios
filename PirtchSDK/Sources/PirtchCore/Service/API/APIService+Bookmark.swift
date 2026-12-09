//
//  APIService+Bookmark.swift
//  Pirtch
//
//  Created by ProtoLimit on 2022/07/28.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {

    private struct PirtchBookmarkContext {
        let statusID: Pirtch.Entity.Status.ID
        let isBookmarked: Bool
    }

    public func bookmark(
        record: PirtchStatus,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Status> {
                
        // update bookmark state and retrieve bookmark context
        let _status = record.entity
        let status = _status.reblog ?? _status
        let isBookmarked = status.bookmarked == true

        let bookmarkContext = PirtchBookmarkContext(
            statusID: status.id,
            isBookmarked: isBookmarked
        )

        // request bookmark or undo bookmark
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let response = try await Pirtch.API.Bookmarks.bookmarks(
                domain: authenticationBox.domain,
                statusID: bookmarkContext.statusID,
                session: session,
                authorization: authenticationBox.userAuthorization,
                bookmarkKind: bookmarkContext.isBookmarked ? .destroy : .create
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
                
        let response = try result.get()
        
        // update bookmark state
        record.entity = response.value
        
        return response
    }
    
}

@MainActor extension APIService {
    public func bookmarkedStatuses(
        limit: Int = onceRequestStatusMaxCount,
        maxID: String? = nil,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let query = Pirtch.API.Bookmarks.BookmarkStatusesQuery(limit: limit, minID: nil, maxID: maxID)
        
        let response = try await Pirtch.API.Bookmarks.bookmarkedStatus(
            domain: authenticationBox.domain,
            session: session,
            authorization: authenticationBox.userAuthorization,
            query: query
        ).singleOutput()

        return response
    }   // end func
    
    public func bookmark(
        actionableStatusId: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Status {
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let response = try await Pirtch.API.Bookmarks.bookmarks(
                domain: authenticationBox.domain,
                statusID: actionableStatusId,
                session: session,
                authorization: authenticationBox.userAuthorization,
                bookmarkKind: .create
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        return response.value
    }
    
    public func unbookmark(
        actionableStatusId: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Status {
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.Status>, Error>
        do {
            let response = try await Pirtch.API.Bookmarks.bookmarks(
                domain: authenticationBox.domain,
                statusID: actionableStatusId,
                session: session,
                authorization: authenticationBox.userAuthorization,
                bookmarkKind: .destroy
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        return response.value
    }
    
}
