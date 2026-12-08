//
//  APIService+Tags.swift
//  
//
//  Created by Marcus Kida on 23.11.22.
//

import Foundation
import Combine
import PirtchSDK

extension Notification.Name {
    public static let followedTagsDidChange = Notification.Name(rawValue: "org.joinpirtch.app.followed-tags-changed")
}

extension APIService {
    
    public func getTagInformation(
        for tag: String,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Tag> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Tags.getTagInformation(
            session: session,
            domain: domain,
            tagId: tag,
            authorization: authorization
        ).singleOutput()
        
        return response
    }
    
    public func followTag(
        for tag: String,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Tag> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Tags.followTag(
            session: session,
            domain: domain,
            tagId: tag,
            authorization: authorization
        ).singleOutput()
        
        NotificationCenter.default.post(name: .followedTagsDidChange, object: nil)
        
        return response
    }
    
    public func unfollowTag(
        for tag: String,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Tag> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Tags.unfollowTag(
            session: session,
            domain: domain,
            tagId: tag,
            authorization: authorization
        ).singleOutput()
        
        NotificationCenter.default.post(name: .followedTagsDidChange, object: nil)

        return response
    }
    
    public func getSuggestedTags(authenticationBox: PirtchAuthenticationBox) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Tag]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.FeaturedTags.getSuggestedTags(
            session: session,
            domain: domain,
            authorization: authorization
        ).singleOutput()
        
        return response
    }
}
