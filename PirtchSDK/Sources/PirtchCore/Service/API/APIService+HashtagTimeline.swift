//
//  APIService+HashtagTimeline.swift
//  Pirtch
//
//  Created by BradGao on 2021/3/30.
//

import Foundation
import Combine
import PirtchSDK

@MainActor extension APIService {
    
    public func hashtagTimeline(
        sinceID: Pirtch.Entity.Status.ID? = nil,
        maxID: Pirtch.Entity.Status.ID? = nil,
        limit: Int = onceRequestStatusMaxCount,
        local: Bool? = nil,
        hashtag: String,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization

        let query = Pirtch.API.Timeline.HashtagTimelineQuery(
            maxID: maxID,
            sinceID: sinceID,
            minID: nil,     // prefer sinceID
            limit: limit,
            local: local,
            onlyMedia: false
        )

        let response = try await Pirtch.API.Timeline.hashtag(
            session: session,
            domain: domain,
            query: query,
            hashtag: hashtag,
            authorization: authorization
        )

        return response
    }
    
}

