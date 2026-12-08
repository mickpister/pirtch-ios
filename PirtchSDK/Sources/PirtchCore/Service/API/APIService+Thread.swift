//
//  APIService+Thread.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-4-12.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {
    
    public func statusContext(
        statusID: Pirtch.Entity.Status.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Context> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Statuses.statusContext(
            session: session,
            domain: domain,
            statusID: statusID,
            authorization: authorization
        ).singleOutput()

        return response
    }   // end func
}
