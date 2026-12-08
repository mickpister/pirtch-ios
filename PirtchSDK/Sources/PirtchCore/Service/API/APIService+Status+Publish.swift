//
//  APIService+Status+Publish.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-7-20.
//

import Foundation
import Combine
import PirtchSDK

extension APIService {

    public func publishStatus(
        domain: String,
        idempotencyKey: String?,
        query: Pirtch.API.Statuses.PublishStatusQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Status> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization

        let response = try await Pirtch.API.Statuses.publishStatus(
            session: session,
            domain: domain,
            idempotencyKey: idempotencyKey,
            query: query,
            authorization: authorization
        ).singleOutput()

        return response
    }

}
