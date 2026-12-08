//
//  APIService+Poll.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-3-3.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
    
    public func poll(
        poll: Pirtch.Entity.Poll,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Poll> {
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Polls.poll(
            session: session,
            domain: authenticationBox.domain,
            pollID: poll.id,
            authorization: authorization
        ).singleOutput()

        return response
    }
    
}

extension APIService {

    public func vote(
        poll: Pirtch.Entity.Poll,
        choices: [Int],
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Poll> {

        let response = try await Pirtch.API.Polls.vote(
            session: session,
            domain: authenticationBox.domain,
            pollID: poll.id,
            query: Pirtch.API.Polls.VoteQuery(choices: choices),
            authorization: authenticationBox.userAuthorization
        ).singleOutput()

        return response
    }
    
}
