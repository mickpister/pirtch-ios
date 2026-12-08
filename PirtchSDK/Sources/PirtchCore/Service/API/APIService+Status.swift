//
//  APIService+Status.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-3-10.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {

    public func status(
        statusID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Status> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Statuses.status(
            session: session,
            domain: domain,
            statusID: statusID,
            authorization: authorization
        ).singleOutput()

        return response
    }
    
    public func deleteContentPost(
        _ postID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Status {
        let authorization = authenticationBox.userAuthorization
        
        let _query: Pirtch.API.Statuses.DeleteStatusQuery? = Pirtch.API.Statuses.DeleteStatusQuery(id: postID)
        guard let query = _query else {
            throw APIError.implicit(.badRequest)
        }
        
        let response = try await Pirtch.API.Statuses.deleteStatus(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authorization
        ).singleOutput()
        
        return response.value
    }
    
    public func revokeQuoteAuthorization(
        forQuotedId quotedID: Pirtch.Entity.Status.ID,
        fromQuotingId quotingID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Status {
            let authorization = authenticationBox.userAuthorization
            
            let _query: Pirtch.API.Statuses.RevokeQuoteAuthorizationQuery? = Pirtch.API.Statuses.RevokeQuoteAuthorizationQuery(quotedId: quotedID, quotingId: quotingID)
            guard let query = _query else {
                throw APIError.implicit(.badRequest)
            }
            
            let response = try await Pirtch.API.Statuses.revokeQuoteAuthorization(
                session: session,
                domain: authenticationBox.domain,
                query: query,
                authorization: authorization
            ).singleOutput()
            
            return response.value
    }

    public func updateQuotePolicy(
        forStatus statusId: Pirtch.Entity.Status.ID,
        to newPolicy: Pirtch.Entity.Source.QuotePolicy,
        authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Entity.Status {
            
            let authorization = authenticationBox.userAuthorization
            
            let _query: Pirtch.API.Statuses.UpdateQuotePolicyQuery? = Pirtch.API.Statuses.UpdateQuotePolicyQuery(statusId: statusId, newPolicy: newPolicy)
            guard let query = _query else {
                throw APIError.implicit(.badRequest)
            }
            
            let response = try await Pirtch.API.Statuses.updateQuotePolicy(
                session: session,
                domain: authenticationBox.domain,
                query: query,
                authorization: authorization
            ).singleOutput()
            
            return response.value
            
    }

    public func muteConversation(
        _ mute: Bool,
        actionableStatusID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Entity.Status {
        try await Pirtch.API.Statuses.muteConversation(
            mute,
            session: session,
            domain: authenticationBox.domain,
            statusID: actionableStatusID,
            authorization: authenticationBox.userAuthorization
        ).value
        
    }
}
