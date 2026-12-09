//
//  Pirtch+API+Account+FollowedTags.swift
//  
//
//  Created by Marcus Kida on 22.11.22.
//

import Foundation
import Combine

extension Pirtch.API.Account {

    static func followedTagsEndpointURL(domain: String) -> URL {
        return Pirtch.API.endpointURL(domain: domain)
            .appendingPathComponent("followed_tags")
    }
    
    /// Followed Tags
    ///
    /// View your followed hashtags.
    ///
    /// - Since: 4.0.0
    /// - Version: 4.0.3
    /// # Reference
    ///   [Document](https://docs.joinmastodon.org/methods/followed_tags/)
    /// - Parameters:
    ///   - session: `URLSession`
    ///   - domain: Pirtch instance domain. e.g. "example.com"
    ///   - authorization: User token
    /// - Returns: `AnyPublisher` contains `[Tag]` nested in the response
    public static func followedTags(
        session: URLSession,
        domain: String,
        query: FollowedTagsQuery,
        authorization: Pirtch.API.OAuth.Authorization
    ) -> AnyPublisher<Pirtch.Response.Content<[Pirtch.Entity.Tag]>, Error> {
        let request = Pirtch.API.get(
            url: followedTagsEndpointURL(domain: domain),
            query: query,
            authorization: authorization
        )
        RateLimitViewModel.shared.didMakeRequest("followed tags")
        return session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                let value = try Pirtch.API.decode(type: [Pirtch.Entity.Tag].self, from: data, response: response)
                return Pirtch.Response.Content(value: value, response: response)
            }
            .eraseToAnyPublisher()
    }
    
    public struct FollowedTagsQuery: Codable, GetQuery {
                
        public let limit: Int? // default 100
        
        enum CodingKeys: String, CodingKey {
            case limit
        }
        
        public init(
            limit: Int?
        ) {
            self.limit = limit
        }
        
        var queryItems: [URLQueryItem]? {
            var items: [URLQueryItem] = []
            limit.flatMap { items.append(URLQueryItem(name: "limit", value: String($0))) }
            guard !items.isEmpty else { return nil }
            return items
        }

    }
    
}
