//
//  APIService+UserTimeline.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-3-30.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
 
    public func userTimeline(
        accountID: String,
        maxID: Pirtch.Entity.Status.ID? = nil,
        sinceID: Pirtch.Entity.Status.ID? = nil,
        limit: Int = onceRequestStatusMaxCount,
        excludeReplies: Bool? = nil,
        excludeReblogs: Bool? = nil,
        onlyMedia: Bool? = nil,
        tagged: String? = nil,
        pinnedOnly: Bool? = nil,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let query = Pirtch.API.Account.AccountStatusesQuery(
            maxID: maxID,
            sinceID: sinceID,
            excludeReplies: excludeReplies,
            excludeReblogs: excludeReblogs,
            onlyMedia: onlyMedia,
            tagged: tagged,
            pinned: pinnedOnly,
            limit: limit
        )
        
        let response = try await Pirtch.API.Account.statuses(
            session: session,
            domain: domain,
            accountID: accountID,
            query: query,
            authorization: authorization
        ).singleOutput()

        return response
    }   // end func
    
}
