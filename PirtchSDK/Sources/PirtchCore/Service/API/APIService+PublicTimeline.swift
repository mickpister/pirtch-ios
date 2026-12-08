//
//  APIService+PublicTimeline.swift
//  Pirtch
//
//  Created by MainasuK on 2022-4-29.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
 
    public func publicTimeline(
        query: Pirtch.API.Timeline.PublicTimelineQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Timeline.public(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        ).singleOutput()

        return response
    }   // end func
    
}
