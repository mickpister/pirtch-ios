//
//  APIService+Block.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-4-2.
//

import UIKit
import Combine
import PirtchSDK

extension APIService {
    
    private struct PirtchBlockContext {
        let sourceUserID: String
        let targetUserID: String
        let targetUsername: String
        let isBlocking: Bool
        let isFollowing: Bool
    }
    
    @discardableResult
    public func getBlocked(
        sinceID: Pirtch.Entity.Status.ID? = nil,
        limit: Int? = nil,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
        let response = try await Pirtch.API.Account.blocks(
            session: session,
            domain: authenticationBox.domain,
            sinceID: sinceID,
            limit: limit,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
    public func block(_ account: Pirtch.Entity.Account.ID, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Relationship {
        let response = try await Pirtch.API.Account.block(
            session: session,
            domain: authenticationBox.domain,
            accountID: account,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response.value
    }
    
    public func unblock(_ account: Pirtch.Entity.Account.ID, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Relationship {
        let response = try await Pirtch.API.Account.unblock(
            session: session,
            domain: authenticationBox.domain,
            accountID: account,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response.value
    }
    
}
