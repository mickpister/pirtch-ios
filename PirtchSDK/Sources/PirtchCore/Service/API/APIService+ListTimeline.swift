import Foundation
import Combine
import PirtchSDK

extension APIService {
    public func listTimeline(
        id: String,
        query: Pirtch.API.Timeline.PublicTimelineQuery,
        authenticationBox: PirtchAuthenticationBox
    ) async throws -> Pirtch.Response.Content<[Pirtch.Entity.Status]> {
        let domain = authenticationBox.domain
        let authorization = authenticationBox.userAuthorization
        
        let response = try await Pirtch.API.Timeline.list(
            session: session,
            domain: domain,
            query: query,
            id: id,
            authorization: authorization
        )

        return response
    }
}

extension APIService {
    public func addAccountToList(
        listID: Pirtch.Entity.List.ID,
        accountID: Pirtch.Entity.Account.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws {
        try await Pirtch.API.Lists.addAccountToList(
            listId: listID,
            accountID: accountID,
            session: session,
            domain: authenticationBox.domain,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
    }
    
    public func removeAccountFromList(
        listID: Pirtch.Entity.List.ID,
        accountID: Pirtch.Entity.Account.ID,
        authenticationBox: PirtchAuthenticationBox
    ) async throws {
        try await Pirtch.API.Lists.deleteAccountFromList(
            listId: listID,
            accountID: accountID,
            session: session,
            domain: authenticationBox.domain,
            authorization: authenticationBox.userAuthorization
        ).singleOutput()
    }
}
