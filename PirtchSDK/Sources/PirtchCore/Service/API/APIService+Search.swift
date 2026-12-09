//
//  APIService+Search.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/3/31.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
 
    public func search(
        query: Pirtch.API.V2.Search.Query,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.SearchResult> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization

        let response = try await Pirtch.API.V2.Search.search(
            session: session,
            domain: domain,
            query: query,
            authorization: authorization
        ).singleOutput()
        
        return response
    }

}
