//
//  µ.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021/2/3.
//

import Foundation
import Combine
import PirtchSDK

public extension Notification.Name {
    static let userFetched = Notification.Name(rawValue: "org.joinpirtch.app.user-fetched")
}

@MainActor extension APIService {
    
    public func homeTimeline(
        itemsNoOlderThan sinceID: Pirtch.Entity.Status.ID? = nil,
        itemsImmediatelyAfter minID: Pirtch.Entity.Status.ID? = nil,
        itemsImmediatelyBefore maxID: Pirtch.Entity.Status.ID? = nil,
        limit: Int = onceRequestStatusMaxCount,
        local: Bool? = nil,
        excludeReplies: Bool? = nil,
        excludeReblogs: Bool? = nil,
        excludeQuotes: Bool? = nil,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        let query = Pirtch.API.Timeline.HomeTimelineQuery(
            maxID: maxID,
            sinceID: sinceID,
            minID: minID,
            limit: limit,
            local: local,
            excludeReplies: excludeReplies,
            excludeReblogs: excludeReblogs,
            excludeQuotes: excludeQuotes
        )

        let response = try await Pirtch.API.Timeline.home(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        ).singleOutput()

        return response
    }
    
}
