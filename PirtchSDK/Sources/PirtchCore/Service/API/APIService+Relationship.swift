//
//  APIService+Relationship.swift
//  Pirtch
//
//  Created by MainasuK Cirno on 2021-4-1.
//

import UIKit
import Combine
import PirtchSDK

extension Notification.Name {
    public static let relationshipChanged = Notification.Name(rawValue: "org.joinpirtch.app.relationship-changed")
}

public enum UserInfoKey {
    public static let relationship = "relationship"
}

extension APIService {
    public func relationship(
        forAccounts accounts: [Pirtch.Entity.Account],
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> [String : Pirtch.Entity.Relationship] {
        
        let ids: [String] = accounts.compactMap { $0.id }
        return try await relationship(forAccountIds: ids, authenticationBox: authenticationBox)
    }
    
    public func relationship(
        forAccountIds ids: [String],
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> [String : Pirtch.Entity.Relationship] {

        guard ids.isEmpty == false else { throw APIError.implicit(.badRequest) }

        let dedupedIds = Array(Set(ids))
        let chunkSize = 100
        var relationships = [String : Pirtch.Entity.Relationship]()
        for start in stride(from: 0, to: dedupedIds.count, by: chunkSize) { // asking for too many at once can cause an API error
            let end = min(start + chunkSize, dedupedIds.count)
            let chunk = Array(dedupedIds[start..<end])
            let query = Pirtch.API.Account.RelationshipQuery(ids: chunk)
            let response = try await Pirtch.API.Account.relationships(
                session: session,
                domain: authenticationBox.domain,
                query: query,
                authorization: authenticationBox.userAuthorization
            ).singleOutput()

            for relationship in response.value {
                relationships[relationship.id] = relationship
            }
        }
        return relationships
    }

}
