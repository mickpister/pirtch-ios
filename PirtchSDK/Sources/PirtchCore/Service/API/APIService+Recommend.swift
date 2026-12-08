//
//  APIService+Recommend.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/3/31.
//

import Combine
import Foundation
import PirtchSDK
import OSLog

extension APIService {
    
    public func suggestionAccount(
        query: Pirtch.API.Suggestions.Query?,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
    
        let response = try await Pirtch.API.Suggestions.accounts(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }

    public func suggestionAccountV2(
        query: Pirtch.API.Suggestions.Query?,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.V2.SuggestionAccount]> {
        let response = try await Pirtch.API.V2.Suggestions.accounts(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()

        return response
    }
}

extension APIService {
    
    public func familiarFollowers(
        query: Pirtch.API.Account.FamiliarFollowersQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.FamiliarFollowers]> {
        let response = try await Pirtch.API.Account.familiarFollowers(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()

        return response
    }
    
}
