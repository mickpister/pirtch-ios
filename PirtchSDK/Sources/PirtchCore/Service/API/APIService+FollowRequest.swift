//
//  APIService+FollowRequest.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/4/27.
//

import UIKit
import Combine
import PirtchSDK

extension APIService {
    
    public func followRequest(
        userID: Pirtch.Entity.Account.ID,
        query: Pirtch.API.Account.FollowRequestQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Relationship> {
        let response = try await Pirtch.API.Account.followRequest(
            session: session,
            domain: authenticationBox.domain,
            userID: userID,
            query: query,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
        
        return response
    }

    public func pendingFollowRequest(
        userID: Pirtch.Entity.Account.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Account]> {
        let response = try await Pirtch.API.Account.pendingFollowRequest(
            session: session,
            domain: authenticationBox.domain,
            userID: userID,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()

        return response
    }
}
