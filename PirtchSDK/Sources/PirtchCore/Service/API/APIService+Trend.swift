//
//  APIService+Trend.swift
//  Pirtch
//
//  Created by MainasuK on 2022-1-18.
//

import Foundation
import PirtchSDK

extension APIService {
    
    public func trendHashtags(
        domain: String,
        query: Pirtch.API.Trends.HashtagQuery?,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Tag]> {
        let response = try await Pirtch.API.Trends.hashtags(
            session: session,
            domain: domain,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
    public func trendStatuses(
        domain: String,
        query: Pirtch.API.Trends.StatusQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let response = try await Pirtch.API.Trends.statuses(
            session: session,
            domain: domain,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()

        return response
    }
    
    public func trendLinks(
        domain: String,
        query: Pirtch.API.Trends.LinkQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Card]> {
        let response = try await Pirtch.API.Trends.links(
            session: session,
            domain: domain,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }
    
}
