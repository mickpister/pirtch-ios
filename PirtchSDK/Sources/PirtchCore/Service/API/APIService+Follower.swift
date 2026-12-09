//
//  APIService+Follower.swift
//  Pirtch
//
//  Created by Cirno MainasuK on 2021-11-1.
//

import UIKit
import Combine
import PirtchSDK

extension APIService {
    
    public func followers(
        userID: Pirtch.Entity.Account.ID,
        maxID: String?,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let query = Pirtch.API.Account.FollowerQuery(
            maxID: maxID,
            limit: nil
        )
        let response = try await Pirtch.API.Account.followers(
            session: session,
            domain: domain,
            userID: userID,
            query: query,
            authorization: authorization
        ).singleOutput()

        return response
    }
}
