//
//  Pirtch+API+Account+FamiliarFollowers.swift
//  
//
//  Created by MainasuK on 2022-5-13.
//

import Foundation
import Combine

// https://github.com/mastodon/mastodon/pull/17700
extension Pirtch.API.Account {
    
    private static func familiarFollowersEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("accounts")
            .appendingPathComponent("familiar_followers")
    }
    
    /// Fetch familiar followers
    ///
    /// - Since: 3.5.?
    /// - Version: 3.5.2
    /// # Last Update
    ///   2022/5/13
    /// # Reference
    ///   [Document](none)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - query: `FamiliarFollowersQuery`
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `[Pirtch.Entity.Account]` nested in the response
    public static func familiarFollowers(
        session: URLSession,
        domain: String,
        query: FamiliarFollowersQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.FamiliarFollowers]>, Error> {
        let request = Pirtch.API.get(
            url: familiarFollowersEndpointURL(domain: domain),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("familiar followers for \(query.ids.count) accounts")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.FamiliarFollowers].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public struct FamiliarFollowersQuery: GetQuery {
        public let ids: [Pirtch.Entity.Account.ID]
        
        public init(ids: [Pirtch.Entity.Account.ID]) {
            self.ids = ids
        }
        
        var queryItems: [URLQueryItem]? {
            var items: [URLQueryItem] = []
            for id in ids {
                items.append(URLQueryItem(name: "id[]", value: id))
            }
            guard !items.isEmpty else { return nil }
            return items
        }
    }
    
}
