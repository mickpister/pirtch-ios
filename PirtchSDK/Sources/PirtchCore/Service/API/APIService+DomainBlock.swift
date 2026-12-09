//
//  APIService+DomainBlock.swift
//  Pirtch
//
//  Created by sxiaojian on 2021/4/29.
//

import Combine
import CoreData
import Foundation
import PirtchSDK

extension APIService {
    func getDomainblocks(
        domain: String,
        limit: Int = onceRequestDomainBlocksMaxCount,
        authorizationBox: PirtchAuthenticationBox
    ) -> AnyPublisher<Pirtch.Response.Content<[String]>, Error> {
        let authorization = authorizationBox.userAuthorization
        
        let query = Pirtch.API.DomainBlock.Query(
            maxID: nil, sinceID: nil, limit: limit
        )
        return Pirtch.API.DomainBlock.getDomainblocks(
            domain: domain,
            session: session,
            authorization: authorization,
            query: query
        )
        .eraseToAnyPublisher()
    }


    public func blockDomain(
        account: Pirtch.Entity.Account,
        authorizationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Empty> {
        let authorization = authorizationBox.userAuthorization

        guard let domain = account.domainFromAcct else {
            throw APIError.implicit(.badRequest)
        }

        let result = try await Pirtch.API.DomainBlock.blockDomain(
            domain: authorizationBox.domain,
            blockDomain: domain,
            session: session,
            authorization: authorization
        ).singleOutput()

        return result
    }
    
    public func unblockDomain(
        account: Pirtch.Entity.Account,
        authorizationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<Pirtch.Entity.Empty> {
        let authorization = authorizationBox.userAuthorization

        guard let domain = account.domainFromAcct else {
            throw APIError.implicit(.badRequest)
        }

        let result = try await Pirtch.API.DomainBlock.unblockDomain(
            domain: authorizationBox.domain,
            blockDomain: domain,
            session: session,
            authorization: authorization
        ).singleOutput()

        return result
    }
}
