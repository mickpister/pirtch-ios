//
//  APIService+LinkMentionsTimeline.swift
//  PirtchSDK
//
//  Created by Shannon Hughes on 6/25/26.
//

import Foundation
import PirtchSDK

@MainActor extension APIService {
    public func linkMentionsTimeline(
        linkUrl: String,
        sinceID: Pirtch.Entity.Status.ID? = nil,
        maxID: Pirtch.Entity.Status.ID? = nil,
        limit: Int = onceRequestStatusMaxCount,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let query = Pirtch.API.Timeline.LinkMentionsTimelineQuery(
            url: linkUrl,
            maxID: maxID,
            sinceID: sinceID,
            minID: nil,
            limit: limit
        )
        return try await Pirtch.API.Timeline.linkMentions(
            session: session,
            domain: authenticationBox.domain,
            query: query,
            authorization: authenticationBox.userAuthorization
        )
    }
}
