//
//  APIService+Mute.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-4-2.
//

import UIKit
import Combine
import PirtchSDK

extension APIService {
    
    private struct PirtchMuteContext {
        let targetUserID: String
        let targetUsername: String
        let isMuting: Bool
    }
    
    @discardableResult
    public func getMutes(
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
        try await _getMutes(sinceID: nil, limit: nil, authenticationBox: authenticationBox)
    }
    
    private func _getMutes(
        sinceID: Pirtch.Entity.Status.ID?,
        limit: Int?,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
        let response = try await Pirtch.API.Account.mutes(
            session: session,
            domain: authenticationBox.domain,
            sinceID: sinceID,
            limit: limit,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
    public func mute(_ accountID: Pirtch.Entity.Account.ID, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Relationship {
        let response = try await Pirtch.API.Account.mute(
            session: session,
            domain: authenticationBox.domain,
            accountID: accountID,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        return response.value
    }
    
    public func unmute(_ accountID: Pirtch.Entity.Account.ID, authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Relationship {
        let response = try await Pirtch.API.Account.unmute(
            session: session,
            domain: authenticationBox.domain,
            accountID: accountID,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        return response.value
    }
    

}

