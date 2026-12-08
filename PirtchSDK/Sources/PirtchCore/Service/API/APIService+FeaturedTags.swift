//
//  APIService+FeaturedTags.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 1/7/26.
//


import Foundation
import Combine
import PirtchSDK

extension APIService {
    
    public func featuredTags(forAccount accountID: Pirtch.Entity.Account.ID?, authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.FeaturedTag]> {
        let result: Result<Pirtch.Response.Content<[Pirtch.Entity.FeaturedTag]>, Error>
        do {
            let response = try await Pirtch.API.FeaturedTags.featuredTags(
                accountID: accountID,
                domain: authenticationBox.domain,
                session: session,
                authorization: authenticationBox.userAuthorization
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
        
        let response = try result.get()
        
        return response
    }

    /// The tagName should NOT include the '#'
    public func feature(
        tagName: String,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.FeaturedTag> {
        let result: Result<Pirtch.Response.Content<Pirtch.Entity.FeaturedTag>, Error>
        do {
            let response = try await Pirtch.API.FeaturedTags.feature(
                tag: tagName,
                domain: authenticationBox.domain,
                session: session,
                authorization: authenticationBox.userAuthorization
            ).singleOutput()
            result = .success(response)
        } catch {
            result = .failure(error)
        }
                
        let response = try result.get()
        
        return response
    }
    
    public func unfeature(
        tag: Pirtch.Entity.FeaturedTag,
        authenticationBox: PirtchAuthenticationBox
    ) async throws {
        try await Pirtch.API.FeaturedTags.unfeature(
            tag: tag,
            domain: authenticationBox.domain,
            session: session,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
    }
}
